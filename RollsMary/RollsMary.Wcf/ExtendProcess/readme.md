### Slow down process
#### JWT Payload
- iat, type long, unix seconds
- exp, type long, unix seconds
- AlertDayBeforeExpiration, datetime, timezone +8
#### fields
- wait seconds array
- delay period
- route block list
- secret key
- database system date
#### config key
- SerialNumber, unix time seconds, 啟動日期
- ProcessToken, jwt
#### DB
- mSysTable add wItemCode **CLIENT_PROCESS_TOKEN**
- SP add RollsMary.spq.GetProcessToken