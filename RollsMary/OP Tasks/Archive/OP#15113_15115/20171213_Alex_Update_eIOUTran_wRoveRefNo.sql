DECLARE @sContext_info VARBINARY(128);
SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
SET CONTEXT_INFO @sContext_info;

Select TOP 100 wRoveRefNo FROM dbo.eIOUTran

BEGIN TRAN

UPDATE eit  
SET wRoveRefNo = CASE WHEN ISNULL(wRoveRefNo, '') = '' THEN ISNULL(msn.wPrefix,'') + '-' ELSE ISNULL(msn.wPrefix,'') + '-' + SUBSTRING(wRoveRefNo, CHARINDEX('-', wRoveRefNo) + 1, LEN(wRoveRefNo)) END
FROM eIOUTran eit
INNER JOIN mSeqNo msn ON msn.wCompNo = eit.wCompNo AND msn.wTableCode = 'IOUREFNO'

Select TOP 100 wRoveRefNo FROM dbo.eIOUTran

ROLLBACK;