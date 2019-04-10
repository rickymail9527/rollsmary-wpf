INSERT INTO dbo.mUsrSMSGroup
(
    --RowID - this column value is auto-generated
    wCompNo,
    wSMSGrp,
    wSMSType,
    wType,
    wDesc,
    wSeq
)
SELECT wCompNo,
'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(mc.wCompNo AS varchar(3)),
'SMS_CUSTWINLOSS_OPEN',
'MANAGE',
N'開場訊息',
1
 FROM dbo.mCompany mc

 INSERT INTO dbo.mUsrSMSGroup
(
    --RowID - this column value is auto-generated
    wCompNo,
    wSMSGrp,
    wSMSType,
    wType,
    wDesc,
    wSeq
)
SELECT wCompNo,
'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(mc.wCompNo AS varchar(3)),
'SMS_CUSTWINLOSS_EXIT',
'MANAGE',
N'離場訊息',
1
FROM dbo.mCompany mc


DECLARE @sUsrSMSGroupSetXml xml

SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SUNPEOPLE' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
 FROM dbo.mUsrSMSGroup mus 
 WHERE mus.wSMSGrp LIKE '%SMS_GRP_SUN_PEOPLE_PLACE%' AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
FOR XML RAW('Record'), ROOT('DataSet'))

EXEC [spa].[SetUsrSMSGroupSet]
	    @pXML		    = @sUsrSMSGroupSetXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'


DECLARE @sUsrSMSTelXml XML

SET @sUsrSMSTelXml = 
(SELECT 0 AS RowID, 'I' AS RecordState,
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(mc.wCompNo AS varchar(3)) AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
'' AS  wDialCode, 
CASE WHEN mc.wCompNo = 10 THEN '=bw53x'
WHEN mc.wCompNo = 61 THEN '=bw53y'
WHEN mc.wCompNo = 18 THEN '=bw53z'
WHEN mc.wCompNo = 16 THEN '=bw530'
WHEN mc.wCompNo = 86 THEN '=bw531'
WHEN mc.wCompNo = 26 THEN '=bw532'
WHEN mc.wCompNo = 25 THEN '=bw533'
WHEN mc.wCompNo = 40 THEN '=bw534'
WHEN mc.wCompNo = 21 THEN '=bw535'
WHEN mc.wCompNo = 29 THEN '=bw536'
WHEN mc.wCompNo = 85 THEN '=bw537'
WHEN mc.wCompNo = 23 THEN '=bw538'
WHEN mc.wCompNo = 50 THEN '=bw539'
WHEN mc.wCompNo = 28 THEN '=bw53A'
WHEN mc.wCompNo = 90 THEN '=bw53C'
WHEN mc.wCompNo = 80 THEN '=bw53D'
WHEN mc.wCompNo = 70 THEN '=bw53E'
WHEN mc.wCompNo = 62 THEN '=bw53F'
WHEN mc.wCompNo = 33 THEN '=bw53G'
WHEN mc.wCompNo = 34 THEN '=bw53H'
WHEN mc.wCompNo = 36 THEN '=bw53I'
WHEN mc.wCompNo = 37 THEN '=bw53J'
WHEN mc.wCompNo = 30 THEN '=bw53K'
WHEN mc.wCompNo = 35 THEN '=bw53L'
WHEN mc.wCompNo = 31 THEN '=bw53M'
WHEN mc.wCompNo = 24 THEN '=bw53B'
ELSE '=bw53w' END
AS wTel
FROM dbo.mCompany mc
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'