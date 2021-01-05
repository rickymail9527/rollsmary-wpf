--Update eUsrSMSGroupSet Table
DECLARE @XMLSetUsrSMSTel XML,
        @pRtnCode		   INT,
        @pErrMessage	   NVARCHAR(2000);
CREATE TABLE #sDataSet_SetUsrSMSTel_Tmp(
   RowID BIGINT, 
   wAgentCodeIn VARCHAR(14), 
   wCustomerRid VARCHAR(14), 
   wType VARCHAR(10), 
   wUserLineGrp NVARCHAR(10), 
   wDialCode VARCHAR(5), 
   wTel VARCHAR(20), 
   wSMSGrp VARCHAR(50), 
   wSeq INT, 
   wCountryCode CHAR(3), 
   wSunBinding char(1),
   wUpdBy BIGINT,
   wUpdDt DATETIME2(7),
   wStatus CHAR(1), 
   RecordState VARCHAR(1)
)

;WITH cteSetUsrSMSTel AS (
SELECT 
   eust.RowID, 
   eust.wAgentCodeIn, 
   eust.wCustomerRid, 
   eust.wType, 
   eust.wUserLineGrp, 
   eust.wDialCode, 
   eust.wTel, 
   eust.wSMSGrp, 
   eust.wSeq, 
   eust.wCountryCode, 
   eust.wSunBinding,
   eust.wUpdBy,
   eust.wUpdDt,
   eust.wStatus
FROM dbo.eUsrSMSTel AS eust 
WHERE eust.wSMSGrp = 'SMS_GRP_ACCOUNT' 
AND eust.wStatus = 'A'
--AND eust.wAgentCodeIn IN (
-- '1000010016'
--)
)
INSERT INTO #sDataSet_SetUsrSMSTel_Tmp
SELECT 
   0,
   csust.wAgentCodeIn, 
   csust.wCustomerRid, 
   csust.wType, 
   csust.wUserLineGrp, 
   csust.wDialCode, 
   csust.wTel, 
   'SMS_GRP_AGENTUPD', 
   0, 
   csust.wCountryCode, 
   csust.wSunBinding,
   csust.wUpdBy,
   dbo.fnUTC8Now(),
   csust.wStatus,
   'I'
FROM cteSetUsrSMSTel csust

--SELECT * FROM #sDataSet_SetUsrSMSGroupSet_Tmp
SET @XMLSetUsrSMSTel = (
	SELECT
    dssst.RowID, 
    dssst.wAgentCodeIn, 
    dssst.wCustomerRid, 
    dssst.wType, 
    dssst.wUserLineGrp, 
    dssst.wDialCode, 
    dssst.wTel, 
    dssst.wSMSGrp, 
    dssst.wSeq, 
    dssst.wCountryCode, 
    dssst.wSunBinding,
    dssst.wUpdBy,
    dssst.wUpdDt,
    dssst.wStatus,
	dssst.RecordState
	FROM
    #sDataSet_SetUsrSMSTel_Tmp dssst
	FOR XML RAW('Record'), ROOT('DataSet'));

EXEC spa.SetUsrSMSTel @XMLSetUsrSMSTel,10,NULL,@pRtnCode OUTPUT,@pErrMessage OUTPUT,'N'     

IF OBJECT_ID('tempdb..#sDataSet_SetUsrSMSTel_Tmp') IS NOT NULL
   DROP TABLE #sDataSet_SetUsrSMSTel_Tmp;


 -- SELECT * FROM dbo.eUsrSMSTel AS eusgs WHERE eusgs.wAgentCodeIn IN (
 --'1000010016')
 --AND eusgs.wSMSGrp = 'SMS_GRP_AGENTUPD'


