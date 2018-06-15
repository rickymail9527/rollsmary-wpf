SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CreateCompSMSGroupSet]
(
	@pCompNo int,
	@pSunPeopleGroup varchar(20),
	@pPotentialSunPeopleGroup varchar(20)
)
AS
BEGIN
	SET NOCOUNT ON;
	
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
	VALUES( @pCompNo,
	'SMS_GRP_MANAGE_MARKETING_' + CAST(@pCompNo AS varchar(3)),
	'SMS_CUSTWINLOSS_OPEN_bk',
	'MANAGE',
	N'開場訊息',
	1)
	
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
	VALUES( @pCompNo,
	'SMS_GRP_MANAGE_MARKETING_' + CAST(@pCompNo AS varchar(3)),
	'SMS_CUSTWINLOSS_EXIT_bk',
	'MANAGE',
	N'離場訊息',
	1)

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
	VALUES( @pCompNo,
	'SMS_GRP_MANAGE_MARKETING_' + CAST(@pCompNo AS varchar(3)),
	'SMS_TABLEROLL_bk',
	'MANAGE',
	N'轉碼及上下數',
	1)
	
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
	VALUES( @pCompNo,
	'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)),
	'SMS_CUSTWINLOSS_OPEN',
	'MANAGE',
	N'開場訊息',
	1)
	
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
	VALUES( @pCompNo,
	'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)),
	'SMS_CUSTWINLOSS_EXIT',
	'MANAGE',
	N'離場訊息',
	1)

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
	VALUES( @pCompNo,
	'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)),
	'SMS_TABLEROLL',
	'MANAGE',
	N'轉碼及上下數',
	1)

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
	VALUES (@pCompNo,
	'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(@pCompNo AS varchar(3)),
	'SMS_PLACE_POTENTIAL',
	'MANAGE',
	N'場面巨額訊息',
	1)

	DECLARE @sUsrSMSGroupSetXml xml
	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'APP_SC' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
	 FROM dbo.mUsrSMSGroup mus 
	 WHERE mus.wSMSGrp = 'SMS_GRP_MANAGE_MARKETING_' + CAST(@pCompNo AS varchar(3)) AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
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
	 WHERE mus.wSMSGrp = 'SMS_GRP_MANAGE_MARKETING_' + CAST(@pCompNo AS varchar(3)) AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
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
	 WHERE mus.wSMSGrp = 'SMS_GRP_MANAGE_MARKETING_' + CAST(@pCompNo AS varchar(3)) AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
	FOR XML RAW('Record'), ROOT('DataSet'))
	
	EXEC [spa].[SetUsrSMSGroupSet]
		    @pXML		    = @sUsrSMSGroupSetXml,
		    @pMainCompNo	= 10,
		    @pNonceToken	= null, 
		    @pErrCode		= null,
		    @pErrMsg		= null,
			@pRtnTable		= 'N'

	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SUNPEOPLE' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
	 FROM dbo.mUsrSMSGroup mus 
	 WHERE mus.wSMSGrp = 'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)) AND mus.wSMSType = 'SMS_CUSTWINLOSS_OPEN'
	FOR XML RAW('Record'), ROOT('DataSet'))
	
	EXEC [spa].[SetUsrSMSGroupSet]
		    @pXML		    = @sUsrSMSGroupSetXml,
		    @pMainCompNo	= 10,
		    @pNonceToken	= null, 
		    @pErrCode		= null,
		    @pErrMsg		= null,
			@pRtnTable		= 'N'

	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, mus.wSMSGrp AS wSMSGrp,NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'SUNPEOPLE' AS wOutputType, 'A' AS wStatus, 'I' AS RecordState
	 FROM dbo.mUsrSMSGroup mus 
	 WHERE mus.wSMSGrp = 'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(@pCompNo AS varchar(3)) AND mus.wSMSType = 'SMS_PLACE_POTENTIAL'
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
	@pSunPeopleGroup AS wTel
	FROM dbo.mCompany mc
	WHERE mc.wCompNo = @pCompNo
	FOR XML RAW('Record'), ROOT('DataSet'))
	    
	EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'

	SET @sUsrSMSTelXml = 
	(SELECT 0 AS RowID, 'I' AS RecordState,
	NULL AS wAgentCodeIn, NULL AS wCustomerRid, 'MANAGE' AS wType, '' AS wUserLineGrp, 'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(mc.wCompNo AS varchar(3)) AS wSMSGrp, NULL AS wManageLvlAgentCodeIn,
	'' AS  wDialCode, 
	@pPotentialSunPeopleGroup AS wTel
	FROM dbo.mCompany mc
	WHERE mc.wCompNo = @pCompNo
	FOR XML RAW('Record'), ROOT('DataSet'))
	    
	EXEC [spa].[SetUsrSMSTel]
	    @pXML		    = @sUsrSMSTelXml,
	    @pMainCompNo	= 10,
	    @pNonceToken	= null, 
	    @pErrCode		= null,
	    @pErrMsg		= null,
		@pRtnTable		= 'N'
END
GO
