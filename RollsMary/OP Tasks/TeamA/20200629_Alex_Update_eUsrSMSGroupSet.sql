--Update eUsrSMSGroupSet Table
DECLARE @XMLUsrSMSGroupSet XML,
        @pRtnCode		   INT,
        @pErrMessage	   NVARCHAR(2000);
CREATE TABLE #sDataSet_SetUsrSMSGroupSet_Tmp(
   RowID BIGINT, 
   wSMSGrp VARCHAR(50), 
   wAgentCodeIn VARCHAR(14), 
   wCustomerRid BIGINT, 
   wOutputType VARCHAR(10), 
   wStatus CHAR(1),
   wUpdBy BIGINT,
   wUpdDt DATETIME2(7), 
   RecordState VARCHAR(1)
)

;WITH cteUsrSMSGroupSet AS (
SELECT 
   eusgs.RowID, 
   eusgs.wSMSGrp, 
   eusgs.wAgentCodeIn, 
   eusgs.wCustomerRid, 
   eusgs.wOutputType, 
   eusgs.wStatus,
   eusgs.wUpdBy,
   eusgs.wUpdDt
FROM dbo.eUsrSMSGroupSet AS eusgs 
WHERE eusgs.wSMSGrp = 'SMS_GRP_ACCOUNT' 
AND eusgs.wOutputType = 'SMS_UO' 
--AND eusgs.wAgentCodeIn IN (
-- '1000010016'
--,'1000010017'
--,'1000010018'
--,'1000010019'
--,'1000010020'
--,'1000010021'
--,'1000010022'
--,'1000010023'
--,'1000010024'
--,'1000010025'
--,'1000010026')
UNION all
SELECT 
   eusgs.RowID, 
   eusgs.wSMSGrp, 
   eusgs.wAgentCodeIn, 
   eusgs.wCustomerRid, 
   eusgs.wOutputType, 
   eusgs.wStatus,
   eusgs.wUpdBy,
   eusgs.wUpdDt
FROM dbo.eUsrSMSGroupSet AS eusgs 
WHERE eusgs.wSMSGrp = 'SMS_GRP_ACCOUNT' 
AND eusgs.wOutputType = 'APP_UO' 
--AND eusgs.wAgentCodeIn IN (
-- '1000010016'
--,'1000010017'
--,'1000010018'
--,'1000010019'
--,'1000010020'
--,'1000010021'
--,'1000010022'
--,'1000010023'
--,'1000010024'
--,'1000010025'
--,'1000010026')
)
INSERT INTO #sDataSet_SetUsrSMSGroupSet_Tmp
SELECT 
0,
'SMS_GRP_AGENTUPD',
cusgs.wAgentCodeIn,
cusgs.wCustomerRid,
cusgs.wOutputType,
CASE WHEN cusgs.wOutputType = 'APP_UO' THEN 'A' else cusgs.wStatus END AS wStatus,
cusgs.wUpdBy,
dbo.fnUTC8Now(),
'I'
FROM cteUsrSMSGroupSet cusgs

--SELECT * FROM #sDataSet_SetUsrSMSGroupSet_Tmp
SET @XMLUsrSMSGroupSet = (
	SELECT
    dsssgs.RowID,
    dsssgs.wSMSGrp, 
    dsssgs.wAgentCodeIn, 
    dsssgs.wCustomerRid, 
    dsssgs.wOutputType, 
    dsssgs.wStatus,
    dsssgs.wUpdBy,
    dsssgs.wUpdDt,
	dsssgs.RecordState
	FROM
    #sDataSet_SetUsrSMSGroupSet_Tmp dsssgs
	FOR XML RAW('Record'), ROOT('DataSet'));

EXEC spa.SetUsrSMSGroupSet @XMLUsrSMSGroupSet,10,NULL,@pRtnCode OUTPUT,@pErrMessage OUTPUT, 'N'

IF OBJECT_ID('tempdb..#sDataSet_SetUsrSMSGroupSet_Tmp') IS NOT NULL
   DROP TABLE #sDataSet_SetUsrSMSGroupSet_Tmp;


--   SELECT * FROM dbo.eUsrSMSGroupSet AS eusgs WHERE eusgs.wAgentCodeIn IN (
-- '1000010016'
--,'1000010017'
--,'1000010018'
--,'1000010019'
--,'1000010020'
--,'1000010021'
--,'1000010022'
--,'1000010023'
--,'1000010024'
--,'1000010025'
--,'1000010026')
-- AND eusgs.wSMSGrp = 'SMS_GRP_AGENTUPD'


