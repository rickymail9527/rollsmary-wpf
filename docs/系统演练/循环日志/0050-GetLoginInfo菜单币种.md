# 0050 · GetLoginInfo + 菜单 + 币种（自治）

- 日期：2026-07-27  
- 约束：仅 `docs/**`；业务源码未改  
- 环境：Docker `rollsmary-sql` · `RollsMary`

## 本轮做了什么

1. 复测 COUNT / ProcessLogin（admin 仍 Y/OK）  
2. **`spq.GetLoginInfo`** 哨兵与登录后 admin → **成功**  
3. 菜单联表 ROOT=15 · MENU=97 · RF 等价 733；**`GetRoleFunctionList`** 可执行  
4. 发现 **mCurrency=0** → 用 `util.spzCreateCurrencyRec` 补 HKD/CNY/MOP（+ Period）  
5. mAgent 材料再扫：**仍无** 可重放世界 INSERT 包 → 保持灰  
6. 落盘脚本与证据清单  

## 产物

| 路径 | 用途 |
|------|------|
| `模拟/币种最小种子.sql` | 可重放币种 |
| `模拟/GetLoginInfo与菜单探测.sql` | 一键探测 |
| `清单/GetLoginInfo-菜单探测-2026-07-27.md` | 实测数字 |
| `模拟/实体缺口矩阵.md` | 矩阵刷新 |
| `GOAL.md` / `STATE.md` | 进度 |

## 边界

- **不宣称 L4**（无客户端）  
- **不宣称 L5**（mAgent/e* 仍 0；eSMS 有数≠转码）  
- 未点名驱动；未伪造户口世界  

## 下一自治（可选）

- eSMS Enquiry 只读地图（已有数）  
- 用户授权后再做客户端 L4  
