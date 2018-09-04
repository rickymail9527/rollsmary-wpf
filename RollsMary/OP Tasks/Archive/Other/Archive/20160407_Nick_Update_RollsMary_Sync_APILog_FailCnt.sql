USE RollsMary_Sync

update dbo.eAPILog set wApiName = 'CALI_API_CustomerPhoto', wFailCnt = 0, wUpdDt = GETDATE() WHERE wQueueType = 'CALI_API' AND wApiName = 'qCustomerPhoto' 

update dbo.eAPILog set wFailCnt = 0, wUpdDt = GETDATE() WHERE wQueueType = 'CALI_API' AND wFailCnt <> 50 AND wFailCnt > 0