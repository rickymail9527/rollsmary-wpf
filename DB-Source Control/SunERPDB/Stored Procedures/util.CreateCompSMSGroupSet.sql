SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CreateCompSMSGroupSet]
(
	@pCompNo int,
	@pSunPeopleGroup varchar(20),
	@pPotentialSunPeopleGroup varchar(20),
	@pAccountTypeUpComp varchar(20),
	@pCheckInRemindComp varchar(20)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	INSERT INTO dbo.UsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    CompNo,
	    SMSGrp,
	    SMSType,
	    FlowType,
	    Description,
	    Seq,
		QueryStr
	)
	VALUES ( 
		@pCompNo,
		'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)),
		'PITTRAN',
		'MANAGE',
		N'開場訊息',
		1,
		''
	)
	
	INSERT INTO dbo.UsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    CompNo,
	    SMSGrp,
	    SMSType,
	    FlowType,
	    Description,
	    Seq,
		QueryStr
	)
	VALUES( @pCompNo,
	'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(@pCompNo AS varchar(3)),
	'PITTRAN',
	'MANAGE',
	N'場面巨額訊息',
	1,
	'SELECT ''Y'' WHERE @sPotentialSMS = ''Y''')

	INSERT INTO dbo.UsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    CompNo,
	    SMSGrp,
	    SMSType,
	    FlowType,
	    Description,
	    Seq,
		QueryStr
	)
	VALUES( @pCompNo,
	'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)),
	'TABLEROLL',
	'MANAGE',
	N'轉碼及上下數',
	1,
	'')
	
	--INSERT INTO dbo.UsrSMSGroup
	--(
	--    --RowID - this column value is auto-generated
	--    CompNo,
	--    SMSGrp,
	--    SMSType,
	--    FlowType,
	--    Description,
	--    Seq,
	--	QueryStr
	--)
	--VALUES( @pCompNo,
	--'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)),
	--'TELEBETEXIT',
	--'MANAGE',
	--N'轉碼及上下數',
	--1,
	--'')
	
	INSERT INTO dbo.UsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    CompNo,
	    SMSGrp,
	    SMSType,
	    FlowType,
	    Description,
	    Seq,
		QueryStr
	)
	VALUES( @pCompNo,
	'SMS_GRP_SUNPEOPLE_ACCOUNTTYPE_UP_COMP_' + CAST(@pCompNo AS varchar(3)),
	'ACCOUNTTYPE_UP_COMP',
	'MANAGE',
	N'會籍客人升级提醒(場館)',
	1,
	'')

	INSERT INTO dbo.UsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    CompNo,
	    SMSGrp,
	    SMSType,
	    FlowType,
	    Description,
	    Seq,
		QueryStr
	)
	VALUES( @pCompNo,
	'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_' + CAST(@pCompNo AS varchar(3)),
	'CHECKIN_REMIND_COMP',
	'MANAGE',
	N'客人入場提示會籍部',
	1,
	'')

	DECLARE @sUsrSMSGroupSetXml xml
	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, mus.SMSGrp AS SMSGrp,NULL AS AgentCodeIn, NULL AS CustomerRid, 'SUNPEOPLE' AS OutputType, 'A' AS RecStatus, 'I' AS RecordState
	 FROM dbo.UsrSMSGroup mus 
	 WHERE mus.SMSGrp = 'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(@pCompNo AS varchar(3)) AND mus.SMSType = 'PITTRAN'
	FOR XML RAW('Record'), ROOT('DataSet'))

	EXEC [spa].[SetUsrSMSGroupSet]
		    @pXML		    = @sUsrSMSGroupSetXml,
		    @pMainCompNo	= 10,
		    @pNonceToken	= null, 
		    @pErrCode		= null,
		    @pErrMsg		= null,
			@pRtnTable		= 'N'

	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, mus.SMSGrp AS SMSGrp,NULL AS AgentCodeIn, NULL AS CustomerRid, 'SUNPEOPLE' AS OutputType, 'A' AS RecStatus, 'I' AS RecordState
	 FROM dbo.UsrSMSGroup mus 
	 WHERE mus.SMSGrp = 'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(@pCompNo AS varchar(3)) AND mus.SMSType = 'PITTRAN'
	FOR XML RAW('Record'), ROOT('DataSet'))
	
	EXEC [spa].[SetUsrSMSGroupSet]
		    @pXML		    = @sUsrSMSGroupSetXml,
		    @pMainCompNo	= 10,
		    @pNonceToken	= null, 
		    @pErrCode		= null,
		    @pErrMsg		= null,
			@pRtnTable		= 'N'

	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, mus.SMSGrp AS SMSGrp,NULL AS AgentCodeIn, NULL AS CustomerRid, 'SUNPPL_ID' AS OutputType, 'A' AS RecStatus, 'I' AS RecordState
	 FROM dbo.UsrSMSGroup mus 
	 WHERE mus.SMSGrp = 'SMS_GRP_SUNPEOPLE_ACCOUNTTYPE_UP_COMP_' + CAST(@pCompNo AS varchar(3)) AND mus.SMSType = 'ACCOUNTTYPE_UP_COMP'
	FOR XML RAW('Record'), ROOT('DataSet'))
	
	EXEC [spa].[SetUsrSMSGroupSet]
		    @pXML		    = @sUsrSMSGroupSetXml,
		    @pMainCompNo	= 10,
		    @pNonceToken	= null, 
		    @pErrCode		= null,
		    @pErrMsg		= null,
			@pRtnTable		= 'N'

	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, mus.SMSGrp AS SMSGrp,NULL AS AgentCodeIn, NULL AS CustomerRid, 'SUNPPL_ID' AS OutputType, 'A' AS RecStatus, 'I' AS RecordState
	 FROM dbo.UsrSMSGroup mus 
	 WHERE mus.SMSGrp = 'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_' + CAST(@pCompNo AS varchar(3)) AND mus.SMSType = 'CHECKIN_REMIND_COMP'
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
	NULL AS AgentCodeIn, NULL AS CustomerRid, 'MANAGE' AS FlowType, '' AS UserLineGrp, 'SMS_GRP_SUN_PEOPLE_PLACE_' + CAST(mc.wCompNo AS varchar(3)) AS SMSGrp, NULL AS ManageLvlAgentCodeIn,
	'' AS  DialCode, 0 AS Seq, NULL AS CountryCode, 'N' AS SunBinding, NULL AS Lang, NULL AS RefTable, NULL AS RefRID, 5 AS RecipientType, 'N' AS IsHoldable,
	@pSunPeopleGroup AS Tel
	FROM RollsMary.dbo.mCompany mc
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
	NULL AS AgentCodeIn, NULL AS CustomerRid, 'MANAGE' AS FlowType, '' AS UserLineGrp, 'SMS_GRP_SUNPEOPLE_PLACE_POTENTIAL_' + CAST(mc.wCompNo AS varchar(3)) AS SMSGrp, NULL AS ManageLvlAgentCodeIn,
	'' AS  DialCode, 0 AS Seq, NULL AS CountryCode, 'N' AS SunBinding, NULL AS Lang, NULL AS RefTable, NULL AS RefRID, 5 AS RecipientType, 'N' AS IsHoldable,
	@pPotentialSunPeopleGroup AS Tel
	FROM RollsMary.dbo.mCompany mc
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
	NULL AS AgentCodeIn, NULL AS CustomerRid, 'MANAGE' AS FlowType, '' AS UserLineGrp, 'SMS_GRP_SUNPEOPLE_ACCOUNTTYPE_UP_COMP_' + CAST(mc.wCompNo AS varchar(3)) AS SMSGrp, NULL AS ManageLvlAgentCodeIn,
	'' AS  DialCode, 0 AS Seq, NULL AS CountryCode, 'N' AS SunBinding, NULL AS Lang, NULL AS RefTable, NULL AS RefRID, 5 AS RecipientType, 'N' AS IsHoldable,
	@pAccountTypeUpComp AS Tel
	FROM RollsMary.dbo.mCompany mc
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
	NULL AS AgentCodeIn, NULL AS CustomerRid, 'MANAGE' AS FlowType, '' AS UserLineGrp, 'SMS_GRP_SUNPEOPLE_CHECKIN_REMIND_COMP_' + CAST(mc.wCompNo AS varchar(3)) AS SMSGrp, NULL AS ManageLvlAgentCodeIn,
	'' AS  DialCode, 0 AS Seq, NULL AS CountryCode, 'N' AS SunBinding, NULL AS Lang, NULL AS RefTable, NULL AS RefRID, 5 AS RecipientType, 'N' AS IsHoldable,
	@pCheckInRemindComp AS Tel
	FROM RollsMary.dbo.mCompany mc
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
