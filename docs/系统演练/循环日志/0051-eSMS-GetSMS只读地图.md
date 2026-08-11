# 0051 · eSMS / GetSMS Docker 只读地图（自治）

- 日期：2026-07-27  
- 约束：仅 `docs/**`；未改业务源码；**未**外发短信正文  

## 本轮

1. 复用静态 `SMSEnquiry-多FunctionCd拆解.md`  
2. Docker COUNT + 类型/公司/状态分布  
3. `spq.GetSMS` 多菜单模式 wCnt 实测  
4. **坐实 S5**：UI 近 3 天 = 0；2015 宽窗 normal = 1831  
5. 落盘探测 SQL + 只读地图；刷新矩阵 / GOAL / STATE  

## 关键数字

| 项 | 值 |
|----|---:|
| eSMS | 4712 |
| GetSMS N 宽窗 | 1831 |
| GetSMS 今日 3 天 | 0 |
| GetSMS TELB | 652 |
| SUNERP.SMS | 0 |

## 产物

- `模拟/eSMS-Docker只读地图.md`  
- `模拟/eSMS-GetSMS探测.sql`  
- 矩阵 / GOAL / STATE / 技能 INDEX  

## 边界

- **不宣称 L4/L5 全业务**  
- 短信有数 ≠ mAgent/eRoll 世界  
