# 技能：UPDATE_ENDPOINT 客户端更新链

> 证据：`ApplicationUpdateChecker.cs` · `LoginViewModel` / `MainViewModel` 调用 · `mSysTable.UPDATE_ENDPOINT`

## 何时踩坑

- 登录后弹更新 / 静默下文件失败  
- 外网连内网更新站超时  
- 更新后进程被 `StartUpRollsClient.exe` 拉起关掉  

**主登录 L4 不依赖更新成功**；更新失败通常不阻塞本地已部署二进制，但错误配置可能拖慢启动或写大量 Fatal 日志。

## 解析顺序

```text
1) CoreRepository.GetUpdateEndPoint(pLocationGrp)  // WCF 侧优先
2) 若空：mSysTable UPDATE_ENDPOINT
      先 wLocationGrp == ""
      再 wLocationGrp == pLocationGrp（如 mac01）覆盖
3) CheckUpdateAppFile(文件时间字典, folder)
      pIsUpdateMary=true → folder "RollsMary"，下载到 tmpFolder 后启 StartUpRollsClient
4) 日志：NLog Fatal "Download …"
```

App.config 另有 `UPDATE_ENDPOINT_*` 键（多站点）；与 mSysTable 并行存在时以**实际调用链**（上表）为准。

## 检查单（有环境时）

```text
[ ] mSysTable 是否有 UPDATE_ENDPOINT（及按 Location 分行）
[ ] 该 URL 本机是否可达（勿用仓库历史内网当生产）
[ ] Wcf GetUpdateEndPoint 是否返回非空
[ ] StartupPath 可写；StartUpRollsClient 是否存在
[ ] 失败时看 Core logs\*.log 中 Download
```

## 诊断 SQL

```sql
SELECT wItemCode, wValue, wLocationGrp, wCompNo
FROM mSysTable
WHERE wItemCode = 'UPDATE_ENDPOINT';
```

## 离线完成边界

链已文档化；**真下载验证属 L4+ 环境**，不作为 L0–L3 完成条件。

## 相关

- `mSysTable与功能开关.md`  
- `域登录LDAP与日志NLog.md`  
- `编译与IIS运行时.md`  
