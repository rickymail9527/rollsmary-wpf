# Sunfinance Api Doc

## General Information
Method: POST
Content in post body, json format
Basic parameters for all calls

Basic response json format

#### Common Response

| Name      | data type | description         |
|-----------|-----------|---------------------|
| message   | string    |回應訊息              |
| code      | string    |回應訊息編號, 0 為成功 |
| data      | object    |按不同 api 回覆的數據, 沒有需要回覆的數據時為空白字串   |

### Sample Path
/apiSUNv2/v2/getAgentProfile


### Sample Request 1

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>

### Sample Response 1  (OK)
<pre>
{
     "message" : "",
     "code" : "0",
     "data" : {
            "custCreditCount" : 4,
            "notifyBeforeDueDate" : 10,
            "enableOverdueApproval" : "Y",
            "callPeriodCount" : 4
            }
}
</pre>

### Sample Request 2 

<pre>
{
    "agentCodeIn" : ""
}
</pre>

### Sample Response 2 (Failure)
<pre>
{
     "message" : "Missing parameter:agentCodeIn",
     "code" : "1001",
     "data" : {}
}
</pre>


## 1.Get Agent Profile 個人化設定

取得個人化設定基本信息(zeplin:Taro-個人化設定)

### Path
/apiSUNv2/v2/getAgentProfile

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>

### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|custCreditCount       | int        | 獨立客人批額                                   | 
|notifyBeforeDueDate   |  int       | 貸款到期前通知 (天)                              |
|enableOverdueApproval | string     | 下線過期貸款批示 Y/N (Y需要, N不需要)              |
|callPeriodCount       | int        | 接收電話時段                                   |

### Sample Response
<pre>
{
    "data" : {
        "custCreditCount" : 4,
        "notifyBeforeDueDate" : 10,
        "enableOverdueApproval" : "Y",
        "callPeriodCount" : 4
        }
}
</pre>

## 2. Set Agent Profile 個人化設定(貸款到期前通知)

目前僅設置貸款到期前通知(zeplin:Taro-個人化設定->儲存)

### Path
/apiSUNv2/v2/setAgentProfile

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| notifyBeforeDueDate  | int        | 貸款到期前通知(天)                               |          |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
    "notifyBeforeDueDate" : 10
}
</pre>

### Response
| Name        | data type | description         |
|-------------|-----------|---------------------|
|             |           |                     |

## 3. Get Agent Profile DefaultSet 下線預設條件

取得下線預設條件(zeplin:Taro-個人化設定-下線預設條件)

### Path
/apiSUNv2/v2/getAgentProfileDefaultSet

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
| agentCodeIn          | string     | 代理                                         |
| callBeforeIOU |  string |  貸款必須電話通知(Y/N) |
| notifyRollingCash | string | 接收現金出碼SMS(Y/N) |
| receivePromoSMS | string | 收公司推廣訊息(Y/N) |
| allowChipInvoice | string | 帳房暫存(Y/N) |
| allowWithdrawWin | string |提取贏錢(Y/N) |
| creditAmt | decimal |貸款批額 |
| creditDay | int |免息天期 |
| mthEndComm | decimal |月結抽取佣金 |
| mthEndSharePoint | decimal |月結給予共通積分 |
| mthEndNoSharePoint | decimal |月結給予不共通積分 |

### Sample Response
<pre>
{
    "data" : {
        "agentCodeIn" : "1000010180",
        "callBeforeIOU" : "Y",
        "notifyRollingCash" : "Y",
        "receivePromoSMS" : "Y",
        "allowChipInvoice" : "N",
        "allowWithdrawWin" : "Y",
		"creditAmt": 20000,
        "creditDay": 35,
        "mthEndComm": 210,
        "mthEndSharePoint": 60,
        "mthEndNoSharePoint": 120
    }
}
</pre>

## 4. Set Agent Profile DefaultSet 下線預設條件

設置下線預設條件(zeplin:Taro-個人化設定-下線預設條件 -> 儲存)

### Path
/apiSUNv2/v2/setAgentProfileDefaultSet

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| callBeforeIOU         | string   |  貸款必須電話通知 | *     |
| notifyRollingCash     | string | 接收現金出碼SMS | *     |
| receivePromoSMS       | string | 收公司推廣訊息 | *     |
| allowChipInvoice      | string | 帳房暫存 |  *    |
| allowWithdrawWin      | string |提取贏錢 |  *    |
| creditAmt             | decimal |貸款批額 |  *    |
| creditDay             | int    |免息天期 |  *    |
| mthEndComm            | decimal |月結抽取佣金 |  *    |
| mthEndSharePoint      | decimal |月結給予共通積分 |  *    |
| mthEndNoSharePoint    | decimal |月結給予不共通積分 |  *    |
### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
    "callBeforeIOU" : "Y",
    "notifyRollingCash" : "Y",
    "receivePromoSMS" : "Y",
    "allowChipInvoice" : "N",
    "allowWithdrawWin" : "Y",
	"creditAmt": 20000,
	"creditDay": 35,
	"mthEndComm": 210,
	"mthEndSharePoint": 60,
	"mthEndNoSharePoint": 120
}
</pre>

### Response
| Name        | data type | description         |
|-------------|-----------|---------------------|
|             |           |                     |

## 5. Get Agent Profile Set List 下線戶口設定列表

取得下線戶口設定列表件(zeplin:Taro-個人化設定-下線戶口設定)

### Path
/apiSUNv2/v2/getAgentProfileSetList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|lvlAgentCodeIn          | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "lvlAgentCodeIn" : "1000010180"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
| agentCodeIn |  string |  代理 |
| agentCode |  string |  代理AgentCode |
| agentCName | string  | 代理姓名 |
| useDefaultSet | string | 下線預設條件 Y/N, Y預設,  N個人(即下線自己設置) |


### Sample Response
<pre>
{
	"data": [{
        "agentCodeIn" : "100100333",
 	"agentCode" : "AA組 8888",
        "agentCName" : "李小吉",
        "useDefaultSet" : "N"
	}, {
        "agentCodeIn" : "10010090",
 	"agentCode" : "AA組 6364",
        "agentCName" : "黃大民",
        "useDefaultSet" : "Y"
	},{
        "agentCodeIn" : "100100071",
 	"agentCode" : "AA組 3986",
        "agentCName" : "葉思思",
        "useDefaultSet" : "Y"
	}
	]
}
</pre>

## 6. Get Agent Profile Set 下線戶口設定

取得下線戶口設定(zeplin:Taro-個人化設定-下線戶口設定-預設條件關)

### Path
/apiSUNv2/v2/getAgentProfileSet

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010030"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
| agentCodeIn          | string     | 代理                                          |
| useDefaultSet     |string | 下線預設條件 (Y/N, Y預設; N個人,即下線自己設置) |
| callBeforeIOU     |  string |  貸款必須電話通知(Y/N) |
| creditAmt         |  decimal |貸款批額(金額)|
| creditDay         |  int | 免息天期(天) | 
| notifyRollingCash | string | 接收現金出碼SMS(Y/N) |
| receivePromoSMS   | string | 收公司推廣訊息(Y/N) |
| allowChipInvoice  | string | 帳房暫存(Y/N) |
| allowWithdrawWin  | string |提取贏錢(Y/N) |

### Sample Response
<pre>
{
    "data" : {
        "agentCodeIn"   : "1000010030",
        "useDefaultSet" : "N",
        "callBeforeIOU" : "Y",
        "creditAmt" : 20000,
        "creditDay" : 20,
        "notifyRollingCash" : "Y",
        "receivePromoSMS" : "Y",
        "allowChipInvoice" : "N",
        "allowWithdrawWin" : "Y"
    }
}
</pre>

## 7. Set Agent Profile Set   下線戶口設定

下線戶口設定(zeplin:Taro-個人化設定-下線戶口設定-預設條件關 -> 儲存)

### Path
/apiSUNv2/v2/setAgentProfileSet

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| useDefaultSet         | string    |  下線預設條件(Y/N: Y預設;  N個人,即下線自己設置)  |   * |
| callBeforeIOU         | string   |  貸款必須電話通知(Y/N) |      |
| creditAmt             |  decimal |貸款批額(金額)|
| creditDay             |  int | 免息天期(天) |
| notifyRollingCash     | string | 接收現金出碼SMS(Y/N) |      |
| receivePromoSMS       | string | 收公司推廣訊息(Y/N) |      |
| allowChipInvoice      | string | 帳房暫存(Y/N) |      |
| allowWithdrawWin      | string |提取贏錢(Y/N) |      |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010030",
    "useDefaultSet" : "N",
    "callBeforeIOU" : "Y",
    "creditAmt" : 30000,
    "creditDay" : 20,
    "notifyRollingCash" : "Y",
    "receivePromoSMS" : "Y",
    "allowChipInvoice" : "N",
    "allowWithdrawWin" : "Y"
}
</pre>

### Response
| Name        | data type | description         |
|-------------|-----------|---------------------|
|             |           |                     |


## 8. Get Agent Profile Overdue Approval 下線過期貸款批示

下線過期貸款批示(zeplin:Taro-個人化設定-下線過期貸款批示-需要/不需要)

### Path
/apiSUNv2/v2/getAgentProfileOverdueApproval

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "10000100180"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|  agentCodeIn          | string     | 代理                                          |
|  enableOverdueApproval    |string | 下線過期貸款批示(Y/N) |
|  conditionOverdueDay    |  int |  貸款過期天數多于(天)|
|  conditionOverAmout        |  decimal |貸款金額多于(金額) |
|  approveRolling   | string | 出碼開工(Y/N) |
|  approveWithdrawal    | string | 取款/轉賬(Y/N) |


### Sample Response
<pre>
{
    "data": {
        "agentCodeIn" : "10000100180",
        "enableOverdueApproval" : "Y",
        "conditionOverdueDay" : 10,
        "conditionOverAmout" : 20000,
        "approveRolling" : "Y",
        "approveWithdrawal" : "Y"
    }
}
</pre>


## 9. Set Agent Profile Overdue Approval 下線過期借款批示

設置下線過期貸款批示(zeplin:Taro-個人化設定-下線過期貸款批示-需要/不需要 -> 儲存)

### Path
/apiSUNv2/v2/setAgentProfileOverdueApproval

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |
|  enableOverdueApproval    |string | 下線過期貸款批示(Y/N) | * |
|  conditionOverdueDay    |  int |  貸款過期天數多于(天)|  |
|  conditionOverAmout        |  decimal |貸款金額多于(金額)  |  |
|  approveRolling   | string | 出碼開工(Y/N) |   |
|  approveWithdrawal    | string | 取款/轉賬(Y/N) |    |


### Sample Request

<pre>
{
    "agentCodeIn" : "1000010030",
    "enableOverdueApproval" : "Y",
    "conditionOverdueDay" : 10,
    "conditionOverAmout" : 20000,
    "approveRolling" : "Y",
    "approveWithdrawal" : "Y"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|


## 10. Get Agent Profile Cust Credit List 獨立客人批額列表

獨立客人批額 List(zeplin:Taro-個人化設定-獨立客人批額)

### Path
/apiSUNv2/v2/getAgentProfileCustCreditList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |



### Sample Request

<pre>
{
    "agentCodeIn" : "1000010030"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|agentCodeIn          | string     | 代理                                           |
|locationGrp           | string    |  地區                                  |
|customerRID          | long     | 客人RowID                                        |
|custName              | string     | 實名客人                                       |
|custCreditAmount      | decimal     | 客人貸款批額度(金額)                            |
|expiryDate            | datetime     | 批額期限(日期)                           |


### Sample Response

<pre>
{
	"data": [{
        	"agentCodeIn" : "1000010030",
        	"locationGrp" : "All"
		"customerRID" : 3000010001,
		"custName" : "李小吉(吉少)",
		"custCreditAmount" : 20000,
		"expiryDate" : "2018-12-20T00:00:00.0000000+08:00"
		},{
        	"agentCodeIn" : "1000010030",
       	 	"locationGrp" : "mac"
		"customerRID" : 3000010002,
		"custName" : "葉思思(思姐)",
		"custCreditAmount" : 30000,
		"expiryDate" : "2018-12-30T00:00:00.0000000+08:00"
		}
	]
}
</pre>

## 11. Get Agent Profile Cust Credit  獨立客人批額

獨立客人批額(zeplin:Taro-個人化設定-獨立客人批額-客人資訊)

### Path
/apiSUNv2/v2/getAgentProfileCustCredit

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |
|customerRID          | long       | 客人RowID                                       | *        |


### Sample Request

<pre>
{
    "agentCodeIn" : "1000010030",
    "customerRID" : 3000010001
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|agentCodeIn          | string     | 代理                                          |
|locationGrp           | string    |  地區(17. Get Agent Profile Location List  地區列表)                                 |
|customerRID          | long     | 客人RowID                                        |
|custName              | string     | 實名客人                                       |
|custCreditAmount      | decimal     | 客人貸款批額度(金額)                            |
|expiryDate            | datetime     | 批額期限(日期)                           |


### Sample Response

<pre>
{
    "data" : {
        "agentCodeIn" : "1000010030",
        "locationGrp" : "All"
        "customerRID" : 3000010001,
        "custName" : "李小吉(吉少)",
        "custCreditAmount" : 20000,
        "expiryDate" : "2018-12-20T00:00:00.0000000+08:00"
    }
}
</pre>



## 12. Get Agent Profile Cust List  取得客人名單

獨立客人批額->取得客人名單(zeplin:Taro-個人化設定-獨立客人批額-實名客人名單)

### Path
/apiSUNv2/v2/getAgentProfileCustList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |


### Sample Request

<pre>
{
    "agentCodeIn" : "1000010030"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|agentCodeIn          | string     | 代理                                          |
|customerRID          | long     | 客人RowID                                        |
|custName              | string     | 實名客人                                       |


### Sample Response

<pre>
{
	"data": [{
    		"agentCodeIn" : "1000010030",
		"customerRID" : 3000010001,
		"custName" : "李小吉(吉少)"
		},{
    		"agentCodeIn" : "1000010030"
		"customerRID" : 3000010002,
		"custName" : "葉思思(思姐)"
		}
	]
}
</pre>

## 13. Set Agent Profile Cust Credit  獨立客人批額

獨立客人批額 (zeplin:Taro-個人化設定-獨立客人批額-客人資訊 -> 儲存)

### Path
/apiSUNv2/v2/setAgentProfileCustCredit

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |
|locationGrp           | string    |  地區                                  |  *  |
|customerRID          | long       | 客人RowID                                       | *        |
|custCreditAmount      | decimal     | 客人貸款批額度(金額)                            |
|expiryDate            | datetime     | 批額期限(日期)                           |
|isDelete            | string     |     是否刪除 Y/N (Y刪除)                      |

### Sample Request

<pre>
{
	"agentCodeIn" : "1000010030",
    "locationGrp" : "All",
	"customerRID" : 3000010001,
	"custCreditAmount" : 20000,
	"expiryDate"  :  "2018-12-20T00:00:00.0000000+08:00"
	"isDelete"    : "N"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|




## 14. Get Agent Profile Call Period 接收電話時段

接收電話時段列表(zeplin:Taro-個人化設定-接收電話時段)

### Path
/apiSUNv2/v2/getAgentProfileCallPeriod

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |


### Sample Request

<pre>
{
    "agentCodeIn" : "1000010030"
}
</pre>

### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|agentProfileCallPeriodRID | long  | 接收電話時段RowID                               |
|agentCodeIn          | string     | 代理                                        |
|authAgentCodeIn          | string     | 授權人戶口                                     |
|authAgentName          | string     | 授權人名稱                                    |
|usrSMSTelRID              | long     | 授權人電話RowID                                      |
|telStatus   | string | 電話狀態A/T, A:  ON,  T: OFF  |
|tel |  string | 電話  |
|weekDayList|   string  |星期幾 0,1,2,3,4,5,6 : 0星期日,1星期一,2星期二... ...|
|startTime | string  | 開始時段 |
|endTime|  string |  結束時段 |


 

### Sample Response

<pre>
{
	"data": [{
  		"agentProfileCallPeriodRID" : 100200001,
		"agentCodeIn" : "1000010180",
		"authAgentCodeIn" : "1000010130",
		"authAgentName" : "李小吉",
		"usrSMSTelRID" : 100020,
               	"telStatus" : "A",
		"tel" : "+853 6666 8839",
		"weekDayList" : "1,2,3,4,5",
		"startTime" : "09:00",
		"endTime" : "18:00"
		},{
        	"agentProfileCallPeriodRID" : 100200002,
		"agentCodeIn" : "1000010180",
		"authAgentCodeIn" : "1000010150",
		"authAgentName" : "黃大民",
		"usrSMSTelRID" : 100021,
               	"telStatus" : "T",
		"tel" : "+853 6666 8636",
		"weekDayList" : "1,2,3,4,5",
		"startTime" : "18:00",
		"endTime" : "22:00"
		}
	]
}
</pre>


## 15. Set Agent Profile Call Period 接收電話時段

Insert/Update 接收電話時段(zeplin:Taro-個人化設定-接收電話時段 -> 儲存)

### Path
/apiSUNv2/v2/setAgentProfileCallPeriod

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentProfileCallPeriodRID | long  | 接收電話時段RowID,新增時為0                         | * |
|agentCodeIn          | string     | 代理                                        |  * |
|authAgentCodeIn        | string     | 授權人戶口                                     | * |
|telStatus |  string | 電話狀態(A/T, A:ON, T:OFF) | * |
|recStatus |  string | 記錄狀態(A/T,  A:新增/修改, T:刪除) | * |
|usrSMSTelRID              | long     | 授權人電話RowID                             | *|
|weekDayList|   string  |星期幾 0,1,2,3,4,5,6 : 0星期日,1星期一,2星期二... ...| * |
|startTime | string  | 開始時段 | * |
|endTime|  string |  結束時段 | * |


### Sample Request

<pre>
{
	"data": [{
        	"agentProfileCallPeriodRID", 0,
		"agentCodeIn" : "1000010180",
		"authAgentCodeIn" : "1000010130",
		"telStatus" : "A",
		"recStatus" : "A",
		"usrSMSTelRID" : 100020,
		"weekDayList" : "1,2,3,4,5",
		"startTime" : "09:00",
		"endTime" : "18:00"
		},{
        	"agentProfileCallPeriodRID", 100200001,
		"agentCodeIn" : "1000010180",
		"authAgentCodeIn" : "1000010150",
		"telStatus" : "T",
		"recStatus" : "A",
		"usrSMSTelRID" : 100021,
		"weekDayList" : "1,2,3,4,5",
		"startTime" : "18:00",
		"endTime" : "22:00"
		},{
         	"agentProfileCallPeriodRID", 100200002,
		"agentCodeIn" : "1000010180",
		"authAgentCodeIn" : "1000010170",
		"telStatus" : "A",
		"recStatus" : "T",
		"usrSMSTelRID" : 100021,
		"weekDayList" : "1,2,3,4,5",
		"startTime" : "18:00",
		"endTime" : "22:00"
		}
	]
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|


## 16. Get Auth Agent Tel List  授權人電話號碼

取得授權人電話號碼列表(zeplin:Taro-個人化設定-接收電話時段-新增-選電話號碼)

### Path
/apiSUNv2/v2/getAgentProfileTelList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                          | *        |


### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>

### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|agentCodeIn          | string     | 代理                                        |
|authAgentCodeIn          | string     | 授權人戶口                                     |
|usrSMSTelRID              | long     | 授權人電話RowID                                      |
|tel |  string | 電話  |
|authCName |  string |授權人名稱  |

### Sample Response

<pre>
{
	"data": [{
		"agentCodeIn" : "1000010180",
		"authAgentCodeIn" : "1000010130",
        	"usrSMSTelRID" : 100020,
		"tel" : "+853 6666 8839",
		"authCName" : "戶口名"
		},{
		"agentCodeIn" : "1000010180",
		"authAgentCodeIn" : "1000010150",
		"usrSMSTelRID" : 100021,
		"tel" : "+853 6666 8636",
		"authCName" : "戶口名"
		}
	]
}
</pre>

## 17. Get Agent Profile Location List  地區列表
地區列表 (zeplin:Taro-個人化設定-獨立客人批額-客人資訊 -> 地區)

### Path
/apiSUNv2/v2/getAgentProfileLocationList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|



### Sample Request

<pre>
{

}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|locationGrp          | string     | 地區                                       |
|locationGrpName              | string     | 地區名稱                                   |


### Sample Response

<pre>
{
	"data": [{
    		"locationGrp" : "all",
		"locationGrpName" : "全部"
		},{
    		"locationGrp" : "mac",
		"locationGrpName" : "澳門"
		},{
    		"locationGrp" : "php",
		"locationGrpName" : "菲律賓"
		},{
    		"locationGrp" : "ovs",
		"locationGrpName" : "海外"
		}
	]
}
</pre>