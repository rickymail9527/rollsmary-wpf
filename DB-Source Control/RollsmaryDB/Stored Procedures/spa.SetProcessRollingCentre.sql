SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRollingCentre]
/*
	版面: 客人轉碼確認, API
*/
(
	@pRollingCentreDtlXML	XML,
	@pRollingCentreRatioXML XML,
	@pBatchGuid				varchar(30),
	@pSystage				int,
	@pStatus				char(1),
	@pAgentCodeIn			varchar(14),
	@pChipCode				varchar(10),
	@pCurrCode				varchar(3),
	@pRateType				char(1),
	@pIsSkipNation			char(1),
	@pSettleCurrCode		varchar(3),
	@pCompNo				INT,
    @pMainCompNo			INT,
	@pUpdBy					BIGINT,
	@pUpdDt					DATETIME2(7),
    @pNonceToken			VARCHAR(64), 
	@pRefNo					VARCHAR(30),
	@pPlayType				VARCHAR(15),
	@pFxRate				NUMERIC(12,6),
	@pRemark				NVARCHAR(200) = null,
	@pCustomerRid			BIGINT=0,
	@pDepositor				NVARCHAR(50)='',
	@pIDNo					VARCHAR(50)='',
	@pIsOneToOneProgram		CHAR(1)='N',
	@pIsHiddenPlay			CHAR(1)='N',
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eRollingCentre', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
        @sDtlDocHandle			INT,
		@sRatioDocHandle		INT,
		@sXMLHdrStr				XML,
		@sXMLDtlStr				XML,
		@sXMLRatioStr			XML,
		@sAgentMDInfoXMLStr		XML,
		@sRefRID				bigint,
		@sAgentCodeIn			varchar(14),
		@sNow					DATETIME2 = dbo.fnUTC8Now(),
		@sBatchGuid				varchar(30),
		@sRefNo					VARCHAR(30) = @pRefNo

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

	SET @sBeginTranCount = @@trancount;

		--SELECT RowID from @sReturnRowID
		--RETURN 

	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pRollingCentreDtlXML
	EXEC sp_xml_preparedocument @sRatioDocHandle OUTPUT, @pRollingCentreRatioXML
	
	-- 
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
		#sDataSetRollingCentreDtl
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, 
		wCompNo int,
		wCageCodeIn varchar(14),
		wCurDateTime datetime2(7),
		wBatchGuid varchar(30),
		wGuid varchar(30),
		wRefRid bigint,
		wRefNo varchar(50),
		wType varchar(20),
		wTranType varchar(5),
		wCurrCode varchar(3),
		wAmount numeric(18,4),
		wTotSetAmt numeric(18,4),
		wSourceType varchar(15),
		wStatus char(1),
		wRemark nvarchar(200),
		wCurrCode_Org varchar(3),
		wFxRate numeric(12,6),
		wCompNo_Org int,
		wCageCodeIn_Org varchar(14),
		wAgentCodeIn_Org varchar(14),
		wAmount_Org numeric(18,4),
		wSettleRid bigint,
		wTotSetAmt_Org numeric(18,4),
		wRollingXML NVARCHAR(4000),
		wTransferXML NVARCHAR(4000),
		RecordStage VARCHAR(1)
	)

	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
		#sDataSetRollingCentreRatio
	FROM OPENXML (@sRatioDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,
		wBatchGuid varchar(30),
		wRollTypeCode varchar(5),
		wRollKey numeric(18,4),
		wRatio numeric(18,4),
		wRollKeyReal NUMERIC(18,4),
		RecordStage VARCHAR(1)
	)

	IF ISNULL(@pBatchGuid,'') = '' BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = N'未有BatchGuid'
		RETURN;
	END

	IF ISNULL(@pAgentCodeIn,'') = '' BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = N'未有戶口'
		RETURN;
	END

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--=====================Rolling Centre Header=============================================================
		--Update RollingCerntre when header created
		IF (SELECT COUNT(1) FROM dbo.eRollingCentre erc WHERE erc.wBatchGuid = @pBatchGuid) > 0
		BEGIN
			SELECT @sXMLHdrStr = (
				SELECT erc.RowID AS RowID, erc.wBatchGuid AS wBatchGuid, ISNULL(@pSystage,erc.wSystage) AS wSystage, ISNULL(@pStatus,erc.wStatus) AS wStatus, erc.wAgentCodeIn AS wAgentCodeIn,
					ISNULL(@pChipCode,erc.wChipCode) AS wChipCode, ISNULL(@pCurrCode,erc.wCurrCode) AS wCurrCode,ISNULL( @pRateType,erc.wRateType) AS wRateType, 
					ISNULL(@pIsSkipNation,erc.wIsSkipNation) AS wIsSkipNation, ISNULL(@pSettleCurrCode,erc.wSettleCurrCode) AS wSettleCurrCode, '' AS wRefNo, 
					
					--Special Handle
					--如果POKER 轉左做A 數唔可以轉返轉頭
					CASE WHEN erc.wPlayType = 'A' THEN erc.wPlayType ELSE ISNULL(@pPlayType,erc.wPlayType) END  AS wPlayType, 
					ISNULL(@pCompNo, 0) AS wCompNo,
					@pUpdBy AS wUpdBy, @pUpdDt AS wUpdDt, ISNULL(@pFxRate,erc.wFxRate) AS wFxRate, ISNULL(@pRemark, erc.wRemark) AS wRemark,
					CASE WHEN ISNULL(@pCustomerRid,0)=0 THEN  erc.wCustomerRid ELSE @pCustomerRid END  as	wCustomerRid,	
					CASE WHEN ISNULL(@pDepositor,'')='' THEN erc.wDepositor ELSE @pDepositor END  AS wDepositor,	
					CASE WHEN ISNULL(@pIDNo,'')='' THEN erc.wIDNo ELSE @pIDNo END   as	wIDNo,
					CASE WHEN ISNULL(@pIsOneToOneProgram,'N') = 'N' THEN erc.wIsOneToOneProgram ELSE @pIsOneToOneProgram END AS wIsOneToOneProgram,
					CASE WHEN ISNULL(@pIsHiddenPlay,'N') = 'N' THEN erc.wIsHiddenPlay ELSE @pIsHiddenPlay END AS wIsHiddenPlay
				FROM dbo.eRollingCentre erc WHERE @pBatchGuid = erc.wBatchGuid
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)

			EXEC [spa].[SetRollingCentre] @sXMLHdrStr, 'U', @pMainCompNo,@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRefRID OUTPUT
			
			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR (@pErrMsg, 16, 1);
			END	
		END
		ELSE BEGIN
			SELECT @sXMLHdrStr = (
				SELECT 0 AS RowID, @pBatchGuid AS wBatchGuid, ISNULL(@pSystage,0) AS wSystage, 'O' AS wStatus, @pAgentCodeIn AS wAgentCodeIn,
					ISNULL(@pChipCode,'') AS wChipCode, ISNULL(@pCurrCode,'') AS wCurrCode,ISNULL( @pRateType,'') AS wRateType, 
					ISNULL(@pIsSkipNation,'') AS wIsSkipNation, ISNULL(@pSettleCurrCode,'') AS wSettleCurrCode, @sRefNo AS wRefNo, ISNULL(@pPlayType,'') AS wPlayType, ISNULL(@pCompNo, 0) AS wCompNo, 
					@pUpdBy AS wUpdBy, @pUpdDt AS wUpdDt, ISNULL(@pFxRate,1) AS wFxRate, ISNULL(@pRemark, '') AS wRemark,
					ISNULL(@pCustomerRid, 0) as	wCustomerRid,	ISNULL(@pDepositor,'') as	wDepositor,	
					ISNULL(@pIDNo, '') as	wIDNo,
					ISNULL(@pIsOneToOneProgram,'N') AS wIsOneToOneProgram,
					ISNULL(@pIsHiddenPlay,'N') AS wIsHiddenPlay
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)

			EXEC [spa].[SetRollingCentre] @sXMLHdrStr, 'I', @pMainCompNo,@pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRefRID OUTPUT

			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR (@pErrMsg, 16, 1);
			END	
			--SELECT @pErrMsg
		END


		--=====================Rolling Centre Detail=============================================================
		SELECT @sXMLDtlStr = (
			SELECT RowID AS RowID,
				wCompNo AS wCompNo,
				wCageCodeIn AS wCageCodeIn,
				wCurDateTime AS wCurDateTime,
				wBatchGuid AS wBatchGuid,
				wGuid AS wGuid,
				wRefRid AS wRefRid,
				wRefNo AS wRefNo,
				wType AS wType,
				wTranType AS wTranType,
				wCurrCode AS wCurrCode,
				wAmount AS wAmount,
				wTotSetAmt AS wTotSetAmt,
				wSourceType AS wSourceType,
				wStatus AS wStatus,
				wRemark AS wRemark,
				wCurrCode_Org AS wCurrCode_Org,
				wFxRate AS wFxRate,
				wCompNo_Org AS wCompNo_Org,
				wCageCodeIn_Org AS wCageCodeIn_Org,
				wAgentCodeIn_Org AS wAgentCodeIn_Org,
				wAmount_Org AS wAmount_Org,
				wSettleRid AS wSettleRid,
				wTotSetAmt_Org AS wTotSetAmt_Org,
				wRollingXML AS wRollingXML,
				wTransferXML AS wTransferXML,
				RecordStage AS RecordStage
			FROM #sDataSetRollingCentreDtl s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC [spa].[SetRollingCentreDtl] @sXMLDtlStr, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'

		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END	

		--=====================Rolling Centre Ratio=============================================================
		SELECT @sXMLRatioStr = (
			SELECT RowID AS RowID,
				wBatchGuid AS wBatchGuid,
				wRollTypeCode AS wRollTypeCode,
				wRollKey AS wRollKey,
				wRatio AS wRatio,
				wRollKeyReal AS wRollKeyReal,
				RecordStage AS RecordStage
			FROM #sDataSetRollingCentreRatio s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
		
		EXEC [spa].[SetRollingCentreRatio] @sXMLRatioStr, @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,'N'

		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END	

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END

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

	EXEC sp_xml_removedocument @sDtlDocHandle
	EXEC sp_xml_removedocument @sRatioDocHandle
END








GO
