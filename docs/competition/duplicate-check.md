# 新项目选题与语义查重（2026-12-11）

## 执行方法与证据范围

实际读取安装的 osc2026-guide 的 Project Research Guide：本机 `moon search KEYWORD --limit 100` → MoonCakes 详情/精确元数据 → 链接仓库 README、实际接口/实现与测试。没有将该 Skill 当作权威查重裁决，也没有改用其另一赛事时间线。

研究原始证据存仓库外 `competition-reviews/new-delivery-20261211-shangwuxi`；本文公开保留可复核链接、固定源码指纹与边界，不上传私人材料或凭据。

实际检索：transport、sinkhorn、wasserstein、finite element、truss、stiffness、structural、frame analysis、beam、deflection、Euler Bernoulli、direct stiffness、plane frame、microtonal、temperament、scala、tuning，均 limit 100。transport、scala、deflection、plane frame 等宽泛查询达到100结果上限，不能声称遍历全站；已用具体算法和反向行为补查。GitHub `language:MoonBit` truss / finite element / microtonal / tuning / beam / stiffness / frame structural / sinkhorn 仓库查询 per_page100；多数零结果，不能据此断言无实现。官方 [awesome-moonbit](https://github.com/moonbit-community/awesome-moonbit) 实际内容及全部相关注册表指纹也检查。注册表当前全文件加载、匹配 reserved/completed/rejected/external-checked 条目，相关完整块保存研究证据，含 MoonOT、MoonPeg、MoonMultigrid、MoonIncidence、MoonShock、moon-geometry 等。

## 三个不同领域候选与评分

每项1–5，重合项5代表低风险。先过硬门禁，不能由总分抵消成熟直接替代。

| 候选 | 广度 | 用户多样 | 复用 | 低重合风险 | 深度 | 可验证 | 可完成 | 维护 | 合计 | 门禁 |
|---|---|---|---|---|---|---|---|---|---|---|
| 离散最优传输 / Sinkhorn | 5 | 4 | 5 | 1 | 5 | 5 | 4 | 4 | 33 | 淘汰：成熟直接重复 |
| 微分音调律与音阶映射 | 3 | 3 | 4 | 2 | 3 | 4 | 3 | 3 | 25 | 暂缓：已有相邻音乐理论；扩展优于独立包 |
| MoonFrame 二维线弹性框架分析 | 4 | 4 | 5 | 4 | 5 | 5 | 4 | 4 | 35 | 通过，自动选择 |

### 候选一：离散最优传输

任务是有限离散分布与代价矩阵→正则化耦合/距离/重心。成熟参考 POT / Sinkhorn 数值方法。MoonCakes [xubowen1234/moonot](https://mooncakes.io/docs/xubowen1234/moonot) 0.1.3 的 README、`moonot.mbt` 和 `moonot_test.mbt` 实读：平衡/非平衡 log-Sinkhorn、边缘残差、divergence、重心及耦合工具与候选直接重合。仓库树固定在 `666263cdbaf7adc5dd1723b3422a66aeb4e35b1c`，相关接口 `balanced_sinkhorn`、`SinkhornOptions`、`SinkhornError` 和独立对称二点测试真实存在。永久注册表已有 MoonOT 完成交付/修复指纹。**淘汰，不通过换名重做。**

### 候选二：微分音调律

任务是比例/音分音阶和键盘映射→频率、调律表；跨生态 Scala 提供成熟格式基线，官方 scl 格式已读。[maya0513/music](https://mooncakes.io/docs/maya0513/music) 0.2.0 实际 pitch API 和测试覆盖 n-EDO 音高/频率、cents，树 `7a62185460bdef8336384a7090870fac5ec27421`；[hyl-star/moonsic](https://mooncakes.io/docs/hyl-star/moonsic) 的实际 pitch 实现与测试包含音名、MIDI、音阶及多种音乐适配，树 `ae98a436f85e9c7c0b878c18bc5bd26c401f368d`。注册表 MoonPeg 已记录相同候选疑虑。Scala 文件导入虽可能不同，但独立建设相较扩展音乐库价值不充分、全核心工程深度风险较高，**暂缓，不以冷门格式凑项目**。

## 入选需求与成熟基线

MoonFrame 是可嵌入的二维线弹性 Euler–Bernoulli 框架数值分析库，不是建筑规范设计或安全认证软件。成熟跨生态 [Pynite](https://github.com/JWock82/Pynite) 的实际 README 和 MIT 许可已读，其节点/杆件/支承/荷载/组合→位移/反力/内力流程证明这是现有跨生态任务；这属于需求依据，不冒称已采访用户或用户有相关职业经验。

三类真实可复用任务：
1. 力学教学/数值方法工具：节点、EA/EI、支承和荷载→位移/反力/平衡/应变能，对照解析梁解。
2. CAD/参数化原型工具：任意旋转多杆几何和刚度→线弹性挠度及杆端内力，通过稳定 MoonBit API 接入，不必运行 Python 服务。
3. 工程数据/报表工具：独立荷载工况和线性组合→杆件截面曲线与多工况包络、稳定文本交换，方便离线批量回归。

完整核心：3自由度节点、局部6x6杆刚度与坐标变换、有限值/尺寸/连接校验、尺度化线性求解与奇异性诊断、非零支承位移、节点弹簧、节点及均布杆荷载、一致荷载向量、端铰静力凝聚与恢复、反力/残差/能量、轴力剪力弯矩与连续挠度场、工况组合与包络、受限文本交换、三个可运行端到端示例。输入采用一致单位，双精度、小变形、线弹性、等截面直杆。

非目标：3D、实体/壳单元、剪切变形、P-Delta/屈曲、接触/塑性、动力/地震、规范验算、商业CAD文件全兼容；不作真实结构安全保证。解析/数值输入预算与病态拒绝边界须文档明确。

验收必须包含：悬臂端力/均布力解析解、简支梁与端铰、旋转不变性、非零沉降/弹簧解析解、固定自由度反力、刚体失稳拒绝、工况线性叠加、交换错误输入；独立 Python 力法/矩阵参考数值，不仅自产 roundtrip；四后端及匿名发布消费者。代码量/提交数不能代替正确性。

## 最接近实现的源码级比较

| 对象 / 状态 | 实读实现/测试 | 与入选核心的关系 | 判断 |
|---|---|---|---|
| CAIMEOX/symbit 0.5.10，非 archived，2026-08-13 最近push | `src/sympy/physics/truss.mbt`、beam.mbt、truss_test.mbt、beam_test.mbt、生成接口；树 `29c2d3c6d40ff8d5cc1434be17ab6261e843d6fe` | Truss::solve 强制 2*joints=members+reactions，以符号节点平衡求静定轴力；Beam 用 singularity functions 求单梁符号反力/挠度。未见组装任意多杆3DOF数值刚架的EA/EI刚度、超静定节点位移/工况包络链路 | 高度相邻，不否认其梁挠度能力；不是同核心工作流 |
| walkzzz/moon-geometry 0.251.0，2026-11-05 push | `numerics/finite_element` 源码/测试；树 `2b59b8b953ecf8764ef6009dc2f7697f2eec539a` | 实际为三角网格标量椭圆PDE局部梯度/质量/组装/Dirichlet与误差工具；不是框架平移旋转自由度、杆荷载、端铰或截面恢复 | 同方向不同单元模型 |
| hp0200/moonbit-sparse-math | 搜索元数据中的通用稀疏矩阵求解 | 线性代数底层可复用，不等于结构模型/约束/荷载/恢复产品 | 基础组件；未宣称审计其全部实现 |
| MoonMultigrid / MoonShock / MoonIncidence 注册表 | 全匹配条目 | 矩形标量椭圆多重网格 / 激波流体 / 边界算子链复形，不是框架有限元 | 不同核心 |
| gmlewis STEP/CAD 相关结果 | 公开搜索摘要 | 几何造型与实体/连接件描述，不承诺弹性刚度求解 | 不据标题推断分析功能 |

独立建设而非向 symbit 或几何库添加小功能的理由：MoonFrame 以数值结构模型与工况求解为稳定边界，核心是装配/约束消元/恢复/失稳诊断，而不是 CAS 表达式或三角标量网格；将全子系统塞入其中会增加不同的数据模型、数值验证和应用生命周期。不是因为不同名字/账号就视为不同产品。不复制这些相邻包代码或测试。

源码/测试与维护证据显示相邻实现有价值，应清楚保留边界。仅能得出：在已记录日期、检索上限和实读源码范围内，未确认 MoonFrame 声明工作流的成熟维护直接替代；**不保证生态绝对唯一**。发布前还要重新反向检索及核验注册表。


## 发布前增量复核（2026-12-11）

再次查询指定账号公开仓库，尚无 `shangwuxi/moonframe`；GitHub 搜索 `moonbit "frame"` 返回 20 项，其中 `ihb2032/MoonFrame` 是表格/DataFrame 库，与本项目的二维杆系有限元任务不同。名称相似不作为能力等价的依据，也不将该搜索外推为全网唯一性证明。相邻结构求解与几何有限元的源码差异仍以本页原查重记录为准。
