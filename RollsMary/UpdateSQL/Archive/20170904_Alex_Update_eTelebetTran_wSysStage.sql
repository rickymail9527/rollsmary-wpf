Select	
--UPDATE m  
--SET wSysStage = 
	(CASE  
		WHEN wSysStage = '1' THEN '201'
		WHEN wSysStage = '3' THEN '202'
		WHEN wSysStage = '8' THEN '208'
		WHEN wSysStage = '9' THEN '209'
		ELSE  wSysStage
	END) 
AS nwSysStage, wSysStage, *
FROM dbo.eTelebetTran m