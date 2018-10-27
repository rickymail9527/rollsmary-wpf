-- OP#2588 更改戶口身份級別計算方式
/* Update existing account type to 3 if it's > 3 and < 7 */
--UPDATE dbo.mAgent SET wAccountType = 3
SELECT ma.wAccountType, * 
FROM dbo.mAgent AS ma 
WHERE ma.wAccountType > 3 AND ma.wAccountType < 7

/* Update existing account type to 4 if it's 7 and mark the wIsSupremacy flag to 'Y' */
--UPDATE dbo.mAgent SET wAccountType = 4
SELECT ma.wAccountType, * 
FROM dbo.mAgent AS ma
WHERE ma.wAccountType = 7

--UPDATE mae SET mae.wIsSupremacy = 'Y'
SELECT ma.wAccountType, * 
FROM mAgentExt AS mae INNER JOIN mAgent AS ma
ON mae.wAgentCodeIn = ma.wAgentCodeIn
WHERE ma.wAccountType = 4

/* Modified the account type level from 7 to 4 and the corresponding NEW wTitle in mLookup */
--DELETE dbo.mLookUp 
SELECT * 
FROM dbo.mLookUp AS mlu WHERE
mlu.wType = 'AGENT_ACCT_TYPE' AND wCode IN ('5', '6', '7')

--UPDATE dbo.mLookUp SET wTitle = N'非凡' 
SELECT * 
FROM dbo.mLookUp AS mlu WHERE mlu.wType = 'AGENT_ACCT_TYPE' AND wCode = N'3'

--UPDATE dbo.mLookUp SET wTitle = N'至尊' 
SELECT * 
FROM dbo.mLookUp AS mlu WHERE mlu.wType = 'AGENT_ACCT_TYPE' AND wCode = N'4'
