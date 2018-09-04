SELECT *
--UPDATE mlu SET mlu.wTitle = N'幕老' 
FROM dbo.mLookUp AS mlu WHERE mlu.wType = 'ACCT_AUTHTYPE' AND mlu.wCode = 'BOSS'