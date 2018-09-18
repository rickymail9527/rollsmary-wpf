SELECT * FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSGrp LIKE '%SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL%'
--/*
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
'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(mc.wCompNo AS varchar(3)),
'SMS_PLACE_POTENTIAL',
'MANAGE',
N'場面巨額訊息',
1
 FROM dbo.mCompany mc

 --[SetUsrSMSGroupSet]
 SELECT * FROM dbo.eUsrSMSGroupSet mus WHERE mus.wSMSGrp LIKE '%SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL%'
 DECLARE @sUsrSMSGroupSetXml xml
SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SUNPEOPLE' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
 FROM dbo.mUsrSMSGroup mus 
 WHERE mus.wSMSGrp LIKE '%SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_%' AND mus.wSMSType = 'SMS_PLACE_POTENTIAL'
FOR XML RAW('Record'), ROOT('DataSet'))

EXEC [spa].[SetUsrSMSGroupSet]
	    @pXML		    = @sUsrSMSGroupSetXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'

SELECT * FROM dbo.eUsrSMSGroupSet mus WHERE mus.wSMSGrp LIKE '%SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL%'

--Tel
SELECT * FROM dbo.eUsrSMSTel eus WHERE eus.wSMSGrp LIKE '%SMS_GRP_SUN_PEOPLE_PLACE_%'

DECLARE @sUsrSMSTelXml XML

SET @sUsrSMSTelXml = 
(SELECT 0 AS RowID, 'I' AS RecordState,
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(mc.wCompNo AS varchar(3)) AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
'' AS  wDialCode, 
CASE 
	WHEN mc.wCompNo = 10 THEN '=bw59G'
	WHEN mc.wCompNo = 61 THEN '=bw59H'
	WHEN mc.wCompNo = 18 THEN '=bw59I'
	WHEN mc.wCompNo = 16 THEN '=bw59J'
	WHEN mc.wCompNo = 86 THEN '=bw5Ad'
	WHEN mc.wCompNo = 26 THEN '=bw5Ae'
	WHEN mc.wCompNo = 25 THEN '=bw5Af'
	WHEN mc.wCompNo = 40 THEN '=bw5Ag'
	WHEN mc.wCompNo = 21 THEN '=bw59K'
	WHEN mc.wCompNo = 29 THEN '=bw59L'
	WHEN mc.wCompNo = 85 THEN '=bw59M'
	WHEN mc.wCompNo = 23 THEN '=bw59N'
	WHEN mc.wCompNo = 50 THEN '=bw59O'
	WHEN mc.wCompNo = 28 THEN '=bw59P'
	WHEN mc.wCompNo = 90 THEN '=bw59R'
	WHEN mc.wCompNo = 80 THEN '=bw59S'
	WHEN mc.wCompNo = 70 THEN '=bw59T'
	WHEN mc.wCompNo = 62 THEN '=bw59U'
	WHEN mc.wCompNo = 33 THEN '=bw59V'
	WHEN mc.wCompNo = 34 THEN '=bw59W'
	WHEN mc.wCompNo = 36 THEN '=bw59X'
	WHEN mc.wCompNo = 37 THEN '=bw59Y'
	WHEN mc.wCompNo = 30 THEN '=bw59Z'
	WHEN mc.wCompNo = 35 THEN '=bw5Aa'
	WHEN mc.wCompNo = 31 THEN '=bw5Ab'
	WHEN mc.wCompNo = 27 THEN '=bw59Q'
	WHEN mc.wCompNo = 51 THEN '=bw5Ac'
	WHEN mc.wCompNo = 39 THEN '=bw5Ah'
	ELSE '=bw53w' END
--'=bw53w' AS wTel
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

SELECT * FROM dbo.mCompany mc