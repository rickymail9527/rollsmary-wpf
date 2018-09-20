SELECT * FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%'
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
'SMS_GRP_MANAGE_MARKETING_' + CAST(mc.wCompNo AS varchar(3)),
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
'SMS_GRP_MANAGE_MARKETING_' + CAST(mc.wCompNo AS varchar(3)),
'SMS_CUSTWINLOSS_EXIT',
'MANAGE',
N'離場訊息',
1
 FROM dbo.mCompany mc

 --[SetUsrSMSGroupSet]
 SELECT * FROM dbo.eUsrSMSGroupSet mus WHERE mus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%'
 DECLARE @sUsrSMSGroupSetXml xml
SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'APP_SC' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
 FROM dbo.mUsrSMSGroup mus 
 WHERE mus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%' AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
FOR XML RAW('Record'), ROOT('DataSet'))

EXEC [spa].[SetUsrSMSGroupSet]
	    @pXML		    = @sUsrSMSGroupSetXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'

SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'APP_UO' AS wOutputType, 'T' AS wStatus, 'I' AS RecordState
 FROM dbo.mUsrSMSGroup mus 
 WHERE mus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%' AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
FOR XML RAW('Record'), ROOT('DataSet'))

EXEC [spa].[SetUsrSMSGroupSet]
	    @pXML		    = @sUsrSMSGroupSetXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'

SET @sUsrSMSGroupSetXml = 
(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SMS_UO' AS wOutputType, 'T' AS wStatus, 'I' AS RecordState
 FROM dbo.mUsrSMSGroup mus 
 WHERE mus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%' AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
FOR XML RAW('Record'), ROOT('DataSet'))

EXEC [spa].[SetUsrSMSGroupSet]
	    @pXML		    = @sUsrSMSGroupSetXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'
SELECT * FROM dbo.eUsrSMSGroupSet mus WHERE mus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%'

--Tel
SELECT * FROM dbo.eUsrSMSTel eus WHERE eus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%'
SELECT mc.wSmsStaffCage,* FROM dbo.mCompany mc

DECLARE @sUsrSMSTelXml XML

CREATE TABLE #sAgentTelSplitList (
		wCompNo int,
		wSmsStaffCage VARCHAR(500),
		wDialCode varchar(5),
		wTel varchar(20)
		)

	DECLARE @wCompNo int,
		@wSmsStaffCage VARCHAR(500)

	DECLARE cuComp CURSOR FORWARD_ONLY
	FOR
	SELECT wCompNo,
		mc.wSmsStaffCage
	FROM dbo.mCompany mc

	OPEN cuComp

	FETCH NEXT
	FROM cuComp
	INTO @wCompNo,
		@wSmsStaffCage

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		INSERT INTO #sAgentTelSplitList
		SELECT @wCompNo,
			item,
			(CASE WHEN  CHARINDEX('-',item) > 0 then (case WHEN CHARINDEX('+',item) > 0 THEN substring(item,2,CHARINDEX('-',item)-2) ELSE substring(item,1,CHARINDEX('-',item)-1) END) ELSE NULL END)
			,(CASE WHEN  CHARINDEX('-',item) > 0 then substring(item, CHARINDEX('-',item)+1,len(item) - CHARINDEX('-',item)) ELSE NULL END)
		FROM dbo.fnSplit(@wSmsStaffCage, ',') fs

		fetch next from cuComp into @wCompNo, @wSmsStaffCage
	END

	CLOSE cuComp

	DEALLOCATE cuComp

	SELECT * FROM #sAgentTelSplitList

SET @sUsrSMSTelXml = 
(SELECT 0 AS RowID, 'I' AS RecordState,
NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_MANAGE_MARKETING_' + CAST(mc.wCompNo AS varchar(3)) AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
mc.wDialCode AS  wDialCode, mc.wTel AS wTel
 FROM #sAgentTelSplitList mc WHERE mc.wDialCode IS NOT NULL AND mc.wTel IS NOT NULL
FOR XML RAW('Record'), ROOT('DataSet'))

SELECT @sUsrSMSTelXml

EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'

DROP TABLE #sAgentTelSplitList
SELECT * FROM dbo.eUsrSMSTel eus WHERE eus.wSMSGrp LIKE '%SMS_GRP_MANAGE_MARKETING%'