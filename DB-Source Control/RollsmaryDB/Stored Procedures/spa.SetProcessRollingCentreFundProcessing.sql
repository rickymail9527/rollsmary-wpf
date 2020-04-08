SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRollingCentreFundProcessing]
/*
	版面: 客人轉碼確認, 
*/
(
	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pRollingXML			XML,
	@pTransferXML			XML,
	@pRollingChipIXML		XML,
	@pTipsXML				XML,
	@pTransferResultXML		XML OUTPUT,
	@pRCExchangeResultXML	XML OUTPUT,
	@pNonceToken			VARCHAR(64), 
	@pTryRun				CHAR(1),
	@pRtnTable				CHAR(1),
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pGUID					VARCHAR(30) OUTPUT,
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--DECLARE @ResulteRCExchange as TABLE
	--(
	--	RowID int PRIMARY KEY,
	--	wTranType varchar(2),
	--	wAgentCodeIn varchar(14),
	--	wCashChip numeric(18,9),
	--	wRemark nvarchar(1000),
	--	wAgentCode nvarchar(20),
	--	wCName nvarchar(30),
	--	wCurrCode VARCHAR(3),
	--	wGUID	VARCHAR(30)
	--);

	--SELECT * from @ResulteRCExchange
	--RETURN

	DECLARE
		@sBatchGuid					VARCHAR(30),
		@sBeginTranCount		INT = 0,
		@sDocHandle					INT,
		@sCompNo					INT,
		@sCageCodeIn				VARCHAR(14),
		@sCounter					VARCHAR(1),
		@sAgentCodeIn				VARCHAR(14),
		@sRollTranTranNo			VARCHAR(14),
		@sCurrCode					VARCHAR(3),
		@sNNChip					NUMERIC(18,4),								--泥碼
		@sRollHdr XML,
		@sRollDtl XML

	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'RCFP') ELSE @pGUID END
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pRollingXML

    SELECT
    	*
    INTO
    	#sDataSet_RollingCentreCheckOut
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wCounter				VARCHAR(2),
		wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),					--貨幣
		wChip					NUMERIC(22, 4)				--泥碼
	)

	SELECT @sBatchGuid = wBatchGuid,
		@sCompNo = wCompNo,
		@sCageCodeIn = wCageCodeIn,
		@sCounter = wCounter,
		@sAgentCodeIn = wAgentCodeIn,
		@sRollTranTranNo = wRollTranNo,
		@sCurrCode = wCurrCode,
		@sNNChip = wChip
	FROM #sDataSet_RollingCentreCheckOut

	DECLARE @TransferCentreResult_Rolling AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(20)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action
		,wCName					NVARCHAR(30)
		,wCardCode				VARCHAR(20)
		,wRolling				NUMERIC(18,4)
		,wKey					CHAR(1)
	)		

	IF (@pTryRun = 'Y')
	BEGIN 
		IF @sNNChip <> 0 BEGIN
					
			--For Display
			BEGIN

			INSERT INTO @TransferCentreResult_Rolling
					( TranID ,
						DtlID ,
						wTranSeq ,
						wTranSubSeq ,
						wTransferTranType ,
						wTranType ,
						wTransferType ,
						wType ,
						wStoreType ,
						wRefNo ,
						RowID ,
						wTranAgentCodeIn ,
						wTranAgentCode ,
						wTranAgentCode_Display ,
						wRelateAgentCodeIn ,
						wRelateAgentCode ,
						wCompNo ,
						wCompCName ,
						wLocationGrp ,
						wCageCodeIn ,
						wCageCName ,
						wCounter ,
						wCurrCode ,
						wCurDateTime ,
						wRemark ,
						wSysRemark ,
						wIsInternalTran ,
						wAmount ,
						wAmountHKD ,
						wFxRate ,
						wFxRateToHKD ,
						wPenalty ,
						wPenaltyHKD ,
						wAction ,
						wCustomerRID ,
						wCustomer ,
						wPrtPage,
						wCName ,
						wCardCode ,
						wRolling ,
						wKey 
					)
			SELECT    0 , -- TranID - int
						0 , -- DtlID - int
						0 , -- wTranSeq - int
						0 , -- wTranSubSeq - int
						'ROLLING' , -- wTransferTranType - varchar(6)
						'' , -- wTranType - varchar(6)
						'' , -- wTransferType - varchar(20)
						'' , -- wType - varchar(10)
						'' , -- wStoreType - varchar(10)
						'' , -- wRefNo - varchar(20)
						0 , -- RowID - bigint
						@sAgentCodeIn , -- wTranAgentCodeIn - varchar(14)
						ma.wAgentCode , -- wTranAgentCode - nvarchar(20)
						ma.wAgentCode_Display , -- wTranAgentCode_Display - nvarchar(30)
						'' , -- wRelateAgentCodeIn - varchar(14)
						N'' , -- wRelateAgentCode - nvarchar(20)
						@sCompNo , -- wCompNo - int
						mc.wCName , -- wCompCName - nvarchar(20)
						'' , -- wLocationGrp - varchar(15)
						@sCageCodeIn , -- wCageCodeIn - varchar(14)
						mcg.wCName , -- wCageCName - nvarchar(30)
						@sCounter , -- wCounter - varchar(2)
						@sCurrCode , -- wCurrCode - varchar(3)
						SYSDATETIME() , -- wCurDateTime - datetime2
						'',  -- wRemark - nvarchar(1500)
						N'' , -- wSysRemark - nvarchar(1500)
						'N' , -- wIsInternalTran - char(1)
						@sNNChip * -1 , -- wAmount - numeric
						NULL , -- wAmountHKD - numeric
						NULL , -- wFxRate - numeric
						NULL , -- wFxRateToHKD - numeric
						NULL , -- wPenalty - numeric
						NULL , -- wPenaltyHKD - numeric
						'' , -- wAction - char(1)
						0 , -- wCustomerRID - bigint
						N'' , -- wCustomer - nvarchar(50)
						0,  -- wPrtPage - int
						ma.wCName , -- wCName - NVARCHAR(30)
						ert.wCardCode , -- wCardCode - VARCHAR(20)
						@sNNChip * -1 , -- wRolling - NUMERIC(18,4)							  
						'N' -- wKey - CHAR(1)
			FROM #sDataSet_RollingCentreCheckOut rcci
			INNER JOIN dbo.mAgent ma (NOLOCK) ON rcci.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN dbo.mCompany mc (NOLOCK) ON mc.wCompNo = rcci.wCompNo
			INNER JOIN dbo.mCage mcg (NOLOCK) ON mcg.wCageCodeIn = rcci.wCageCodeIn
			INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = rcci.wRollTranNo

			END 
											

		END
	END
	ELSE
	BEGIN
		--退碼
		IF @sNNChip <> 0
		BEGIN
			;WITH cteLastRollTranDtl AS (
				SELECT TOP 1 ertd.RowID, ertd.wTranNo, ertd.wYear, ertd.wMonth, ertd.wIsMthInterestRoll, ertd.wFxRateChip, ertd.wIsLocalCapital
				FROM dbo.eRollTranDtl ertd (NOLOCK) 
				WHERE ertd.wTranNo = @sRollTranTranNo
				ORDER BY ertd.wRollDateTime DESC
			)
			INSERT INTO #tmpSetRollTranHdr
			(
				wTmpRowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wDate, wShift, wRollDateTime, wChipCode, wCurrCode,
				wStatus, wCustType, wPlayType, wSettleCurrCode, wUpdBy, wUpdDt, wGuid, wIsMthInterestRoll, wIsLocalCapital,
				wIsSkipNation, wPeriodCodeIn, wYear, wMonth, wFxRate, wFxRateChip, wIsRealCash,wRealCashAmt,wCashAmt, 
				wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOUAmt,wSetType
			)
			SELECT 1, sdi.wAgentCodeIn, sdi.wCompNo, sdi.wCageCodeIn, sdi.wCounter, ert.wDate, ert.wShift, NULL, ert.wChipCode, sdi.wCurrCode,
				ert.wStatus, ert.wCustType, ert.wPlayType, ert.wSettleCurrCode, sdi.wUpdBy, NULL, @pGUID, clrtd.wIsMthInterestRoll, clrtd.wIsLocalCapital,
				erc.wIsSkipNation, ert.wPeriodCodeIn, clrtd.wYear,clrtd.wMonth,ert.wFxRate, clrtd.wFxRateChip, 'N',0 AS wRealCashAmt, 0 AS wCashAmt,
				0 AS wCapitalAmt, 0 AS wIOUAmt, 0 AS wCIOUAmt, 0 AS wMIOUAmt, 'NORM'
			FROM #sDataSet_RollingCentreCheckOut sdi 
			INNER JOIN dbo.eRollingCentre erc (NOLOCK) ON erc.wBatchGuid = sdi.wBatchGuid
			INNER JOIN dbo.eRollTran ert (NOLOCK) ON sdi.wRollTranNo = ert.wTranNo
			INNER JOIN cteLastRollTranDtl clrtd (NOLOCK) ON clrtd.wTranNo = sdi.wRollTranNo
					
			INSERT INTO #tmpSetRollTranBody
			(
				wTmpHdrRowID,wAgentCodeIn,wTranRowID,wTranNo,wCardCode,wCashAmt,wCapitalAmt,wIOUAmt,wCIOUAmt,wMIOUAmt,
				wSettleInstantTranNo,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wIOURefNo,wShowType,wTelbSessionID,wRemark,
				wUpdBy,wUpdDt,wGuid,wRolling,--wChipType,
				wRecordStage
			)
			SELECT 1, sdi.wAgentCodeIn, ert.RowID, ert.wTranNo,ert.wCardCode, 0 as wCashAmt,0 as wCapitalAmt,0 as wIOUAmt,0 as wCIOUAmt,0 as wMIOUAmt,
				'' AS wSettleInstantTranNo, '' AS wRefNoOperate, '' AS wRefNoForeign, '' AS wRefNoBPlay, '' AS wIOURefNo, ert.wShowType, '' AS wTelbSessionID, '' AS wRemark,
				sdi.wUpdBy, NULL, @pGUID, (@sNNChip * -1) AS wRolling, 'I'
			FROM #sDataSet_RollingCentreCheckOut sdi 
			INNER JOIN dbo.eRollingCentre erc (NOLOCK) ON erc.wBatchGuid = sdi.wBatchGuid
			INNER JOIN dbo.eRollTran ert (NOLOCK) ON sdi.wRollTranNo = ert.wTranNo
					
			SET @sRollHdr = 
							(SELECT * FROM #tmpSetRollTranHdr srth
							FOR XML RAW('Record'), ROOT('DataSet'))
					
			SET @sRollDtl = 
							(SELECT 
							* FROM #tmpSetRollTranBody srtb
							FOR XML RAW('Record'), ROOT('DataSet'))
			--=================================================
		END
	END

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF (@pTryRun <> 'Y')
		BEGIN
			EXEC [spa].[SetRollingV2]
				@pMainCompNo			= @pMainCompNo,
				@pAgentCodeIn			= @sAgentCodeIn,
				@pBatchGuid				= @sBatchGuid,
				@pRollTranXml			= @sRollHdr,
				@pRollTranDtlXml		= @sRollDtl,
				@pPitTranXml			= null,
				@pOpListXML				= NULL,
				@pErrCode				= @pErrCode OUTPUT,
				@pErrMsg				= @pErrMsg OUTPUT
		END
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END 

		IF @pRollingChipIXML IS NOT NULL
			EXEC [spa].[SetRollingCentreChipI] @pMainCompNo, @pMainCageCodeIn, @pMainCounter, @pRollingChipIXML, @pNonceToken, @pTryRun, @pGUID OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT

		IF @pRollingXML IS NOT NULL OR @pTransferXML IS NOT NULL 
			EXEC [spa].[SetRollingCentreExchange] @pMainCompNo, @pMainCageCodeIn, @pMainCounter, @pRollingXML, @pTransferXML, @pTransferResultXML OUTPUT, @pRCExchangeResultXML OUTPUT, @pNonceToken, @pTryRun, @pRtnTable, @pGUID OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT

		IF @pTipsXML IS NOT NULL
			EXEC [spa].[SetRollingCentreInOut] @pTipsXML, @pMainCompNo, @pTestMode, @pNonceToken, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT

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
END
GO
