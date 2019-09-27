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
/apiSUNv2/v2/getAgentProfileOverdueMarkerSet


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
			"agentCodeIn" : "1000010180",
			"isOverdueMarkerNotify" : "Y",
			"iOUOverdueDay" : 12,
			"overIOUAmt" : 123,
			"isChipBNotify" : "Y",
			"isReturnIOUNotify" : "Y",
			"isCashInRolling": "Y"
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




## 18.1 Get Agent  Chip Tran 存款結賒

存款結賒(zeplin:Taro-股東下線設定-存款結賒)

### Path
/apiSUNv2/v2/getAgentChipTranList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|lvlAgentCodeIn          | string     | 代理                                        | *        |
### Sample Request

<pre>
{
    "lvlAgentCodeIn" : "1000012221"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
| agentCodeIn          | string     | 代理                                          |  
| agentCName           | string     | 代理姓名                                      |                                       
| agentCode            | string     | 代理agentcode                                 |
| totalAmount          | decimal    | 總金額                                        |
| chipCode             | string     | 貨幣                                          |
| amount               | decimal    | 金額                                          |
### Sample Response
<pre>
{
    "data" : [
        {   
            "agentCodeIn":"1000012221",
            "agentCName":"李小吉",
            "agentCode":"999組 8888",
            "totalAmount":123,
            "chipCodeList":[
                {   
                    "chipCode":"HKD",
                    "amount":50
                },
                 {   
                    "chipCode":"CNY",
                    "amount":40
                },
                {   
                    "chipCode":"PHP",
                    "amount":120
                }
            ]
        },
        {   
            "agentCodeIn":"1000012222",
            "agentCName":"黃大民",
            "agentCode":"999組 6364",
            "totalAmount":123,
            "chipCodeList":[
                {
                    "chipCode":"HKD",
                    "amount":50
                },
                 {
                    "chipCode":"CNY",
                    "amount":40
                },
                {
                    "chipCode":"PHP",
                    "amount":120
                }
            ]
        },
         {   
            "agentCodeIn":"1000012223",
            "agentCName":"業思思",
            "agentCode":"999組 3986",
            "totalAmount":123,
            "chipCodeList":[
                {
                    "chipCode":"HKD",
                    "amount":50
                },
                 {
                    "chipCode":"CNY",
                    "amount":40
                },
                {
                    "chipCode":"PHP",
                    "amount":120
                }
            ]
        }
    ]
}
</pre>

## 18.1.1 Get Agent Chip Tran Dtl 存款結賒Details

存款結賒(zeplin:Taro-股東下線設定-存款結賒-詳細存款結賒內容)

### Path
/apiSUNv2/v2/getAgentChipTranDtl

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn          | string     | 代理                                           | *        |
|chipCode             | string     | 貨幣                                           | *        |
|totalAmount          | decimal    | 金額                                           | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000012221",
    "chipCode":"HKD",
	"totalAmount":50
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
| agentCName           | string     | 代理   
| curDateTime          | datetime   | 日期
| tranType             | string     | 交易類型(CR/CS,  CR=提取, CS=存入)
| storeType            | string     | 類別(WIN/STORE_C, WIN=WIN贏錢, STORE_C=存C)
| cashChip             | decimal    | 提取金額
| balance              | decimal    | 結賒                                     |
| updByCName           | string     | 經手人
| compCName            | string     | 公司
| remark               | string     | 備註

### Sample Response
<pre>
{
    "data": [
        {   
            "agentCName": "林意貞",
            "curDateTime": "2016-04-29T15:20:00",
            "tranType": "CR",
            "storeType": "WIN",
            "cashChip": 112,
            "balance": 133104,
            "updByCName": "李一一",
            "compCName": "巴黎人",
            "remark": "COD2"
        },
        {  
            "agentCName": "林意貞",
            "curDateTime": "2016-04-29T15:20:00",
            "tranType": "CS",
            "storeType": "STORE_c",
            "cashChip": 112,
            "balance": 133104,
            "updByCName": "習一一",
            "compCName": "中央賬房",
            "remark": "COD2"
        }
    ]
}
</pre>

## 18.2.1 Get Agent Profile OverdueMarkerSet 下線過期出碼通知

取得下線過期出碼通知(zeplin:Taro-股東下線設定->下線過期出碼通知)

### Path
/apiSUNv2/v2/getAgentProfileOverdueMarkerSet

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn           | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>


### Response
| Name                               | data type  | description                                   |
|------------------------------------|------------|-----------------------------------------------|
| agentCodeIn                        | string     | 代理                                          |
| isOverdueMarkerNotify              | string     | 下線過期出碼通知 （Y/N）, Y需要,  N不需要 (為"Y"時 才顯示下列數據)|
| iOUOverdueDay                      |  int       | 貸款過期天數多於（天） |
| overIOUAmt                       | decimal    | 貸款金額多於 （萬）|
| isChipBNotify                      | string     | 存取款通知  （Y/N）, Y需要,  N不需要|
| isReturnIOUNotify                  | string     | 出回M通知  （Y/N）, Y需要,  N不需要|
| isCashInRolling                    | string     | 現金入場通知  （Y/N）, Y需要,  N不需要|

### Sample Response
<pre>
{
		"data":{
			"agentCodeIn" : "1000010180",
			"isOverdueMarkerNotify" : "Y",
			"iOUOverdueDay" : 12,
			"overIOUAmt" : 123,
			"isChipBNotify" : "Y",
			"isReturnIOUNotify" : "Y",
			"isCashInRolling": "Y"
		}
}
</pre>

## 18.3.1 Get Agent Profile Condition Set  下線戶口條件設定

下線戶口條件設定
下線戶口條件設定(zeplin:Taro-股東下線設定-下線戶口條件設定)

### Path
/apiSUNv2/v2/getAgentProfileConditionSet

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
| markerReturnDay      |  int     | 回M數期 |
| isMappingAssistantContact | string | 配對助手接觸(Y/N) |
| isReceiveCashCheckInSMS     | string | 接收現金開工信息(Y/N) 	|
| isReceivePromoSMS   | string | 收公司推廣訊息(Y/N) |
| defaultMarkerReturnDay       | int       | 默認回M數期  （天）|   * |

### Sample Response
<pre>
{
    "data": {
        "agentCodeIn": "1000012222",
        "markerReturnDay": 20,
        "isMappingAssistantContact": "Y",
        "isReceiveCashCheckInSMS": "Y",
        "isReceivePromoSMS": "Y",
		"defaultMarkerReturnDay":30
    }
}
</pre>


## 18.4.1 Get Agent Profile CommSet List   佣金設定

取得佣金設定(zeplin:Taro-股東下線設定-下線戶口條件設定/下線獨立戶口設定->佣金設定)

### Path
/apiSUNv2/v2/getAgentProfileCommSetList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        |
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
	"profileTranType" : "I"
	
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        | 
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| rollTypeGroup        | string     |  佣金類型(CAPTITAL/CASH/IOU,  CAPTITAL=股本, CASH=現金,IOU=簽碼)| 
| useAdvanced          | string     |  基本或進階（Y/N）| 
| commRateCurrMonth    | numeric(18,4)|本月佣金(每10萬)| 
| commRateNextMonth    | numeric(18,4)|下月佣金(每10萬)  (頁面填寫)| 
| defaultCommRate      | numeric(18,4)|默認佣金(每10萬)  (頁面填寫)| 

### Sample Response

<pre>
{
	"data":{
		"agentCodeIn"    : "1000010180",
		"profileTranType" : "I",
		"commList":[
                {  
                    "RollTypeGroup":"CAPTITAL",
                    "useAdvanced":"N",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
                    "defaultCommRate":200				
					
                },
                 {  
                    "RollTypeGroup":"CASH",
                    "UseAdvanced":"N",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
                    "defaultCommRate":200					
                },
                {   
                    "RollTypeGroup":"IOU",
                    "useAdvanced":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
                    "defaultCommRate":200					
                }
            ]
	}
}
</pre>

## 18.4.2 Get Agent Profile CommSet Location List    佣金設定-地区

取得佣金設定(zeplin:Taro-股東下線設定-下線戶口條件設定/下線獨立戶口設定->佣金設定-地区)

### Path
/apiSUNv2/v2/getAgentProfileCommSetLocationList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        |
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| rollTypeGroup        | string     |  股本/現金/簽碼| 


### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
	"profileTranType" : "I",
	"rollTypeGroup"  : "CAPTITAL"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        | 
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| rollTypeGroup        | string     |  佣金類型(CAPTITAL/CASH/IOU,  CAPTITAL=股本, CASH=現金,IOU=簽碼)| 
| useAdvanced          | string     |  基本或進階（Y/N）| 
| locationGrp          | string     |  地區| 
| locationGrpName      | string     |  地區名稱| 
| useAdvancedLoc       | string     |  基本或進階（Y/N）| 
| commRateCurrMonth    | numeric(18,4)|本月佣金(每10萬)| 
| commRateNextMonth    | numeric(18,4)|下月佣金(每10萬)   （頁面填寫）| 
| havePoint            | string     |  是否有積分（Y/N） | 
| defaultCommRate      | numeric(18,4)|默認佣金(每10萬)  (頁面填寫)| 

### Sample Response

<pre>
{
	"data":{
		"agentCodeIn"    : "1000010180",
		"profileTranType" : "I",
		"rollTypeGroup":"CAPTITAL",
		"useAdvanced":"Y",
		"commList":[
                {  
                    "locationGrp":"mac01",
					"locationGrpName":"澳門",
                    "useAdvancedLoc":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
					"havePoint":"Y",
					"defaultCommRate":200
                },
                 { 
                    "locationGrp":"philip02",
					"locationGrpName":"菲律賓",
                    "useAdvancedLoc":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
					"havePoint":"Y",
					"defaultCommRate":200
                },
                {   
                    "locationGrp":"kor01",
					"locationGrpName":"韓國",
                    "useAdvancedLoc":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
					"havePoint":"N",
					"defaultCommRate":200
                }
            ]
	}
}
</pre>


## 18.4.3 Get Agent Profile CommSet Comp List   佣金設定-公司(按地區列表該地區所有公司)

取得佣金設定(zeplin:Taro-股東下線設定-下線戶口條件設定/下線獨立戶口設定->佣金設定-公司(按地區列表該地區所有公司))

### Path
/apiSUNv2/v2/getAgentProfileCommSetCompList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        |
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| rollTypeGroup        | string     |  佣金類型(CAPTITAL/CASH/IOU,  CAPTITAL=股本, CASH=現金,IOU=簽碼)| 
| locationGrp          | string     |  地區| 


### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
	"profileTranType" : "I",
	"rollTypeGroup"  : "CAPTITAL",
	"locationGrp"    : "mac"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        | 
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| rollTypeGroup        | string     |  佣金類型(CAPTITAL/CASH/IOU,  CAPTITAL=股本, CASH=現金,IOU=簽碼)|  
| useAdvanced          | string     |  基本或進階（Y/N）| 
| locationGrp          | string     |  地區| 
| compNo               | int        |  公司| 
| cageCodeIn           | string     |  場地| 
| cageCName            | string     |  場地名稱| 
| useAdvancedComp      | string     |  基本或進階（Y/N）| 
| commRateCurrMonth    | numeric(18,4)|本月佣金(每10萬)| 
| commRateNextMonth    | numeric(18,4)|下月佣金(每10萬)   （頁面填寫）| 
| havePoint            | string     |  是否有積分（Y/N） | 
| defaultCommRate      | numeric(18,4)|默認佣金(每10萬)  (頁面填寫)| 

### Sample Response

<pre>
{
	"data":{
		"agentCodeIn"    : "1000010180",
		"profileTranType" : "I",
		"rollTypeGroup":"CAPTITAL",
		"useAdvanced":"Y",
		"locationGrp":"mac",
		"commList":[
                { 
                    "compNo":10,
					"cageCodeIn":"1000000001",
					"cageCName":"星際",
                    "useAdvancedComp":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
					"havePoint":"Y",
					"defaultCommRate":200
                },
                 {  
                    "compNo":23,
					"cageCodeIn":"2300000001",
					"cageCName":"四季",
                    "useAdvancedComp":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
					"havePoint":"Y",
					"defaultCommRate":200
                },
                 {   
                    "compNo":34,
					"cageCodeIn":"3400000001",
					"cageCName":"晨麗2",
                    "useAdvancedComp":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
					"havePoint":"Y",
					"defaultCommRate":200
                }
            ]
	}
}
</pre>

## 18.4.4  Get Agent Profile CommSet CurrCode List   佣金設定-按貨幣

取得佣金設定(zeplin:Taro-股東下線設定-下線戶口條件設定/下線獨立戶口設定-佣金設定-公司->佣金設定-按貨幣)

### Path
/apiSUNv2/v2/getAgentProfileCommSetCurrCodeList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        |
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| rollTypeGroup        | string     |  佣金類型(CAPTITAL/CASH/IOU,  CAPTITAL=股本, CASH=現金,IOU=簽碼)|  
| compNo               | int        |  公司| 
| cageCodeIn           | string     |  場地| 
### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
	"profileTranType" : "I",
	"rollTypeGroup"  : "CAPTITAL",
	"compNo":10,
	"cageCodeIn":"100000001"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        | 
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| rollTypeGroup        | string     |  佣金類型(CAPTITAL/CASH/IOU,  CAPTITAL=股本, CASH=現金,IOU=簽碼)| 
| useAdvanced          | string     |  基本或進階（Y/N）| 
| compNo               | int        |  公司| 
| cageCodeIn           | string     |  場地| 
| currCode             | string     |  貨幣| 
| useAdvancedCurrCode  | string     |  基本或進階（Y/N）| 
| commRateCurrMonth    | numeric(18,4)|本月佣金(每10萬)| 
| commRateNextMonth    | numeric(18,4)|下月佣金(每10萬)   （頁面填寫）| 
| havePoint            | string     |  是否有積分（Y/N） | 
| defaultCommRate      | numeric(18,4)|默認佣金(每10萬)  (頁面填寫)| 

### Sample Response

<pre>
{
	"data":{
		"agentCodeIn"    : "1000010180",
		"profileTranType" : "I",
		"rollTypeGroup":"CAPTITAL",
		"useAdvanced":"Y",
		"compNo":10,
		"cageCodeIn":"100000001",
		"commList":[
                {  
					"currCode":"HKD",
                    "useAdvancedCurrCode":"Y",
					"commRateCurrMonth":200,
					"commRateNextMonth":null,
					"havePoint":"Y",
					"defaultCommRate":200
                }
            ]
	}
}
</pre>

## 18.5.1 Get Agent Profile BPlayRatio List  B仔佔成

取得B仔佔成(zeplin:Taro-股東下線設定-下線戶口條件設定/下線獨立戶口設定->B仔佔成)

### Path
/apiSUNv2/v2/GetAgentProfileBPlayRatioList 

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
	"profileTranType" : "I"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        | 
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| useAdvanced          | string     |  基本或進階（（Y/N））| 
| locationGrp          | string     |  地區| 
| useAdvancedLoc       | string     |  基本或進階（（Y/N））|  
| canBPlayMaxRatio     | string     |  最高佔成（Y/N）|  

### Sample Response

<pre>
{
	"data":{
		"agentCodeIn"    : "1000010180",
		"profileTranType" : "I",
		"useAdvanced":"Y",
		"commList":[
                {  
                    "locationGrp":"mac01",
                    "useAdvancedLoc":"Y",
					"canBPlayMaxRatio":"Y"
                },
                 {   
                    "locationGrp":"philip02",
                    "useAdvancedLoc":"Y",
					"canBPlayMaxRatio":"Y"
                },
                {   
                    "locationGrp":"kor01",
                    "useAdvancedLoc":"Y",
					"canBPlayMaxRatio":"N"
                }
            ]
	}
}
</pre>


## 18.5.2 Get Agent Profile BPlayRatio  Comp List  B仔佔成-地區（澳門） 
取得B仔佔成(zeplin:Taro-股東下線設定-下線戶口條件設定/下線獨立戶口設定-> B仔佔成-地區（澳門）)

### Path
/apiSUNv2/v2/getAgentProfileBPlayRatioCompList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn           | string     |  代理                                         | *        |
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        |
|locationGrp           | string     |  地區|   

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
	"profileTranType" : "I",
	"locationGrp"  : "mac01"
	
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     |  代理                                         | *        |
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| locationGrp          | string     |  地區|   
| useAdvanced          | string     |  基本或進階（（Y/N））| 
| compNo               | int        |  公司|   
| cageCodeIn           | string     |  場地| 
| cageCName            | string     |  場地名稱| 
| useAdvancedComp      | string     |  基本或進階（（Y/N））| 
| canBPlayMaxRatio     | string     |  最高佔成（Y/N）|  

### Sample Response

<pre>
{
	"data":{
		"agentCodeIn"    : "1000010180",
		"profileTranType" : "I",
		"locationGrp":"mac01",
		"useAdvanced":"Y",
		"commList":[
                {   "compNo":10,
					"cageCodeIn":"1000000001",
					"cageCName":"星際",
                    "useAdvancedComp":"Y",
					"canBPlayMaxRatio":"Y"
                },
                 {  
                    "compNo":23,
					"cageCodeIn":"2300000001",
					"cageCName":"四季",
                    "useAdvancedComp":"Y",
					"canBPlayMaxRatio":"Y"
                }
            ]
	}
}
</pre>


## 18.6.1 Get Agent Profile ConditionSet List  下線獨立戶口設置 

取得下線獨立戶口設定(zeplin:Taro-股東下線設定->下線獨立戶口設定)

### Path
/apiSUNv2/v2/getAgentProfileConditionSetList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn           | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| agentCode            | string     |代理戶口|  
| agentCName           | string     |代理姓名|  
| profileTranType      | string     |  户口設定类型（I/D,I=自己,D=下線預設)         | *        | 
| isDefaultSetting     | string     |Y用上線的,  N用自己的|   

### Sample Response

<pre>
{
		"data":[{
		  
			"agentCodeIn"     : "1000010180", 
			"agentCode"      : "999組 1",
			"agentCName"          : "陳大文",
			"profileTranType" : "I",
			"isDefaultSetting"   : "N"
		},{
		  
			"agentCodeIn"     : "1000010181", 
			"agentCode"      : "999組 888",
			"agentCName"          : "黃大民",
			"profileTranType" : "D",
			"isDefaultSetting"   : "Y"
		}]
	}
</pre>


## 18.6.2 Get Agent Profile SelfConditionSet    下線獨立戶口設置 （本戶口設定）

取得下線獨立戶口設定(zeplin:Taro-股東下線設定-下線獨立戶口設定->本戶口設定)

### Path
/apiSUNv2/v2/getAgentProfileSelfConditionSet

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn           | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| isDefaultSetting                  | string    | 下線戶口預設條件 （Y/N）|   * |
| isBeforeMarkerNotify              | string    | 出碼必須電話通知 （Y/N  SELT時, Y用上線的,  N用自己的）|   * |
| isMappingAssistantContact         | string    | 配對助手接觸 （Y/N）|   * |
| isChipIOrCashNotify               | string    | 離場存單/取現通知 （Y/N）（只有本戶能Set）|   * |
| isReceiveCashCheckInSMS           | string    | 接收現金開工信息（Y/N）|   * |
| isReceivePromoSMS                 | string    | 接收公司推廣訊息 （Y/N）|   * |

### Sample Response

<pre>
{
   "data":{ 
			"agentCodeIn" : "1000010180",
			"isDefaultSetting" : "Y",
			"isBeforeMarkerNotify" : "Y",
			"isMappingAssistantContact" : "Y",
			"isChipIOrCashNotify" : "Y",
			"isReceiveCashCheckInSMS" : "Y",
			"isReceivePromoSMS" : "Y"
	}
}
</pre>

## 18.6.3 Get Agent Profile DownConditionSet    下線獨立戶口設置 （下線戶口設定）

取得下線獨立戶口設定(zeplin:Taro-股東下線設定-下線獨立戶口設定->下線戶口設定)

### Path
/apiSUNv2/v2/getAgentProfileDownConditionSet

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn           | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180",
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| isDefaultSetting                  | string    | 下線戶口預設條件 （Y/N）|   * |
| isBeforeMarkerNotify              | string    | 出碼必須電話通知 （Y/N  SELT時, Y用上線的,  N用自己的）|   * |
| creditStatus                      | string    | 批額狀態,只要有一個貨幣爲O,即爲O,用於出碼必須電話通知選項:當下線任一貨幣的批額是待審批status,  此選項就須顯示; 反之隱藏  （O待審批, C已完成） * |
| isHoldCredit                      | string    | 停用批額  （Y/N）|   * |
| markerReturnDay                   | int       | 回M數期  （天）|   * |
| isMappingAssistantContact         | string    | 配對助手接觸 （Y/N）|   * |
| isChipIOrCashNotify               | string    | 離場存單/取現通知 （Y/N）（只有本戶能Set）|   * |
| isReceiveCashCheckInSMS           | string    | 接收現金開工信息（Y/N）|   * |
| isReceivePromoSMS                 | string    | 接收公司推廣訊息 （Y/N）|   * |
| defaultMarkerReturnDay            | int       | 默認回M數期  （天）（股東預設）|   * |

### Sample Response

<pre>
{
    "data":{
			"agentCodeIn" : "1000010180",
			"isDefaultSetting" : "Y",
			"isBeforeMarkerNotify" : "Y",
			"creditStatus" : "O",
			"isHoldCredit" : "N",
			"markerReturnDay" : 12,
			"isMappingAssistantContact" : "Y",
		    "isChipIOrCashNotify" : "Y",
	        "isReceiveCashCheckInSMS" : "Y",
	        "isReceivePromoSMS" : "Y",
			"defaultMarkerReturnDay": 30
	}
}
</pre>

## 18.6.4 Get Agent Profile CreditSet  List  下線獨立戶口設置 （批額設定）

取得下線獨立戶口設定(zeplin:Taro-股東下線設定-下線獨立戶口設定-下線戶口設定->批額設定)

### Path
/apiSUNv2/v2/getAgentProfileCreditSetList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn           | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| currCode             | string     | 貨幣| 
| highestCreditAmt     | decimal    | 當前最高批額 注:(這個值的單位不是萬, UI要顯示時, 要/10000轉爲萬)* |
| creditAmtTemp        | decimal    | 批額(有待審批就取待審批/審批過就取已審批的) 注:(這個值的單位不是萬, UI要顯示時, 要/10000轉爲萬)*|   * |
| creditStatus         | string     | 批額狀態  （O待審批, C已完成,  R 拒絕） * |

### Sample Response

<pre>
{   
    "data":{
	"agentCodeIn" : "1000010180",
     "list": [
            {
                "currCode": "AUD",
                "highestCreditAmt": null,
                "creditAmtTemp": null,
                "creditStatus": null
            },
            {
                "currCode": "CNY",
                "highestCreditAmt": 800.0000,
                "creditAmtTemp": 700.0000,
                "creditStatus": "O"
            },
            {
                "currCode": "HKD",
                "highestCreditAmt": 400.0000,
                "creditAmtTemp": 422.0000,
                "creditStatus": "O"
            },
            {
                "currCode": "KRW",
                "highestCreditAmt": null,
                "creditAmtTemp": null,
                "creditStatus": null
            },
            {
                "currCode": "PHP",
                "highestCreditAmt": null,
                "creditAmtTemp": null,
                "creditStatus": null
            },
            {
                "currCode": "TWD",
                "highestCreditAmt": null,
                "creditAmtTemp": null,
                "creditStatus": null
            },
            {
                "currCode": "USD",
                "highestCreditAmt": 322.0000,
                "creditAmtTemp": null,
                "creditStatus": "C"
            },
            {
                "currCode": "VND",
                "highestCreditAmt": null,
                "creditAmtTemp": null,
                "creditStatus": null
            }
        ]
	}
}
</pre>

## 18.6.5  CheckForSetAgentProfileCreditSet  Check1.1.20 Set的Param是否正常, 有問題返回Msg

### Path
/apiSUNv2/v2/CheckForSetAgentProfileCreditSet

### Sample Request

<pre>
{
"agentProfileCreditSetData": [{ 
            "AgentCodeIn": "1000010180",
			"List":[{
				"CurrCode": "HKD",   
				"CreditAmtTemp": 500,
				"CreditStatus":"O" },
			   {
				"CurrCode": "USD",   
				"CreditAmtTemp": 322,
				"CreditStatus":"O"
				}]
	} ]
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| message              | string     | 回應訊息|   * |
| code                 | string     | 回應訊息編號, 0 為成功                             |* |

### Sample Response

<pre>
{
   {
    "code": "0",
    "msg": "OK"
    }
}
</pre>


## 18.7.1 Get Agent Profile Hold Chip Tran 凍結下線存款

凍結下線存款(zeplin:Taro-股東下線設定-凍結下線存款)

### Path
/apiSUNv2/v2/getAgentProfileHoldChipTranList
### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|lvlAgentCodeIn          | string     | 代理                                          | *        |


### Sample Request

<pre>
{
    "lvlAgentCodeIn" : "1000010030"
}
</pre>


### Response
| Name                 | data type  | description                                   |
|----------------------|------------|-----------------------------------------------|
|  rowID               | long     |                                               |
|  agentCodeIn         | string     | agentCodeIn 
|  agentCodeDisplay    | string     | 戶口                                      |
|  requestRefNo        | string | 凍結編號 |
|  holdType            | string |  類型(CHIPB)|
|  expiryType          | string |期限(ONETIME 一次性/LONGTERM 長期) |
|  expiryDate          | date | 到期日期 |
|  currCode            | string | 貨幣 |
|  holdChipAmt         | decimal | 凍結金額 |
|  confirmUser         | string | 確認的經手人 |
|  confirmComp         | string | 確認經手人的公司 |
|  holdStatus          | string | 狀態(O 已凍結/C 已解凍) |
|  crtTimestamp        | datetime | 創建日期
|  updDt               | datetime | 更新日期


### Sample Response
<pre>
{
	"data": [{
	    "rowID" : 200001,
        "agentCodeIn" : "1000012221",
		"agentCodeDisplay" : "001組 2511 | 戶口姓名AA2511",
        "requestRefNo" : "123456"
		"holdType" : "CHIPB",
		"expiryType" : "ONETIME",
		"expiryDate" : "2019/11/30",
		"currCode":"HKD",
        "holdChipAmt":10,
        "confirmUser":1,
        "confirmComp":20,
        "holdStatus":"C",
        "crtTimestamp":"2019-06-05 13:54",
        "updDt":"2019-06-05 13:54"
		},{
		"rowID" : 200002,
        "agentCodeIn" : "1000012221",
		"agentCodeDisplay" : "001組 2511 | 戶口姓名AA2511",
        "requestRefNo" : "356032"
		"holdType" : "CHIPB",
		"expiryType" : "ONETIME",
		"expiryDate" : "2019/11/30",
		"currCode":"CNY",
        "holdChipAmt":20,
        "confirmUser":0,
        "confirmComp":0,
        "holdStatus":"O",
        "crtTimestamp":"2019-06-05 13:54",
        "updDt":"2019-06-05 13:54"
		}
	]
}
</pre>


## 18.8 取得APP Setting(股東是否可在APP進行修改)

取得股東是否可在APP進行修改

### Path
/apiSUNv2/v2/getAgentProfileSetting

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|agentCodeIn           | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "agentCodeIn" : "1000010180"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理                                          | *        |
| enableAppsSetting                  | string    | 股東是否可在APP進行修改 （Y/N）|   * |
|  isShareHolder | string  |是否股東(Y/N)| |

### Sample Response

<pre>
{
   "data":{ 
			"agentCodeIn" : "1000010180",
			"enableAppsSetting" : "Y",
			"isShareHolder","Y"
	}
}
</pre>

## 18.9  Get  CurrList ByCompNo 取得地區公司

取得地區公司

### Path
/apiSUNv2/v2/getCurrListByCompNo

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|CompNo                | int        | 公司                                          | *        |

### Sample Request

<pre>
{
    "compNo" : 10
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| compNo               | int        | 公司                                          | *        |
| CompCName           | string     | 公司名稱|   * |
| currCode             | string     | 貨幣|   * |
| currCName            | string     | 貨幣名稱|   * |


### Sample Response

<pre>
{
   "data":[{ 
			"compNo" : 10,
			"CompCName" : "星際",
			"currCode" : "CNY",
			"currCName" : "人民幣"
	},{ 
			"compNo" : 10,
			"CompCName" : "星際",
			"currCode" : "HKD",
			"currCName" : "港幣"
	}]
}
</pre>

## 18.10 Get  All CurrList  取得所有所有地區公司貨幣

取得所有所有地區公司貨幣

### Path
/apiSUNv2/v2/getAllCurrList

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|

### Sample Request


### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| currCode             | string     | 貨幣|   * |
| currCName            | string     | 貨幣名稱|   * |


### Sample Response

<pre>
{
   "data":[ {
            "currCode": "AUD",
            "currCName": "澳洲幣"
        },
        {
            "currCode": "CNY",
            "currCName": "人民幣"
        },
        {
            "currCode": "HKD",
            "currCName": "港幣"
        },
        {
            "currCode": "KRW",
            "currCName": "韓幣"
        },
        {
            "currCode": "PHP",
            "currCName": "披索"
        },
        {
            "currCode": "TWD",
            "currCName": "新台幣"
        },
        {
            "currCode": "USD",
            "currCName": "美金"
        },
        {
            "currCode": "VND",
            "currCName": "越南盾"
        }]
}
</pre>

## 18.11 Get AgentList By UpLvlAgentCodeIn 取得下線戶口List

取得下線戶口List

### Path
/apiSUNv2/v2/getAgentListByUpLvlAgentCodeIn

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
|lvlAgentCodeIn        | string     | 代理                                          | *        |

### Sample Request

<pre>
{
    "lvlAgentCodeIn" : "1000010180"
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| agentCodeIn          | string     | 代理編號                                      | *        |
| agentCodeDisplay     | string     | 戶口|   * |
| agentCode            | string     | 戶口號碼|   * |
| agentCode_Old        | string     | 原戶口號碼 |   * |
| agentCode_Src        | string     | AgentCode Src|   * |
| agentCName           | string     | 代理中文名|   * |


### Sample Response

<pre>
{
   "data":[ {
            "agentCodeIn": "1000010181",
            "agentCodeDisplay": "001組 9 | 戶口姓名AA10",
            "agentCode": "001組 9",
            "agentCode_Old": "AA9",
            "agentCode_Src": "0019",
            "agentCName": "戶口姓名AA10"
        },
        {
            "agentCodeIn": "1000010182",
            "agentCodeDisplay": "001組 11 | 戶口姓名AA11",
            "agentCode": "001組 11",
            "agentCode_Old": "AA11",
            "agentCode_Src": "00111",
            "agentCName": "戶口姓名AA11"
        }]
}
</pre>

## 18.12  CheckForSetAgentProfileDownConditionSet  Check1.1.16 Set的Param是否正常, 有問題返回Msg

### Path
/apiSUNv2/v2/checkForSetAgentProfileDownConditionSet

### Sample Request

<pre>
{
"agentProfileDownConditionSetData":[ { 
	"AgentCodeIn" : "1000010180",
	"IsDefaultSetting" : "Y",
	"IsBeforeMarkerNotify" : "Y",
	"CreditAmt" : 400,
	"CreditStatus" : "O",
	"IsHoldCredit" : "N",
	"MarkerReturnDay" : 12,
	"IsMappingAssistantContact" : "Y",
	"IsChipIOrCashNotify" : "Y",
	"IsReceiveCashCheckInSMS" : "Y",
	"IsReceivePromoSMS" : "Y"
	 } ]
	} 
}
</pre>

### Response

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| message              | string     | 回應訊息|   * |
| code                 | string     | 回應訊息編號, 0 為成功                             |* |

### Sample Response

<pre>
{
   {
    "code": "0",
    "msg": "OK"
    }
}
</pre>



