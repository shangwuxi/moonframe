# 验证与复现

## 固定环境

使用官方 MoonBit `1.0.0-rc2+ca74ebe6d`（2026-12-04），moon/moonrun `0.1.20261207`。项目不需要原生第三方数值库。

```sh
moon info
moon fmt --check
python3 tools/validate.py wasm-gc
python3 tools/validate.py wasm
python3 tools/validate.py js
python3 tools/validate.py native
```

`tools/install-ci.sh` 从官方版本路径下载工具链及 core，核对 SHA-256，并独立配置环境；它不会切换全局登录。每个目标均执行 `check/build/test --deny-warn`、独立参考数据校验和三个工作流示例。

## 验收内容

- 解析解：悬臂集中力、固端和简支均布荷载、轴向均布荷载、支承沉降、刚体位移。
- 静力约束：全局力/力矩平衡、自由自由度残差、弹簧反力、释放端弯矩。
- 连续场：截面内力、四次挠度场及三点 Gauss 积分的杆件应变能。
- 独立交叉验证：`tools/reference.py` 独立实现积分刚度和 Cholesky 解法，四组超静定门架数据保存在 `tests/portal-reference.json`；不读取 MoonBit 实现来生成期望值。
- 边界：非有限数、尺寸错误（包括空右端项）、资源上限、快照独立性、拓扑变化、奇异机构、非法 JSON、重复键和冲突支承。
- 实际用户流程：`examples/education`、`examples/cad`、`examples/batch`，仅调用公共 API。

2026-12-11 本地初验四目标均为 32/32 测试通过；增加空矩阵尺寸回归后为 33 项，以最终 CI 的实际日志为准。Linux native 使用独立 WSL 工具链，Windows 验证另外三个目标。初次 Linux 脚本换行和归档执行权限问题已修正；CI 安装器为实际归档内所有 bin 程序恢复执行位。

## 解释范围

这不是精度基准或大型结构性能测试；没有声称通过任何工程规范认证。四个门架只是有边界的交叉参考，不能覆盖所有病态条件。致密求解最多 384 自由度、128 节点、512 杆件；极端刚度比可能返回奇异/数值错误。新消费者验证应从 MoonCakes 精确版本安装，不用本地路径覆盖；公开发布与 CI 状态请在仓库 Actions 和 Release 核查，不应把本地通过称作主办方验收。

公共接口审查将 Model、LoadCase、Supports、Solution 的内部数组显式设为私有字段，避免消费者绕过校验或修改求解快照；外部包测试核对拷贝接口。
