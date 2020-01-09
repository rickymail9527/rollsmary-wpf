IF NOT EXISTS ( SELECT  1
                FROM    RollsMary.dbo.mUsrSMSGroup
                WHERE   wSMSType = 'SMS_EASYBET_SUNPEOPLEDAILY' )
BEGIN
	INSERT INTO dbo.mUsrSMSGroup 
	( --RowID - this column value is auto-generated 
		wCompNo, 
		wSMSGrp, 
		wSMSType, 
		wType, 
		wDesc, 
		wSeq 
	) 
	VALUES ( 
	-- RowID - bigint 
	0, 
	-- wCompNo - int 
	'SMS_GRP_SUNPEOPLE_TELEBET', 
	-- wSMSGrp - varchar 
	'SMS_EASYBET_SUNPEOPLEDAILY', 
	-- wSMSType - varchar 
	'MANAGE', 
	-- wType - varchar 
	N'SUNPEOPLE好易投日結', 
	-- wDesc - nvarchar 
	1 
	-- wSeq - int 
	) 
END

IF NOT EXISTS ( SELECT  1
                FROM    RollsMary.dbo.eUsrSMSGroupSet
                WHERE   wSMSGrp = 'SMS_GRP_SUNPEOPLE_TELEBET' )
BEGIN
	DECLARE @sUsrSMSGroupSetXml xml 
	SET @sUsrSMSGroupSetXml = 
	(SELECT 0 AS RowID, 
	'SMS_GRP_SUNPEOPLE_TELEBET' AS wSMSGrp,
	NULL AS wAgentCodeIn, 
	NULL AS wCustomerRid, 
	'SUNPEOPLE' AS wOutputType, 
	'A' AS wStatus, 
	'I' AS RecordState 
	FOR XML RAW('Record'), ROOT('DataSet'))
	EXEC [spa].[SetUsrSMSGroupSet] @pXML = @sUsrSMSGroupSetXml
									,@pMainCompNo = 10
									,@pNonceToken = NULL
									,@pErrCode = NULL
									,@pErrMsg = NULL
									,@pRtnTable = 'N'
END

IF NOT EXISTS ( SELECT  1
                FROM    RollsMary.dbo.eUsrSMSTel
                WHERE   wSMSGrp = 'SMS_GRP_SUNPEOPLE_TELEBET' )
BEGIN
	DECLARE @sUsrSMSTelXml XML
	SET @sUsrSMSTelXml = (SELECT
			0 AS RowID
		   ,'I' AS RecordState
		   ,NULL AS wAgentCodeIn
		   ,NULL AS wCustomerRid
		   ,'MANAGE' AS wType
		   ,'' AS wUserLineGrp
		   ,'SMS_GRP_SUNPEOPLE_TELEBET' AS wSMSGrp
		   ,NULL AS wManageLvlAgentCodeIn
		   ,'' AS wDialCode
		   ,'=bw53w' AS wTel --UAT 
		FOR XML RAW ('Record'), ROOT ('DataSet'))
	SELECT
		@sUsrSMSTelXml
	EXEC [spa].[SetUsrSMSTel] @pXML = @sUsrSMSTelXml
							 ,@pMainCompNo = 10
							 ,@pNonceToken = NULL
							 ,@pErrCode = NULL
							 ,@pErrMsg = NULL
							 ,@pRtnTable = 'N'
END