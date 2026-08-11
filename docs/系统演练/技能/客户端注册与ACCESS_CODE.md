# 技能：客户端注册（Cage 注册）与 ACCESS_CODE

## 现象

- 登录框 **AllowLogin=false**，但不是 ConnectTimeOut  
- 或要求输入「注册码」才出现厅柜注册区  
- 或首次安装必须登记 Cage / 主币

## LoadRegister 逻辑

读本地 `WPFClientSetting`（与 endpoint 相关的客户端设置）：

| 字段 | 用途 |
|------|------|
| CageCodeIn | 登录厅柜 |
| MainCurrCode | 主币 |
| IsCounter | 是否柜台 |
| CRMCounterRid / Device / TelExtNo | CRM/设备 |

```text
若 Cage 或 MainCurr 已有值:
    写入 LoginInfo 厅柜/币/Counter
    AllowLogin = true
    隐藏注册区
否则:
    isRegistryEnable = true
    AllowLogin = false   ← 未注册完不能登
```

**注意：** 这与 WCF 超时是两条线。预加载成功仍可能因**未注册**不能登。

## ACCESS_CODE 解锁注册 UI

```text
mSysTable.ACCESS_CODE → __enableRegisterCore
用户输入 wEnableRegisterCore
当 输入 == "#" + ACCESS_CODE + "#" 时显示注册区
```

| 坑 | 说明 |
|----|------|
| 空库无 ACCESS_CODE | 注册解锁串未知 |
| 用户不知要加 `#` 包裹 | 输入裸码永远不匹配 |
| 设置文件坏/丢 | 每次都像首次安装 |

## 排查

1. 是否已有客户端设置文件（Cage/Curr）  
2. mSysTable 是否有 `ACCESS_CODE`  
3. 预加载是否已 AllowLogin 又被 LoadRegister 改回 false  
4. 注册后重开进程是否持久化  

## 相关

- `技能/mSysTable与功能开关.md`  
- `技能/WCF与启动预加载排障.md`  
