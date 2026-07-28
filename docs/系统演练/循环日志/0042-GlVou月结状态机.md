# 循环 0042 — GlVou 凭证 · 月结状态机

## 产出

- `模拟/GlVou-月结状态机地图.md`
- STATE / README / INDEX / 校验

## 要点

1. 总账 GlVou/BalUpdate 与业务 SetMthEndInfo 两竖井分离。  
2. RecordState 0/1/2；复核 wIsReviewed；SETMTHENDINFO 队列。  
3. RollexAcct.Db 为会计结构源；GV1–GV10。  
