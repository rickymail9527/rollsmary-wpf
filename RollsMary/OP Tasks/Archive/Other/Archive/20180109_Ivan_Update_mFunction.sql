--OP#15579 MARY 功能表列設置 (市場部)
--UPDATE dbo.mfunction SET wParentCd = 'MARKETING', wSort = 1
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'AGENTCONTACTLST' AND wParentCd ='AGENT'

--UPDATE dbo.mfunction SET wParentCd = 'MARKETING', wSort = 2
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'AGENTFOLLOW' AND wParentCd ='AGENT'

--UPDATE dbo.mfunction SET wParentCd = 'MARKETING', wSort = 3
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'STAFFFOLLOWLST' AND wParentCd ='AGENT'

--UPDATE dbo.mfunction SET wSort = 4
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'MDMTHREPORT' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 5
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'MD_ACCOUNTDATAANALYSIS' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 6
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'MDWINLOSS' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 7
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'AGENTMDLST' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 8
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'MD_ACCOUNTDATAANALYSIS' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 9
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'MD_ACCOUNTDATATRACKING' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 10
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'MDAGENTFOLLOWMOVEMENT' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 11
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'TRIPLST' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wSort = 12
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'TEAMANALYSIS' AND wParentCd ='MARKETING'

--UPDATE dbo.mfunction SET wParentCd = 'MARKETING', wSort = 13
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'TEAMTARGET_SETTING' AND wParentCd ='SYSTEM'

--UPDATE dbo.mfunction SET wParentCd = 'MARKETING', wSort = 14
SELECT * 
FROM dbo.mfunction
WHERE wFunctionCd = 'DEPARTMENTTEAMLST' AND wParentCd ='CRMMASTER'

