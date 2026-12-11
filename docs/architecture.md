# 架构与数值路径

1. `types/geometry/model`：有效值构造、拓扑、局部坐标。模型是有界可变 builder，结果不可变快照。
2. `element/transform/assembly`：局部6×6矩阵，TᵀKT，全局连接叠加和弹簧。
3. `loads/uniform/combinations`：未凝聚物理荷载、均布力一致向量、拓扑检查；全局方向荷载先转局部。
4. `releases`：原始Krr独立求解，Kaa-Kar Krr⁻¹Kra与fa-Kar Krr⁻¹fr；两端同时释放不依赖先后顺序。
5. `supports/solve/linear`：分离已知位移，ff减Kfc uc；对角尺度平衡后带主元LU，组件式回代误差上限1e-8。零自由DOF也可求反力。
6. `recovery/sections/deflection`：恢复铰端杆内转角，端力Ku-f，截面平衡积分与含特解位移。节点转角和释放端杆内转角不混同。
7. `energy/diagnostics/envelope`：三点Gauss积分精确积分当前均布力下N²/M²；支反力与弹簧反力分别计入整体平衡；包络保留控制工况索引。
8. `interchange`：schema v1严格JSON，数据和几何验证，不带IO或路径读取。

异常以Result[_,FrameError]返回：Invalid/Limit/Singular/Numerical。公共索引先校验，结果数组返回拷贝。工况保存几何快照，解保存杆件、节点、荷载、支承、位移和弹簧快照。集合上限和分配尺寸在乘法前有界；公共低层矩阵接口只接受指定大小。

`nodal_vector`仅含节点施加力；`equivalent_vector`是不考虑释放的等效向量；实际求解采用`Model::effective_loads`，正确处理释放。非零沉降不是外荷载，组合系数不缩放它。应变能是物理杆内力积分，不把1/2 uᵀKu误当分布荷载下全部能量。
