SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrSMSTel_ManageFlow]
	@pUserLineGrp nvarchar(10) = '',
	@pSMSType varchar(50) = '',
	@pLvlAgentCodeIn varchar(14) = '',
	@pCompNo int = 0,
	@pRecipientType INT,
	@pQueryParamXML XML
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle				INT
	
	--DBML
	/*
	SELECT eus.DialCode, 
		eus.Tel AS Tel, 
		eus.SMSGrp,
		ISNULL(euss.RecStatus,'T') AS IsSCApp, 
		ISNULL(euss.RecStatus,'T') AS  IsUOSMS,
		CAST(CASE WHEN eus.SMSGrp='SMS_GRP_VIP_BIRTHDAY_MANAGE' THEN IIF(eus.Tel='Alvin','T','A') ELSE ISNULL(euss.RecStatus,'T') END AS CHAR(1)) AS IsSunPeople,
		CAST(CASE WHEN eus.SMSGrp='SMS_GRP_VIP_BIRTHDAY_MANAGE' THEN IIF(eus.Tel='Alvin','A','T') ELSE ISNULL(euss.RecStatus,'T') END AS CHAR(1)) AS IsSunPeopleID,
		eus.Lang, 
		eus.RecipientType,
		eus.IsHoldable
	FROM dbo.UsrSMSTel AS eus
	INNER JOIN dbo.UsrSMSGroupSet AS euss ON eus.SMSGrp = euss.SMSGrp
	WHERE 1 <> 1
	return
	--*/

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pQueryParamXML
	
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY ParamField,ParamIn), 
		*
	INTO
		#sDataSet_SunAppTel
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		ParamField VARCHAR(50), 
		ParamIn NVARCHAR(100)
	)

	SELECT usg.RowID, usg.CompNo, usg.SMSGrp, usg.SMSType,usg.FlowType, usg.QueryStr, 
		(CASE WHEN ISNULL(usg.QueryStr,'') = '' THEN 'Y' ELSE 'N' END) AS IsVaild
	INTO #sTmpUsrSMSGroup
	FROM dbo.UsrSMSGroup AS usg 
	WHERE usg.SMSType = @pSMSType
	AND (usg.CompNo = @pCompNo OR usg.CompNo = 0)
	AND usg.FlowType = 'MANAGE'

	DECLARE @cRowID BIGINT,
		@cQueryStr NVARCHAR(4000)

	DECLARE cuUsrSMSGroup CURSOR FORWARD_ONLY
	FOR
	SELECT stusg.RowID, stusg.QueryStr 
	FROM #sTmpUsrSMSGroup AS stusg
	WHERE IsVaild = 'N'

	OPEN cuUsrSMSGroup

	FETCH NEXT
	FROM cuUsrSMSGroup
	INTO @cRowID,
		@cQueryStr

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		SELECT @cQueryStr = REPLACE(@cQueryStr, ds.ParamField + ' ', '''' + ISNULL(ds.ParamIn, '') + ''' ')
		FROM #sDataSet_SunAppTel AS ds

		PRINT @cQueryStr;
		
		DECLARE @tmpResult TABLE(
			wIsValid CHAR(1)
		)
		
		INSERT INTO @tmpResult
		(
		    wIsValid
		)
		EXECUTE(@cQueryStr)

		DECLARE @sEXEResult CHAR(1) = 'N';

		SELECT @sEXEResult = wIsValid FROM @tmpResult;

		DELETE FROM @tmpResult;
		
		UPDATE stusg SET IsVaild = @sEXEResult FROM #sTmpUsrSMSGroup AS stusg WHERE RowID = @cRowID

		fetch next from cuUsrSMSGroup into @cRowID, @cQueryStr
	END

	CLOSE cuUsrSMSGroup

	DEALLOCATE cuUsrSMSGroup

	;WITH cteAgentLevel AS (
		SELECT mal.wLvlAgentCodeIn, mal.wAgentCodeIn 
		FROM RollsMary.dbo.mAgentLevel mal WHERE mal.wAgentLevel = 1 AND mal.wAgentCodeIn = @pLvlAgentCodeIn AND mal.wExpireYearMth = ''
	)
	SELECT eus.DialCode, 
		eus.Tel AS Tel, 
		eus.SMSGrp,
		ISNULL(euss1.RecStatus,'T') AS IsSCApp, 
		ISNULL(euss3.RecStatus,'T') AS  IsUOSMS,
		CAST(CASE WHEN eus.SMSGrp='SMS_GRP_VIP_BIRTHDAY_MANAGE' THEN IIF(eus.Tel='Alvin','T','A') ELSE ISNULL(euss4.RecStatus,'T') END AS CHAR(1)) AS IsSunPeople,
		CAST(CASE WHEN eus.SMSGrp='SMS_GRP_VIP_BIRTHDAY_MANAGE' THEN IIF(eus.Tel='Alvin','A','T') ELSE ISNULL(euss5.RecStatus,'T') END AS CHAR(1)) AS IsSunPeopleID,
		eus.Lang, 
		eus.RecipientType,
		eus.IsHoldable
	FROM #sTmpUsrSMSGroup mus
	LEFT JOIN UsrSMSGroupSet euss1 ON euss1.SMSGrp = mus.SMSGrp AND euss1.OutputType = 'APP_SC'
	LEFT JOIN UsrSMSGroupSet euss3 ON euss3.SMSGrp = mus.SMSGrp AND euss3.OutputType = 'SMS_UO'
	LEFT JOIN UsrSMSGroupSet euss4 ON euss4.SMSGrp = mus.SMSGrp AND euss4.OutputType = 'SUNPEOPLE'
	LEFT JOIN UsrSMSGroupSet euss5 ON euss5.SMSGrp = mus.SMSGrp AND euss5.OutputType = 'SUNPPL_ID'
	INNER JOIN UsrSMSTel eus ON mus.SMSGrp = eus.SMSGrp AND eus.FlowType = 'MANAGE' AND (ISNULL(eus.UserLineGrp,'') = @pUserLineGrp) AND (ISNULL(eus.RecipientType,0) = 0 OR eus.RecipientType = @pRecipientType)
	LEFT JOIN cteAgentLevel cteal ON cteal.wLvlAgentCodeIn = eus.ManageLvlAgentCodeIn
	--LEFT JOIN mAgentLevel mal ON mal.wAgentLevel = 1 AND mal.wAgentCodeIn = @pLvlAgentCodeIn AND mal.wExpireYearMth = '' AND mal.wLvlAgentCodeIn = eus.wManageLvlAgentCodeIn
	WHERE 
	mus.FlowType = 'MANAGE' AND mus.IsVaild = 'Y'
	AND
	@pSMSType = mus.SMSType
	AND
	(ISNULL(eus.ManageLvlAgentCodeIn,'') = @pLvlAgentCodeIn OR ISNULL(eus.ManageLvlAgentCodeIn,'') = '' OR cteal.wAgentCodeIn = @pLvlAgentCodeIn)
	AND (mus.CompNo = @pCompNo OR mus.CompNo = 0)
	GROUP BY eus.DialCode, eus.Tel,eus.SMSGrp, euss1.RecStatus, euss3.RecStatus, euss4.RecStatus, euss5.RecStatus, eus.Lang, eus.RecipientType, eus.IsHoldable
END




GO
