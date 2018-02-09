SELECT * FROM dbo.mCage mc

-- Skip RecalAgentIOU
declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info

-- eDeptNotification
SELECT * FROM dbo.eDeptNotification edn
--TRUNCATE TABLE eDeptNotification


--eShiftAuth -- 3 sec
SELECT TOP 1 esa.wAuthCageCodeIn,'>>',mc.wCageCodeIn,* 
--UPDATE esa SET esa.wAuthCageCodeIn = mc.wCageCodeIn
FROM eShiftAuth esa
INNER JOIN dbo.mCage mc
ON esa.wCompNo = mc.wCompNo

--eTransferCentre -- 1 MIN
SELECT TOP 1 etc.wCageCodeIn,'>>',mc.wCageCodeIn,* 
--Update etc SET etc.wCageCodeIn = mc.wCageCodeIn
FROM eTransferCentre etc
INNER JOIN dbo.mCage mc
ON etc.wCompNo = mc.wCompNo

--eUsrDepositWithdrawRequest 
SELECT TOP 1 ud.wCageCodeIn,'>>',mc.wCageCodeIn,*
--Update ud SET ud.wCageCodeIn = mc.wCageCodeIn  
FROM eUsrDepositWithdrawRequest ud
INNER JOIN dbo.mCage mc
ON ud.wCompNo = mc.wCompNo



--mCompanyLineGrp
SELECT TOP 1 mcl.wCageCodeIn,'>>',mc.wCageCodeIn,*
--Update mcl SET mcl.wCageCodeIn = mc.wCageCodeIn   
FROM mCompanyLineGrp mcl 
INNER JOIN dbo.mCage mc
ON mcl.wCompNo = mc.wCompNo



--mPrintoutAlign
SELECT TOP 1 pa.wCageCodeIn,'>>',mc.wCageCodeIn,*
--Update pa SET pa.wCageCodeIn = mc.wCageCodeIn  
FROM mPrintoutAlign pa
INNER JOIN dbo.mCage mc
ON pa.wCompNo = mc.wCompNo


--zRecalAgentBalLog
SELECT TOP 1 ra.wCageCodeIn,'>>',mc.wCageCodeIn,*
--Update ra SET ra.wCageCodeIn = mc.wCageCodeIn  
FROM zRecalAgentBalLog ra
INNER JOIN dbo.mCage mc
ON ra.wCompNo = mc.wCompNo

--mAgentBal --15sec
SELECT top 1 mab.wCageCodeIn,'>>',mc.wCageCodeIn,*
--Update mab SET mab.wCageCodeIn = mc.wCageCodeIn  
FROM dbo.mAgentBal mab
INNER JOIN dbo.mCage mc
ON mab.wCompNo = mc.wCompNo

--Checking..4MIN
--EXEC util.RecalAgentBalWithLineGrp @pUpdate = 'Y' -- varchar(1)

--mAgentIOU
SELECT top 1 mab.wCageCodeIn,'>>',mc.wCageCodeIn,*
--Update mab SET mab.wCageCodeIn = mc.wCageCodeIn  
FROM dbo.mAgentIOU mab
INNER JOIN dbo.mCage mc
ON mab.wCompNo = mc.wCompNo

--recal..
--EXEC util.RecalAgentIOU @pAgentCodeInCSV = '' -- varchar(max)




