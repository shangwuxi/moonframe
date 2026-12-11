# 来源、组件与许可

| 材料 | 使用方式 | 许可与履行 |
|---|---|---|
| MoonFrame 生产代码、说明、原始解析算例和 Python quadrature/Cholesky 测试工具 | 原创，Codex 辅助设计与生成 | MIT；分发保留根 LICENSE 版权和许可，无保证 |
| [MoonBit core](https://github.com/moonbitlang/core)，RC2 工具链配套核心库 | 通过工具链链接的运行依赖（builtin/json），未复制源码 | Apache-2.0；官方组件保留其自身版权/许可；若另行再分发该源码或二进制，须随组件附相应许可和 NOTICE；本包不打包 core 或编译产物 |
| [Pynite](https://github.com/JWock82/Pynite)，实际读取 README、MIT LICENSE | 仅参考节点/杆件/支承/组合工作流，不调用、不移植、不复制测试或数值数据 | MIT 上游；未分发其材料；不宣称与其完整功能或数值输出等价 |
| [SymBit](https://github.com/CAIMEOX/symbit) | Apache-2.0 项目的实际 truss/beam 实现和测试只读语义比较 | 未复制、派生或分发其代码 / 数据 |
| [moon-geometry](https://github.com/walkzzz/moon-geometry) | MIT 项目的三角形标量 FEM 只读语义比较 | 未复制、派生或分发其代码 / 数据 |

4组门架 fixture 由本仓库原创 `tools/reference.py` 生成，没有搬用第三方算例数据库。Euler–Bernoulli 梁、线性有限元、矩阵旋转、静力凝聚和 Gauss 积分是公开数学方法，代码独立表达。没有使用第三方图片、字体、私有数据或未知许可文件。项目许可证不覆盖外部依赖或第三方商标。自动检测与上述来源核查不能替代法律意见。
