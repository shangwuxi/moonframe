# MoonFrame：二维线弹性框架分析

[![验收流水线](https://github.com/shangwuxi/moonframe/actions/workflows/ci.yml/badge.svg)](https://github.com/shangwuxi/moonframe/actions/workflows/ci.yml)

MoonFrame 是用 MoonBit 实现的可嵌入数值库：将平面节点、杆件、支承及荷载转换为弹性位移、支反力、杆端力、连续截面内力和挠度。采用每节点三自由度、小变形 Euler–Bernoulli 梁柱模型，无 Python、浏览器、文件系统或网络运行时依赖。

- **力学教学**：从悬臂输入得到解析挠度和整体平衡校核；见 `examples/education`。
- **CAD / 参数化工具**：任意方向多杆框架经 JSON 往返后求解，输出杆端力与挠度采样；见 `examples/cad`。
- **批处理分析**：组合独立荷载工况，输出带控制工况索引的截面包络；见 `examples/batch`。

这是计算内核，不是建筑规范设计、结构安全认证或施工决策工具。工程用途需要独立模型校核、专业审查及验证。

## 环境与安装

开发及 CI 固定 **moonc `1.0.0-rc2+ca74ebe6d`，moon / moonrun `0.1.20261207`**。CI 从官方精确版本档案下载并核验 SHA256，见 `tools/install-ci.sh`。不要求切换用户其他项目的全局工具链。支持 wasm-gc、wasm、js、native；JS 需要 Node.js，native 需要兼容 C 编译器。

在已有 MoonBit 模块中执行：

```sh
moon add shangwuxi/moonframe@0.1.0
```

包的 `moon.pkg`：

```moonbit
import { "shangwuxi/moonframe" }
pkgtype(kind: "executable")
```

创建 `main.mbt`：

```moonbit
fn main {
  let model = @moonframe.Model::new()
  ignore(model.add_node(0.0, 0.0).unwrap())
  ignore(model.add_node(2.0, 0.0).unwrap())
  let section = @moonframe.Section::new(100.0, 3.0, 4.0).unwrap()
  ignore(model.add_member(0, 1, section).unwrap())
  let supports = model.supports()
  supports.fixed(0).unwrap()
  let load = model.load_case()
  load.add_nodal(1, 0.0, -12.0, 0.0).unwrap()
  let result = model.solve(supports, load).unwrap()
  let tip = result.displacement_at(1, @moonframe.Y).unwrap()
  if !@moonframe.nearly_equal(tip, -0.08) { abort("unexpected tip") }
  println("tip_y = -0.08")
}
```

运行 `moon run . --target wasm-gc`，输出 `tip_y = -0.08`。示例的无量纲一致单位下，`EI=400`，`L=2`，挠度为 `PL³/(3EI)=-0.08`。应用代码应处理 `Result`，这里的 unwrap 仅用于固定有效示例。

## 核心能力与约定

| 输入 / API | 输出与边界 |
|---|---|
| `Section::new(E,A,I)`、`add_node`、`add_member` | 校验有限正材料 / 截面、非零杆长、索引及刚度范围 |
| `supports.prescribe(node,dof,value)` / `fixed` | 全局 X、Y、逆时针 Rz；支持非零沉降，不覆盖冲突约束 |
| `add_spring` | 对地零参考线性弹簧，同自由度可并联 |
| `add_nodal`、`add_uniform`、`add_uniform_global` | 节点力 / 矩、局部或全局均布力；一致等效荷载 |
| `release(index,start,end)` | 杆端转角静力凝聚、等效荷载同凝聚、杆内独立转角恢复 |
| `combine([(factor,case),...])` | 线性工况组合，拒绝拓扑不一致；非零支承沉降不乘组合系数 |
| `solve`、`member_end_forces` | 尺度平衡、带主元消去、回代误差校验；位移 / 反力 / 杆端作用力 |
| `section_force` / `force_diagram` | 正拉力 N、左段向上 V、正弯矩 M（下缘受拉）；解析连续场 |
| `deflection` / `deflection_diagram` | 含均布荷载特解的轴向二次 / 横向四次位移及转角，不只插值节点 |
| `force_critical_stations` / `force_envelope` | 端点及剪力零点；指定站位逐点包络及控制工况，非同时发生的力状态 |
| `equilibrium` / `member_strain_energy` | 外载与对地反力平衡、自由 DOF 残差、含特解的物理应变能 |
| `export_analysis` / `import_analysis` | 无 IO 的版本化 JSON 往返、严格形状 / 数值 / 资源校验 |

局部 X 从杆起点指向终点，局部 Y 是其逆时针法向；节点平移使用全局坐标。`member_end_forces` 是节点施加给杆件的局部六分量 `[Fx0,Fy0,M0,Fx1,Fy1,M1]`，与截面切面正号不同。`reaction_at` 是约束反力（自由 DOF 的值为数值残差），弹簧对结构的力由 `spring_reactions` 单独给出；**整体平衡必须同时计入两者**。始终自行选择一致单位，不进行单位换算。

仅铰释放不自动固定节点：如果某节点转角没有任何连接刚度，则需显式约束其未使用转角，否则返回 `Singular`。该策略不会隐藏真实机构。`Solution` 是模型 / 荷载快照，返回数组可改动但不影响内部结果。模型构建顺序是节点及杆件 → 创建工况和支承；随后改变拓扑会使旧工况失效。

## JSON 交换

schema v1 的必填字段（不接受未知字段和重复键）：

```json
{"version":1,"nodes":[[0,0],[2,0]],"members":[[0,1,100,3,4,0,0]],"supports":[[0,0,0],[0,1,0],[0,2,0]],"nodal":[[1,0,-12,0]],"uniform":[],"springs":[]}
```

- `members`：`[起点,终点,E,A,I,起端释放0或1,末端释放0或1]`。
- `supports`：`[节点,自由度0=X/1=Y/2=Rz,位移值]`。
- `nodal`：`[节点,Fx,Fy,Mz]`；`uniform`：`[杆件,qx,qy]`（局部坐标）；`springs`：`[节点,自由度,刚度]`。
- 调用 `import_analysis(text).unwrap().solve()` 求解；`export_analysis(model,supports,load)` 导出累积后的单工况。JSON 键的序列化顺序不构成跨版本协议保证。

## 复现、测试与示例

```sh
git clone https://github.com/shangwuxi/moonframe.git
cd moonframe
moon info
moon fmt --check
moon check --target wasm-gc --deny-warn
moon build --target wasm-gc --deny-warn
moon test --target wasm-gc --deny-warn
moon run examples/education --target wasm-gc
moon run examples/cad --target wasm-gc
moon run examples/batch --target wasm-gc
python tools/reference.py --check
python tools/validate.py wasm-gc
```

把最后命令目标改为 `wasm`、`js`、`native` 可复现其他后端。CI 对四目标分别执行检查、构建、测试、独立参考算例和三个真实工作流。库内 **32 项测试**，其中 4 组超静定门架参考采用仓库内独立 Python 高斯积分 + Cholesky 实现，生产实现使用显式单元矩阵 + 尺度平衡带主元消去；另有解析悬臂、简支 / 固支均布梁、沉降、弹簧、双铰、旋转客观性、资源和非法输入测试。没有宣称代码覆盖率百分比或与 Pynite 全功能一致。

## 限制与诊断

- 128 节点（384 自由度）、512 杆件、384 弹簧；密集 O(DOF³) 求解，面向小型框架，不是大规模稀疏求解器。
- JSON 上限 1,048,576 个 UTF-16 code units，默认解析深度 128；最多4096节点荷载行 / 均布荷载行；图表最多4096区间；包络最多256工况、4097站点且乘积不超过65536。
- 单工况恒定截面、线弹性、细长杆、小位移；只支持节点荷载与全杆均布力。没有任意点载 / 分段载、温度、初始应变或刚域。
- 不支持3D、剪切变形、板壳实体、非线性、P-Δ / 屈曲、塑性、接触、动力或规范设计。
- 刚度或荷载极端尺度、机构 / 近机构、溢出均返回错误。主元阈值是尺度平衡矩阵最大项的 `1e-12`，可能保守拒绝病态但数学可解的模型；不提供条件数或安全系数。
- 包络只保证给定站位精确；`force_critical_stations` 可补弯矩极值站位，挠度图不声称已自动求全局极值。

更多：[架构与数值约定](docs/architecture.md)、[验证记录](docs/validation.md)、[查重边界](docs/competition/duplicate-check.md)、[来源及许可](NOTICE.md)、[安全边界](SECURITY.md)。

## 许可证、依赖与 AI

项目原创实现和测试使用 MIT，见 [LICENSE](LICENSE)。运行依赖 MoonBit 官方核心库（Apache-2.0）；不内嵌其源码。Pynite 仅作为跨生态工作流参考，不复制实现、测试或数据；相邻 SymBit、moon-geometry 仅作选题比较。组件级来源、许可与边界见 [NOTICE.md](NOTICE.md)。设计、编码、文档及测试由 OpenAI Codex 辅助生成并通过列出的自动化验证；仍应进行独立专业审查。
