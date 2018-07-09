SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessEAgentMD]
/*
	版面: 客人轉碼確認, API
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
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eAgentMD', -- For RowID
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
		@sIDNo								varchar(50)

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	EXEC sp_xml_preparedocument @sAgentMDDocHandle OUTPUT, @pAgentMDXML
	EXEC sp_xml_preparedocument @sAgentMDInfoDocHandle OUTPUT, @pAgentMDInfoXML
	EXEC sp_xml_preparedocument @sAgentMDCompInfoDocHandle OUTPUT, @pAgentMDCompInfoXML
	EXEC sp_xml_preparedocument @sAgentMDOtherInfoDocHandle OUTPUT, @pAgentMDOtherInfoXML
	EXEC sp_xml_preparedocument @sAgentMDTelDocHandle OUTPUT, @pAgentMDTelXML
	
	-- 
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
		#sDataSetAgentMD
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
		wCountyCode		varchar(14)
	)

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
		wStreetCode varchar(54),
		wHouse nvarchar(50),
		wBuilding nvarchar(50),
		wFloor nvarchar(15),
		wBlock nvarchar(30),
		wPostCode varchar(30)
	)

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
		wRollingYearAmt numeric(22,4),
		wDetailRemark NVARCHAR(200),
		wDetailValue nvarchar(50),
		wCreditAmt numeric(18,4),
		wOutstandingAmt numeric(18,4),
		wCreditDate date,
		wCreditDay int,
		wCreditItem varchar(15),
		wFollowBy bigint,
		RecordState VARCHAR(1)
	)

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


	SELECT @sIDNo = wIDNo FROM #sDataSetAgentMDInfo sdsam
	UPDATE #sDataSetAgentMD SET wIDNo = @sIDNo

	SELECT @sAgentCodeIn = am.wAgentCodeIn FROM #sDataSetAgentMD am

	IF ISNULL(@sAgentCodeIn,'') <> '' BEGIN
		IF (SELECT COUNT(1) 
		FROM #sDataSetAgentMD sdsam
		INNER JOIN dbo.eAgentMD eam ON ISNULL(eam.wAgentCodeIn,'') = ISNULL(sdsam.wAgentCodeIn,'')
		WHERE eam.wStatus = 'P') > 0 
		AND
			@pActionType = 'I'
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = N'已有未批核紀錄'
			RETURN;
		END
	END
	ELSE BEGIN
		IF (SELECT COUNT(1) 
		FROM #sDataSetAgentMD sdsam
		INNER JOIN dbo.eAgentMD eam ON ISNULL(eam.wIDNo,'') =  ISNULL(sdsam.wIDNo,'')
		WHERE eam.wStatus = 'P' AND ISNULL(eam.wAgentCodeIn,'') = '') > 0
		AND
			@pActionType = 'I'
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = N'已有未批核紀錄'
			RETURN;
		END
	END

	IF(SELECT COUNT(1) 
	FROM #sDataSetAgentMD sdsam
	INNER JOIN dbo.eAgentMD eam ON eam.RowID = sdsam.RowID
	WHERE eam.wStatus = 'C') > 0
		BEGIN
		SET @pErrCode = 1002
		SET @pErrMsg = N'已批核 保存失敗'
		RETURN;
	END

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF ISNULL(@sAgentCodeIn,'') = ''
		BEGIN
			SELECT @sIDFileCount = COUNT(1) FROM #sDataSetAgentMD am
			INNER JOIN dbo.eAgentMD eam ON eam.wIDNo = am.wIDNo
			WHERE eam.wStatus <> 'D'

			SELECT @sIDFileRefNo = eam.RowID FROM #sDataSetAgentMD am
			INNER JOIN dbo.eAgentMD eam ON eam.wIDNo = am.wIDNo AND eam.wEditCount = 1
			AND am.RowID <> eam.RowID
			WHERE eam.wStatus <> 'D'
			
		END
		ELSE BEGIN
			SELECT @sAgentFileCount = count(1) FROM #sDataSetAgentMD am
			INNER JOIN dbo.eAgentMD eam ON eam.wAgentCodeIn = am.wAgentCodeIn
			AND am.RowID <> eam.RowID
			WHERE eam.wStatus <> 'D'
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
				
		EXEC [spa].[SetEAgentMD] @sXMLStr, @pActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRefRID OUTPUT

		--SELECT @sXMLStr,@sRefRID,@pActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		UPDATE #sDataSetAgentMD SET RowID = @sRefRID
		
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
				ISNULL(wCountyCode,'') AS wCountyCode
			FROM #sDataSetAgentMDInfo s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC [spa].[SetEAgentMDInfo] @sAgentMDInfoXMLStr, @pActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT

		--SELECT @sAgentMDInfoXMLStr,@pActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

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
				ISNULL(wPostCode,'') AS wPostCode
			FROM #sDataSetAgentMDCompInfo s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC [spa].[SetEAgentMDCompInfo] @sAgentMDCompInfoXMLStr, @pActionType, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT

		--SELECT @sAgentMDCompInfoXMLStr,@pActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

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
				ISNULL(wRollingYearAmt,0) AS wRollingYearAmt,
				ISNULL(wDetailRemark,'') AS wDetailRemark,
				ISNULL(wDetailValue,'') AS wDetailValue,
				ISNULL(wCreditAmt,0) AS wCreditAmt,
				ISNULL(wOutstandingAmt,0) AS wOutstandingAmt,
				wCreditDate AS wCreditDate,
				ISNULL(wCreditDay,0) AS wCreditDay,
				ISNULL(wCreditItem,'') AS wCreditItem,
				ISNULL(wFollowBy,0) AS wFollowBy,
				RecordState AS RecordState
			FROM #sDataSetAgentMDOtherInfo s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC [spa].[SetEAgentMDOtherInfo] @sAgentMDOtherInfoXMLStr, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'

		--SELECT @sAgentMDOtherInfoXMLStr,@pActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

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

	EXEC sp_xml_removedocument @sAgentMDDocHandle
	EXEC sp_xml_removedocument @sAgentMDInfoDocHandle
	EXEC sp_xml_removedocument @sAgentMDCompInfoDocHandle
	EXEC sp_xml_removedocument @sAgentMDOtherInfoDocHandle
	EXEC sp_xml_removedocument @sAgentMDTelDocHandle
END
GO
