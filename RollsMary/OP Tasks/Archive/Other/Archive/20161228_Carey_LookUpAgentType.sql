SELECT * 
--UPDATE mlu SET mlu.wActive = 'N'
FROM dbo.mLookUp mlu 
WHERE mlu.wType = 'AGENTTYPE' AND mlu.wCode = 'ALL'

