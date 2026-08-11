# 循环 0023 — Agent 摘要 / 码房 / Rolling 中心地图

## 产出

- `模拟/Agent-码房-Rolling三模块地图.md`
- 更新 INDEX / STATE / README / 空库一页纸 入口

## 要点

1. **AGENT_SUMMARY** = mAgent 脊柱 + 多子 SP（批额/借贷追踪/转码额）；按 pAgentCodeIn。  
2. **FINANCIAL_CENTRE** = eChipTran + eCapitalTran；Hold 硬条件 H/CS/O + 空 IOURefNo。  
3. **ROLLCENTERLST** = eRollingCentre* + eRollTran；有转码无中心头仍列表空。  
4. 三者可互跳；演示数据要分块灌，不能指望只灌 eIOU。  
