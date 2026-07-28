# 循环 0019 — IOU_IOEnquiry + TranLog 拆解

## 产出

- `模拟/IOU_IOEnquiry-UI到SP拆解.md`（要点：eIOUTran；列表日期几乎只用 TDate；Dtl pType 空）
- `模拟/TranLogEnquiry-UI到SP拆解.md`（eTranLog；默认日期=登录班次窗）
- 更新 Enquiry 地图 / INDEX / STATE / 空库一页纸

## 静态新坑

1. **IO 列表 SP 不用 pFDate**（`wDate < TDate` only）。  
2. **Dtl 默认 pType=""**，注释承认 TOP10 才容易有数。  
3. IO 查询事实是 **eIOUTran**，不是 OsList 的 eSpecialIOUTran。  
4. 资料日志默认绑 **LoginInfo 日窗**，班次空则查询先天残。  
