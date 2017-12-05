DECLARE @sContext_info VARBINARY(128);
SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
SET CONTEXT_INFO @sContext_info;

Select	
--UPDATE eit  
--SET wRoveRefNo = 
	(CASE  
		WHEN ISNULL(wRoveRefNo,'') = '' THEN ISNULL(msn.wPrefix,'') + CONVERT(VARCHAR,eit.wDate,112) + '-'
		ELSE wRoveRefNo
	END) 
AS nwRoveRefNo, wRoveRefNo, eit.*
FROM eIOUTran eit
INNER JOIN mSeqNo msn ON msn.wCompNo = eit.wCompNo AND msn.wTableCode = 'IOUREFNO'