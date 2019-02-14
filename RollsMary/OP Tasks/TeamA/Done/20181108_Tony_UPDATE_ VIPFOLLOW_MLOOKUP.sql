SELECT *
--UPDATE lp SET lp.wActive = 'N'
FROM dbo.mLookUp lp 
WHERE lp.wType = 'MD_TRANFOLLOW'
AND lp.wCode = 'VIPFOLLOW'