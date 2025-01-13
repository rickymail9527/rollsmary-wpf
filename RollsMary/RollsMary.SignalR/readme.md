### 事前準備
- [SignalR](https://learn.microsoft.com/zh-tw/aspnet/signalr/overview/) , 非 .NET Core 或更新的版本
- [GalaSoft MvvmLight使用](https://www.cnblogs.com/chenxizhang/archive/2011/10/01/2197786.html)
- [GalaSoft MvvmLight Messenger](https://dotnetpattern.com/mvvm-light-messenger)
### 新增訊息通知
1. 在 RollsMary.dbo.mQueryNotification 增加監聽的規則
2. 在 SUNERP.dbo.QueryNotificationV3 增加監聽的規則
3. 在 QueryListenerModel 的 ProcessDataChanged 增加通知判斷
4. 在 Model 新增對應的類別由 RollsMary.dbo.mQueryNotification 的 wAnalyseCmd 欄位值返回的查詢    
```sql
e.g.   
SELECT wValue AS ProcessToken, SYSDATETIMEOFFSET() AS DBDateTime FROM [dbo].[mSysTable] m WHERE m.wItemCode='CLIENT_PROCESS_TOKEN'  
```
5. 自訂 IHubContext 廣播訊息事件, 需要用 push 開頭, e.g. **pushRollsMaryVersion**  
```csharp
IHubContext.Clients.Group(_compNo.ToString()).pushRollsMaryVersion(_model.wVersion, _model.wForceUpdate);
```
6. 在 RollsMary.Core.Helpers.SignalRHubService 新增接收事件, 需用用 On 開頭 e.g. **OnPushRollsMaryVersion** , 接收參數要跟第 4 項的定義相同
7. 在 RollsMary.Base.Model.Messages 資料夾新增對應的訊息類別, 並繼承 MessageBase , 類別成員需要符合第 4 項的廣播訊息事件傳送的資料, e.g. **pushRollsMaryVersion(_model.wVersion, _model.wForceUpdate)**  
```csharp
 public class UpdateVersionMessage : MessageBase {
        public string Version { get; set; }
        public char ForceUpdate { get; set; }
    }
```
8. 在 RollsMary.Core.ViewModel.MainViewModel 的 **RegisterMessages()** 方法中註冊接收訊息事件

### 監聽規則
- 監聽載入來源 **SUNERP.spq.GetQueryNotificationV3**
- 同一 TableName, RecType, QueryName 不能一樣
- AnalyseCmd 欄位值可以是 sql statement, 也可以是 stored procedure, 如果是 sql statement 請留意有沒有 wUpdDt 或 UpdDT 欄位, 監聽查詢時會加入條件查詢  
```csharp
//RollsMary.SignalR / Model / QueryListenerModel.cs, line 251
_sqlAnalyseCmd.CommandType = System.Data.CommandType.Text;
_sqlAnalyseCmd.CommandText = AnalyseCmd + ConditionUpdateTimeAnalyseStr + " " + LatestUpdateTimeStr;
//e.g. SELECT m.RowID AS rowID, 'CONTACT_OTHER' AS processCode FROM [SUNERP].[dbo].[OtherContact] m where m.wUpdDt < @pLastUpdateTime
```
- 如果 AnalyseCmd 欄位值是 stored procedure, stored procedure 需要一個參數接收時間值
```csharp
//e.g. exec [spq].[GetPitUpdateCount] @pLastUpdateTime
```

### 重載（reload)
- 如果 SUNERP.dbo.QueryNotificationV3 有任何異動, 進 windows 服務找到 RollsMary SignalR Service , 右鍵 restart, 才會重新載入監聽項目
- 如果有變更程式, 先進 windows 服務停止 **RollsMary SignalR Service** , 再用有 administrator 權限的 cmd, 移動到程式目錄的位置 e.g. c:\projects\SignalR  
- RollsMary.SignalR.exe -u 為移除服務
- RollsMary.SignalR.exe -i 為安裝服務
- 如果無法安裝服務, 請先檢查 windows 服務 **RollsMary SignalR Service** 的狀態, 狀態顯示為停止的話, 再開啟系統管理員, 找到服務的執行緒並終止工作, 再重新執行安裝即可