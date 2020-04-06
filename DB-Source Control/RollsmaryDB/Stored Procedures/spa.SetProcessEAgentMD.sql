SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessEAgentMD]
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
		wRowNum int,
		RowID bigint PRIMARY KEY,
		wRefNo varchar(30),
		wAgentCodeIn varchar(14),
		wDeptRid bigint,
		wTeamRid bigint,
		wFollowBy bigint,
		wCurDateTime datetime2(7),
		wStatus char(1),
		wUpdBy bigint,
		wUpdDt datetime2(7),
		wAuthBy bigint,
		wAuthDt datetime2(7),
		wEditCount int,
		wFollowDt date,
		wIDNo varchar(50)
	)
	IF @pAgentMDXML IS NOT NULL
		INSERT INTO
			#sDataSetAgentMD
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		FROM OPENXML (@sAgentMDDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wRefNo varchar(30),
			wAgentCodeIn varchar(14),
			wDeptRid bigint,
			wTeamRid bigint,
			wFollowBy bigint,
			wCurDateTime datetime2(7),
			wStatus char(1),
			wUpdBy bigint,
			wUpdDt datetime2(7),
			wAuthBy bigint,
			wAuthDt datetime2(7),
			wEditCount int,
			wFollowDt date,
			wIDNo varchar(50)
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
			[SUNERP].[dbo].[AgentMD]
		WHERE
			AgentCodeIn = @pAgentCodeIn
		AND
			RecStatus = 'C'
		IF NOT EXISTS(SELECT 1 FROM #sDataSetAgentMD)
		BEGIN
			SET @sActionType = 'I'
			INSERT INTO 
				#sDataSetAgentMD(
					wRowNum,
					RowID,
					wRefNo,
					wAgentCodeIn,
					wDeptRid,
					wTeamRid,
					wFollowBy,
					wCurDateTime,
					wStatus,
					wUpdBy,
					wUpdDt,
					wAuthBy,
					wAuthDt,
					wEditCount,
					wFollowDt,
					wIDNo)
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
				[dbo].[mAgent]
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
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDInfo
		FROM OPENXML (@sAgentMDInfoDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wRefRID bigint,
			wAgentCodeIn varchar(14),
			wFeature nvarchar(100),
			wAddress nvarchar(200),
			wPostCode varchar(30),
			wAccountBook char(1),
			wAccountBookRemark nvarchar(100),
			wCharacter varchar(30),
			wAgentExperience varchar(15),
			wCName			nvarchar(30),
			wEName			nvarchar(40),
			wNickName		nvarchar(40),
			wSex			char(1),
			wBirthDate		date,
			wAgentType		varchar(15),
			wAccountType	varchar(10),
			wNationality	varchar(3),
			wIDType			varchar(50),
			wIDNo			varchar(50),
			wPassptExpiry	date,
			wLang1			varchar(50),
			wEmail			nvarchar(50),
			wSMS_Remark		nvarchar(50),
			wQQ				varchar(30),
			wWeChat			nvarchar(30),
			wWhatsapp		varchar(50),
			wLine			varchar(50),
			wProvinceCode	varchar(14),
			wCityCode		varchar(14),
			wCountyCode		varchar(14),
			wLoyaltyRating  varchar(14),
			wFundSourceRemark nvarchar(4000)
		)

	IF @pAgentMDCompInfoXML IS NOT NULL
	BEGIN
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDCompInfo
		FROM OPENXML (@sAgentMDCompInfoDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wRefRID bigint,
			wWorkInfo nvarchar(30),
			wPosition nvarchar(30),
			wCompName nvarchar(50),
			wIsListed char(1),
			wListedNo varchar(10),
			wCompNationality varchar(3),
			wCompScale varchar(30),
			wEstablishment varchar(4),
			wCompType varchar(30),
			wBusiness varchar(30),
			wCompAsset varchar(30),
			wHasAssetCert char(1),
			wNationality varchar(3),
			wProvinceCode varchar(14),
			wCityCode varchar(14),
			wCountyCode varchar(14),
			wStreetCode nvarchar(54),
			wHouse nvarchar(50),
			wBuilding nvarchar(50),
			wFloor nvarchar(15),
			wBlock nvarchar(30),
			wPostCode varchar(30),
			wBusinessType NVARCHAR(10),
			wBusinessCategory NVARCHAR(50),
			wUpdBy BIGINT,
			wUpdDt datetime2(7),
			wDialCode VARCHAR(5),
			wTel VARCHAR(20),
			wCountryCode VARCHAR(14),
			wStatus char(1),
			wRemark NVARCHAR(4000),
			wRegisteredFund numeric(18, 4),
			RecordState VARCHAR(1)
		)
		UPDATE
			#sDataSetAgentMDCompInfo
		SET
			wUpdBy = @pUpdBy
		WHERE
			wUpdBy IS NULL
	END

	IF @pAgentMDOtherInfoXML IS NOT NULL
	BEGIN
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDOtherInfo
		FROM OPENXML (@sAgentMDOtherInfoDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, 
			wRefRID bigint,
			wCategory VARCHAR(30), 
			wSeq int,
			wStartDateTime datetime2(7),
			wEndDateTime datetime2(7),
			wOtherComp NVARCHAR(50), 
			wOtherCasino NVARCHAR(50), 
			wAgentCode nvarchar(50),
			wOperateTopAmt numeric(18,4),
			wOperateAvgAmt numeric(18,4),
			wCurrCode varchar(3),
			wRollingMonthAmt numeric(22,4),
			wDetailRemark NVARCHAR(1000),
			wDetailValue nvarchar(50),
			wCreditAmt numeric(18,4),
			wOutstandingAmt numeric(18,4),
			wCreditDate date,
			wCreditDay int,
			wCreditItem varchar(15),
			wFollowBy bigint,
			RecordState VARCHAR(1),
			wCapitalAmt numeric(18, 4),
		    wUpdBy BIGINT,
            wUpdDt datetime2(7),
            wRemark NVARCHAR(4000)
		)
		UPDATE
			#sDataSetAgentMDOtherInfo
		SET
			wUpdBy = @pUpdBy
		WHERE
			wUpdBy IS NULL
	END

	IF @pAgentMDTelXML IS NOT NULL
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetAgentMDTel
		FROM OPENXML (@sAgentMDTelDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, 
			wRefRID BIGINT, 
			wType VARCHAR(10), 
			wDialCode VARCHAR(5), 
			wTel VARCHAR(20), 
			wSeq INT,
			wCountryCode CHAR(3),
			wRelation varchar(15),
			RecordState VARCHAR(1)
		)

	IF @pAgentMDInfoXML IS NOT NULL
	BEGIN
		SELECT @sIDNo = wIDNo FROM #sDataSetAgentMDInfo sdsam
		UPDATE #sDataSetAgentMD SET wIDNo = @sIDNo
	END
	SELECT @sAgentCodeIn = am.wAgentCodeIn FROM #sDataSetAgentMD am

	IF ISNULL(@sAgentCodeIn,'') <> '' BEGIN
		IF (SELECT COUNT(1) 
		FROM #sDataSetAgentMD sdsam
		INNER JOIN SUNERP.dbo.AgentMD eam ON ISNULL(eam.AgentCodeIn,'') = ISNULL(sdsam.wAgentCodeIn,'')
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
		INNER JOIN SUNERP.dbo.AgentMD eam ON ISNULL(eam.IDNo,'') =  ISNULL(sdsam.wIDNo,'')
		WHERE ISNULL(eam.AgentCodeIn,'') = '' AND eam.RecStatus = 'C') > 0
		AND
			@sActionType = 'I'
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = N'已有紀錄'
			RETURN;
		END
	END

	/*IF(SELECT COUNT(1) 
	FROM #sDataSetAgentMD sdsam
	INNER JOIN SUNERP.dbo.AgentMD eam ON eam.RowID = sdsam.RowID
	WHERE eam.wStatus = 'C') > 0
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
			INNER JOIN SUNERP.dbo.AgentMD eam ON eam.IDNo = am.wIDNo
			WHERE eam.RecStatus <> 'D'

			SELECT @sIDFileRefNo = eam.RowID FROM #sDataSetAgentMD am
			INNER JOIN SUNERP.dbo.AgentMD eam ON eam.IDNo = am.wIDNo AND eam.EditCount = 1
			AND am.RowID <> eam.RowID
			WHERE eam.RecStatus <> 'D'
			
		END
		ELSE BEGIN
			SELECT @sAgentFileCount = count(1) FROM #sDataSetAgentMD am
			INNER JOIN SUNERP.dbo.AgentMD eam ON eam.AgentCodeIn = am.wAgentCodeIn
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
					wAgentCodeIn + '-' + CAST((@sAgentFileCount+1) as varchar(10)) 
				END AS wRefNo,
				ISNULL(@sAgentCodeIn,'') AS wAgentCodeIn,
				wDeptRid AS wDeptRid,
				wTeamRid AS wTeamRid,
				wFollowBy AS wFollowBy,
				wCurDateTime AS wCurDateTime,
				wStatus AS wStatus,
				wUpdBy AS wUpdBy,
				wUpdDt AS wUpdDt,
				wAuthBy AS wAuthBy,
				wAuthDt AS wAuthDt,
				CASE WHEN ISNULL(@sAgentCodeIn,'') = '' THEN
					ISNULL(@sIDFileCount,0) +1
				ELSE 
					(ISNULL(@sAgentFileCount,0) +1) 
				END 
					AS wEditCount,
				wFollowDt AS wFollowDt,
				wIDNo AS wIDNo
			FROM #sDataSetAgentMD s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC [spa].[SetEAgentMD] @sXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRefRID OUTPUT

		--SELECT @sXMLStr,@sRefRID, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		UPDATE #sDataSetAgentMD SET RowID = @sRefRID
		
		IF @pAgentMDInfoXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDInfoXMLStr = (
				SELECT RowID AS RowID,
					@sRefRID AS wRefRID,
					ISNULL(@sAgentCodeIn,'') AS wAgentCodeIn,
					ISNULL(wFeature,'') AS wFeature,
					ISNULL(wAddress,'') AS wAddress,
					ISNULL(wPostCode,'') AS wPostCode,
					ISNULL(wAccountBook,'N') AS wAccountBook,
					ISNULL(wAccountBookRemark,'') wAccountBookRemark,
					ISNULL(wCharacter,'') AS wCharacter,
					ISNULL(wAgentExperience,'') AS wAgentExperience,
					ISNULL(wCName,'') AS wCName,
					ISNULL(wEName,'') AS wEName,
					ISNULL(wNickName,'') AS wNickName,
					ISNULL(wSex,'') AS wSex,
					ISNULL(wBirthDate,'') AS wBirthDate,
					ISNULL(wAgentType,'') AS wAgentType,
					ISNULL(wAccountType,'') AS wAccountType,
					ISNULL(wNationality,'') AS wNationality,
					ISNULL(wIDType,'') AS wIDType,
					ISNULL(wIDNo,'') AS wIDNo,
					ISNULL(wPassptExpiry,'') AS wPassptExpiry,
					ISNULL(wLang1,'') AS wLang1,
					ISNULL(wEmail,'') AS wEmail,
					ISNULL(wSMS_Remark,	'') AS wSMS_Remark,
					ISNULL(wQQ,'') AS wQQ,
					ISNULL(wWeChat,	'') AS wWeChat,
					ISNULL(wWhatsapp,'') AS wWhatsapp,
					ISNULL(wLine,'') AS wLine,
					ISNULL(wProvinceCode,'') AS wProvinceCode,
					ISNULL(wCityCode,'') AS wCityCode,
					ISNULL(wCountyCode,'') AS wCountyCode,
					ISNULL(wLoyaltyRating,'') AS wLoyaltyRating,
					ISNULL(wFundSourceRemark,'') AS wFundSourceRemark
				FROM #sDataSetAgentMDInfo s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetEAgentMDInfo] @sAgentMDInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
		END
		--SELECT @sAgentMDInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @pAgentMDCompInfoXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDCompInfoXMLStr = (
				SELECT RowID AS RowID,
					@sRefRID AS wRefRID,
					ISNULL(wWorkInfo,'') AS wWorkInfo,
					ISNULL(wPosition ,'')AS wPosition,
					ISNULL(wCompName,'') AS wCompName,
					ISNULL(wIsListed,'N') AS wIsListed,
					ISNULL(wListedNo,'') AS wListedNo,
					ISNULL(wCompNationality,'') AS wCompNationality,
					ISNULL(wCompScale,'') AS wCompScale,
					ISNULL(wEstablishment,'') AS wEstablishment,
					ISNULL(wCompType,'') AS wCompType,
					ISNULL(wBusiness,'') AS wBusiness,
					ISNULL(wCompAsset,'') AS wCompAsset,
					ISNULL(wHasAssetCert,'N') AS wHasAssetCert,
					ISNULL(wNationality,'') AS wNationality,
					ISNULL(wProvinceCode,'') AS wProvinceCode,
					ISNULL(wCityCode,'') AS wCityCode,
					ISNULL(wCountyCode,'') AS wCountyCode,
					ISNULL(wStreetCode,'') AS wStreetCode,
					ISNULL(wHouse,'') AS wHouse,
					ISNULL(wBuilding,'') AS wBuilding,
					ISNULL(wFloor,'') AS wFloor,
					ISNULL(wBlock,'') AS wBlock,
					ISNULL(wPostCode,'') AS wPostCode,
					ISNULL(wBusinessType,'') AS wBusinessType,
					ISNULL(wBusinessCategory,'') AS wBusinessCategory,
					ISNULL(wUpdBy,0) AS wUpdBy,
					ISNULL(wUpdDt,dbo.fnUTC8Now()) AS wUpdDt,
					ISNULL(wDialCode,'') AS wDialCode,
					ISNULL(wTel,'') AS wTel,
					ISNULL(wCountryCode,'') AS wCountryCode,
					wStatus AS wStatus,
				    ISNULL(wRemark,'') AS wRemark,
			        ISNULL(wRegisteredFund,0) AS wRegisteredFund,
					RecordState AS RecordState
				FROM #sDataSetAgentMDCompInfo s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetEAgentMDCompInfo] @sAgentMDCompInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
		END
		--SELECT @sAgentMDCompInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @pAgentMDOtherInfoXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDOtherInfoXMLStr = (
				SELECT RowID AS RowID,
					@sRefRID AS wRefRID,
					wCategory AS wCategory,
					ISNULL(wSeq,1) AS wSeq,
					wStartDateTime AS wStartDateTime,
					wEndDateTime AS wEndDateTime,
					ISNULL(wOtherComp,'') AS wOtherComp,
					ISNULL(wOtherCasino,'') AS wOtherCasino,
					ISNULL(wAgentCode,'') AS wAgentCode,
					ISNULL(wOperateTopAmt,0) AS wOperateTopAmt,
					ISNULL(wOperateAvgAmt,0) AS wOperateAvgAmt,
					ISNULL(wCurrCode,'') AS wCurrCode,
					ISNULL(wRollingMonthAmt,0) AS wRollingMonthAmt,
					ISNULL(wDetailRemark,'') AS wDetailRemark,
					ISNULL(wDetailValue,'') AS wDetailValue,
					ISNULL(wCreditAmt,0) AS wCreditAmt,
					ISNULL(wOutstandingAmt,0) AS wOutstandingAmt,
					wCreditDate AS wCreditDate,
					ISNULL(wCreditDay,0) AS wCreditDay,
					ISNULL(wCreditItem,'') AS wCreditItem,
					ISNULL(wFollowBy,0) AS wFollowBy,
					RecordState AS RecordState,
					ISNULL(wCapitalAmt,0) AS wCapitalAmt,
				    ISNULL(wUpdBy,0) AS wUpdBy,
					ISNULL(wUpdDt,dbo.fnUTC8Now()) AS wUpdDt,
					ISNULL(wRemark,'') AS wRemark
				FROM #sDataSetAgentMDOtherInfo s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetEAgentMDOtherInfo] @sAgentMDOtherInfoXMLStr, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'
		END
		--SELECT @sAgentMDOtherInfoXMLStr, @sActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @pAgentMDTelXML IS NOT NULL
		BEGIN
			SELECT @sAgentMDTelXMLStr = (
				SELECT RowID AS RowID, 
					@sRefRID AS wRefRID, 
					ISNULL(wType,'') AS wType, 
					wDialCode AS wDialCode, 
					wTel AS wTel, 
					ISNULL(wSeq,1) AS wSeq,
					wCountryCode AS wCountryCode,
					ISNULL(wRelation,'') AS wRelation,
					RecordState AS RecordState
				FROM #sDataSetAgentMDTel s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetEAgentMDTel] @sAgentMDTelXMLStr, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'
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
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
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
