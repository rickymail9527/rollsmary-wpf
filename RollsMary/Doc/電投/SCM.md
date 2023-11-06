# SCM Api Doc

## General Information
Method: POST
Content in post body, json format
Basic parameters for all calls

Basic response json format

#### Sucessful, Http status will return 200 OK
No general return result

#### Failure, Http status will return 400 BadRequest
| Name      | data type | description         |
|-----------|-----------|---------------------|
| message   | string    |回應訊息              |
| code      | string    |回應訊息編號, 0 為成功 |

## 1. Sync Game History 同步遊戲記錄

數據由 SCM 提供, 如果 refRID 存在, 會視為 Update, 否則 Insert, 收 

### Path
/api/SCMv3/syncGameHistory

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| zoneCd               | string     | 地點                                          | *        |
| admissionId          | long       | SCM 入場惟一碼                                 | *        |
| tranTypeCd           | string     | 交易類型                                      | *        |
| tranDateTime         | datetime   | SCM 交易時間                                  | *        |
| betAmt               | decimal    | 投注金額                                      | *        |
| betResult            | string     | 投注結果 {W, L}                               | *        |
| cashChipAmt          | deciaml    | 現碼金額                                      | *        |
| cashChipBFBalanceAmt | deciaml    | 現碼承上金額                                  | *        |
| cashChipBalanceAmt   | deciaml    | 現碼結餘金額                                  | *        |
| NNChipAmt            | deciaml    | 泥碼金額                                      | *       |
| NNChipBFBalanceAmt   | deciaml    | 泥碼承上金額                                  | *        |
| NNChipBalanceAmt     | deciaml    | 泥碼結餘金額                                  | *        |
| refRID               | long       | SCM 遊戲記錄惟一碼                             | *       |
| latestFundInRID      | string     | 最近一次存入資金於 Rollsmary 的惟一碼           | *        |
| hasSeat              | char       | 有沒有坐位                                    | *        |
| updBy                | long       | Rollsmary 員工惟一碼                          | *        |

### Sample Request

<pre>
{
	"dataList": [{
        "zoneCd" : "D",
        "admissionId" : "10010000",
        "tranTypeCd" : "B",
        "tranDateTime" : "2018-11-02T17:55:10.123456",
        "betAmt" : "10000.00",
        "betResult" : "",
        "cashChipAmt" : "10000.00",
        "cashChipBFBalanceAmt" : "0",
        "cashChipBalanceAmt" : "0",
        "NNChipAmt" : "0",
        "NNChipBFBalanceAmt" : "0",
        "NNChipBalanceAmt" : "0",
        "importRID" : "12345678912345",
        "latestFundInRID" : "12345678912345",
        "hasSeat" : "Y",
        "updBy": "1000000000"
	}, {
        "zoneCd" : "D",
        "admissionId" : "10010000",
        "tranTypeCd" : "B",
        "tranDateTime" : "2018-11-02T17:55:11.123456",
        "betAmt" : "10000.00",
        "betResult" : "",
        "cashChipAmt" : "10000.00",
        "cashChipBFBalanceAmt" : "0",
        "cashChipBalanceAmt" : "0",
        "NNChipAmt" : "0",
        "NNChipBFBalanceAmt" : "0",
        "NNChipBalanceAmt" : "0",
        "importRID" : "456123",
        "latestFundInRID" : "12345678912345",
        "hasSeat" : "Y",
        "updBy": "1000000000"
	}
	]
}
</pre>

### Response
| Name        | data type | description         |
|-------------|-----------|---------------------|

## 2. Telebet Exit 客人離場

### Path
/api/SCMv3/telebetExit

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| admissionId          | long       | SCM 入場惟一碼                                 | *        |
| fundInOutRowId       | long       | SCM 此要求惟一碼, 檢測是否重覆數據               | *        |
| custCurTableBal      | decimal    | 客人離枱金額                                   | *        |

### Response
| Name        | data type | description         |
|-------------|-----------|---------------------|
|             |           |                     |

## 3. Telebet Fund Out 客人提點

### Path
/api/SCMv3/telebetFundOut

### Request

| Name                 | data type  | description                                   | Required |
|----------------------|------------|-----------------------------------------------|----------|
| admissionId          | long       | SCM 入場惟一碼                                 | *        |
| fundInOutRowId       | long       | SCM 此要求惟一碼, 檢測是否重覆數據               | *        |
| custCurTableBal      | decimal    | 客人離枱金額                                   | *        |
| fundOutAmt           | decimal    | 提點金額                                       | *        |

### Response
| Name        | data type | description         |
|-------------|-----------|---------------------|
|             |           |                     |