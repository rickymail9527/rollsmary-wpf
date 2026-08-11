# 循环 0037 — P3 SCMv3 WebAPI ↔ bFlowCd 对照

## 产出

- `模拟/SCMv3-bFlowCd对照.md`
- STATE / README / INDEX / 总计划 G-D / 校验

## 要点

1. 入站 WebAPI.SCM V3 Action → apiSet.SCM_* → 审批设 bFlowCd → 码房。  
2. 出站 `SCMv3_API_URL` + fundInComplete；与入站不是同一服务。  
3. 干净库无请求行 = E1/API1；本地成功外线挂 = EB7。  
