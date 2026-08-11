# 循环 0018 — OnLogin 全链路 + Enquiry 地图

## 产出

- `模拟/OnLoginCommand-登录点击全链路.md`
- `模拟/Enquiry查询模块地图.md`
- 更新 INDEX / STATE / 空库一页纸 / README

## 要点

1. ConnectTimeOut ≈ 预加载；msgErrLoginFailed ≈ OnLogin/ProcessLogin。  
2. 成功路径：UserLogin → GetLoginInfo(isLogined) → 第二波 → MainWindow。  
3. Enquiry 统一 SearchPanel 模式；转码/借贷已深挖，其余地图级。  
