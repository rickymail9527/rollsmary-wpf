CREATE TABLE #sSMSType (
    wSMSType VARCHAR(50),
    wDesc	   NVARCHAR(50)
);
INSERT INTO #sSMSType
VALUES
(
    'SMS_IOU', N'貸款'
),
(
    'SMS_IOU_HOLDCARD', N'凍卡出M'
),
(
    'SMS_IOURTN', N'貸款歸還'
),
(
    'SMS_IOURTN_FOREIGN', N'海外貸款歸還'
),
(
    'SMS_IOURTN_HOLDCARD', N'解凍卡回M'
),
(
    'SMS_IOURTN_OPERATE', N'海外貸款歸還'
),
(
    'SMS_IOURTN_OPERATE', N'營運貸款歸還'
),
(
    'SMS_IOUWARN', N'借貸提示'
);

SELECT
    ma.wAgentCodeIn,
    ma.wLineGrp,
    sst.*
INTO #sToDo
FROM dbo.mAgentLevel AS mal
INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
JOIN #sSMSType AS sst ON 1 = 1
WHERE mal.wAgentLevel = 1
	 AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
	 AND ma.wLineGrp IN ('A', 'E', 'J', 'X', 'Z')
	 AND mal.wType = 'AGENT';


INSERT INTO dbo.mUsrSMSGroup (
						   --RowID - this column value is auto-generated
						   wCompNo,
						   wSMSGrp,
						   wSMSType,
						   wType,
						   wDesc,
						   wSeq
					    )
SELECT
    0 AS wCompNo,
    'SMS_GRP_SUNPEOPLE_IOU_' + std.wLineGrp AS wSMSGrp,
    std.wSMSType AS wSMSGrp,
    'MANAGE' AS wType,
    std.wDesc AS wDesc,
    1 AS wSeq
FROM #sToDo AS std;

/************************************************************************************************************************************************/

DECLARE @sUsrSMSGroupSetXml XML;

SET @sUsrSMSGroupSetXml = (	SELECT
						    0 AS RowID,
						    'SMS_GRP_SUNPEOPLE_IOU_' + ma.wLineGrp AS wSMSGrp,
						    NULL AS wAgentCodeIn,
						    NULL AS wCustomerRid,
						    'SUNPEOPLE' AS wOutputType,
						    'A' AS wStatus,
						    'I' AS RecordState
						FROM dbo.mAgentLevel AS mal
						INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
						WHERE mal.wAgentLevel = 1
							 AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
							 AND ma.wLineGrp IN ('A', 'E', 'J', 'X', 'Z')
							 AND mal.wType = 'AGENT'
						FOR XML RAW('Record'), ROOT('DataSet')
					 );

SELECT @sUsrSMSGroupSetXml;

EXEC spa.SetUsrSMSGroupSet
    @pXML = @sUsrSMSGroupSetXml,
    @pMainCompNo = 10,
    @pNonceToken = NULL,
    @pErrCode = NULL,
    @pErrMsg = NULL,
    @pRtnTable = 'N';

/************************************************************************************************************************************************/

DECLARE @sUsrSMSTelXml XML;

SET @sUsrSMSTelXml = (	SELECT
					    0 AS RowID,
					    'I' AS RecordState,
					    NULL AS wAgentCodeIn,
					    NULL AS wCustomerRid,
					    'MANAGE' AS wType,
					    '' AS wUserLineGrp,
					    'SMS_GRP_SUNPEOPLE_IOU_' + ma.wLineGrp AS wSMSGrp,
					    ma.wAgentCodeIn AS wManageLvlAgentCodeIn,
					    '' AS wDialCode,
					    CASE WHEN ma.wLineGrp IN ('A', 'E', 'J') THEN '=bw5D3' /** LIVE : =bw5D3 **/ WHEN ma.wLineGrp IN ('X', 'Z') THEN '=bw5D5' /** LIVE : =bw5D5 **/ END AS wTel
					FROM dbo.mAgentLevel AS mal
					INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
					WHERE mal.wAgentLevel = 1
						 AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
						 AND ma.wLineGrp IN ('A', 'E', 'J', 'X', 'Z')
						 AND mal.wType = 'AGENT'
					FOR XML RAW('Record'), ROOT('DataSet')
				 );

SELECT @sUsrSMSTelXml;

EXEC spa.SetUsrSMSTel
    @pXML = @sUsrSMSTelXml,
    @pMainCompNo = 10,
    @pNonceToken = NULL,
    @pErrCode = NULL,
    @pErrMsg = NULL,
    @pRtnTable = 'N';


DROP TABLE #sSMSType;
DROP TABLE #sToDo;