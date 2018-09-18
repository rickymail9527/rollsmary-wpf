DECLARE @sContext_info VARBINARY(128);
SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
SET CONTEXT_INFO @sContext_info;

SELECT ma.wIOUContractNo, ma.wIsDirectCreditAcc,* 
--UPDATE ma SET ma.wIsDirectCreditAcc = CASE WHEN ISNULL(ma.wIOUContractNo, '') = '' THEN 'N' ELSE 'Y' END
FROM dbo.mAgent ma
WHERE ma.wType = 'AGENT'
