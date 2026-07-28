# 技能：SearchPanel 通用搜索面板

> 证据：`RollsMary.Base/Design/SearchPanelViewModel.cs` · 各 `*Enquiry*ViewModel` / `*LstViewModel` 构造里 `new SearchPanelViewModel(this.FunctionCd)`

## 是什么

业务列表页的**共用筛选壳**：代理、公司多选、日期/年月、勾选框、下拉列表等。  
**真正过滤语义在各页面 LoadData → SP 参数映射**，不在 SearchPanel 自身。

## 模式

```text
页面 FunctionCd（权限/配置键）
  → new SearchPanelViewModel(FunctionCd)
  → 用户点查询
  → 页面读 __spvm.Uc* / wCheckBox* / wText*
  → 组装 *Rt → WCF → SP
```

| 页面例 | FunctionCd / 行为 |
|--------|-------------------|
| 转码查询 | ROLLINGENQUIRY → 见 `转码查询UI到SP对照.md` |
| SMS / 交易日志 / 结算佣金 Enquiry | 同模式，各自 Rt/SP |
| BPlay / Rolling / CRM Inventory 列表 | 同构造 |

## 空列表时不要先改 SearchPanel

```text
1) 该页是否有 RoleFunction（菜单 + SEARCH 等动作）
2) 页面 LoadData 参数映射（对照该页技能或 SP 头注释）
3) 班次/日期窗 / 事实表 COUNT
4) SearchPanel 仅检查：公司多选是否空、日期是否未填
```

## 设计文件注意

`Base/Design/SearchPanelViewModel.cs` 大量 `Visibility`/`Seq*` 设计时默认；**运行时**以完整 ViewModel 绑定为准。排障以**具体页面 LoadData** 为准。

## 离线完成边界

本技能关闭「其它 Enquiry 复用 SearchPanel」薄项：  
模式已说明；逐页 SP 不在 L0–L3 必做范围（见 Non-goals / 移交）。

## 相关

- `转码查询UI到SP对照.md`  
- `业务列表过滤-转码与借贷样例.md`  
- `RoleFunction菜单空.md`  
