SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentMD]
/*
	版面: 客人轉碼確認, 
*/
(
    @pAgentMDXML			XML,
	@pAgentMDInfoXML		XML,
	@pAgentMDCompInfoXML	XML,
	@pAgentMDOtherInfoXML	XML,
	@pAgentMDTelXML			XML,
    @pActionType			CHAR(1), -- I(Insert)/O(Fund_Out Request)/P(Fund_Out Process)/E(Exit)/R(ROLLING)/X(Exchange)/C(RollBack),M(MTH_END_SETTLE)
	@pUpdBy					BIGINT,
    @pMainCompNo			INT,
    @pNonceToken			VARCHAR(64), 
	@pAgentCodeIn			VARCHAR(14) = NULL,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'AgentMD', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
        @sAgentMDDocHandle		INT,
		@sAgentMDInfoDocHandle		INT,
		@sAgentMDCompInfoDocHandle		INT,
		@sAgentMDOtherInfoDocHandle		INT,
		@sAgentMDTelDocHandle		INT,
		@sXMLStr					XML,
		@sAgentMDInfoXMLStr			XML,
		@sAgentMDCompInfoXMLStr		XML,
		@sAgentMDOtherInfoXMLStr	XML,
		@sAgentMDTelXMLStr			XML,
		@sRefRID					bigint,
		@sAgentCodeIn				varchar(14),
		@sAgentFileCount			int,
		@sIDFileCount				int,
		@sIDFileRefNo               bigint,
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
		@sIDNo								varchar(50),
		@sActionType	CHAR(1)
		

	SET @sActionType = @pActionType
	--DECLARE @sReturnRowID TABLE (
	--    RowID		BIGINT
	--)

	--SELECT RowID from @sReturnRowID
	--RETURN 
	IF @pAgentMDXML IS NOT NULL
		EXEC sp_xml_preparedocument @sAgentMDDocHandle OUTPUT, @pAgentMDXML
	IF @pAgentMDInfoXML IS NOT NULL
		EXEC sp_xml_preparedocument @sAgentMDInfoDocHandle OUTPUT, @pAgentMDInfoXML
	IF @pAgentMDCompInfoXML IS NOT NULL
		EXEC sp_xml_preparedocument @sAgentMDCompInfoDocHandle OUTPUT, @pAgentMDCompInfoXML
	IF @pAgentMDOtherInfoXML IS NOT NULL
		EXEC sp_xml_preparedocument @sAgentMDOtherInfoDocHandle OUTPUT, @pAgentMDOtherInfoXML
	IF @pAgentMDTelXML IS NOT NULL
		EXEC sp_xml_preparedocument @sAgentMDTelDocHandle OUTPUT, @pAgentMDTelXML
	
	--
	CREATE TABLE #sDataSetAgentMD (
		RowNum int,
		RowID bigint PRIMARY KEY,
		RefNo varchar(30),
		AgentCodeIn varchar(14),
		DeptRid bigint,
		TeamRid bigint,
		FollowBy bigint,
		CurDateTime datetime2(7),
		RecStatus char(1),
		UpdBy bigint,
		UpdDt datetime2(7),
		AuthBy bigint,
		AuthDt datetime2(7),
		EditCount int,
		FollowDt date,
		IDNo varchar(50)
	)
	IF @pAgentMDXML IS NOT NULL
		INSERT INTO
			#sDataSetAgentMD
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		FROM OPENXML (@sAgentMDDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			RefNo varchar(30),
			AgentCodeIn varchar(14),
			DeptRid bigint,
			TeamRid bigint,
			FollowBy bigint,
			CurDateTime datetime2(7),
			RecStatus char(1),
			UpdBy bigint,
			UpdDt datetime2(7),
			AuthBy bigint,
			AuthDt datetime2(7),
			EditCount int,
			FollowDt date,
			IDNo varchar(50)
		)
	ELSE IF ISNULL(@pAgentCodeIn, '') <> ''
	BEGIN
		INSERT INTO
			#sDataSetAgentMD
		SELECT 
		TOP 1
			1,
			RowID,
			RefNo,
			AgentCodeIn,
			DeptRid,
			TeamRid,
			FollowBy,
			CurDateTime,
			RecStatus,
			@pUpdBy,
			@sNow,
			AuthBy,
			AuthDt,
			EditCount,
			FollowDt,
			IDNo
		FROM 
			[dbo].[AgentMD]
		WHERE
			AgentCodeIn = @pAgentCodeIn
		AND
			RecStatus = 'C'

		IF NOT EXISTS(SELECT 1 FROM #sDataSetAgentMD)
		BEGIN
			SET @sActionType = 'I'
			INSERT INTO 
				#sDataSetAgentMD(
					RowNum,
					RowID,
					RefNo,
					AgentCodeIn,
					DeptRid,
					TeamRid,
					FollowBy,
					CurDateTime,
					RecStatus,
					UpdBy,
					UpdDt,
					AuthBy,
					AuthDt,
					EditCount,
					FollowDt,
					IDNo)
			SELECT
				1,
	            @sRowID,
				wAgentCodeIn + '-1',
				wAgentCodeIn,
				0,
				0,
				0,
				@sNow,
				'C',
				@pUpdBy,
				@sNow,
				0,
				@sNow,
				1,
				@sNow,
				wIDNo
			FROM
				[RollsMary].[dbo].[mAgent]
			WHERE
				[wAgentCodeIn] = @pAgentCodeIn
		END
		ELSE IF ISNULL(@sActionType, '') = ''
		BEGIN
			SET @sActionType = 'U'
		END
	END

	IF @pAgentMDInfoXML IS NOT NULL
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDInfo
		FROM OPENXML (@sAgentMDInfoDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			RefRID bigint,
			AgentCodeIn varchar(14),
			Feature nvarchar(100),
			Address nvarchar(200),
			PostCode varchar(30),
			AccountBook char(1),
			AccountBookRemark nvarchar(100),
			Character varchar(30),
			AgentExperience varchar(15),
			CName			nvarchar(30),
			EName			nvarchar(40),
			NickName		nvarchar(40),
			Sex			char(1),
			BirthDate		date,
			AgentType		varchar(15),
			AccountType	varchar(10),
			Nationality	varchar(3),
			IDType			varchar(50),
			IDNo			varchar(50),
			PassptExpiry	date,
			Lang1			varchar(50),
			Email			nvarchar(50),
			SMS_Remark		nvarchar(50),
			QQ				varchar(30),
			WeChat			nvarchar(30),
			Whatsapp		varchar(50),
			Line			varchar(50),
			ProvinceCode	varchar(14),
			CityCode		varchar(14),
			CountyCode		varchar(14),
			LoyaltyRating  varchar(14),
			FundSourceRemark nvarchar(4000)
		)

	IF @pAgentMDCompInfoXML IS NOT NULL
	BEGIN
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDCompInfo
		FROM OPENXML (@sAgentMDCompInfoDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			RefRID bigint,
			WorkInfo nvarchar(30),
			Position nvarchar(30),
			CompName nvarchar(50),
			IsListed char(1),
			ListedNo varchar(10),
			CompNationality varchar(3),
			CompScale varchar(30),
			Establishment varchar(4),
			CompType varchar(30),
			Business varchar(30),
			CompAsset varchar(30),
			HasAssetCert char(1),
			Nationality varchar(3),
			ProvinceCode varchar(14),
			CityCode varchar(14),
			CountyCode varchar(14),
			StreetAddr nvarchar(54),
			HouseAddr nvarchar(50),
			BuildingAddr nvarchar(50),
			FloorAddr nvarchar(15),
			BlockAddr nvarchar(30),
			PostCode varchar(30),
			BusinessType NVARCHAR(10),
			BusinessCategory NVARCHAR(50),
			UpdBy BIGINT,
			UpdDt datetime2(7),
			DialCode VARCHAR(5),
			Tel VARCHAR(20),
			CountryCode VARCHAR(14),
			RecStatus char(1),
			Remark NVARCHAR(4000),
			RegisteredFund numeric(18, 4),
			RecordState VARCHAR(1)
		)
		UPDATE
			#sDataSetAgentMDCompInfo
		SET
			UpdBy = @pUpdBy
		WHERE
			UpdBy IS NULL
	END

	IF @pAgentMDOtherInfoXML IS NOT NULL
	BEGIN
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDOtherInfo
		FROM OPENXML (@sAgentMDOtherInfoDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, 
			RefRID bigint,
			Category VARCHAR(30), 
			Seq int,
			StartDateTime datetime2(7),
			EndDateTime datetime2(7),
			OtherComp NVARCHAR(50), 
			OtherCasino NVARCHAR(50), 
			AgentCode nvarchar(50),
			OperateTopAmt numeric(18,4),
			OperateAvgAmt numeric(18,4),
			CurrCode varchar(3),
			RollingMonthAmt numeric(22,4),
			DetailRemark NVARCHAR(1000),
			DetailValue nvarchar(50),
			CreditAmt numeric(18,4),
			OutstandingAmt numeric(18,4),
			CreditDate date,
			CreditDay int,
			CreditItem varchar(15),
			FollowBy bigint,
			RecordState VARCHAR(1),
			CapitalAmt numeric(18, 4),
		    UpdBy BIGINT,
            UpdDt datetime2(7),
            Remark NVARCHAR(4000),
			GamblingType VARCHAR(30)
		)
		UPDATE
			#sDataSetAgentMDOtherInfo
		SET
			UpdBy = @pUpdBy
		WHERE
			UpdBy IS NULL
	END

	IF @pAgentMDTelXML IS NOT NULL
	BEGIN
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDTel
		FROM OPENXML (@sAgentMDTelDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, 
			RefRID BIGINT, 
			RecType VARCHAR(10), 
			DialCode VARCHAR(5), 
			Tel VARCHAR(20), 
			Seq INT,
			CountryCode CHAR(3),
			Relation varchar(15),
			RecordState VARCHAR(1)
		)
	END

	IF @pAgentMDInfoXML IS NOT NULL
	BEGIN
		SELECT @sIDNo = IDNo FROM #sDataSetAgentMDInfo sdsam
		UPDATE #sDataSetAgentMD SET IDNo = @sIDNo
	END
	SELECT @sAgentCodeIn = am.AgentCodeIn FROM #sDataSetAgentMD am

	IF ISNULL(@sAgentCodeIn,'') <> '' BEGIN
		IF (SELECT COUNT(1) 
		FROM #sDataSetAgentMD sdsam
		INNER JOIN dbo.AgentMD eam ON ISNULL(eam.AgentCodeIn,'') = ISNULL(sdsam.AgentCodeIn,'')
		WHERE eam.RecStatus = 'C'
		) > 0 
		AND
			@sActionType = 'I'
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = N'已有紀錄'
			RETURN;
		END
	END
	ELSE BEGIN
		IF (SELECT COUNT(1) 
		FROM #sDataSetAgentMD sdsam
		INNER JOIN dbo.AgentMD eam ON ISNULL(eam.IDNo,'') =  ISNULL(sdsam.IDNo,'')
		WHERE ISNULL(eam.AgentCodeIn,'') = '' AND eam.RecStatus = 'C') > 0
		AND
			@sActionType = 'I'
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = N'已有紀錄'
			RETURN;
		END
	END

	IF @pAgentMDTelXML IS NOT NULL 
	BEGIN
		IF EXISTS(
		SELECT 
			1
		FROM 
			#sDataSetAgentMDTel t
		LEFT JOIN
			dbo.AgentMDCompInfo c 
		ON
			c.RecStatus = 'A' 
		AND
			t.RefRID = c.RowID
		LEFT JOIN 
			dbo.AgentMD md 
		ON 
			md.RecStatus = 'C' 
		AND
			c.RefRID = md.RowID
		AND
			(ISNULL(@pAgentCodeIn, '') = '' OR md.AgentCodeIn = @pAgentCodeIn) 
		WHERE 
			RecType = 'COMP'
		AND
			(c.RowID IS NULL OR md.RowID IS NULL))
		BEGIN
			SET @pErrCode = 1401
			SET @pErrMsg = N'AgentTel有不存在的AgentCompInfo RowID(s)。'
			RETURN;
		END
	END
	/*IF(SELECT COUNT(1) 
	FROM #sDataSetAgentMD sdsam
	INNER JOIN dbo.AgentMD eam ON eam.RowID = sdsam.RowID
	WHERE eam.Status = 'C') > 0
		BEGIN
		SET @pErrCode = 1002
		SET @pErrMsg = N'已批核 保存失敗'
		RETURN;
	END */

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF ISNULL(@sAgentCodeIn,'') = ''
		BEGIN
			SELECT @sIDFileCount = COUNT(1) FROM #sDataSetAgentMD am
			INNER JOIN dbo.AgentMD eam ON eam.IDNo = am.IDNo
			WHERE eam.RecStatus <> 'D'

			SELECT @sIDFileRefNo = eam.RowID FROM #sDataSetAgentMD am
			INNER JOIN dbo.AgentMD eam ON eam.IDNo = am.IDNo AND eam.EditCount = 1
			AND am.RowID <> eam.RowID
			WHERE eam.RecStatus <> 'D'
			
		END
		ELSE BEGIN
			SELECT @sAgentFileCount = count(1) FROM #sDataSetAgentMD am
			INNER JOIN dbo.AgentMD eam ON eam.AgentCodeIn = am.AgentCodeIn
			AND am.RowID <> eam.RowID
			WHERE eam.RecStatus <> 'D'
		END

		SELECT @sXMLStr = (
			SELECT RowID AS RowID,
				CASE WHEN ISNULL(@sAgentCodeIn,'') = '' THEN
					(CASE WHEN ISNULL(@sIDFileRefNo,0) = 0 THEN
						'' 
						ELSE CAST(@sIDFileRefNo AS varchar(20)) + '-' + CAST((@sIDFileCount+1) as varchar(10)) END)
				ELSE
					AgentCodeIn + '-' + CAST((@sAgentFileCount+1) as varchar(10)) 
				END AS RefNo,
				ISNULL(@sAgentCodeIn,'') AS AgentCodeIn,
				DeptRid AS DeptRid,
				TeamRid AS TeamRid,
				FollowBy AS FollowBy,
				CurDateTime AS CurDateTime,
				RecStatus AS RecStatus,
				UpdBy AS UpdBy,
				UpdDt AS UpdDt,
				AuthBy AS AuthBy,
				AuthDt AS AuthDt,
				CASE WHEN ISNULL(@sAgentCodeIn,'') = '' THEN
					ISNULL(@sIDFileCount,0) +1
				ELSE 
					(ISNULL(@sAgentFileCount,0) +1) 
				END 
					AS EditCount,
				FollowDt AS FollowDt,
				IDNo AS IDNo
			FROM #sDataSetAgentMD s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC [spa].[SetAgentMD] @sXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRefRID OUTPUT

		--SELECT @sXMLStr,@sRefRID, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		UPDATE #sDataSetAgentMD SET RowID = @sRefRID
		
		IF @pAgentMDInfoXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDInfoXMLStr = (
				SELECT RowID AS RowID,
					@sRefRID AS RefRID,
					ISNULL(@sAgentCodeIn,'') AS AgentCodeIn,
					ISNULL(Feature,'') AS Feature,
					ISNULL(Address,'') AS Address,
					ISNULL(PostCode,'') AS PostCode,
					ISNULL(AccountBook,'N') AS AccountBook,
					ISNULL(AccountBookRemark,'') AS AccountBookRemark,
					ISNULL(Character,'') AS Character,
					ISNULL(AgentExperience,'') AS AgentExperience,
					ISNULL(CName,'') AS CName,
					ISNULL(EName,'') AS EName,
					ISNULL(NickName,'') AS NickName,
					ISNULL(Sex,'') AS Sex,
					ISNULL(BirthDate,'') AS BirthDate,
					ISNULL(AgentType,'') AS AgentType,
					ISNULL(AccountType,'') AS AccountType,
					ISNULL(Nationality,'') AS Nationality,
					ISNULL(IDType,'') AS IDType,
					ISNULL(IDNo,'') AS IDNo,
					ISNULL(PassptExpiry,'') AS PassptExpiry,
					ISNULL(Lang1,'') AS Lang1,
					ISNULL(Email,'') AS Email,
					ISNULL(SMS_Remark,	'') AS SMS_Remark,
					ISNULL(QQ,'') AS QQ,
					ISNULL(WeChat,	'') AS WeChat,
					ISNULL(Whatsapp,'') AS Whatsapp,
					ISNULL(Line,'') AS Line,
					ISNULL(ProvinceCode,'') AS ProvinceCode,
					ISNULL(CityCode,'') AS CityCode,
					ISNULL(CountyCode,'') AS CountyCode,
					ISNULL(LoyaltyRating,'') AS LoyaltyRating,
					ISNULL(FundSourceRemark,'') AS FundSourceRemark
				FROM #sDataSetAgentMDInfo s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetAgentMDInfo] @sAgentMDInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
		END
		--SELECT @sAgentMDInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @pAgentMDCompInfoXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDCompInfoXMLStr = (
				SELECT RowID AS RowID,
					@sRefRID AS RefRID,
					ISNULL(WorkInfo,'') AS WorkInfo,
					ISNULL(Position ,'')AS Position,
					ISNULL(CompName,'') AS CompName,
					ISNULL(IsListed,'N') AS IsListed,
					ISNULL(ListedNo,'') AS ListedNo,
					ISNULL(CompNationality,'') AS CompNationality,
					ISNULL(CompScale,'') AS CompScale,
					ISNULL(Establishment,'') AS Establishment,
					ISNULL(CompType,'') AS CompType,
					ISNULL(Business,'') AS Business,
					ISNULL(CompAsset,'') AS CompAsset,
					ISNULL(HasAssetCert,'N') AS HasAssetCert,
					ISNULL(Nationality,'') AS Nationality,
					ISNULL(ProvinceCode,'') AS ProvinceCode,
					ISNULL(CityCode,'') AS CityCode,
					ISNULL(CountyCode,'') AS CountyCode,
					ISNULL(StreetAddr,'') AS StreetAddr,
					ISNULL(HouseAddr,'') AS HouseAddr,
					ISNULL(BuildingAddr,'') AS BuildingAddr,
					ISNULL(FloorAddr,'') AS FloorAddr,
					ISNULL(BlockAddr,'') AS BlockAddr,
					ISNULL(PostCode,'') AS PostCode,
					ISNULL(BusinessType,'') AS BusinessType,
					ISNULL(BusinessCategory,'') AS BusinessCategory,
					ISNULL(UpdBy,0) AS UpdBy,
					ISNULL(UpdDt,@sNow) AS UpdDt,
					ISNULL(DialCode,'') AS DialCode,
					ISNULL(Tel,'') AS Tel,
					ISNULL(CountryCode,'') AS CountryCode,
					RecStatus AS RecStatus,
				    ISNULL(Remark,'') AS Remark,
			        ISNULL(RegisteredFund,0) AS RegisteredFund,
					RecordState AS RecordState
				FROM #sDataSetAgentMDCompInfo s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetAgentMDCompInfo] @sAgentMDCompInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
		END
		--SELECT @sAgentMDCompInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @pAgentMDOtherInfoXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDOtherInfoXMLStr = (
				SELECT RowID AS RowID,
					@sRefRID AS RefRID,
					Category AS Category,
					ISNULL(Seq,1) AS Seq,
					StartDateTime AS StartDateTime,
					EndDateTime AS EndDateTime,
					ISNULL(OtherComp,'') AS OtherComp,
					ISNULL(OtherCasino,'') AS OtherCasino,
					ISNULL(AgentCode,'') AS AgentCode,
					ISNULL(OperateTopAmt,0) AS OperateTopAmt,
					ISNULL(OperateAvgAmt,0) AS OperateAvgAmt,
					ISNULL(CurrCode,'') AS CurrCode,
					ISNULL(RollingMonthAmt,0) AS RollingMonthAmt,
					ISNULL(DetailRemark,'') AS DetailRemark,
					ISNULL(DetailValue,'') AS DetailValue,
					ISNULL(CreditAmt,0) AS CreditAmt,
					ISNULL(OutstandingAmt,0) AS OutstandingAmt,
					CreditDate AS CreditDate,
					ISNULL(CreditDay,0) AS CreditDay,
					ISNULL(CreditItem,'') AS CreditItem,
					ISNULL(FollowBy,0) AS FollowBy,
					RecordState AS RecordState,
					ISNULL(CapitalAmt,0) AS CapitalAmt,
				    ISNULL(UpdBy,0) AS UpdBy,
					ISNULL(UpdDt,@sNow) AS UpdDt,
					ISNULL(Remark,'') AS Remark,
					ISNULL(GamblingType,'-1') AS GamblingType
				FROM #sDataSetAgentMDOtherInfo s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
			EXEC [spa].[SetAgentMDOtherInfo] @sAgentMDOtherInfoXMLStr, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'
		END
		--SELECT @sAgentMDOtherInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @pAgentMDTelXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDTelXMLStr = (
				SELECT RowID AS RowID, 
					s.RefRID AS RefRID, 
					ISNULL(RecType,'') AS RecType, 
					DialCode AS DialCode, 
					Tel AS Tel, 
					ISNULL(Seq,1) AS Seq,
					CountryCode AS CountryCode,
					ISNULL(Relation,'') AS Relation,
					RecordState AS RecordState
				FROM #sDataSetAgentMDTel s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetAgentMDTel] @sAgentMDTelXMLStr, @pMainCompNo, @pUpdBy, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'
		END
		--SELECT @sAgentMDTelXMLStr, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END

		SELECT RowID FROM #sDataSetAgentMD

    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH

	IF @pAgentMDXML IS NOT NULL
		EXEC sp_xml_removedocument @sAgentMDDocHandle
	IF @pAgentMDInfoXML IS NOT NULL
		EXEC sp_xml_removedocument @sAgentMDInfoDocHandle
	IF @pAgentMDCompInfoXML IS NOT NULL
		EXEC sp_xml_removedocument @sAgentMDCompInfoDocHandle
	IF @pAgentMDOtherInfoXML IS NOT NULL
		EXEC sp_xml_removedocument @sAgentMDOtherInfoDocHandle
	IF @pAgentMDTelXML IS NOT NULL
		EXEC sp_xml_removedocument @sAgentMDTelDocHandle
END
GO
