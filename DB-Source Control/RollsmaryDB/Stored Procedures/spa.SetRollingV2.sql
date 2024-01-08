SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetRollingV2]
	/*版面:轉碼管理,轉碼管理,即出*/
	/*
		Remark: #1 - 2017-07-20 - 現時Agent做任何轉碼時都會Gen佣金設定 (新SP: [spa].[SetSettleItemSetGenerate])
				#2 - 2018-06-04 - spa.SetSettleItemSetGenerate 搬入去eQueProcs

		--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
(
	@pMainCompNo			INT,
	@pAgentCodeIn			varchar(14),
	@pBatchGuid             varchar(30),
	@pRollTranXml			XML OUTPUT,
	@pRollTranDtlXml		XML OUTPUT,
	@pPitTranXml			XML,
	@pOpListXML				XML,
	@pErrCode				int OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
	AS
	BEGIN
	SET NOCOUNT ON;
		/*
		DECLARE for XML
		#sDataSet_SetRollTranHdr 
		#sDataSet_SetRollTranBody

		DECLARE TMP TABLE FOR INSERTng
		#tmpRollTran
		#tmpRollTranDtl
		#tmpRollTranDtlRatio

		#tmpRollTranDtlBPlay
		#tmpRollTranDtlForeign
		#tmpRollTranDtlOperate
		
		#tmpRollingCentreRatio



		*/
		DECLARE @sBeginTranCount	INT = 0,
		 @sDocHdrHandle				INT,
		 @sDocBodyHandle			INT,
		 @sDocPitHandle				INT,
		 @sDocOpListHandle			INT

		SET @sBeginTranCount = @@trancount;

		DECLARE @sSetType varchar(5)
		, @sPokerChipAmt NUMERIC(18,4)
		, @sIsPokerRoll CHAR(1)
		, @sPokerCashChipAmt NUMERIC(18,4)

		--本次本金來源_REAL (類型)
		DECLARE @sTotalRealSource_C NUMERIC(22,4),
				@sTotalRealSource_S NUMERIC(22,4),
				@sTotalRealSource_I NUMERIC(22,4),
				@sTotalRealSource_CI NUMERIC(22,4),
				@sTotalRealSource_MI NUMERIC(22,4)

		--本次本金來源 (類型)
		DECLARE @sTotalSource_C NUMERIC(22,4),
				@sTotalSource_S NUMERIC(22,4),
				@sTotalSource_I NUMERIC(22,4),
				@sTotalSource_CI NUMERIC(22,4),
				@sTotalSource_MI NUMERIC(22,4),
				@sTotalSource_NNChip NUMERIC(22,4)

		--本次Rolling的本金(類型)
		DECLARE @sRollingSource_C NUMERIC(22,4),
				@sRollingSource_S NUMERIC(22,4),
				@sRollingSource_I NUMERIC(22,4),
				@sRollingSource_CI NUMERIC(22,4),
				@sRollingSource_MI NUMERIC(22,4)

		--本次Rolling的本金比例(類型)
		DECLARE @sRollingSourceRatio_C NUMERIC(18,4),
				@sRollingSourceRatio_S NUMERIC(18,4),
				@sRollingSourceRatio_I NUMERIC(18,4),
				@sRollingSourceRatio_CI NUMERIC(18,4),
				@sRollingSourceRatio_MI NUMERIC(18,4)

		--新增及已有的本金加總(類型)
		DECLARE @sTotalRollKey_C numeric(22,4),
				@sTotalRollKey_S numeric(22,4),
				@sTotalRollKey_I numeric(22,4),
				@sTotalRollKey_CI numeric(22,4),
				@sTotalRollKey_MI numeric(22,4)

		DECLARE @sTotalRollKeyReal_C numeric(22,4),
				@sTotalRollKeyReal_S numeric(22,4),
				@sTotalRollKeyReal_I numeric(22,4),
				@sTotalRollKeyReal_CI numeric(22,4),
				@sTotalRollKeyReal_MI numeric(22,4)

		--新增及已有的本金加總比例(類型)
		DECLARE @sTotalRollRatio_C numeric(18,4),
				@sTotalRollRatio_S numeric(18,4),
				@sTotalRollRatio_I numeric(18,4),
				@sTotalRollRatio_CI numeric(18,4),
				@sTotalRollRatio_MI numeric(18,4)

		DECLARE @sRollCentreDtlXML XML
		DECLARE @sRollCentreRatioXML XML

	
		--DECLARE @dbml AS TABLE(
		--	RowID bigint
		--)
		--SELECT * FROM  @dbml
		--RETURN 
	

		EXEC sp_xml_preparedocument @sDocHdrHandle OUTPUT, @pRollTranXml;
		EXEC sp_xml_preparedocument @sDocBodyHandle OUTPUT, @pRollTranDtlXml;
		EXEC sp_xml_preparedocument @sDocPitHandle OUTPUT, @pPitTranXml;
		EXEC sp_xml_preparedocument @sDocOpListHandle OUTPUT, @pOpListXML;

		CREATE TABLE #sDataSet_SetRollTranHdr(
			wTmpRowID bigint,
		    wAgentCodeIn varchar(14),
			wCompNo int,
			wCageCodeIn varchar(14),
			wCounter varchar(2),
			wDate date,
			wShift char(1),
			wRollDateTime datetime2(7),
			wChipCode varchar(10),
			wCurrCode varchar(3),
			wStatus char(1),
			wCustType char(1),
			wPlayType varchar(10),
			wSettleCurrCode varchar(3),
		    wUpdBy bigint,
		    wUpdDt datetime2(7),
			wGuid varchar(30),
			wIsMthInterestRoll char(1),
			wIsLocalCapital char(1),
			wIsSkipNation CHAR(1),
			wPeriodCodeIn varchar(14),
			wYear varchar(4),
			wMonth varchar(2),
			wFxRate NUMERIC(12,6),
			wFxRateChip NUMERIC(12, 6),
			wIsRealCash varchar(1),
			wRealCashAmt NUMERIC(18,4),
			wRealChipAmt NUMERIC(18,4),
			wNNChipAmt NUMERIC(18,4),
			wPokerChipAmt NUMERIC(18,4),
			wPokerCashChipAmt NUMERIC(18,4),
			wIsPokerRoll CHAR(1),
			wCashAmt NUMERIC(22,4), 
			wCapitalAmt NUMERIC(22,4), 
			wIOUAmt NUMERIC(22,4), 
			wCIOUAmt NUMERIC(22,4), 
			wMIOUAmt NUMERIC(22,4),
			wSetType varchar(5),
			wRateType varchar(14),
			wRemark NVARCHAR(200),
			wIDNo VARCHAR(50),
			wCustomerRid BIGINT ,
			wDepositor NVARCHAR(50),
			wIsHiddenPlay CHAR(1)
	    )

		INSERT INTO #sDataSet_SetRollTranHdr(
			wTmpRowID,
		    wAgentCodeIn,
			wCompNo,
			wCageCodeIn,
			wCounter,
			wDate,
			wShift,
			wRollDateTime,
			wChipCode,
			wCurrCode,
			wStatus,
			wCustType,
			wPlayType ,
			wSettleCurrCode,
		    wUpdBy,
		    wUpdDt,
			wGuid,
			wIsMthInterestRoll,
			wIsLocalCapital,
			wIsSkipNation,
			wPeriodCodeIn,
			wYear,
			wMonth,
			wFxRate,
			wFxRateChip,
			wIsRealCash,
			wRealCashAmt,
			wRealChipAmt,
			wNNChipAmt,
			wPokerChipAmt,
			wPokerCashChipAmt,
			wIsPokerRoll,
			wCashAmt, 
			wCapitalAmt, 
			wIOUAmt, 
			wCIOUAmt, 
			wMIOUAmt,
			wSetType,
			wRateType,
			wRemark,
			wIDNo ,
			wCustomerRid  ,
			wDepositor ,
			wIsHiddenPlay
		)
		SELECT
	        wTmpRowID,
		    wAgentCodeIn,
			wCompNo,
			wCageCodeIn,
			wCounter,
			wDate,
			wShift,
			wRollDateTime,
			wChipCode,
			wCurrCode,
			wStatus,
			wCustType,
			wPlayType ,
			wSettleCurrCode,
		    wUpdBy,
		    wUpdDt,
			wGuid,
			wIsMthInterestRoll,
			wIsLocalCapital,
			wIsSkipNation,
			wPeriodCodeIn,
			wYear,
			wMonth,
			wFxRate,
			wFxRateChip,
			wIsRealCash,
			wRealCashAmt,
			wRealChipAmt,
			wNNChipAmt,
			wPokerChipAmt,
			wPokerCashChipAmt,
			wIsPokerRoll,
			wCashAmt, 
			wCapitalAmt, 
			wIOUAmt, 
			wCIOUAmt, 
			wMIOUAmt,
			wSetType,
			wRateType,
			wRemark,
			wIDNo ,
			wCustomerRid,
			wDepositor ,
			wIsHiddenPlay
	    FROM OPENXML (@sDocHdrHandle, 'DataSet/Record', 1)
		WITH (
			wTmpRowID bigint,
		    wAgentCodeIn varchar(14),
			wCompNo int,
			wCageCodeIn varchar(14),
			wCounter varchar(2),
			wDate date,
			wShift char(1),
			wRollDateTime datetime2(7),
			wChipCode varchar(10),
			wCurrCode varchar(3),
			wStatus char(1),
			wCustType char(1),
			wPlayType varchar(10),
			wSettleCurrCode varchar(3),
		    wUpdBy bigint,
		    wUpdDt datetime2(7),
			wGuid varchar(30),
			wIsMthInterestRoll char(1),
			wIsLocalCapital char(1),
			wIsSkipNation CHAR(1),
			wPeriodCodeIn varchar(14),
			wYear varchar(4),
			wMonth varchar(2),
			wFxRate NUMERIC(12,6),
			wFxRateChip NUMERIC(12, 6),
			wIsRealCash varchar(1),
			wRealCashAmt NUMERIC(18,4),
			wRealChipAmt NUMERIC(18,4),
			wNNChipAmt NUMERIC(18,4),
			wPokerChipAmt NUMERIC(18,4),
			wPokerCashChipAmt NUMERIC(18,4),
			wIsPokerRoll CHAR(1),
			wCashAmt NUMERIC(22,4), 
			wCapitalAmt NUMERIC(22,4), 
			wIOUAmt NUMERIC(22,4), 
			wCIOUAmt NUMERIC(22,4), 
			wMIOUAmt NUMERIC(22,4),
			wSetType varchar(5),
			wRateType varchar(14),
			wRemark NVARCHAR(200),
			wIDNo VARCHAR(50),
			wCustomerRid  BIGINT,
			wDepositor NVARCHAR(50),
			wIsHiddenPlay CHAR(1)
	    );

		CREATE TABLE #sDataSet_SetRollTranBody(
			wRowNum INT,
			wTmpHdrRowID bigint,
			wAgentCodeIn varchar(14),
			wTranRowID bigint,
			wTranNo varchar(14),
			wCardCode nvarchar(5),
			wCashAmt NUMERIC(22,4), 
			wCapitalAmt NUMERIC(22,4), 
			wIOUAmt NUMERIC(22,4), 
			wCIOUAmt NUMERIC(22,4), 
			wMIOUAmt NUMERIC(22,4),
			wSettleInstantTranNo varchar(20),
			wRefNoOperate varchar(200),
			wRefNoForeign varchar(200),
			wRefNoBPlay varchar(200),
			wIOURefNo varchar(50),
			wShowType varchar(3),
			wTelbSessionID bigint,
			wRemark nvarchar(100),
			wUpdBy bigint,
		    wUpdDt datetime2(7),
			wGuid varchar(30),
			wRolling NUMERIC(22, 4),
			wTotalRolling NUMERIC(22, 4),
			wTotalRollingKey NUMERIC(22, 4),
			wIsOperateTran char(1),
			wRollSource VARCHAR(15),
			wPassShowTypeCheck CHAR(1),
			wChipType varchar(3),
			wProgramCentreRID BIGINT,
			wRecordStage char(1)
	    )

		INSERT INTO #sDataSet_SetRollTranBody
		(
		    wRowNum,
		    wTmpHdrRowID,
		    wAgentCodeIn,
		    wTranRowID,
		    wTranNo,
			wCardCode,
		    wCashAmt,
		    wCapitalAmt,
		    wIOUAmt,
		    wCIOUAmt,
		    wMIOUAmt,
		    wSettleInstantTranNo,
		    wRefNoOperate,
		    wRefNoForeign,
		    wRefNoBPlay,
		    wIOURefNo,
		    wShowType,
		    wTelbSessionID,
		    wRemark,
		    wUpdBy,
		    wUpdDt,
		    wGuid,
		    wRolling,
		    wTotalRolling,
		    wTotalRollingKey,
		    wIsOperateTran,
		    wRollSource,
		    wPassShowTypeCheck,
		    wChipType,
			wProgramCentreRID,
		    wRecordStage
		)
		(SELECT
	    	ROW_NUMBER() OVER(ORDER BY wCardCode) AS wRowNum, 
	        wTmpHdrRowID,
		    wAgentCodeIn,
		    wTranRowID,
		    wTranNo,
			wCardCode,
		    wCashAmt,
		    wCapitalAmt,
		    wIOUAmt,
		    wCIOUAmt,
		    wMIOUAmt,
		    wSettleInstantTranNo,
		    wRefNoOperate,
		    wRefNoForeign,
		    wRefNoBPlay,
		    wIOURefNo,
		    wShowType,
		    wTelbSessionID,
		    wRemark,
		    wUpdBy,
		    wUpdDt,
		    wGuid,
		    wRolling,
		    wTotalRolling,
		    wTotalRollingKey,
		    wIsOperateTran,
		    wRollSource,
		    wPassShowTypeCheck,
		    wChipType,
			wProgramCentreRID,
		    wRecordStage
	    FROM OPENXML (@sDocBodyHandle, 'DataSet/Record', 1)
		WITH (
			wTmpHdrRowID bigint,
			wAgentCodeIn varchar(14),
			wTranRowID bigint,
			wTranNo varchar(14),
			wCardCode nvarchar(5),
			wCashAmt NUMERIC(22,4), 
			wCapitalAmt NUMERIC(22,4), 
			wIOUAmt NUMERIC(22,4), 
			wCIOUAmt NUMERIC(22,4), 
			wMIOUAmt NUMERIC(22,4),
			wSettleInstantTranNo varchar(20),
			wRefNoOperate varchar(200),
			wRefNoForeign varchar(200),
			wRefNoBPlay varchar(200),
			wIOURefNo varchar(50),
			wShowType varchar(3),
			wTelbSessionID bigint,
			wRemark nvarchar(100),
			wUpdBy bigint,
		    wUpdDt datetime2(7),
			wGuid varchar(30),
			wRolling NUMERIC(22, 4),
			wTotalRolling NUMERIC(22, 4),
			wTotalRollingKey NUMERIC(22, 4),
			wIsOperateTran char(1),
			wRollSource VARCHAR(15),
			wPassShowTypeCheck CHAR(1),
			wChipType varchar(3),
			wProgramCentreRID BIGINT,
			wRecordStage char(1))
	    );

		IF (SELECT count(1) FROM #sDataSet_SetRollTranBody scrc) < 1 BEGIN
			SET @pErrCode = 9
			SET @pErrMsg = N'轉碼失敗'
			--RAISERROR (@pErrMsg, 11, 1)
			RETURN
		END

		CREATE TABLE #sDataSet_SetPitTran(
			RowID BIGINT ,
			PitTranRequestRID BIGINT
		)

		INSERT INTO #sDataSet_SetPitTran
		(
		    RowID,
		    PitTranRequestRID
		)
		(SELECT
	        RowID,
		    PitTranRequestRID
	    FROM OPENXML (@sDocPitHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			PitTranRequestRID bigint)
	    );

		CREATE TABLE #DataSet_SetOp(
			RowID bigint,
			wRefNo VARCHAR(20)
		)

		INSERT INTO #DataSet_SetOp
		(
		    RowID,
		    wRefNo
		)
		(SELECT
	        rowID,
		    wRefNo
	    FROM OPENXML (@sDocOpListHandle, 'DataSet/Record', 1)
		WITH (
			rowID bigint,
			wRefNo VARCHAR(20))
	    );		
		
		--Check Rolling wGuid
		--Check Zero Rolling
		--Check RollCombo
		--Check Operate
		--Check Foreign
		--Check BPlay
		--Check card code
		--Set RollDateTime, Date, Shift, YearMth 修正Client 端 Date, Shift, Period 不正確問題
		-- Insert into TmpRollTran
		-- Insert TmpRollTranDetail
		-- Insert TmpRollTranDtlRatio
		-- Insert TmpRollTranRefTable
		-- Update Tmp Data
		-- Cal Tran Rolling & Key
		-- Cal Rolling Bal

		--=========Declare TempTable =========================================
		DECLARE @sNewRowID int, @sRecordStage char(1)

		SELECT
		    @sNewRowID as wNewRowID, RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn,
		    wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,
		    wAgentStaffName,wSettleInstantTranNo,wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,wPotentialFollowUpBy,
		    wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
		    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode,wProgramCentreRID,wIsCheckOutSettle,wIsHiddenPlay
		INTO #tmpRollTran
		FROM dbo.eRollTran ert (NOLOCK) WHERE 1 <> 1

		SELECT 
		    @sNewRowID as wTranNewRowID,@sNewRowID as wNewRowID, RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,wShift,wPeriodCodeIn,wRollDateTime,wCashType,wRolling,wDailyBal,
			wMthBal,wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,wIOURefNo,wSettleInstantTranNo,wYear,wMonth,
			wAgentCodeIn,wCageDailyBal,wCageMthBal,wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital,wAuthBy,wFxRateChip,
			wRollingHKD,wTelbSessionID,wRollSource,wGuid,wArchive,wSettleCurrCode,CAST(0 AS NUMERIC(18,4)) AS  wCashAmt, 
			CAST(0 AS NUMERIC(22,4)) as wCapitalAmt, CAST(0 AS NUMERIC(22,4)) as wIOUAmt, CAST(0 AS NUMERIC(22,4)) as wCIOUAmt, CAST(0 AS NUMERIC(22,4)) as wMIOUAmt, CAST('' AS VARCHAR(5)) AS wRollTypeCode,
			wSection
		INTO #tmpRollTranDtl
		FROM dbo.eRollTranDtl ertd (NOLOCK) WHERE 1 <> 1

		SELECT
		    @sNewRowID as wNewRowID,
			RowID,wReferRID,wRollTypeCode,wRollInput,wRollRatio,
		    wRatio,wUpdBy,wUpdDt,wArchive
		INTO #tmpRollTranDtlRatio
		FROM dbo.eRollTranDtlRatio ertdr (NOLOCK) WHERE 1 <> 1

		SELECT
		    --RowID - this column value is auto-generated
		    wTranNo,
		    wReferRID,
		    wBPlayTranRefNo,
		    wBPlayTranDtlRID,
		    wUpdBy,
		    wUpdDt,
		    wArchive
		INTO #tmpRollTranDtlBPlay
		FROM dbo.eRollTranDtlBPlay ertdb (NOLOCK) WHERE 1 <> 1

		SELECT
		    --RowID - this column value is auto-generated
		    wTranNo,
		    wReferRID,
		    wForeignTourNo,
		    wForeignTranRefNo,
		    wForeignTranDtlRID,
		    wUpdBy,
		    wUpdDt,
		    wArchive
		INTO #tmpRollTranDtlForeign
		FROM dbo.eRollTranDtlForeign ertdf (NOLOCK) WHERE 1 <> 1

		SELECT 
		    --RowID - this column value is auto-generated
		    wTranNo,
		    wReferRID,
		    wOperateTranRefNo,
		    wOperateTranDtlRID,
		    wUpdBy,
		    wUpdDt,
		    wArchive
		INTO #tmpRollTranDtlOperate
		FROM dbo.eRollTranDtlOperate ertdo (NOLOCK) WHERE 1 <> 1

		SELECT ercd.RowID, wCompNo, wCageCodeIn, wCurDateTime, wBatchGuid, wGuid, wRefRid, wRefNo, 
					wType, wTranType, wCurrCode, wAmount, wTotSetAmt, wSourceType, 'C' AS wStatus, wRemark, wCurrCode_Org, 
					wFxRate, wCompNo_Org, wCageCodeIn_Org, CAST(0 AS numeric(18,4)) AS wUsedAmount, wAgentCodeIn_Org,
					wAmount_Org,wSettleRid,wTotSetAmt_Org,wRollingXML,wTransferXML, 'U' AS RecordStage
		INTO #tmpSourceDtl
		FROM dbo.eRollingCentreDtl ercd (NOLOCK)
		WHERE 1 <> 1

		CREATE TABLE #tmpTotalRollRatio (
			wTranNo varchar(14),
			wTotalCash NUMERIC(22, 4),
			wTotalCapital NUMERIC(22, 4),
			wTotalIOU NUMERIC(22, 4),
			wTotalCIOU NUMERIC(22, 4),
			wTotalMIO NUMERIC(22, 4),
			wTotalAll NUMERIC(22, 4),
			wCashRatio NUMERIC(18, 4),
			wCapitalRatio NUMERIC(18, 4),
			wIOURatio NUMERIC(18, 4),
			wCIOURatio NUMERIC(18, 4),
			wMIRatio NUMERIC(18, 4)
		)

		CREATE TABLE #tmpNewRollTran(
			wTranNo varchar(14)
		)

		SELECT 
			RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt 
		INTO #tmpRollTranDtlSourceRatio 
		FROM eRollTranDtlSourceRatio (NOLOCK)
		WHERE 1 = 0
		
		--#tmpSourceDtl replaced
		--SELECT RowID,wCompNo,wCageCodeIn,wCurDateTime,wBatchGuid,wGuid,wRefRid,wRefNo,wType,
		--    wTranType,wCurrCode,wAmount,wTotSetAmt,wSourceType,wStatus,wRemark,wCurrCode_Org,wFxRate,wCompNo_Org,wCageCodeIn_Org, 'I' as RecordStage
		--INTO #tmpRollingCentreDtl
		--FROM dbo.eRollingCentreDtl ercd WHERE 1 <> 1

		SELECT RowID,wBatchGuid, wRollTypeCode,wRollKey AS wCurrRollKey, wRollKey,wRatio as wCurrRatio, wRatio,'I' as RecordStage, wRollKey AS wUsedRollKey, wRollKeyReal
		INTO #tmpRollingCentreRatio
		FROM dbo.eRollingCentreRatio ercr (NOLOCK) WHERE 1 <> 1
		
		BEGIN TRY
		--*************Set if BatchGuid then Get setType*********************
		IF (ISNULL(@pBatchGuid,'') <> '') BEGIN
			SELECT @sSetType = sdssrth.wSetType, @sPokerChipAmt = sdssrth.wPokerChipAmt,@sPokerCashChipAmt = wPokerCashChipAmt, @sIsPokerRoll = ISNULL(sdssrth.wIsPokerRoll,'N') FROM #sDataSet_SetRollTranHdr sdssrth
		END

		--====End Declare Temp Table======================================

		--======Check Rolling wGuid========================================
		IF	((SELECT TOP 1 ISNULL(wGuid,'') FROM #sDataSet_SetRollTranBody sdssrtb) <> '')
		BEGIN
			DECLARE @sGuid VARCHAR(30) , @sGuid_DateTime DATETIME2
			SELECT TOP 1 @sGuid = ISNULL(wGuid,'') FROM #sDataSet_SetRollTranBody

			
			BEGIN TRY
				SET @sGuid_DateTime = dbo.fnGetGuid_DateTime(@sGuid)
			END TRY
			BEGIN CATCH
				SET @sGuid_DateTime = dbo.fnUTC8Now()
			END CATCH

			IF (DATEDIFF(MINUTE,@sGuid_DateTime,dbo.fnUTC8Now()) > 15)
			BEGIN
				SET @pErrCode = 1
				SET @pErrMsg = (N'操作超時 ')
				RETURN
			END

		END

		--=====Check Zero Rolling============================================
		SELECT @sTotalSource_NNChip = ISNULL(SUM(ISNULL(sdh.wNNChipAmt,0)),0) FROM #sDataSet_SetRollTranHdr sdh WHERE sdh.wNNChipAmt <> 0
		IF (SELECT COUNT(1) FROM #sDataSet_SetRollTranBody sdb
		WHERE sdb.wCashAmt = 0 AND sdb.wCapitalAmt = 0 AND sdb.wIOUAmt = 0 AND sdb.wCIOUAmt = 0 AND sdb.wMIOUAmt = 0 AND sdb.wRolling = 0) > 0 AND @sTotalSource_NNChip = 0 AND @sPokerChipAmt = 0 AND ISNULL(@sPokerCashChipAmt,0) = 0
			AND @sIsPokerRoll <> 'Y'
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = (N'Zero Rolling for record is not allowed. ')
			RETURN
		END
		--=====Update ShowType==============================================
		-- Special(做手腳) for 即出 B 數

			
		--/*
		;WITH cteCheckBPlay AS ( 
			SELECT sdb.wRowNum, sdb.wAgentCodeIn, SUM(ISNULL(ebta.wRatio+ebta.wShareRatio,0)) AS wRatio
			FROM #sDataSet_SetRollTranBody sdb
			LEFT JOIN dbo.eBPlayTran (NOLOCK) ebt ON ebt.wRefNo IN (SELECT item FROM dbo.fnSplit_VARCHAR(sdb.wRefNoBPlay, ','))
			LEFT JOIN dbo.eBPlayTranAgent ebta (NOLOCK) ON ebta.wBPlayTranRID = ebt.RowID AND ebta.wAgentCodeIn = sdb.wAgentCodeIn
			WHERE ISNULL(sdb.wPassShowTypeCheck,'') = 'N' 
			GROUP BY sdb.wRowNum, sdb.wAgentCodeIn
		)
		UPDATE sdb SET
			sdb.wShowType = CASE WHEN ISNULL(sdb.wRefNoBPlay,'') <> '' THEN 
								CASE WHEN (ccb.wRatio > 0) THEN 'B' ELSE 'BX' END
							ELSE '' END
		FROM #sDataSet_SetRollTranBody sdb
		LEFT JOIN cteCheckBPlay ccb ON sdb.wRowNum = ccb.wRowNum AND sdb.wAgentCodeIn = ccb.wAgentCodeIn

		UPDATE sdb SET 
			sdb.wChipType = CASE WHEN ISNULL(sdb.wShowType,'') IN ('','BX') THEN 'A' ELSE 'B' END
		FROM #sDataSet_SetRollTranBody sdb
		--******************Check RollCombo**************************
		SELECT sdh.wAgentCodeIn,sdh.wCompNo,sdh.wChipCode,sdh.wCurrCode,sdh.wPlayType,sdb.wShowType,count(vmrc.wPlayType) AS wComboCount
		INTO #sCheckRollCombo
		FROM #sDataSet_SetRollTranHdr sdh 
		INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
		INNER JOIN dbo.mCompany mc (NOLOCK) ON sdh.wCompNo = mc.wCompNo
		LEFT JOIN dbo.vwManilaRollCombo vmrc (NOLOCK) ON 
			sdh.wChipCode = vmrc.wChipCode AND vmrc.wCurrCode = sdh.wCurrCode 
			AND vmrc.wPlayType = ISNULL(sdh.wPlayType,'') AND vmrc.wShowType = ISNULL(sdb.wShowType,'')
			AND vmrc.wLocationGrp = mc.wLocationGrp
		GROUP BY sdh.wAgentCodeIn,sdh.wCompNo,sdh.wChipCode,sdh.wCurrCode,sdh.wPlayType,sdb.wShowType

		--SELECT * FROM #sCheckRollCombo

		IF (SELECT count(1) FROM #sCheckRollCombo scrc WHERE scrc.wComboCount = 0) > 0 BEGIN
			SET @pErrCode = 3
			SET @pErrMsg = N'轉碼組合不存在 (' + ( SELECT TOP 1 crc.wAgentCodeIn + ',' + ISNULL(crc.wPlayType,'') +','+ crc.wChipCode + ','+crc.wCurrCode + ','+ISNULL(crc.wShowType,'') + ')'
                                        FROM    #sCheckRollCombo crc
                                        WHERE   crc.wComboCount = 0)
			--RAISERROR (@pErrMsg, 11, 1)
			RETURN
		END

		--***************Check card code**********************************
		--DECLARE @sTranNo 
		IF (SELECT COUNT(1)
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wCompNo = sdh.wCompNo AND ert.wCardCode = sdb.wCardCode AND ert.wStatus = 'O' AND sdh.wAgentCodeIn = ert.wAgentCodeIn
			WHERE ISNULL(ert.wTranNo,'') <> ISNULL(sdb.wTranNo,'')
		) > 0 BEGIN
			SET @pErrCode = 4
			SET @pErrMsg = N'轉碼卡已存在 (' + ( SELECT TOP 1 ISNULL(sdb.wCardCode,'')
                                        FROM #sDataSet_SetRollTranHdr sdh
										INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
										INNER JOIN dbo.eRollTran ert ON ert.wCompNo = sdh.wCompNo AND ert.wCardCode = sdb.wCardCode AND ert.wStatus = 'O' AND sdh.wAgentCodeIn = ert.wAgentCodeIn
										WHERE ISNULL(ert.wTranNo,'') <> ISNULL(sdb.wTranNo,''))
			--RAISERROR (@pErrMsg, 11, 1)
			RETURN
		END

		--***************Check Source In Rolling Centre Sum**************************
		IF ISNULL(@pBatchGuid,'') <> '' BEGIN
			SELECT @sTotalRollKey_C = SUM(CASE WHEN ercr.wRollTypeCode = 'C' THEN ISNULL(ercr.wRollKey,0) ELSE 0 END),
					@sTotalRollKey_S = SUM(CASE WHEN ercr.wRollTypeCode = 'S' THEN ISNULL(ercr.wRollKey,0) ELSE 0 END),
					@sTotalRollKey_I = SUM(CASE WHEN ercr.wRollTypeCode = 'I' THEN ISNULL(ercr.wRollKey,0) ELSE 0 END),
					@sTotalRollKey_CI = SUM(CASE WHEN ercr.wRollTypeCode = 'CI' THEN ISNULL(ercr.wRollKey,0) ELSE 0 END),
					@sTotalRollKey_MI = SUM(CASE WHEN ercr.wRollTypeCode = 'MI' THEN ISNULL(ercr.wRollKey,0) ELSE 0 END),
					@sTotalRollRatio_C = SUM(CASE WHEN ercr.wRollTypeCode = 'C' THEN ISNULL(ercr.wRatio,0) ELSE 0 END),
					@sTotalRollRatio_S = SUM(CASE WHEN ercr.wRollTypeCode = 'S' THEN ISNULL(ercr.wRatio,0) ELSE 0 END),
					@sTotalRollRatio_I = SUM(CASE WHEN ercr.wRollTypeCode = 'I' THEN ISNULL(ercr.wRatio,0) ELSE 0 END),
					@sTotalRollRatio_CI = SUM(CASE WHEN ercr.wRollTypeCode = 'CI' THEN ISNULL(ercr.wRatio,0) ELSE 0 END),
					@sTotalRollRatio_MI = SUM(CASE WHEN ercr.wRollTypeCode = 'MI' THEN ISNULL(ercr.wRatio,0) ELSE 0 END),
					@sTotalRollKeyReal_C = SUM(CASE WHEN ercr.wRollTypeCode = 'C' THEN ISNULL(ercr.wRollKeyReal,0) ELSE 0 END),
					@sTotalRollKeyReal_S = SUM(CASE WHEN ercr.wRollTypeCode = 'S' THEN ISNULL(ercr.wRollKeyReal,0) ELSE 0 END),
					@sTotalRollKeyReal_I = SUM(CASE WHEN ercr.wRollTypeCode = 'I' THEN ISNULL(ercr.wRollKeyReal,0) ELSE 0 END),
					@sTotalRollKeyReal_CI = SUM(CASE WHEN ercr.wRollTypeCode = 'CI' THEN ISNULL(ercr.wRollKeyReal,0) ELSE 0 END),
					@sTotalRollKeyReal_MI = SUM(CASE WHEN ercr.wRollTypeCode = 'MI' THEN ISNULL(ercr.wRollKeyReal,0) ELSE 0 END)
			FROM eRollingCentreRatio ercr (NOLOCK) 
			WHERE ercr.wBatchGuid = @pBatchGuid

			--***********計算本次加彩各type的source 總值*********************
			INSERT INTO #tmpSourceDtl
			(
			    RowID,
			    wCompNo,
			    wCageCodeIn,
			    wCurDateTime,
			    wBatchGuid,
			    wGuid,
			    wRefRid,
			    wRefNo,
			    wType,
			    wTranType,
			    wCurrCode,
			    wAmount,
			    wTotSetAmt,
			    wSourceType,
			    wStatus,
			    wRemark,
			    wCurrCode_Org,
			    wFxRate,
			    wCompNo_Org,
			    wCageCodeIn_Org,
			    wUsedAmount,
			    wAgentCodeIn_Org,
			    wAmount_Org,
			    wSettleRid,
			    wTotSetAmt_Org,
				wRollingXML,
				wTransferXML,
			    RecordStage
			)
			SELECT ercd.RowID, ercd.wCompNo, ercd.wCageCodeIn, ercd.wCurDateTime, ercd.wBatchGuid,ercd.wGuid, wRefRid, ercd.wRefNo, 
				wType, ercd.wTranType, ercd.wCurrCode, ercd.wAmount, ercd.wTotSetAmt, wSourceType, 'C' AS wStatus, ercd.wRemark, wCurrCode_Org, 
				ercd.wFxRate, wCompNo_Org, wCageCodeIn_Org, CAST(0 AS numeric(18,4)) AS wUsedAmount, wAgentCodeIn_Org,
				wAmount_Org,wSettleRid,wTotSetAmt_Org,wRollingXML,wTransferXML, 'U' AS RecordStage
			FROM dbo.eRollingCentreDtl ercd (NOLOCK)
			INNER JOIN dbo.eIOUTran AS eiout ON eiout.wRefNo = ercd.wRefNo　--OP#1071 資金組合錯誤，主要因為會將已還清M單撈出，所以要將還款完的M單排除掉。
			WHERE ercd.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
			AND ercd.wStatus = 'O' AND ISNULL(ercd.wTranType,'') IN ('','CR','CIO','IO','SO','PO')
			AND ercd.wType NOT IN ('ROLLING','R_SUSPEND','R_ROLLING')
			AND (eiout.wTranType LIKE '%O%' AND eiout.wStatus <> 'C') --OP#1071 資金組合錯誤
			/*OP#1071 未修正前
			SELECT ercd.RowID, wCompNo, wCageCodeIn, wCurDateTime, wBatchGuid, wGuid, wRefRid, wRefNo, 
				wType, wTranType, wCurrCode, wAmount, wTotSetAmt, wSourceType, 'C' AS wStatus, wRemark, wCurrCode_Org, 
				wFxRate, wCompNo_Org, wCageCodeIn_Org, CAST(0 AS numeric(18,4)) AS wUsedAmount, wAgentCodeIn_Org,
				wAmount_Org,wSettleRid,wTotSetAmt_Org,wRollingXML,wTransferXML, 'U' AS RecordStage
			FROM dbo.eRollingCentreDtl ercd (NOLOCK)
			WHERE ercd.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
			AND ercd.wStatus = 'O' AND ISNULL(ercd.wTranType,'') IN ('','CR','CIO','IO','SO','PO')
			AND ercd.wType NOT IN ('ROLLING','R_SUSPEND','R_ROLLING')
			*/

			--如果POKER 碼入場...現有所有SOURCE 拎出黎計算
			IF (@sPokerChipAmt > 0 OR @sIsPokerRoll = 'Y' OR ISNULL(@sPokerCashChipAmt,0) > 0)
			BEGIN

				DECLARE @sLastPokerCheckin DATETIME2(7)
				SELECT TOP 1 @sLastPokerCheckin = rc.wCurDateTime FROM eRollingCentreDtl rc
				WHERE rc.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
				AND rc.wType = 'POKER' ORDER BY rc.wCurDateTime desc

				SET @sLastPokerCheckin = ISNULL(@sLastPokerCheckin,'1990-01-01')

				INSERT INTO #tmpSourceDtl
				(
					RowID,
					wCompNo,
					wCageCodeIn,
					wCurDateTime,
					wBatchGuid,
					wGuid,
					wRefRid,
					wRefNo,
					wType,
					wTranType,
					wCurrCode,
					wAmount,
					wTotSetAmt,
					wSourceType,
					wStatus,
					wRemark,
					wCurrCode_Org,
					wFxRate,
					wCompNo_Org,
					wCageCodeIn_Org,
					wUsedAmount,
					wAgentCodeIn_Org,
					wAmount_Org,
					wSettleRid,
					wTotSetAmt_Org,
					wRollingXML,
					wTransferXML,
					RecordStage
				)
				SELECT ercd.RowID, wCompNo, wCageCodeIn, wCurDateTime, wBatchGuid, wGuid, wRefRid, wRefNo, 
					wType, wTranType, wCurrCode, wAmount, wTotSetAmt, wSourceType, 'C' AS wStatus, wRemark, wCurrCode_Org, 
					wFxRate, wCompNo_Org, wCageCodeIn_Org, CAST(0 AS numeric(18,4)) AS wUsedAmount, wAgentCodeIn_Org,
					wAmount_Org,wSettleRid,wTotSetAmt_Org,wRollingXML,wTransferXML, 'U' AS RecordStage
				FROM dbo.eRollingCentreDtl ercd (NOLOCK)
				WHERE ercd.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
				AND ercd.wStatus = 'C' AND (ISNULL(ercd.wTranType,'') IN ('','CR','CIO','IO','SO','PO') OR (ISNULL(ercd.wTranType,'') = 'CS' AND wType = 'CASH'))
				AND ercd.wType NOT IN ('ROLLING','R_SUSPEND','R_ROLLING')
				--AND wCurDateTime > @sLastPokerCheckin

			END
			
			--SELECT * FROM #tmpSourceDtl

			--現金Source計算在內
			INSERT INTO #tmpSourceDtl
			(
			    RowID,
			    wCompNo,
			    wCageCodeIn,
			    wCurDateTime,
			    wBatchGuid,
			    wGuid,
			    wRefRid,
			    wRefNo,
			    wType,
			    wTranType,
			    wCurrCode,
			    wAmount,
			    wTotSetAmt,
			    wSourceType,
			    wStatus,
			    wRemark,
			    wCurrCode_Org,
			    wFxRate,
			    wCompNo_Org,
			    wCageCodeIn_Org,
			    wUsedAmount,
				wAmount_Org,
				wTotSetAmt_Org,
				wRollingXML,
				wTransferXML,
				RecordStage
			)
			SELECT 0, sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, @pBatchGuid,
			(SELECT TOP 1 wGuid FROM #sDataSet_SetRollTranBody) AS wGuid
			, 0, '', 'CASH', 'CS',sdh.wCurrCode, SUM(sdh.wRealCashAmt),0,
				'CASH','C','',sdh.wCurrCode,1,sdh.wCompNo,sdh.wCageCodeIn,0,SUM(sdh.wRealCashAmt),0,'','','I'
			FROM #sDataSet_SetRollTranHdr sdh
			WHERE sdh.wIsRealCash = 'Y'
			GROUP BY sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, sdh.wCurrCode,sdh.wGuid

			--現金碼
			INSERT INTO #tmpSourceDtl
			(
			    RowID,
			    wCompNo,
			    wCageCodeIn,
			    wCurDateTime,
			    wBatchGuid,
			    wGuid,
			    wRefRid,
			    wRefNo,
			    wType,
			    wTranType,
			    wCurrCode,
			    wAmount,
			    wTotSetAmt,
			    wSourceType,
			    wStatus,
			    wRemark,
			    wCurrCode_Org,
			    wFxRate,
			    wCompNo_Org,
			    wCageCodeIn_Org,
			    wUsedAmount,
				wAmount_Org,
				wTotSetAmt_Org,
				wRollingXML,
				wTransferXML,
				RecordStage
			)
			SELECT 0, sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, @pBatchGuid, 
			(SELECT TOP 1 wGuid FROM #sDataSet_SetRollTranBody) AS wGuid
			, 0, '', 'CASH', 'CS',sdh.wCurrCode, SUM(sdh.wRealChipAmt),0,
				'CASH_CHIP','C','',sdh.wCurrCode,1,sdh.wCompNo,sdh.wCageCodeIn,0,SUM(sdh.wRealChipAmt),0,'','','I'
			FROM #sDataSet_SetRollTranHdr sdh
			WHERE sdh.wRealChipAmt > 0
			GROUP BY sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, sdh.wCurrCode,sdh.wGuid

			--泥碼
			INSERT INTO #tmpSourceDtl
			(
			    RowID,
			    wCompNo,
			    wCageCodeIn,
			    wCurDateTime,
			    wBatchGuid,
			    wGuid,
			    wRefRid,
			    wRefNo,
			    wType,
			    wTranType,
			    wCurrCode,
			    wAmount,
			    wTotSetAmt,
			    wSourceType,
			    wStatus,
			    wRemark,
			    wCurrCode_Org,
			    wFxRate,
			    wCompNo_Org,
			    wCageCodeIn_Org,
			    wUsedAmount,
				wAmount_Org,
				wTotSetAmt_Org,
				wRollingXML,
				wTransferXML,
				RecordStage
			)
			SELECT 0, sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, @pBatchGuid, 
			(SELECT TOP 1 wGuid FROM #sDataSet_SetRollTranBody) AS wGuid
			, 0, '', 'NNCHIP', 'CS',sdh.wCurrCode, SUM(sdh.wNNChipAmt),0,
				'NNCHIP','C','',sdh.wCurrCode,1,sdh.wCompNo,sdh.wCageCodeIn,0,SUM(sdh.wNNChipAmt),0,'','','I'
			FROM #sDataSet_SetRollTranHdr sdh
			WHERE sdh.wNNChipAmt > 0
			GROUP BY sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, sdh.wCurrCode,sdh.wGuid

			DECLARE @sTmpPokerIOUAmt NUMERIC(18,4) = 0

			SELECT 
				@sTotalRealSource_C = SUM(CASE WHEN sd.wType IN ('CASH','CASH_CHIP') OR (sd.wType = 'ECHIP_B' AND sd.wTranType = 'CR') OR 
					(sd.wType = 'EIOU' AND sd.wSourceType IN ('HOLD_STORE','TIMELY') ) THEN wAmount ELSE 0 END),
					@sTmpPokerIOUAmt = SUM(CASE WHEN sd.wType IN ('EIOU') AND sd.wSourceType IN ('POKER') THEN wAmount ELSE 0 END),
				@sTotalRealSource_I = SUM(CASE WHEN sd.wType IN ('EIOU','ESPIOU') AND sd.wSourceType IN ('IOU') THEN wAmount ELSE 0 END),
				@sTotalRealSource_CI = SUM(CASE WHEN sd.wType = 'EIOU' AND sd.wSourceType IN ('CIO','HOLD_MAXIOU','POKER') THEN wAmount ELSE 0 END),
				@sTotalRealSource_MI = SUM(CASE WHEN sd.wType = 'EIOU' AND sd.wSourceType = 'MTHINT' THEN sd.wAmount ELSE 0  END),
				@sTotalRealSource_S = SUM(CASE WHEN sd.wType = 'EIOU' AND sd.wSourceType IN ('CAPITAL', 'CAPITAL_M', 'CREDIT', 'HOLD_COMM', 'MTHINT_M') THEN sd.wAmount ELSE 0 END) 
			FROM #tmpSourceDtl sd

			IF (SELECT SUM(sdb.wRolling) FROM #sDataSet_SetRollTranBody sdb) > 0
				AND (ISNULL(@sTotalRealSource_C,0) + ISNULL(@sTotalRealSource_I,0) + ISNULL(@sTotalRealSource_CI,0) + ISNULL(@sTotalRealSource_MI,0) + ISNULL(@sTotalRealSource_S,0)) > 0
				AND @sSetType <> 'KEY' 
				AND @sPokerChipAmt = 0
				AND ISNULL(@sPokerCashChipAmt,0) = 0
				AND @sIsPokerRoll <> 'Y' BEGIN
				SET @pErrCode = 4
				SET @pErrMsg = N'轉碼類型不正確, 必須為加彩'

				RETURN;
			END

			IF(SELECT COUNT(1) FROM dbo.eRollingCentreDtl ercd (NOLOCK)
				WHERE ercd.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
				AND ercd.wStatus IN ('C','S') --AND ISNULL(ercd.wTranType,'') IN ('','CR','CIO','IO','SO')
				AND ercd.wType IN ('CASH','EIOU','ECHIP_B','ESPIOU','CASH_CHIP')) < 1 AND @sSetType <> 'KEY' AND
				(SELECT SUM(sdb.wRolling) FROM #sDataSet_SetRollTranBody sdb) > 0
			BEGIN

				SET @pErrCode = 4
				SET @pErrMsg = N'轉碼類型不正確, 必須為加彩'

				RETURN;
			END

			--IF @sTotalSource_NNChip = 0 AND @sSetType <> 'KEY' BEGIN
			--	SET @pErrCode = 4
			--	SET @pErrMsg = N'轉碼類型不正確, 必須為加彩'

			--	RETURN;
			--END

				--SELECT '###tmpSourceDtl', * FROM #tmpSourceDtl

				--***********計算本次加彩各type的source 總值*********************
			IF @sSetType = 'KEY' OR @sPokerChipAmt > 0 OR @sIsPokerRoll = 'Y' OR ISNULL(@sPokerCashChipAmt,0) > 0 BEGIN
				SELECT @sRollingSource_C = ISNULL(sdh.wCashAmt,0), 
					@sRollingSource_CI = ISNULL(sdh.wCIOUAmt,0), 
					@sRollingSource_I = ISNULL(sdh.wIOUAmt,0),
					@sRollingSource_MI = ISNULL(sdh.wMIOUAmt,0),
					@sRollingSource_S = ISNULL(sdh.wCapitalAmt,0)
				FROM #sDataSet_SetRollTranHdr sdh
				WHERE sdh.wSetType = 'KEY'

				--如果POKER 改為用SOURCE 
				IF @sPokerChipAmt > 0 OR @sIsPokerRoll = 'Y' OR ISNULL(@sPokerCashChipAmt,0) > 0
				BEGIN
					SELECT @sRollingSource_C =ISNULL(@sTotalRealSource_C,0), 
					@sRollingSource_I =  ISNULL(@sTotalRealSource_I,0),
					@sRollingSource_CI = ISNULL(@sTotalRealSource_CI,0), 
					@sRollingSource_MI = ISNULL(@sTotalRealSource_MI,0) , 
					@sRollingSource_S = ISNULL(@sTotalRealSource_S,0)
				END

				--SELECT '##check source',@sTotalSource_C, @sRollingSource_C,@sTotalSource_I,@sRollingSource_I,@sTotalSource_CI,@sRollingSource_CI,@sTotalSource_MI,@sRollingSource_MI,@sTotalSource_S,@sRollingSource_S
				
				--/*--資金來源 = Rolling, 2019-03-20 先comment, 因rolling 到萬位問題, 千位roll公司卡
				DECLARE @sSpecialRatioCheck TABLE
				(
					wCount int
				)
				
				INSERT INTO @sSpecialRatioCheck(wCount) EXEC [spq].[GetRollingCentreSpecialRatioCheck] @pAgentCodeIn

				--將萬位後的轉有公司卡, 所以rolling, 只做到萬位
				/*
				加個COL 去KEY
				10.5 本金 ROLLING 10
				eRollingCentreRatio 
				wRollKEY = 10
				wRatio = 1
				
				wRollKeyReal = 10.5
				RollTran 照KEY 10
				
				如果溝貨...
				0.9 CASH
				0.9 IOU
				ROLLING 1 本金 1.8
				eRollingCentreRatio 
				wRollKEY = 0.1 wRatio = 0.1 REAL = 0.9 CASH
				wRollKEY = 0.9 wRatio = 0.9 REAL = 0.9 IOU
				I > CI > C > S > MI<===用返呢個黎扣
				*/

				DECLARE @sTotalRealSource NUMERIC(18,4), @sTotalSource NUMERIC(18,4), @sTotalSourceBal NUMERIC(18,4)
				SET @sTotalRealSource = (ISNULL(@sTotalRealSource_C,0) + ISNULL(@sTotalRealSource_I,0) + ISNULL(@sTotalRealSource_CI,0) + ISNULL(@sTotalRealSource_MI,0) + ISNULL(@sTotalRealSource_S,0));
				SET @sTotalSource_I = @sTotalRealSource_I
				SET @sTotalSource_CI = @sTotalRealSource_CI
				SET @sTotalSource_C = @sTotalRealSource_C
				SET @sTotalSource_MI = @sTotalRealSource_MI
				SET @sTotalSource_S = @sTotalRealSource_S

				DECLARE @sRollRounding NUMERIC(18,4)

				SELECT @sRollRounding = mc.wRollingRounding FROM #sDataSet_SetRollTranHdr AS sdssrth
				LEFT JOIN dbo.mChip AS mc ON mc.wCompNo = sdssrth.wCompNo AND mc.wChipCode = sdssrth.wChipCode
				
				SET @sTotalSource = IIF(@sRollRounding <> 0, @sTotalRealSource - (@sTotalRealSource % @sRollRounding),@sTotalRealSource)
				SET @sTotalSourceBal = @sTotalSource;

				--IF @sPokerChipAmt > 0 BEGIN
				--	SET @sPokerChipAmt = IIF(@sRollRounding <> 0, @sPokerChipAmt - (@sPokerChipAmt % @sRollRounding),@sPokerChipAmt)
				--END
				--SELECT '1033', @sRollRounding, @sPokerChipAmt

				--RETURN

				IF (SELECT SUM(sc.wCount) FROM @sSpecialRatioCheck AS sc) > 0 BEGIN
					IF (@sTotalSource <>
						(@sRollingSource_C + @sRollingSource_I + @sRollingSource_CI + @sRollingSource_MI + @sRollingSource_S)) AND 
						ISNULL(@sPokerChipAmt,0) = 0 AND @sIsPokerRoll <> 'Y' AND ISNULL(@sPokerCashChipAmt,0) = 0 BEGIN															
						SET @pErrCode = 4
						SET @pErrMsg = N'資金組合不正確'


						--SELECT  (ISNULL(@sTotalSource_C,0) + ISNULL(@sTotalSource_I,0) + ISNULL(@sTotalSource_CI,0) + ISNULL(@sTotalSource_MI,0) + ISNULL(@sTotalSource_S,0)),
						--	(@sRollingSource_C + @sRollingSource_I + @sRollingSource_CI + @sRollingSource_MI + @sRollingSource_S)											

						RETURN;         
					END
				END ELSE BEGIN 
					--OP#34375 現時100M+31.2C 系統會取比例為31.2C+99.8, 更改為100M+31C
					SET @sTotalSourceBal = IIF(@sRollRounding <> 0 , ((ISNULL(@sTotalRealSource_C,0) % @sRollRounding)
									+ (ISNULL(@sTotalRealSource_I,0) % @sRollRounding)
									+ (ISNULL(@sTotalRealSource_CI,0)  % @sRollRounding)
									+ (ISNULL(@sTotalRealSource_MI,0)  % @sRollRounding)
									+ (ISNULL(@sTotalRealSource_S,0) % @sRollRounding)),0);

					--SELECT @sTotalSourceBal

					SET @sTotalSourceBal = @sTotalSourceBal - (@sTotalSourceBal % @sRollRounding)

					--SELECT @sTotalSourceBal AS TotalSourceBal,@sTotalRealSource AS TotalRealSource, @sTotalSource AS TotalSource

					--IF @sTotalRealSource > @sTotalSource AND @sTotalSource_I > 0 BEGIN
					--	SET @sTotalSource_I = CASE WHEN @sTotalSource_I > @sTotalSourceBal THEN @sTotalSourceBal ELSE @sTotalSource_I END
					--	SET @sTotalSourceBal = @sTotalSourceBal - @sTotalSource_I
					--END
					--IF @sTotalRealSource > @sTotalSource AND @sTotalSource_CI > 0 BEGIN
					--	SET @sTotalSource_CI = CASE WHEN @sTotalSource_CI > @sTotalSourceBal THEN @sTotalSourceBal ELSE @sTotalSource_CI END
					--	SET @sTotalSourceBal = @sTotalSourceBal - @sTotalSource_CI
					--END
					--IF @sTotalRealSource > @sTotalSource AND @sTotalSource_C > 0 BEGIN
					--	SET @sTotalSource_C = CASE WHEN @sTotalSource_C > @sTotalSourceBal THEN @sTotalSourceBal ELSE @sTotalSource_C END
					--	SET @sTotalSourceBal = @sTotalSourceBal - @sTotalSource_C
					--END
					--IF @sTotalRealSource > @sTotalSource AND @sTotalSource_S > 0 BEGIN
					--	SET @sTotalSource_S = CASE WHEN @sTotalSource_S > @sTotalSourceBal THEN @sTotalSourceBal ELSE @sTotalSource_S END
					--	SET @sTotalSourceBal = @sTotalSourceBal - @sTotalSource_S
					--END
					--IF @sTotalRealSource > @sTotalSource AND @sTotalSource_MI > 0 BEGIN
					--	SET @sTotalSource_MI = CASE WHEN @sTotalSource_MI > @sTotalSourceBal THEN @sTotalSourceBal ELSE @sTotalSource_MI END
					--	SET @sTotalSourceBal = @sTotalSourceBal - @sTotalSource_MI
					--END
					--SELECT ISNULL(@sTotalSource_C,0) AS TotalSource_C , @sRollingSource_C as RollingSource_C, 
					--	ISNULL(@sTotalSource_I,0) AS TotalSource_I , @sRollingSource_I AS RollingSource_I, 
					--	ISNULL(@sTotalSource_CI,0) AS TotalSource_CI, @sRollingSource_CI AS RollingSource_CI, 
					--	ISNULL(@sTotalSource_MI,0) AS TotalSource_MI, @sRollingSource_MI AS RollingSource_MI,
					--	ISNULL(@sTotalSource_S,0) AS TotalSource_S, @sRollingSource_S AS RollingSource_S

					
					IF @sTotalRealSource > @sTotalSource AND @sTotalSource_I > 0 BEGIN
						SET @sTotalSource_I = CASE WHEN (@sTotalSource_I % @sRollRounding) > @sTotalSourceBal THEN @sTotalSource_I - @sTotalSource_I % @sRollRounding + @sTotalSourceBal ELSE @sTotalSource_I END
						IF @sTotalSourceBal > 0 BEGIN
							SET @sTotalSourceBal = @sTotalSourceBal - (@sTotalSource_I % @sRollRounding)
						END
					END
					IF @sTotalRealSource > @sTotalSource AND @sTotalSource_CI > 0 BEGIN
						SET @sTotalSource_CI = CASE WHEN (@sTotalSource_CI % @sRollRounding) > @sTotalSourceBal THEN @sTotalSource_CI - @sTotalSource_CI % @sRollRounding + @sTotalSourceBal ELSE @sTotalSource_CI END
						IF @sTotalSourceBal > 0 BEGIN
							SET @sTotalSourceBal = @sTotalSourceBal - (@sTotalSource_CI % @sRollRounding)
						END
					END
					IF @sTotalRealSource > @sTotalSource AND @sTotalSource_C > 0 BEGIN
						SET @sTotalSource_C = CASE WHEN (@sTotalSource_C % @sRollRounding) > @sTotalSourceBal THEN @sTotalSource_C - @sTotalSource_C % @sRollRounding + @sTotalSourceBal ELSE @sTotalSource_C END
						IF @sTotalSourceBal > 0 BEGIN
							SET @sTotalSourceBal = @sTotalSourceBal - (@sTotalSource_C % @sRollRounding)
						END
					END
					IF @sTotalRealSource > @sTotalSource AND @sTotalSource_S > 0 BEGIN
						SET @sTotalSource_S = CASE WHEN (@sTotalSource_S % @sRollRounding) > @sTotalSourceBal THEN @sTotalSource_S - @sTotalSource_S % @sRollRounding + @sTotalSourceBal ELSE @sTotalSource_S END
						IF @sTotalSourceBal > 0 BEGIN
							SET @sTotalSourceBal = @sTotalSourceBal - (@sTotalSource_S % @sRollRounding)
						END
					END
					IF @sTotalRealSource > @sTotalSource AND @sTotalSource_MI > 0 BEGIN
						SET @sTotalSource_MI = CASE WHEN (@sTotalSource_MI % @sRollRounding) > @sTotalSourceBal THEN @sTotalSource_MI - @sTotalSource_MI % @sRollRounding + @sTotalSourceBal ELSE @sTotalSource_MI END
						IF @sTotalSourceBal > 0 BEGIN
							SET @sTotalSourceBal = @sTotalSourceBal - (@sTotalSource_MI % @sRollRounding)
						END
					END

					--SELECT ISNULL(@sTotalSource_C,0) AS TotalSource_C , @sRollingSource_C as RollingSource_C, 
					--	ISNULL(@sTotalSource_I,0) AS TotalSource_I , @sRollingSource_I AS RollingSource_I, 
					--	ISNULL(@sTotalSource_CI,0) AS TotalSource_CI, @sRollingSource_CI AS RollingSource_CI, 
					--	ISNULL(@sTotalSource_MI,0) AS TotalSource_MI, @sRollingSource_MI AS RollingSource_MI,
					--	ISNULL(@sTotalSource_S,0) AS TotalSource_S, @sRollingSource_S AS RollingSource_S

					IF (ISNULL(@sTotalSource_C,0) <> @sRollingSource_C OR 
						ISNULL(@sTotalSource_I,0) <> @sRollingSource_I OR 
						ISNULL(@sTotalSource_CI,0) <> @sRollingSource_CI OR 
						ISNULL(@sTotalSource_MI,0) <> @sRollingSource_MI OR
						ISNULL(@sTotalSource_S,0) <> @sRollingSource_S) AND ISNULL(@sPokerChipAmt,0) = 0 AND @sIsPokerRoll <> 'Y' AND ISNULL(@sPokerCashChipAmt,0) = 0
					BEGIN
						SET @pErrCode = 4
						SET @pErrMsg = N'資金組合不正確'

						RETURN;
					END
				END
				--*/

				DECLARE @sRollingSource_Total numeric(22,4)
				SET @sRollingSource_Total = @sRollingSource_C + @sRollingSource_CI + @sRollingSource_I + @sRollingSource_MI + @sRollingSource_S
				
				--計算本次Rolling比例
				SET @sRollingSourceRatio_C = round((@sRollingSource_C / @sRollingSource_Total),4)
				SET @sRollingSourceRatio_CI = round((@sRollingSource_CI / @sRollingSource_Total),4)
				SET @sRollingSourceRatio_I = round((@sRollingSource_I / @sRollingSource_Total),4)
				SET @sRollingSourceRatio_MI = round((@sRollingSource_MI / @sRollingSource_Total),4)
				SET @sRollingSourceRatio_S = round((@sRollingSource_S / @sRollingSource_Total),4)

				--如果比例加總 > 1, 以C > S > I > CI > MI 方式 1 - 其他比例 = C, 因為C 的佣條件最高, 所以最先降低比例
				if round(@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_MI, 4) > 1 BEGIN
					IF @sRollingSourceRatio_C > 0 BEGIN
						SET @sRollingSourceRatio_C = 1 - ( @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_MI)
					END
					ELSE IF @sRollingSourceRatio_S > 0 BEGIN
						SET @sRollingSourceRatio_S = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_MI)
					END
					ELSE IF @sRollingSourceRatio_I > 0 BEGIN
						SET @sRollingSourceRatio_I = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S +  @sRollingSourceRatio_CI + @sRollingSourceRatio_MI)
					END
					ELSE IF @sRollingSourceRatio_CI > 0 BEGIN
						SET @sRollingSourceRatio_CI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_MI)
					END
				       ELSE IF @sRollingSourceRatio_MI > 0 BEGIN
						SET @sRollingSourceRatio_MI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_CI )
					END
				END  --如果比例加總 < 1, 以 I > CI > C > S > MI 方式 1 - 其他比例, 先提高I的比例
				ELSE IF ROUND(@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_MI, 4) < 1 BEGIN
					IF @sRollingSourceRatio_I > 0 begin
						set @sRollingSourceRatio_I = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S +  @sRollingSourceRatio_CI + @sRollingSourceRatio_MI)
					end
					ELSE IF @sRollingSourceRatio_CI > 0 begin
						set @sRollingSourceRatio_CI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_MI)
					end
					ELSE IF @sRollingSourceRatio_C > 0 begin
						set @sRollingSourceRatio_C = 1 - ( @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_MI)
					end
					ELSE IF @sRollingSourceRatio_S > 0 begin
						set @sRollingSourceRatio_S = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_MI)
					END
				       ELSE IF @sRollingSourceRatio_MI > 0 BEGIN
						SET @sRollingSourceRatio_MI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_S)
					END
				END

				--新增及已有的本金加總
				DECLARE @sTotalRollKey numeric(22,4)

				SET @sTotalRollKey_C = ISNULL(@sTotalRollKey_C,0) + @sRollingSource_C
				SET	@sTotalRollKey_S = ISNULL(@sTotalRollKey_S,0) + @sRollingSource_S
				SET	@sTotalRollKey_I = ISNULL(@sTotalRollKey_I,0) + @sRollingSource_I
				SET	@sTotalRollKey_CI = ISNULL(@sTotalRollKey_CI,0) + @sRollingSource_CI
				SET	@sTotalRollKey_MI = ISNULL(@sTotalRollKey_MI,0) + @sRollingSource_MI

				SET @sTotalRollKeyReal_C = ISNULL(@sTotalRollKeyReal_C,0) + @sTotalRealSource_C
				SET	@sTotalRollKeyReal_S = ISNULL(@sTotalRollKeyReal_S,0) + @sTotalRealSource_S
				SET	@sTotalRollKeyReal_I = ISNULL(@sTotalRollKeyReal_I,0) + @sTotalRealSource_I
				SET	@sTotalRollKeyReal_CI = ISNULL(@sTotalRollKeyReal_CI,0) + @sTotalRealSource_CI
				SET	@sTotalRollKeyReal_MI = ISNULL(@sTotalRollKeyReal_MI,0) + @sTotalRealSource_MI

				SET @sTotalRollKey = @sTotalRollKey_C + @sTotalRollKey_S + @sTotalRollKey_I + @sTotalRollKey_CI + @sTotalRollKey_MI

				--計算全個Batch的Rolling比例
				SET @sTotalRollRatio_C = round((@sTotalRollKey_C / @sTotalRollKey),4)
				SET @sTotalRollRatio_S = round((@sTotalRollKey_S / @sTotalRollKey),4)
				SET @sTotalRollRatio_I = round((@sTotalRollKey_I / @sTotalRollKey),4)
				SET @sTotalRollRatio_CI = round((@sTotalRollKey_CI / @sTotalRollKey),4)
				SET @sTotalRollRatio_MI = round((@sTotalRollKey_MI / @sTotalRollKey),4)

				--如果全個Batch比例加總 > 1, 以C > S > I > CI > MI 方式 1 - 其他比例 = C, 因為C 的佣條件最高, 所以最先降低比例
				IF round(@sTotalRollRatio_C + @sTotalRollRatio_S + @sTotalRollRatio_I + @sTotalRollRatio_CI + @sTotalRollRatio_MI, 4) > 1 BEGIN
					IF @sTotalRollRatio_C > 0 BEGIN
						SET @sTotalRollRatio_C = 1 - ( @sTotalRollRatio_S + @sTotalRollRatio_I + @sTotalRollRatio_CI + @sTotalRollRatio_MI)
					END
					ELSE IF @sTotalRollRatio_S > 0 BEGIN
						SET @sTotalRollRatio_S = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_I + @sTotalRollRatio_CI + @sTotalRollRatio_MI)
					END
					ELSE IF @sTotalRollRatio_I > 0 BEGIN
						SET @sTotalRollRatio_I = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_S +  @sTotalRollRatio_CI + @sTotalRollRatio_MI)
					END
					ELSE IF @sTotalRollRatio_CI > 0 BEGIN
						SET @sTotalRollRatio_CI = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_S + @sTotalRollRatio_I + @sTotalRollRatio_MI)
					END
				       ELSE IF @sTotalRollRatio_MI > 0 BEGIN
						SET @sTotalRollRatio_MI = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_S + @sTotalRollRatio_I + @sTotalRollRatio_CI )
					END
				END  --如果全個Batch比例加總 < 1, 以 I > CI > C > S > MI 方式 1 - 其他比例, 先提高I的比例
				ELSE IF ROUND(@sTotalRollRatio_C + @sTotalRollRatio_S + @sTotalRollRatio_I + @sTotalRollRatio_CI + @sTotalRollRatio_MI, 4) < 1 BEGIN
					IF @sTotalRollRatio_I > 0 begin
						set @sTotalRollRatio_I = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_S +  @sTotalRollRatio_CI + @sTotalRollRatio_MI)
					end
					ELSE IF @sTotalRollRatio_CI > 0 begin
						set @sTotalRollRatio_CI = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_S + @sTotalRollRatio_I + @sTotalRollRatio_MI)
					end
					ELSE IF @sTotalRollRatio_C > 0 begin
						set @sTotalRollRatio_C = 1 - ( @sTotalRollRatio_S + @sTotalRollRatio_I + @sTotalRollRatio_CI + @sTotalRollRatio_MI)
					end
					ELSE IF @sTotalRollRatio_S > 0 begin
						set @sTotalRollRatio_S = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_I + @sTotalRollRatio_CI + @sTotalRollRatio_MI)
					END
				       ELSE IF @sTotalRollRatio_MI > 0 BEGIN
						SET @sTotalRollRatio_MI = 1 - (@sTotalRollRatio_C + @sTotalRollRatio_I + @sTotalRollRatio_CI + @sTotalRollRatio_S)
					END
				END

				INSERT INTO #tmpRollingCentreRatio
				(
				    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey,wRollKey,wRatio, wRollKeyReal
				)
				VALUES
				(
					0,@pBatchGuid,'C',@sRollingSource_C,@sRollingSourceRatio_C,'I',0, @sTotalRollKey_C, @sTotalRollRatio_C, @sTotalRollKeyReal_C
				)

				INSERT INTO #tmpRollingCentreRatio
				(
				    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey,wRollKey,wRatio, wRollKeyReal
				)
				VALUES
				(
					0,@pBatchGuid,'I',@sRollingSource_I,@sRollingSourceRatio_I,'I',0, @sTotalRollKey_I, @sTotalRollRatio_I, @sTotalRollKeyReal_I
				)

				INSERT INTO #tmpRollingCentreRatio
				(
				    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey,wRollKey,wRatio, wRollKeyReal
				)
				VALUES
				(
					0,@pBatchGuid,'CI',@sRollingSource_CI,@sRollingSourceRatio_CI,'I',0, @sTotalRollKey_CI, @sTotalRollRatio_CI, @sTotalRollKeyReal_CI
				)

				INSERT INTO #tmpRollingCentreRatio
				(
				    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey,wRollKey,wRatio, wRollKeyReal
				)
				VALUES
				(
					0,@pBatchGuid,'S',@sRollingSource_S,@sRollingSourceRatio_S,'I',0, @sTotalRollKey_S, @sTotalRollRatio_S, @sTotalRollKeyReal_S
				)

				INSERT INTO #tmpRollingCentreRatio
				(
				    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey,wRollKey,wRatio,wRollKeyReal
				)
				VALUES
				(
					0,@pBatchGuid,'MI',@sRollingSource_MI,@sRollingSourceRatio_MI,'I',0, @sTotalRollKey_MI, @sTotalRollRatio_MI, @sTotalRollKeyReal_MI
				)

				--Carey Test 20181203
				--SELECT * FROM #tmpRollingCentreRatio

				UPDATE rcr SET
					rcr.RowID = ISNULL(ercr.RowID,0),
					rcr.wRollKey = ISNULL(ercr.wRollKey,0) + rcr.wCurrRollKey,
					rcr.RecordStage = (CASE WHEN ISNULL(ercr.RowID,0) <> 0 THEN 'U' ELSE 'I' END)
				FROM #tmpRollingCentreRatio rcr
				LEFT JOIN dbo.eRollingCentreRatio ercr (NOLOCK) ON rcr.wBatchGuid = ercr.wBatchGuid
				AND rcr.wRollTypeCode = ercr.wRollTypeCode
			END --END KEY
		END	--End wBatchGuid <> ''

		--Check Operate

		--Check Foreign

		--Check BPlay

		--Set RollDateTime, Date, Shift, YearMth, 修正Client 端 Date, Shift, Period 不正確問題
		UPDATE sdh SET 
			sdh.wRollDateTime = DATEADD(millisecond, ISNULL(sdh.wTmpRowID,0), dbo.fnUTC8Now()),
			sdh.wPeriodCodeIn = sp.wPeriodCodeIn,
			sdh.wDate = cs.wDate,
			sdh.wShift = cs.wShift,
			sdh.wYear = sp.wYear,
			sdh.wMonth = sp.wMonth,
			sdh.wUpdDt = DATEADD(millisecond, ISNULL(sdh.wTmpRowID,0), dbo.fnUTC8Now())
		FROM #sDataSet_SetRollTranHdr sdh
		INNER JOIN eCompShift cs (NOLOCK) ON sdh.wCompNo = cs.wCompNo 
			AND cs.wCageCodeIn = sdh.wCageCodeIn AND cs.wComplete = 0
		INNER JOIN dbo.mSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate 
			AND sp.wCompNo = cs.wCompNo AND sp.wCageCodeIn = cs.wCageCodeIn
		WHERE sdh.wShift <= 3

		UPDATE sdh SET 
			sdh.wRollDateTime = DATEADD(millisecond, ISNULL(sdh.wTmpRowID,0), dbo.fnUTC8Now()),
			sdh.wPeriodCodeIn = sp.wPeriodCodeIn,
			sdh.wDate = sp.wEndDate,
			sdh.wShift = 3,
			sdh.wUpdDt = DATEADD(millisecond, ISNULL(sdh.wTmpRowID,0), dbo.fnUTC8Now())
		FROM #sDataSet_SetRollTranHdr sdh
		INNER JOIN dbo.mSettlePeriod sp (NOLOCK) ON sdh.wCompNo = sp.wCompNo 
			AND sp.wCageCodeIn = sdh.wCageCodeIn AND sdh.wYear = sp.wYear AND sp.wMonth = sdh.wMonth 
		WHERE sdh.wShift = 4

		DECLARE @sYearMth varchar(6)

		SELECT TOP 1 @sYearMth = sdh.wYear + sdh.wMonth FROM #sDataSet_SetRollTranHdr sdh

		--SET wFxRate & wFxRateChip
		UPDATE sdh SET 
			sdh.wFxRate = gcl.wFxRate
		FROM #sDataSet_SetRollTranHdr sdh
		INNER JOIN dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') gcl ON sdh.wCurrCode = gcl.wCurr

		UPDATE sdh SET 
			sdh.wFxRateChip = mccp.wFxRate
		FROM #sDataSet_SetRollTranHdr sdh
		INNER JOIN dbo.mChipCurrencyPeriod mccp ON sdh.wChipCode = mccp.wChipCode AND mccp.wToCurrCode = sdh.wCurrCode

		--SET wIsOperateTran
		UPDATE sdb SET 
			wIsOperateTran = 'Y'
		FROM #sDataSet_SetRollTranBody sdb
		WHERE wCardCode LIKE '%Y%'

		--;WITH cteRollingSum AS (
		--	SELECT rtd.wTranNo, SUM(rtd.wRolling) AS wTotalRolling, 
		--	SUM(CASE WHEN rtd.wSetType = 'KEY' THEN rtd.wRolling ELSE 0 END) AS wTotalRollingKey, 
		--	(CASE WHEN sdh.wSetType = 'KEY' THEN sdb.wRolling ELSE 0 END) AS wRolling
		--	FROM #sDataSet_SetRollTranHdr sdh 
		--	INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
		--	INNER JOIN dbo.eRollTranDtl rtd (NOLOCK) ON rtd.wTranNo = sdb.wTranNo
		--	WHERE ISNULL(sdb.wTranNo,'') <> ''
		--	GROUP BY rtd.wTranNo,rtd.wSetType,sdb.wRolling,sdh.wSetType
		--)UPDATE sdb SET 
		--	wTotalRolling = crs.wTotalRolling + sdb.wTotalRolling,
		--	wTotalRollingKey = crs.wTotalRollingKey + crs.wRolling
		--FROM #sDataSet_SetRollTranBody sdb
		--INNER JOIN cteRollingSum crs ON crs.wTranNo = sdb.wTranNo

		--現金客 離場即出
		DECLARE @sIsCashCustomer VARCHAR(1) = 'Y'
		SELECT @sIsCashCustomer = dbo.fnGetCashCustByAgent(@pAgentCodeIn)

		IF @sIsCashCustomer = 'Y'
		BEGIN
			--現金客另外要CHECK 是否可月結
			IF EXISTS (SELECT 1 FROM dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @pAgentCodeIn AND mai.wType = 'CASHCUST_MTH' AND mai.wValue = 'Y')
			BEGIN
				SET @sIsCashCustomer = 'N'
			END 

			--澳門以外不能即出
			IF (@sIsCashCustomer = 'Y' AND EXISTS (SELECT 1 FROM #sDataSet_SetRollTranHdr sdssrth INNER JOIN dbo.mCompany mc ON mc.wCompNo = sdssrth.wCompNo WHERE mc.wLocationGrp != 'mac01'))
			BEGIN
				SET @sIsCashCustomer = 'N'
			END
		END

		-- Insert into TmpRollTran for new RollTran
		INSERT INTO #tmpRollTran
		(
		    wNewRowID, RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn,
		    wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,
		    wAgentStaffName,wSettleInstantTranNo,wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,wPotentialFollowUpBy,
		    wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
		    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode,wProgramCentreRID,wIsCheckOutSettle,wIsHiddenPlay
		)
		SELECT sdb.wRowNum, sdb.wTranRowID, sdh.wCompNo, sdh.wCageCodeIn, sdb.wTranNo, sdh.wDate, sdh.wShift, sdh.wRollDateTime, NULL AS wOutDateTime, sdh.wCounter, 1, sdh.wChipCode, sdh.wAgentCodeIn,
			sdh.wCurrCode, sdb.wCardCode, (CASE WHEN ISNULL(@sTotalSource_NNChip,0) <> 0 THEN 0 ELSE sdb.wRolling END), (CASE WHEN sdh.wSetType = 'KEY' THEN sdb.wRolling ELSE 0 END) AS wRollingKey, NULL AS wCustWinLoss, sdh.wStatus, NULL AS wStatus_Place, NULL AS wStatus_SMS, sdh.wPeriodCodeIn, sdh.wUpdBy, sdh.wUpdDt,
			'' AS wAgentStaffName, NULL AS wSettleInstantTranNo, sdb.wIsOperateTran, 'N', 'N', sdh.wFxRate, 'N' AS wIsPotentialAgent, NULL AS wPotentialFollowUpBy,
			NULL AS wPotentialFollowUpDt, '' AS wTableType, sdb.wRefNoOperate, sdb.wRefNoForeign, sdb.wRefNoBPlay, sdb.wShowType, NULL AS wTelbSessionID, sdh.wCustType, sdh.wPlayType,
			'Y' AS wIsSCGunner, '' AS wPointSettleType, 0 AS wTableCheckOutAmt, 0 AS wTips, 0 AS wWinLoss, '', 'N', sdh.wIsSkipNation, sdh.wSettleCurrCode, sdb.wProgramCentreRID,@sIsCashCustomer,sdh.wIsHiddenPlay
		FROM #sDataSet_SetRollTranHdr sdh
		INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
		WHERE wTranRowID = 0

		--Insert into TmpRollTran for currRollTran
		INSERT INTO #tmpRollTran
		(
		    wNewRowID, RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn,
		    wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,
		    wAgentStaffName,wSettleInstantTranNo,wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,wPotentialFollowUpBy,
		    wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
		    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode,wProgramCentreRID,wIsCheckOutSettle,wIsHiddenPlay
		)
		SELECT sdb.wRowNum, ert.RowID,ert.wCompNo,ert.wCageCodeIn,ert.wTranNo,ert.wDate,ert.wShift,ert.wInDateTime,ert.wOutDateTime,ert.wCounter,ert.wRollCount,ert.wChipCode,ert.wAgentCodeIn,
		    ert.wCurrCode,ert.wCardCode,(CASE WHEN ISNULL(@sTotalSource_NNChip,0) <> 0 THEN 0 ELSE sdb.wRolling END) + ert.wRolling,((CASE WHEN sdh.wSetType = 'KEY' THEN sdb.wRolling ELSE 0 END) + ert.wRollingKey) AS wRollingKey,ert.wCustWinLoss,ert.wStatus,ert.wStatus_Place,ert.wStatus_SMS,ert.wPeriodCodeIn, sdh.wUpdBy, sdh.wUpdDt,
		    ert.wAgentStaffName,ert.wSettleInstantTranNo,ert.wIsOperateTran,ert.wIsGrpFirst,ert.wIsCageFirst,ert.wFxRate,ert.wIsPotentialAgent,ert.wPotentialFollowUpBy,
		    ert.wPotentialFollowUpDt,ert.wTableType,ert.wRefNoOperate,ert.wRefNoForeign,ert.wRefNoBPlay,ert.wShowType,ert.wTelbSessionID,ert.wCustType,ert.wPlayType,
		    ert.wIsSCGunner,ert.wPointSettleType,ert.wTableCheckOutAmt,ert.wTips,ert.wWinLoss,ert.wGuid,ert.wArchive,ert.wIsSkipNation,ert.wSettleCurrCode,sdb.wProgramCentreRID,@sIsCashCustomer,ert.wIsHiddenPlay
		FROM #sDataSet_SetRollTranHdr sdh
		INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
		INNER JOIN dbo.eRollTran ert (NOLOCK) ON sdb.wTranRowID = ert.RowID

		--SELECT '1242##tmpRollTran',* FROM #tmpRollTran
		--RETURN
		
	--====================================================================================================================================================================================--
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END
		--==============Insert RollTran====================================================================
			DECLARE 
			    	@sRollTranXML			XML,
			        @sRollTranRID			BIGINT,
			        @sRollTranErrorCode		INT,
			        @sRollTranErrorMsg		NVARCHAR(100), 
					@sActionType char(1)
			DECLARE @wNewRowID int, @wTranNo varchar(14), @wAgentCodeIn VARCHAR(14), @wCompNo INT 

			DECLARE @sIsGrpFirst VARCHAR(1) = 'Y', @sIsCageFirst VARCHAR(1) = 'Y';

			DECLARE cuRollTran CURSOR FORWARD_ONLY
			FOR
			SELECT 
				trt.wNewRowID, trt.wTranNo, trt.wAgentCodeIn, trt.wCompNo
			FROM #tmpRollTran trt

			OPEN cuRollTran

			FETCH NEXT
			FROM cuRollTran
			INTO @wNewRowID, @wTranNo, @wAgentCodeIn, @wCompNo

			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				SET @sActionType = CASE WHEN ISNULL(@wTranNo,'') <> '' THEN 'U' ELSE 'I' END

				SELECT TOP 1 @sIsGrpFirst = 'N' FROM eRollTran WITH (NOLOCK) WHERE wAgentCodeIn = @wAgentCodeIn
                SELECT TOP 1 @sIsCageFirst = 'N' FROM eRollTran WITH (NOLOCK) WHERE wAgentCodeIn = @wAgentCodeIn AND wCompNo = @wCompNo

				SET @sRollTranXML = 
				(SELECT 
				RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn,
			    wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,
			    wAgentStaffName,wSettleInstantTranNo,wIsOperateTran,@sIsGrpFirst AS wIsGrpFirst,@sIsCageFirst AS wIsCageFirst,wFxRate,
				wIsPotentialAgent,wPotentialFollowUpBy,
			    wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
			    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode,wProgramCentreRID,wIsCheckOutSettle,wIsHiddenPlay
				FROM #tmpRollTran trt WHERE trt.wNewRowID = @wNewRowID
				FOR XML RAW('Record'), ROOT('DataSet'))

				--SELECT 'line1264',@sRollTranXML

				EXEC [spa].[SetRollTran]
					@pXML = @sRollTranXML,
				    @pActionType = @sActionType,
				    @pMainCompNo = @pMainCompNo,
				    @pNonceToken = '', 
					@pRtnTable = 'N',
				    @pRtnRowID = @sRollTranRID OUTPUT,
					@pErrCode = @sRollTranErrorCode OUTPUT,	
				    @pErrMsg = @sRollTranErrorMsg OUTPUT

				--SELECT @sRollTranRID,@sRollTranErrorCode,@sRollTranErrorMsg

				UPDATE trt SET
					trt.RowID = @sRollTranRID,
					wTranNo = cast(@sRollTranRID AS varchar(14))
				FROM #tmpRollTran trt 
				WHERE trt.wNewRowID = @wNewRowID
				AND RowID = 0

				INSERT INTO #tmpNewRollTran
				(
				    wTranNo
				)
				SELECT cast(@sRollTranRID AS varchar(14))
				FROM #sDataSet_SetRollTranBody trt 
				WHERE trt.wRowNum = @wNewRowID
				AND wTranRowID = 0

				UPDATE trt SET
					trt.wTranRowID = @sRollTranRID,
					trt.wTranNo = cast(@sRollTranRID AS varchar(14))
				FROM #sDataSet_SetRollTranBody trt 
				WHERE trt.wRowNum = @wNewRowID
				AND wTranRowID = 0

				--SELECT '##afterSaveHdr',@wNewRowID, * FROM #sDataSet_SetRollTranBody

				--SELECT @sRollTranRID, @sRollTranErrorCode, @sRollTranErrorMsg
				DECLARE @sProgramCentreJson NVARCHAR(max), @sProgramBaseJson NVARCHAR(max)

				IF @sActionType = 'I' AND (SELECT ISNULL(trt.wProgramCentreRID,0) FROM #tmpRollTran trt WHERE trt.wNewRowID = @wNewRowID) <> 0 BEGIN
					SET @sProgramBaseJson = (SELECT '0' AS TestMode, 
												'' AS NonceToken
											FOR JSON PATH)

					SET @sProgramCentreJson = (SELECT
					   0 AS RowID,
					   wInDateTime AS CrtTimestamp,
					   trt.wProgramCentreRID AS ProgramCentreRID,
					   trt.wGuid AS UUID,
					   'eRollTran' AS RefTable,
					   trt.RowID AS RefRID,
					   trt.wTranNo AS RefNo,
					   'ROLLING' AS RecType,
					   '' AS TranType,
					   trt.wCurrCode AS CurrCode,
					   0 AS Amount,
					   'A' AS RecStatus,
					   trt.wUpdBy AS UpdBy,
					   trt.wUpdDt AS UpdDT,
					   'I' AS RecordState
					   FROM #tmpRollTran trt
					   WHERE trt.wNewRowID = @wNewRowID FOR JSON PATH)

					EXEC SUNERP.spa.SetProgramCentreDtl @pBaseJson = @sProgramBaseJson,             -- nvarchar(max)
					                                    @pJson = @sProgramCentreJson,                 -- nvarchar(max)
					                                    @pMainCompNo = @pMainCompNo,             -- int
					                                    @pIsReturnRID = 'N',           -- char(1)
					                                    @pErrCode = @pErrCode OUTPUT, -- int
					                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				END

				fetch next from cuRollTran into @wNewRowID,@wTranNo, @wAgentCodeIn, @wCompNo
			END

			CLOSE cuRollTran

			DEALLOCATE cuRollTran

			--SELECT '###tmpNewRollTran', * from #tmpNewRollTran
			--==========End Insert RollTran========================================================

			--==========Insert TmpRollTranDetail===================================================
			--因為有不同source 要分開不同的Dtl, 所以要
			--以while loop 轉碼卡
			--		while loop不同的soure
			--以計算出每張轉碼卡會以多少次轉碼達成全部的source
			DECLARE @sNewRollTranDtlRID int = 1

			DECLARE @sRollingSource_C_Used numeric(22,4) = 0,
					@sRollingSource_S_Used numeric(22,4) = 0,
					@sRollingSource_I_Used numeric(22,4) = 0,
					@sRollingSource_CI_Used numeric(22,4) = 0,
					@sRollingSource_MI_Used numeric(22,4) = 0

			DECLARE @sRollTranDtl_C numeric(22,4),
					@sRollTranDtl_S numeric(22,4),
					@sRollTranDtl_I numeric(22,4),
					@sRollTranDtl_CI numeric(22,4),
					@sRollTranDtl_MI numeric(22,4)

			DECLARE @cuNewRowID int, @cuRowID bigint, @cuCompNo int, @cuCageCodeIn varchar(14),@cuTranNo varchar(14),@cuSeqNo int,@cuDate date,@cuShift char(1),
			@cuPeriodCodeIn varchar(14),@cuRollDateTime datetime2(7),@cuCashType varchar(5),@cuRolling numeric(22,4),@cuDailyBal numeric(22,4),
			@cuMthBal numeric(22,4),@cuRemark nvarchar(100),@cuSetType varchar(5), @cuUpdBy bigint, @cuUpdDt datetime2(7),@cuPrtPage int,@cuPrtRow int,@cuRollTranBal numeric(22,4),@cuIOURefNo varchar(50),
			@cuSettleInstantTranNo varchar(20),@cuYear varchar(4),@cuMonth varchar(2),
			@cuAgentCodeIn varchar(14),@cuCageDailyBal numeric(22,4),@cuCageMthBal numeric(22,4),@cuCurrCode varchar(3),@cuFxRate numeric(12,6),@cuIsMthInterestRoll char(1),@cuIsLocalCapital char(1),
			@cuAuthBy bigint,@cuFxRateChip numeric(12,6),
			@cuRollingHKD numeric(22,4),@cuTelbSessionID varchar(35),@cuRollSource varchar(15),@cuGuid varchar(30),@cuArchive varchar(1),@cuSettleCurrCode varchar(3), 
			@cuCardCode nvarchar(5), @cuChipCode varchar(10)
			--,@cuCashAmt NUMERIC(18,4), @cuCapitalAmt NUMERIC(18,4), @cuIOUAmt NUMERIC(18,4), @cuCIOUAmt NUMERIC(18,4), @cuMIOUAmt NUMERIC(18,4)

			--SELECT '##1',
			--	sdb.wRowNum AS wNewRowID, 0 AS RowID, sdh.wCompNo, sdh.wCageCodeIn, sdb.wTranNo, 0 AS wSeqNo, sdh.wDate,
			--		sdh.wShift, sdh.wPeriodCodeIn, sdh.wRollDateTime, 'N' AS wCashType, sdb.wRolling, 0 AS wDailyBal, 0 AS wMthBal,
			--		sdb.wRemark, sdh.wSetType, sdh.wUpdBy, sdh.wUpdDt, 0 AS wPrtPage, 0 AS wPrtRow, sdb.wTotalRolling AS wRollTranBal, '' AS wIOURefNo,
			--		sdb.wSettleInstantTranNo, sdh.wYear, sdh.wMonth, sdh.wAgentCodeIn, 0 AS wCageDailyBal, 0 AS wCageMthBal,
			--		sdh.wCurrCode, sdh.wFxRate, sdh.wIsMthInterestRoll, sdh.wIsLocalCapital, 0 AS wAuthBy, sdh.wFxRateChip,
			--		(sdb.wRolling * sdh.wFxRateChip * sdh.wFxRate) as wRollingHKD, 
			--		'' AS wTelbSessionID, '' AS wRollSource, sdb.wGuid, 'N' AS wArchive, sdh.wSettleCurrCode, sdb.wCashAmt, sdb.wCapitalAmt, sdb.wIOUAmt, sdb.wCIOUAmt, sdb.wMIOUAmt
			--FROM #sDataSet_SetRollTranHdr sdh
			--INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			--WHERE sdb.wRolling <> 0

			--SELECT '##2', * FROM #sDataSet_SetRollTranHdr sdh

			--SELECT '##3', * FROM #sDataSet_SetRollTranBody sdb 
			
			--****************計算RollTranDtl 內的DailyBal, MthBal, CageDailtBal & CageMthBal************************************************************************
			--DECLARE @sDailyBal NUMERIC(22,4), @sMthBal NUMERIC(22,4), @sCageDailyBal NUMERIC(22,4), @sCageMthBal NUMERIC(22,4)

			SELECT sdh.wAgentCodeIn, sdb.wCardCode, sdh.wCurrCode, sdh.wChipCode, SUM(ISNULL(ertd.wRolling,0)) as wRolling, 0 AS wCurSumRolling
			INTO #tmpDailyBal
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			LEFT JOIN dbo.eRollTran ert (NOLOCK) ON sdh.wAgentCodeIn = ert.wAgentCodeIn AND ert.wCardCode = sdb.wCardCode AND ert.wCurrCode = sdh.wCurrCode
			LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ert.wTranNo = ertd.wTranNo AND ertd.wDate = sdh.wDate
			GROUP BY sdh.wAgentCodeIn, sdb.wCardCode, sdh.wCurrCode, sdh.wChipCode

			SELECT sdh.wAgentCodeIn, sdh.wCurrCode, sdh.wChipCode, SUM(ISNULL(ertd.wRolling,0)) as wRolling, 0 AS wCurSumRolling
			INTO #tmpMthBal
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			LEFT JOIN dbo.eRollTran ert (NOLOCK) ON sdh.wAgentCodeIn = ert.wAgentCodeIn AND ert.wCurrCode = sdh.wCurrCode
			LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ert.wTranNo = ertd.wTranNo AND ertd.wYear = sdh.wYear AND ertd.wMonth = sdh.wMonth
			GROUP BY sdh.wAgentCodeIn, sdh.wCurrCode, sdh.wChipCode

			SELECT sdh.wAgentCodeIn, sdb.wCardCode, sdh.wCurrCode, sdh.wChipCode, sdh.wCompNo, SUM(ISNULL(ertd.wRolling,0)) as wRolling, 0 AS wCurSumRolling 
			INTO #tmpCageDailyBal
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			LEFT JOIN dbo.eRollTran ert (NOLOCK) ON sdh.wAgentCodeIn = ert.wAgentCodeIn AND ert.wCardCode = sdb.wCardCode AND ert.wCurrCode = sdh.wCurrCode AND sdh.wCompNo = ert.wCompNo
			LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ert.wTranNo = ertd.wTranNo AND ertd.wDate = sdh.wDate
			GROUP BY sdh.wAgentCodeIn, sdb.wCardCode, sdh.wCurrCode, sdh.wChipCode, sdh.wCompNo

			SELECT sdh.wAgentCodeIn, sdh.wCurrCode, sdh.wChipCode, sdh.wCompNo, SUM(ISNULL(ertd.wRolling,0)) as wRolling, 0 AS wCurSumRolling 
			INTO #tmpCageMthBal
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			LEFT JOIN dbo.eRollTran ert (NOLOCK) ON sdh.wAgentCodeIn = ert.wAgentCodeIn AND ert.wCurrCode = sdh.wCurrCode AND sdh.wCompNo = ert.wCompNo
			LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ert.wTranNo = ertd.wTranNo AND ertd.wYear = sdh.wYear AND ertd.wMonth = sdh.wMonth
			GROUP BY sdh.wAgentCodeIn, sdh.wCurrCode, sdh.wChipCode, sdh.wCompNo

			--********************************While Loop轉碼卡**********************************
			DECLARE @cuSource_RowID bigint, @cuSource_OutstandingAmount NUMERIC(22,4), @cuSource_Type varchar(10), @cuSource_SourceType varchar(15), @cuSource_UsedAmount NUMERIC(22,4), @cuRollType VARCHAR(5),
				@cuSource_RefNo varchar(50)

			DECLARE @sDtlAmount NUMERIC(22,4), @sRollTypeCode varchar(5), @sDtlAmountHKD NUMERIC(22,4)

			----Test 2019-03-26
			--SELECT 
			--	sdb.wRowNum AS wNewRowID, 0 AS RowID, sdh.wCompNo, sdh.wCageCodeIn, sdb.wTranNo, 0 AS wSeqNo, sdh.wDate,
			--		sdh.wShift, sdh.wPeriodCodeIn, sdh.wRollDateTime, 'N' AS wCashType, sdb.wRolling, 0 AS wDailyBal, 0 AS wMthBal,
			--		sdb.wRemark, sdh.wSetType, sdh.wUpdBy, sdh.wUpdDt, 0 AS wPrtPage, 0 AS wPrtRow, sdb.wTotalRolling AS wRollTranBal, '' AS wIOURefNo,
			--		sdb.wSettleInstantTranNo, sdh.wYear, sdh.wMonth, sdh.wAgentCodeIn, 0 AS wCageDailyBal, 0 AS wCageMthBal,
			--		sdh.wCurrCode, sdh.wFxRate, sdh.wIsMthInterestRoll, sdh.wIsLocalCapital, 0 AS wAuthBy, sdh.wFxRateChip,
			--		(sdb.wRolling * sdh.wFxRateChip * sdh.wFxRate) as wRollingHKD, 
			--		'' AS wTelbSessionID, '' AS wRollSource, sdb.wGuid, 'N' AS wArchive, sdh.wSettleCurrCode, 
			--		sdb.wCardCode, sdh.wChipCode
			--		--, sdb.wCashAmt, sdb.wCapitalAmt, sdb.wIOUAmt, sdb.wCIOUAmt, sdb.wMIOUAmt
			--FROM #sDataSet_SetRollTranHdr sdh
			--INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			--WHERE sdb.wRolling <> 0
			----end test

			DECLARE @sSection INT = 0

			DECLARE cuSetRollTranDtl CURSOR FORWARD_ONLY
			FOR
			SELECT 
				sdb.wRowNum AS wNewRowID, 0 AS RowID, sdh.wCompNo, sdh.wCageCodeIn, sdb.wTranNo, 0 AS wSeqNo, sdh.wDate,
					sdh.wShift, sdh.wPeriodCodeIn, sdh.wRollDateTime, 'N' AS wCashType, sdb.wRolling, 0 AS wDailyBal, 0 AS wMthBal,
					sdb.wRemark, sdh.wSetType, sdh.wUpdBy, sdh.wUpdDt, 0 AS wPrtPage, 0 AS wPrtRow, sdb.wTotalRolling AS wRollTranBal, '' AS wIOURefNo,
					sdb.wSettleInstantTranNo, sdh.wYear, sdh.wMonth, sdh.wAgentCodeIn, 0 AS wCageDailyBal, 0 AS wCageMthBal,
					sdh.wCurrCode, sdh.wFxRate, sdh.wIsMthInterestRoll, sdh.wIsLocalCapital, 0 AS wAuthBy, sdh.wFxRateChip,
					(sdb.wRolling * sdh.wFxRateChip * sdh.wFxRate) as wRollingHKD, 
					'' AS wTelbSessionID, '' AS wRollSource, sdb.wGuid, 'N' AS wArchive, sdh.wSettleCurrCode, 
					sdb.wCardCode, sdh.wChipCode
					--, sdb.wCashAmt, sdb.wCapitalAmt, sdb.wIOUAmt, sdb.wCIOUAmt, sdb.wMIOUAmt
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			WHERE (sdb.wRolling <> 0 OR @sIsPokerRoll = 'Y')

			OPEN cuSetRollTranDtl

			FETCH NEXT
			FROM cuSetRollTranDtl
			INTO @cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,@cuShift ,
			@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@cuRolling,@cuDailyBal ,
			@cuMthBal,@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuIOURefNo ,
			@cuSettleInstantTranNo,@cuYear,@cuMonth,
			@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,
			@cuAuthBy ,@cuFxRateChip,
			@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode, @cuCardCode, @cuChipCode
			--, @cuCashAmt, @cuCapitalAmt, @cuIOUAmt, @cuCIOUAmt, @cuMIOUAmt

			WHILE (@@FETCH_STATUS = 0)
			BEGIN
			----test 2019-03-26
			--	SELECT  @cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,@cuShift ,
			--@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@cuRolling,@cuDailyBal ,
			--@cuMthBal,@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuIOURefNo ,
			--@cuSettleInstantTranNo,@cuYear,@cuMonth,
			--@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,
			--@cuAuthBy ,@cuFxRateChip,
			--@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode, @cuCardCode, @cuChipCode
			----end test 2019-03-26
				--add RollTran Section 2019-10-18

				SELECT @sSection = MAX(wSection) FROM dbo.eRollTranDtlSection AS ertds WHERE ertds.wTranNo = @cuTranNo
				DECLARE @sRollTranDtlSectionXML XML

				IF(ISNULL(@sSection,0) <= 0) BEGIN

					SET @sSection = 1;
			
					SET @sRollTranDtlSectionXML = (
						SELECT -1 AS RowID,
							@cuTranNo AS wTranNo,
							dbo.fnUTC8Now() AS wCurDateTime,
							@cuGuid AS wGuid,
							1 AS wSection
					FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC spa.SetRollTranDtlSection @pXML = @sRollTranDtlSectionXML,                 
				             @pActionType = 'I',            -- char(1)
				             @pMainCompNo = @cuCompNo,             -- int
				             @pNonceToken = '',            -- varchar(64)
				             @pErrCode = @pErrCode OUTPUT, -- int
				             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN      
					RAISERROR (@pErrMsg, 16, 1);
				END
					
				END

				IF ISNULL(@pBatchGuid,'') <> '' BEGIN
					IF @sSetType = 'KEY' BEGIN 
					--*****************While Loop Rolling Centre 上的不同source************************
						--SELECT '##4', MIN(tsd.RowID), SUM(tsd.wAmount) - SUM(tsd.wUsedAmount), tsd.wType, tsd.wSourceType , SUM(tsd.wUsedAmount), tsd.wRefNo
						--FROM #tmpSourceDtl tsd
						--GROUP BY tsd.wType, tsd.wSourceType, tsd.wRefNo
						IF OBJECT_ID('tempdb..#tmpSourceDtlRollType') IS NOT NULL 
							DROP TABLE #tmpSourceDtlRollType

						SELECT RowID, wAmount, wUsedAmount, (CASE WHEN tsd.wType IN ('CASH','ECHIP_B') THEN 'C' ELSE 
									(CASE WHEN tsd.wSourceType = 'HOLD_STORE' THEN 'C'  
									 WHEN tsd.wSourceType IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','TIMELY') THEN 'S' 
									 WHEN tsd.wSourceType = 'IOU' THEN 'I'
									 WHEN tsd.wSourceType IN ('CIO','HOLD_MAXIOU') THEN 'CI' 
									 WHEN tsd.wSourceType = 'MTHINT' THEN 'MI' ELSE 'I' END) END) AS wRollType
						INTO #tmpSourceDtlRollType
						FROM #tmpSourceDtl tsd

						SELECT MIN(tsd.RowID), SUM(tsd.wAmount) - SUM(tsd.wUsedAmount) , SUM(tsd.wUsedAmount), tsd.wRollType
						FROM #tmpSourceDtlRollType tsd
						GROUP BY tsd.wRollType
						ORDER BY CASE WHEN tsd.wRollType = 'I' THEN 1
									WHEN tsd.wRollType = 'CI' THEN 2
									WHEN tsd.wRollType = 'C' THEN 3
									WHEN tsd.wRollType = 'S' THEN 4
									ELSE 5 END 

						DECLARE cuSource CURSOR FORWARD_ONLY
						FOR
						SELECT MIN(tsd.RowID), SUM(tsd.wAmount) - SUM(tsd.wUsedAmount) , SUM(tsd.wUsedAmount), tsd.wRollType
						FROM #tmpSourceDtlRollType tsd
						GROUP BY tsd.wRollType
						ORDER BY CASE WHEN tsd.wRollType = 'I' THEN 1
									WHEN tsd.wRollType = 'CI' THEN 2
									WHEN tsd.wRollType = 'C' THEN 3
									WHEN tsd.wRollType = 'S' THEN 4
									ELSE 5 END 

						OPEN cuSource

						FETCH NEXT
						FROM cuSource
						INTO
							@cuSource_RowID, @cuSource_OutstandingAmount, @cuSource_UsedAmount, @cuRollType

						WHILE (@@FETCH_STATUS = 0 AND @cuRolling <> 0)
						BEGIN
							----test 2019-03-26
							--SELECT @cuSource_RowID, @cuSource_OutstandingAmount, @cuSource_UsedAmount, @cuRollType
							--	--End test 2019-03-26
							IF ISNULL(@cuRolling,0) <> 0 BEGIN
								--IF (@cuSource_Type = 'CASH' OR @cuSource_Type = 'ECHIP_B') AND @cuSource_OutstandingAmount >= @cuRolling BEGIN
								IF @cuRollType = 'C' AND @cuSource_OutstandingAmount >= @cuRolling BEGIN
									SET @sDtlAmount = @cuRolling
									SET @sRollTypeCode = 'C'
								--END ELSE IF (@cuSource_Type = 'CASH' OR @cuSource_Type = 'ECHIP_B')  AND @cuSource_OutstandingAmount < @cuRolling BEGIN
								END ELSE IF @cuRollType = 'C'  AND @cuSource_OutstandingAmount < @cuRolling BEGIN
									SET @sDtlAmount = @cuSource_OutstandingAmount
									SET @sRollTypeCode = 'C'
								--END ELSE IF @cuSource_Type IN ('EIOU','ESPIOU') BEGIN
								END ELSE BEGIN
									--IF @cuSource_SourceType = 'HOLD_STORE' BEGIN
									--	IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
									--		SET @sDtlAmount = @cuRolling
									--		SET @sRollTypeCode = 'C'
									--	END 
									--	ELSE BEGIN
									--		SET @sDtlAmount = @cuSource_OutstandingAmount
									--		SET @sRollTypeCode = 'C'
									--	END
									--END
									--ELSE IF @cuSource_SourceType IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','TIMELY') BEGIN
									IF @cuRollType = 'S' BEGIN
										IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
											SET @sDtlAmount = @cuRolling
											SET @sRollTypeCode = 'S'
										END 
										ELSE BEGIN
											SET @sDtlAmount = @cuSource_OutstandingAmount
											SET @sRollTypeCode = 'S'
										END
									END
									--ELSE IF @cuSource_SourceType = 'IOU' BEGIN
									ELSE IF @cuRollType = 'I' BEGIN
										IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
											SET @sDtlAmount = @cuRolling
											SET @sRollTypeCode = 'I'
										END 
										ELSE BEGIN
											SET @sDtlAmount = @cuSource_OutstandingAmount
											SET @sRollTypeCode = 'I'
										END
									END
									--ELSE IF @cuSource_SourceType IN ('CIO','HOLD_MAXIOU') BEGIN
									ELSE IF @cuRollType = 'CI' BEGIN
										IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
											SET @sDtlAmount = @cuRolling
											SET @sRollTypeCode = 'CI'
										END 
										ELSE BEGIN
											SET @sDtlAmount = @cuSource_OutstandingAmount
											SET @sRollTypeCode = 'CI'
										END
									END
									--ELSE IF @cuSource_SourceType = 'MTHINT' BEGIN
									ELSE IF @cuRollType = 'MI' BEGIN
										IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
											SET @sDtlAmount = @cuRolling
											SET @sRollTypeCode = 'MI'
										END 
										ELSE BEGIN
											SET @sDtlAmount = @cuSource_OutstandingAmount
											SET @sRollTypeCode = 'MI'
										END
									END
								END
							END
							
							UPDATE tsd SET 
								tsd.wUsedAmount = tsd.wUsedAmount + @sDtlAmount
							FROM #tmpSourceDtl tsd
							WHERE tsd.RowID = @cuSource_RowID

							IF @sDtlAmount <> 0 BEGIN
								--SELECT '##Dtl@sDtlAmount',@cuRolling,@sDtlAmount, @cuTranNo
								SET @cuRolling = @cuRolling - @sDtlAmount
							END

							SELECT @cuDailyBal = wRolling + tdb.wCurSumRolling + @sDtlAmount
							FROM #tmpDailyBal tdb
							WHERE tdb.wAgentCodeIn = @cuAgentCodeIn AND tdb.wCardCode = @cuCardCode AND tdb.wCurrCode = @cuCurrCode AND tdb.wChipCode = @cuChipCode

							UPDATE tdb SET wCurSumRolling = wCurSumRolling + @sDtlAmount
							FROM #tmpDailyBal tdb
							WHERE tdb.wAgentCodeIn = @cuAgentCodeIn AND tdb.wCardCode = @cuCardCode AND tdb.wCurrCode = @cuCurrCode AND tdb.wChipCode = @cuChipCode

							SELECT @cuMthBal = tmb.wRolling + tmb.wCurSumRolling + @sDtlAmount
							FROM #tmpMthBal tmb
							WHERE tmb.wAgentCodeIn = @cuAgentCodeIn AND tmb.wCurrCode = @cuCurrCode AND tmb.wChipCode = @cuChipCode

							UPDATE tmb SET wCurSumRolling = wCurSumRolling + @sDtlAmount
							FROM #tmpMthBal tmb
							WHERE tmb.wAgentCodeIn = @cuAgentCodeIn  AND tmb.wCurrCode = @cuCurrCode AND tmb.wChipCode = @cuChipCode

							SELECT @cuCageDailyBal = tcdb.wRolling + tcdb.wCurSumRolling + @sDtlAmount
							FROM #tmpCageDailyBal tcdb
							WHERE tcdb.wAgentCodeIn = @cuAgentCodeIn AND tcdb.wCardCode = @cuCardCode AND tcdb.wCurrCode = @cuCurrCode AND tcdb.wChipCode = @cuChipCode

							UPDATE tcdb SET wCurSumRolling = wCurSumRolling + @sDtlAmount
							FROM #tmpCageDailyBal tcdb
							WHERE tcdb.wAgentCodeIn = @cuAgentCodeIn AND tcdb.wCardCode = @cuCardCode AND tcdb.wCurrCode = @cuCurrCode AND tcdb.wChipCode = @cuChipCode

							SELECT @cuCageMthBal = tcmb.wRolling + tcmb.wCurSumRolling + @sDtlAmount
							FROM #tmpCageMthBal tcmb
							WHERE tcmb.wAgentCodeIn = @cuAgentCodeIn AND tcmb.wCurrCode = @cuCurrCode AND tcmb.wChipCode = @cuChipCode

							UPDATE tcmb SET wCurSumRolling = wCurSumRolling + @sDtlAmount
							FROM #tmpCageMthBal tcmb
							WHERE tcmb.wAgentCodeIn = @cuAgentCodeIn AND tcmb.wCurrCode = @cuCurrCode AND tcmb.wChipCode = @cuChipCode

							SET @cuRollTranBal = (@cuRollTranBal + @sDtlAmount)

							SET @sDtlAmountHKD = (@sDtlAmount * @cuFxRateChip * @cuFxRate)

							IF @sDtlAmount <> 0 BEGIN
								INSERT INTO #tmpRollTranDtl
								(
								    wNewRowID,RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,
									wShift,wPeriodCodeIn,wRollDateTime,wCashType,wRolling,wDailyBal,wMthBal,
									wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,wIOURefNo,
									wSettleInstantTranNo,wYear,wMonth,wAgentCodeIn,wCageDailyBal,wCageMthBal,
									wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital,wAuthBy,wFxRateChip,
									wRollingHKD,wTelbSessionID,wRollSource,wGuid,wArchive,wSettleCurrCode,
									wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOUAmt,wRollTypeCode, wSection
								)VALUES(
									@sNewRollTranDtlRID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,
									@cuShift ,@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@sDtlAmount,@cuDailyBal ,@cuMthBal,
									@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal , @cuSource_RefNo ,
									@cuSettleInstantTranNo,@cuYear,@cuMonth,@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,
									@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,@cuAuthBy ,@cuFxRateChip,
									@sDtlAmountHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode, 
									(CASE WHEN @sRollTypeCode = 'C' THEN @sDtlAmount ELSE 0 END), 
									(CASE WHEN @sRollTypeCode = 'S' THEN @sDtlAmount ELSE 0 END),
									(CASE WHEN @sRollTypeCode = 'I' THEN @sDtlAmount ELSE 0 END),
									(CASE WHEN @sRollTypeCode = 'CI' THEN @sDtlAmount ELSE 0 END),
									(CASE WHEN @sRollTypeCode = 'MI' THEN @sDtlAmount ELSE 0 END),
									@sRollTypeCode, @sSection
								)
							END

							--SELECT '##5',
							--@cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,
							--	@cuShift ,@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@sDtlAmount,@cuDailyBal ,@cuMthBal,
							--	@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuSource_RefNo ,
							--	@cuSettleInstantTranNo,@cuYear,@cuMonth,@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,
							--	@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,@cuAuthBy ,@cuFxRateChip,
							--	@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode, 
							--	(CASE WHEN @sRollTypeCode = 'C' THEN @sDtlAmount ELSE 0 END), 
							--	(CASE WHEN @sRollTypeCode = 'S' THEN @sDtlAmount ELSE 0 END),
							--	(CASE WHEN @sRollTypeCode = 'I' THEN @sDtlAmount ELSE 0 END),
							--	(CASE WHEN @sRollTypeCode = 'CI' THEN @sDtlAmount ELSE 0 END),
							--	(CASE WHEN @sRollTypeCode = 'MI' THEN @sDtlAmount ELSE 0 END),
							--	@sRollTypeCode

							/*
							計算本次轉碼的轉碼比例, 因為是Batch 轉碼, 所以轉碼比例不是以Dtl 的source 做計算
							而是以整個Batch 的本次加彩比例做計數, 同時轉碼也是以Batch 比例
							*/
							--20190501 0022 edit
							--SET @sRollTranDtl_C = ROUND(@sDtlAmount * @sRollingSourceRatio_C,-4);
							--SET @sRollTranDtl_S = ROUND(@sDtlAmount * @sRollingSourceRatio_S,-4);
							--SET @sRollTranDtl_I = ROUND(@sDtlAmount * @sRollingSourceRatio_I,-4);
							--SET @sRollTranDtl_CI = ROUND(@sDtlAmount * @sRollingSourceRatio_CI,-4);
							--SET @sRollTranDtl_MI = ROUND(@sDtlAmount * @sRollingSourceRatio_MI,-4);
							SET @sRollTranDtl_C = (CASE WHEN @sRollTypeCode = 'C' THEN @sDtlAmount ELSE 0 END);
							SET @sRollTranDtl_S = (CASE WHEN @sRollTypeCode = 'S' THEN @sDtlAmount ELSE 0 END);
							SET @sRollTranDtl_I = (CASE WHEN @sRollTypeCode = 'I' THEN @sDtlAmount ELSE 0 END);
							SET @sRollTranDtl_CI = (CASE WHEN @sRollTypeCode = 'CI' THEN @sDtlAmount ELSE 0 END);
							SET @sRollTranDtl_MI = (CASE WHEN @sRollTypeCode = 'MI' THEN @sDtlAmount ELSE 0 END);

							----test 2019-03-26
							--SELECT @sDtlAmount

							IF @sRollTranDtl_I > @sRollingSource_I - @sRollingSource_I_Used BEGIN
								SET @sRollTranDtl_I = @sRollingSource_I - @sRollingSource_I_Used
							END

							IF @sRollTranDtl_CI > @sRollingSource_CI - @sRollingSource_CI_Used BEGIN
								SET @sRollTranDtl_CI = @sRollingSource_CI - @sRollingSource_CI_Used
							END

							IF @sRollTranDtl_C > @sRollingSource_C - @sRollingSource_C_Used BEGIN
								SET @sRollTranDtl_C = @sRollingSource_C - @sRollingSource_C_Used
							END

							IF @sRollTranDtl_S > @sRollingSource_S - @sRollingSource_S_Used BEGIN
								SET @sRollTranDtl_S = @sRollingSource_S - @sRollingSource_S_Used
							END

							IF @sRollTranDtl_MI > @sRollingSource_MI - @sRollingSource_MI_Used BEGIN
								SET @sRollTranDtl_MI = @sRollingSource_MI - @sRollingSource_MI_Used
							END

							IF (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI <> @sDtlAmount) BEGIN
								IF @sRollingSourceRatio_I > 0 BEGIN
									IF (@sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_CI + @sRollTranDtl_MI) <= (@sRollingSource_I - @sRollingSource_I_Used)) BEGIN
										SET @sRollTranDtl_I = @sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_CI + @sRollTranDtl_MI)
									END
									ELSE BEGIN
										SET @sRollTranDtl_I = (@sRollingSource_I - @sRollingSource_I_Used)
									END
								END
							END

							IF (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI <> @sDtlAmount) BEGIN
								IF @sRollingSourceRatio_CI > 0 BEGIN
									IF (@sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_MI) <= (@sRollingSource_I - @sRollingSource_I_Used)) BEGIN
										SET @sRollTranDtl_CI = @sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_MI)
									END
									ELSE BEGIN
										SET @sRollTranDtl_CI = (@sRollingSource_CI - @sRollingSource_CI_Used)
									END
								END
							END

							IF (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI <> @sDtlAmount) BEGIN
								IF @sRollingSourceRatio_C > 0 BEGIN
									IF(@sDtlAmount - (@sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI) <= (@sRollingSource_C - @sRollingSource_C_Used)) BEGIN
										SET @sRollTranDtl_C = @sDtlAmount - (@sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI)
									END
									ELSE BEGIN
										SET @sRollTranDtl_C = (@sRollingSource_C - @sRollingSource_C_Used)
									END
								END
							END

							IF (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI <> @sDtlAmount) BEGIN
								IF @sRollingSourceRatio_S > 0 BEGIN
									IF (@sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI) <= (@sRollingSource_S - @sRollingSource_S_Used)) BEGIN
										SET @sRollTranDtl_S = @sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI)
									END
									ELSE BEGIN
										SET @sRollTranDtl_S = (@sRollingSource_S - @sRollingSource_S_Used)
									END
								END
							END

							IF (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI <> @sDtlAmount) BEGIN 
								IF @sRollingSourceRatio_MI > 0 BEGIN
									IF (@sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI) <= (@sRollingSource_MI - @sRollingSource_MI_Used)) BEGIN
										SET @sRollTranDtl_MI = @sDtlAmount - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI)
									END
									ELSE BEGIN
										SET @sRollTranDtl_MI = (@sRollingSource_MI - @sRollingSource_MI_Used)
									END
								END
							END

							IF @sDtlAmount <> 0 BEGIN
								INSERT INTO #tmpRollTranDtlRatio
								(
								    wNewRowID,
								    RowID,wReferRID,wRollTypeCode,wRollInput,
								    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
								)SELECT 0 AS wNewRowID,
									0 AS RowID, @sNewRollTranDtlRID AS wReferRID, 'C' AS wRollTypeCode, @sRollTranDtl_C AS wRollInput,
									@sRollTranDtl_C AS wRollRatio, /*@sRollingSourceRatio_C*/@sTotalRollRatio_C AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
								FROM #sDataSet_SetRollTranHdr sdh

								INSERT INTO #tmpRollTranDtlRatio
								(
								    wNewRowID,
								    RowID,wReferRID,wRollTypeCode,wRollInput,
								    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
								)SELECT 0 AS wNewRowID,
									0 AS RowID, @sNewRollTranDtlRID AS wReferRID, 'I' AS wRollTypeCode, @sRollTranDtl_I AS wRollInput,
									@sRollTranDtl_I AS wRollRatio, /*@sRollingSourceRatio_I*/@sTotalRollRatio_I AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
								FROM #sDataSet_SetRollTranHdr sdh

								INSERT INTO #tmpRollTranDtlRatio
								(
								    wNewRowID,
								    RowID,wReferRID,wRollTypeCode,wRollInput,
								    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
								)SELECT 0 AS wNewRowID,
									0 AS RowID, @sNewRollTranDtlRID AS wReferRID, 'CI' AS wRollTypeCode, @sRollTranDtl_CI AS wRollInput,
									@sRollTranDtl_CI AS wRollRatio, /*@sRollingSourceRatio_CI*/@sTotalRollRatio_CI AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
								FROM #sDataSet_SetRollTranHdr sdh

								INSERT INTO #tmpRollTranDtlRatio
								(
								    wNewRowID,
								    RowID,wReferRID,wRollTypeCode,wRollInput,
								    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
								)SELECT 0 AS wNewRowID,
									0 AS RowID, @sNewRollTranDtlRID AS wReferRID, 'S' AS wRollTypeCode, @sRollTranDtl_S AS wRollInput,
									@sRollTranDtl_S AS wRollRatio, /*@sRollingSourceRatio_S*/@sTotalRollRatio_S AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
								FROM #sDataSet_SetRollTranHdr sdh

								INSERT INTO #tmpRollTranDtlRatio
								(
								    wNewRowID,
								    RowID,wReferRID,wRollTypeCode,wRollInput,
								    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
								)SELECT 0 AS wNewRowID,
									0 AS RowID, @sNewRollTranDtlRID AS wReferRID, 'MI' AS wRollTypeCode, @sRollTranDtl_MI AS wRollInput,
									@sRollTranDtl_MI AS wRollRatio, /*@sRollingSourceRatio_MI*/@sTotalRollRatio_MI AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
								FROM #sDataSet_SetRollTranHdr sdh
							END
							--@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI
							SET @sRollingSource_C_Used = @sRollingSource_C_Used + @sRollTranDtl_C
							SET @sRollingSource_S_Used = @sRollingSource_S_Used + @sRollTranDtl_S
							SET @sRollingSource_I_Used = @sRollingSource_I_Used + @sRollTranDtl_I
							SET @sRollingSource_CI_Used = @sRollingSource_CI_Used + @sRollTranDtl_CI
							SET @sRollingSource_MI_Used = @sRollingSource_MI_Used + @sRollTranDtl_MI

							SET @sNewRollTranDtlRID = @sNewRollTranDtlRID + 1;

							FETCH NEXT FROM cuSource INTO @cuSource_RowID, @cuSource_OutstandingAmount, @cuSource_UsedAmount, @cuRollType--@cuSource_Type, @cuSource_SourceType, @cuSource_UsedAmount, @cuSource_RefNo
						END

						CLOSE cuSource

						DEALLOCATE cuSource
						--SELECT 'T1KEY',@sTotalRollRatio_C,@sTotalRollRatio_I,@sTotalRollRatio_CI,@sTotalRollRatio_S,@sTotalRollRatio_MI
					END--Set Type Key
					ELSE BEGIN -- SetType = NORM
						DECLARE @sDtlRolling NUMERIC(18,4) = @cuRolling

						IF ISNULL(@sTotalSource_NNChip,0) <> 0 BEGIN
							SET @cuRolling = 0
						END

						SELECT @cuDailyBal = wRolling + tdb.wCurSumRolling + @cuRolling
						FROM #tmpDailyBal tdb
						WHERE tdb.wAgentCodeIn = @cuAgentCodeIn AND tdb.wCardCode = @cuCardCode AND tdb.wCurrCode = @cuCurrCode AND tdb.wChipCode = @cuChipCode

						UPDATE tdb SET wCurSumRolling = wCurSumRolling + @cuRolling
						FROM #tmpDailyBal tdb
						WHERE tdb.wAgentCodeIn = @cuAgentCodeIn AND tdb.wCardCode = @cuCardCode AND tdb.wCurrCode = @cuCurrCode AND tdb.wChipCode = @cuChipCode

						SELECT @cuMthBal = tmb.wRolling + tmb.wCurSumRolling + @cuRolling
						FROM #tmpMthBal tmb
						WHERE tmb.wAgentCodeIn = @cuAgentCodeIn AND tmb.wCurrCode = @cuCurrCode AND tmb.wChipCode = @cuChipCode

						UPDATE tmb SET wCurSumRolling = wCurSumRolling + @cuRolling
						FROM #tmpMthBal tmb
						WHERE tmb.wAgentCodeIn = @cuAgentCodeIn  AND tmb.wCurrCode = @cuCurrCode AND tmb.wChipCode = @cuChipCode

						SELECT @cuCageDailyBal = tcdb.wRolling + tcdb.wCurSumRolling + @cuRolling
						FROM #tmpCageDailyBal tcdb
						WHERE tcdb.wAgentCodeIn = @cuAgentCodeIn AND tcdb.wCardCode = @cuCardCode AND tcdb.wCurrCode = @cuCurrCode AND tcdb.wChipCode = @cuChipCode

						UPDATE tcdb SET wCurSumRolling = wCurSumRolling + @cuRolling
						FROM #tmpCageDailyBal tcdb
						WHERE tcdb.wAgentCodeIn = @cuAgentCodeIn AND tcdb.wCardCode = @cuCardCode AND tcdb.wCurrCode = @cuCurrCode AND tcdb.wChipCode = @cuChipCode

						SELECT @cuCageMthBal = tcmb.wRolling + tcmb.wCurSumRolling + @cuRolling
						FROM #tmpCageMthBal tcmb
						WHERE tcmb.wAgentCodeIn = @cuAgentCodeIn AND tcmb.wCurrCode = @cuCurrCode AND tcmb.wChipCode = @cuChipCode

						UPDATE tcmb SET wCurSumRolling = wCurSumRolling + @cuRolling
						FROM #tmpCageMthBal tcmb
						WHERE tcmb.wAgentCodeIn = @cuAgentCodeIn AND tcmb.wCurrCode = @cuCurrCode AND tcmb.wChipCode = @cuChipCode

						SET @cuRollTranBal = (@cuRollTranBal + @cuRolling)

						INSERT INTO #tmpRollTranDtl
						(
						    wNewRowID,RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,
							wShift,wPeriodCodeIn,wRollDateTime,wCashType,wRolling,wDailyBal,wMthBal,
							wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,wIOURefNo,
							wSettleInstantTranNo,wYear,wMonth,wAgentCodeIn,wCageDailyBal,wCageMthBal,
							wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital,wAuthBy,wFxRateChip,
							wRollingHKD,wTelbSessionID,wRollSource,wGuid,wArchive,wSettleCurrCode, wSection
						)VALUES(
							@cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,
							@cuShift ,@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@sDtlRolling,@cuDailyBal ,@cuMthBal,
							@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuIOURefNo ,
							@cuSettleInstantTranNo,@cuYear,@cuMonth,@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,
							@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,@cuAuthBy ,@cuFxRateChip,
							@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode, @sSection
						)

						--IF ISNULL(@sTotalSource_NNChip,0) <> 0 BEGIN
						--	set @sRollTranDtl_C = @sTotalRollRatio_C
						--	set @sRollTranDtl_S = @sTotalRollRatio_S
						--	set @sRollTranDtl_I = @sTotalRollRatio_I
						--	set @sRollTranDtl_CI = @sTotalRollRatio_CI
						--	set @sRollTranDtl_MI = @sTotalRollRatio_MI
						--END

						set @sRollTranDtl_C = round(@cuRolling * @sTotalRollRatio_C , -4)
						set @sRollTranDtl_S = round(@cuRolling * @sTotalRollRatio_S, -4)
						set @sRollTranDtl_I = round(@cuRolling * @sTotalRollRatio_I, -4)
						set @sRollTranDtl_CI = round(@cuRolling * @sTotalRollRatio_CI, -4)
						set @sRollTranDtl_MI = round(@cuRolling * @sTotalRollRatio_MI, -4)

						if round(@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI - @cuRolling, 0) > 0 begin
							if @sTotalRollRatio_C > 0 begin
								set @sRollTranDtl_C = @cuRolling - (@sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI)
							end
							ELSE IF @sTotalRollRatio_S > 0 begin
								set @sRollTranDtl_S = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI)
							end
							ELSE IF @sTotalRollRatio_I > 0 begin
								set @sRollTranDtl_I = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_CI + @sRollTranDtl_MI)
							end
							ELSE IF @sTotalRollRatio_CI > 0 begin
								set @sRollTranDtl_CI = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_MI)
							END
						    ELSE IF @sTotalRollRatio_MI > 0 BEGIN
								SET @sRollTranDtl_MI = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI)
							END
						END
						ELSE IF ROUND(@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI - @cuRolling, 0) < 0 BEGIN
							IF @sTotalRollRatio_I > 0 begin
								set @sRollTranDtl_I = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_CI + @sRollTranDtl_MI)
							end
							ELSE IF @sTotalRollRatio_CI > 0 begin
								set @sRollTranDtl_CI = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_MI)
							end
							ELSE IF @sTotalRollRatio_C > 0 begin
								set @sRollTranDtl_C = @cuRolling - (@sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI)
							end
							ELSE IF @sTotalRollRatio_S > 0 begin
								set @sRollTranDtl_S = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_I + @sRollTranDtl_CI + @sRollTranDtl_MI)
							END
						    ELSE IF @sTotalRollRatio_MI > 0 BEGIN
								SET @sRollTranDtl_MI = @cuRolling - (@sRollTranDtl_C + @sRollTranDtl_S + @sRollTranDtl_I + @sRollTranDtl_CI)
							END
						END


						INSERT INTO #tmpRollTranDtlRatio
						(
						    wNewRowID,
						    RowID,wReferRID,wRollTypeCode,wRollInput,
						    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
						)SELECT 0 AS wNewRowID,
							0 AS RowID, @cuNewRowID AS wReferRID, 'C' AS wRollTypeCode, 0 AS wRollInput,
							@sRollTranDtl_C AS wRollRatio, /*@sTotalRollRatio_C*/@sTotalRollRatio_C AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
						FROM #sDataSet_SetRollTranHdr sdh

						INSERT INTO #tmpRollTranDtlRatio
						(
						    wNewRowID,
						    RowID,wReferRID,wRollTypeCode,wRollInput,
						    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
						)SELECT 0 AS wNewRowID,
							0 AS RowID, @cuNewRowID AS wReferRID, 'I' AS wRollTypeCode, 0 AS wRollInput,
							@sRollTranDtl_I AS wRollRatio, /*@sTotalRollRatio_I*/@sTotalRollRatio_I AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
						FROM #sDataSet_SetRollTranHdr sdh

						INSERT INTO #tmpRollTranDtlRatio
						(
						    wNewRowID,
						    RowID,wReferRID,wRollTypeCode,wRollInput,
						    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
						)SELECT 0 AS wNewRowID,
							0 AS RowID, @cuNewRowID AS wReferRID, 'CI' AS wRollTypeCode, 0 AS wRollInput,
							@sRollTranDtl_CI AS wRollRatio, /*@sTotalRollRatio_CI*/@sTotalRollRatio_CI AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
						FROM #sDataSet_SetRollTranHdr sdh

						INSERT INTO #tmpRollTranDtlRatio
						(
						    wNewRowID,
						    RowID,wReferRID,wRollTypeCode,wRollInput,
						    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
						)SELECT 0 AS wNewRowID,
							0 AS RowID, @cuNewRowID AS wReferRID, 'S' AS wRollTypeCode, 0 AS wRollInput,
							@sRollTranDtl_S AS wRollRatio, /*@sTotalRollRatio_S*/@sTotalRollRatio_S AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
						FROM #sDataSet_SetRollTranHdr sdh

						INSERT INTO #tmpRollTranDtlRatio
						(
						    wNewRowID,
						    RowID,wReferRID,wRollTypeCode,wRollInput,
						    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
						)SELECT 0 AS wNewRowID,
							0 AS RowID, @cuNewRowID AS wReferRID, 'MI' AS wRollTypeCode, 0 AS wRollInput,
							@sRollTranDtl_MI AS wRollRatio, /*@sTotalRollRatio_MI*/@sTotalRollRatio_MI AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
						FROM #sDataSet_SetRollTranHdr sdh

						--SELECT 'T1NORM',@sTotalRollRatio_C,@sTotalRollRatio_I,@sTotalRollRatio_CI,@sTotalRollRatio_S,@sTotalRollRatio_MI
					END --SetType = NORM
				END --BATCH GUID
					--*******************END While Loop Rolling Centre 上的不同source************************

				--SELECT '1977', * FROM #tmpRollTranDtlRatio

				fetch next from cuSetRollTranDtl into @cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,@cuShift ,
					@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@cuRolling,@cuDailyBal ,
					@cuMthBal,@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuIOURefNo ,
					@cuSettleInstantTranNo,@cuYear,@cuMonth,
					@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,
					@cuAuthBy ,@cuFxRateChip,
					@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode,@cuCardCode,@cuChipCode
					--, @cuCashAmt, @cuCapitalAmt, @cuIOUAmt, @cuCIOUAmt, @cuMIOUAmt
			END

			CLOSE cuSetRollTranDtl

			DEALLOCATE cuSetRollTranDtl
			----test 2019-03-26
			--SELECT '1993',* FROM #tmpRollTranDtl
			--SELECT * FROM #tmpRollTranDtlRatio

			--*********************END While Loop轉碼卡******************************

			--SELECT '##6', * FROM #tmpRollTranDtl

				--INSERT INTO #tmpRollTranDtl
				--(
				--    wNewRowID,RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,
				--	wShift,wPeriodCodeIn,wRollDateTime,wCashType,wRolling,wDailyBal,wMthBal,
				--	wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,wIOURefNo,
				--	wSettleInstantTranNo,wYear,wMonth,wAgentCodeIn,wCageDailyBal,wCageMthBal,
				--	wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital,wAuthBy,wFxRateChip,
				--	wRollingHKD,wTelbSessionID,wRollSource,wGuid,wArchive,wSettleCurrCode
				--)
				--SELECT sdb.wRowNum AS wNewRowID, 0 AS RowID, sdh.wCompNo, sdh.wCageCodeIn, sdb.wTranNo, 0 AS wSeqNo, sdh.wDate,
				--	sdh.wShift, sdh.wPeriodCodeIn, sdh.wRollDateTime, 'N' AS wCashType, sdb.wRolling, 0 AS wDailyBal, 0 AS wMthBal,
				--	sdb.wRemark, sdb.wSetType, sdh.wUpdBy, sdh.wUpdDt, 0 AS wPrtPage, 0 AS wPrtRow, sdb.wTotalRolling AS wRollTranBal, '' AS wIOURefNo,
				--	sdb.wSettleInstantTranNo, sdh.wYear, sdh.wMonth, sdh.wAgentCodeIn, 0 AS wCageDailyBal, 0 AS wCageMthBal,
				--	sdh.wCurrCode, sdh.wFxRate, sdh.wIsMthInterestRoll, sdh.wIsLocalCapital, 0 AS wAuthBy, sdh.wFxRateChip,
				--	(sdb.wRolling * sdh.wFxRateChip * sdh.wFxRate) as wRollingHKD, 
				--	'' AS wTelbSessionID, '' AS wRollSource, sdb.wGuid, 'N' AS wArchive, sdh.wSettleCurrCode
				--FROM #sDataSet_SetRollTranHdr sdh
				--INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
				--WHERE sdb.wRolling <> 0
				
				--;WITH cteRollTranDetail AS (
				--	SELECT ertd.wTranNo , MAX(ISNULL(ertd.wSeqNo,0)) + 1 AS wSeqNo
				--	FROM #tmpRollTranDtl trtd 
				--	LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON trtd.wTranNo = ertd.wTranNo
				--	GROUP BY ertd.wTranNo
				--)
				--UPDATE trtd SET 
				--	trtd.wSeqNo = crtd.wSeqNo
				--FROM #tmpRollTranDtl trtd 
				--INNER JOIN cteRollTranDetail crtd ON crtd.wTranNo = trtd.wTranNo
			DECLARE 
				@sRollTranDtlXML			XML,
				@sRollTranDtlRID			BIGINT,
				@sRollTranDtlErrorCode		INT,
				@sRollTranDtlErrorMsg		NVARCHAR(100)

			--Set SeqNo
			UPDATE  trtd SET trtd.wSeqNo=ertd.wSeqNo
			FROM  #tmpRollTranDtl trtd INNER JOIN  dbo.eRollTranDtl ertd WITH (NOLOCK) ON  ertd.RowID= trtd.RowID;

			DECLARE @maxSeqNo INT=0;
			--SELECT @maxSeqNo = ISNULL(MAX(ertd.wSeqNo),0) 
			SELECT ISNULL(MAX(ertd.wSeqNo),0) AS wMaxSeqNo, 0 AS wNum, trtd.wTranNo
			INTO #tmpRollTranDtlSeq
			FROM #tmpRollTranDtl trtd 
			LEFT JOIN dbo.eRollTranDtl ertd WITH (NOLOCK) ON trtd.wTranNo = ertd.wTranNo
			GROUP BY trtd.wTranNo

			DECLARE @cuSeqTranNo VARCHAR(14), @cuMaxSeqNo INT
			DECLARE cuSeqRollTranNo CURSOR FORWARD_ONLY
			FOR
			SELECT 
				rtd.wTranNo, rtd.wMaxSeqNo
			FROM #tmpRollTranDtlSeq rtd
			
			OPEN cuSeqRollTranNo
			FETCH NEXT
			FROM cuSeqRollTranNo
			INTO @cuSeqTranNo, @cuMaxSeqNo
			
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				DECLARE @num INT = 0

				UPDATE trtd SET 
					trtd.wSeqNo = (@num + @cuMaxSeqNo),
					@num = @num + 1				
				FROM #tmpRollTranDtl trtd
				WHERE trtd.wTranNo = @cuSeqTranNo

				FETCH next from cuSeqRollTranNo into @cuSeqTranNo, @cuMaxSeqNo
			END
			
			CLOSE cuSeqRollTranNo
			
			DEALLOCATE cuSeqRollTranNo

			IF (SELECT COUNT(*) FROM #tmpRollTranDtl GROUP BY wSeqNo,wTranNo HAVING COUNT(*) > 1) > 0
			BEGIN
				RAISERROR (N'重覆轉碼', 16, 1);
			END 

			--SELECT '###tmpRollTranDtl',* FROM #tmpRollTranDtl

			DECLARE cuRollTranDtl CURSOR FORWARD_ONLY
			FOR
			SELECT 
				trtd.wNewRowID
			FROM #tmpRollTranDtl trtd

			OPEN cuRollTranDtl

			FETCH NEXT
			FROM cuRollTranDtl
			INTO @wNewRowID

			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				
				--SELECT '2096', * FROM #tmpRollTranDtl

				SET @sRollTranDtlXML = 
				(SELECT 
				trtd.RowID,trtd.wCompNo,trtd.wCageCodeIn,trtd.wTranNo,trtd.wSeqNo,trtd.wDate,
				trtd.wShift,trtd.wPeriodCodeIn,trtd.wRollDateTime,trtd.wCashType,
				(CASE WHEN ISNULL(@sTotalSource_NNChip,0) <> 0 THEN 0 ELSE trtd.wRolling END) AS wRolling,
				trtd.wDailyBal,trtd.wMthBal,
				CASE WHEN ISNULL(et.wProgramCentreRID,0)=0 then trtd.wRemark ELSE trtd.wRemark + N'(Program 生成轉碼)'END AS wRemark,
				trtd.wSetType,trtd.wUpdBy,trtd.wUpdDt,trtd.wPrtPage,trtd.wPrtRow,trtd.wRollTranBal,trtd.wIOURefNo,
				trtd.wSettleInstantTranNo,trtd.wYear,trtd.wMonth,trtd.wAgentCodeIn,trtd.wCageDailyBal,trtd.wCageMthBal,
				trtd.wCurrCode,trtd.wFxRate,trtd.wIsMthInterestRoll,trtd.wIsLocalCapital,trtd.wAuthBy,trtd.wFxRateChip,
				(CASE WHEN ISNULL(@sTotalSource_NNChip,0) <> 0 THEN 0 ELSE trtd.wRollingHKD END) AS wRollingHKD,
				trtd.wTelbSessionID,trtd.wRollSource,trtd.wGuid,trtd.wArchive,trtd.wSettleCurrCode, trtd.wSection
				FROM #tmpRollTranDtl trtd 
				LEFT JOIN RollsMary.dbo.eRollTran et ON et.wTranNo = trtd.wTranNo
				WHERE trtd.wNewRowID = @wNewRowID
				FOR XML RAW('Record'), ROOT('DataSet'))

				--SELECT '2109', @sRollTranDtlXML

				EXEC [spa].[SetRollTranDtl]
				@pXML = @sRollTranDtlXML,
				@pActionType = 'I',
				@pMainCompNo = @pMainCompNo,
				@pNonceToken = '', 
				@pRtnTable = 'N',
				@pRtnRowID = @sRollTranDtlRID OUTPUT,
				@pErrCode = @sRollTranDtlErrorCode OUTPUT,
				@pErrMsg = @sRollTranDtlErrorMsg OUTPUT

				--SELECT 'line2097', @sRollTranDtlXML

				IF @sRollTranDtlErrorCode > 0 BEGIN      
					RAISERROR (@sRollTranDtlErrorMsg, 16, 1);
				END

				UPDATE trtd SET
					trtd.RowID = @sRollTranDtlRID
				FROM #tmpRollTranDtl trtd 
				WHERE trtd.wNewRowID = @wNewRowID

				UPDATE trtdr SET
					trtdr.wReferRID = @sRollTranDtlRID
				FROM #tmpRollTranDtlRatio trtdr
				WHERE trtdr.wReferRID = @wNewRowID
				--SELECT '##7', @sRollTranDtlRID, @sRollTranDtlErrorCode, @sRollTranDtlErrorMsg

				fetch next from cuRollTranDtl into @wNewRowID
			END

			CLOSE cuRollTranDtl

			DEALLOCATE cuRollTranDtl
			
			--==============================Insert eRollTranDtlOperate==========================================================
			INSERT INTO dbo.eRollTranDtlOperate (
				wTranNo,
				wReferRID,
				wOperateTranRefNo,
				wOperateTranDtlRID,
				wUpdBy,
				wUpdDt,
				wArchive
				)
			SELECT 
				ert.wTranNo,
				ertd.RowID,
				ert.wRefNoOperate,
				154713,
				ertd.wUpdBy,
				SYSDATETIME(), -- wUpdDt - datetime2(7)
				'N'
			FROM #tmpRollTran AS ert
			INNER JOIN #tmpRollTranDtl AS ertd
				ON ertd.wTranNo = ert.wTranNo AND ertd.wSeqNo = 1
			INNER JOIN #DataSet_SetOp AS dsso ON ert.wRefNoOperate LIKE '%'+dsso.wRefNo+'%'
					
			--SELECT '##8', * FROM  #tmpSourceDtl

			--SELECT '##9', 0 AS RowID, 
			--	trtd.wCompNo AS wCompNo,
			--	trtd.wCageCodeIn, 
			--	trtd.wRollDateTime AS wCurDateTime,
			--	@pBatchGuid,
			--	trtd.wGuid AS wGuid,
			--	trtd.RowID AS wRefRid,
			--	trtd.wTranNo AS wRefNo,
			--	'ROLLING' AS wType,
			--	'' AS wTranType,
			--	trtd.wCurrCode,
			--	trtd.wRolling,
			--	0 AS wTotSetAmt,
			--	trtd.wRollTypeCode AS wSourceType,
			--	'' AS wStatus,
			--	NULL AS wRemark,
			--	NULL AS wCurrCode_Org,
			--	1 AS wFxRate,
			--	NULL AS wCompNo_Org,
			--	NULL AS wCageCodeIn_Org 
			--FROM #tmpRollTranDtl trtd

			--=================** Insert RollTranDtlIOU==================================
			IF (SELECT COUNT(1)  
			FROM dbo.eRollingCentreDtl ercd (NOLOCK)
			WHERE ercd.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
			AND ercd.wStatus = 'O' AND ISNULL(ercd.wTranType,'') IN ('CIO','IO','SO')
			AND ercd.wType = 'EIOU'			
			) > 0
			BEGIN

				;WITH cteiou AS (
					SELECT ercd.wRefNo
					FROM dbo.eRollingCentreDtl ercd (NOLOCK)
					WHERE ercd.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
					AND ercd.wStatus = 'O' AND ISNULL(ercd.wTranType,'') IN ('CIO','IO','SO')
					AND ercd.wType = 'EIOU'
				)
				SELECT 
				   ROW_NUMBER() OVER(ORDER BY RowID) AS wRowNum,
				   CAST(0 AS BIGINT) AS RowID,
				   wTranNo,
				   RowID AS wReferRID,
				   iou.wRefNo AS wIOURefNo
				INTO #sRollTranDtlIOU
				FROM #tmpRollTranDtl dtl
				INNER JOIN cteiou iou
				ON 1 = 1
				WHERE wSetType = 'KEY'


				DECLARE @sRecCount INT = 0, @sRuningIndex INT = 1, @sRowID BIGINT
				SELECT @sRecCount = COUNT(*) FROM #sRollTranDtlIOU
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, 'eRollTranDtlIOU', @sRowID OUTPUT

					UPDATE #sRollTranDtlIOU SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END  

				INSERT INTO dbo.eRollTranDtlIOU
				(
				    RowID,
				    wTranNo,
				    wReferRID,
				    wIOURefNo
				)
				SELECT RowID,
                       wTranNo,
                       wReferRID,
                       wIOURefNo 
				FROM #sRollTranDtlIOU
			END

			----------------------------------------------------------------------------------------------------

		--=================** Insert Rolling Centre==================================
			IF ISNULL(@pBatchGuid,'') <> '' BEGIN
				DECLARE @sRateType varchar(14),
						@sChipCode varchar(10),  
						@sCurrCode varchar(3), 
						@sIsSkipNation CHAR(1),
						@sSettleCurrCode varchar(3),
						@sCompNo INT,
                        @sUpdBy BIGINT,
						@sUpdDt DATETIME2(7),
						-- Gen佣金設定表用
						@sCageCodeIn	VARCHAR(14),
						@sFxRate		NUMERIC(9,6),
						@sPlayType		VARCHAR(10),
						@sShowType		VARCHAR(3),
						@sRemark        NVARCHAR(200),
						@sCustomerRid   BIGINT,
						@sDepositor		nvarchar(50),
						@sIDNo			varchar(50),
						@sIsOneToOneProgram VARCHAR(1)='N',
						@sIsHiddenPlay	CHAR(1) = 'N'

				SELECT 
					@sRateType = sdh.wRateType, 
					@sChipCode = sdh.wChipCode,
					@sCurrCode = sdh.wCurrCode, 
					@sIsSkipNation = sdh.wIsSkipNation, 
					@sSettleCurrCode = sdh.wSettleCurrCode, 
					@sCompNo = sdh.wCompNo,
					@sCageCodeIn = sdh.wCageCodeIn,
					@sFxRate = sdh.wFxRate,
					@sPlayType = sdh.wPlayType,
					@sUpdBy=sdh.wUpdBy,
					@sUpdDt=sdh.wUpdDt,
					@sRemark = sdh.wRemark,
					@sCustomerRid=sdh.wCustomerRid,
					@sDepositor=sdh.wDepositor,
					@sIDNo=sdh.wIDNo,
					@sIsHiddenPlay = sdh.wIsHiddenPlay
				FROM #sDataSet_SetRollTranHdr sdh

				SELECT TOP 1 @sShowType = sdssrtb.wShowType				
				FROM #sDataSet_SetRollTranBody sdssrtb

				INSERT INTO #tmpSourceDtl
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wCurDateTime,
					    wBatchGuid,
					    wGuid,
					    wRefRid,
					    wRefNo,
					    wType,
					    wTranType,
					    wCurrCode,
					    wAmount,
					    wTotSetAmt,
					    wSourceType,
					    wStatus,
					    wRemark,
					    wCurrCode_Org,
					    wFxRate,
					    wCompNo_Org,
					    wCageCodeIn_Org,
						wRollingXML,
						wTransferXML,
						RecordStage
					)
				SELECT 0 AS RowID, 
					trtd.wCompNo AS wCompNo,
					trtd.wCageCodeIn, 
					trtd.wRollDateTime AS wCurDateTime,
					@pBatchGuid,
					trtd.wGuid AS wGuid,
					trtd.RowID AS wRefRid,
					trtd.wTranNo AS wRefNo,
					'POKER' AS wType,
					'CR' AS wTranType, -- POKER 轉一條龍
					trtd.wCurrCode,
					@sPokerChipAmt,
					0 AS wTotSetAmt,
					'POKER' AS wSourceType,
					'C' AS wStatus,
					trtd.wRemark AS wRemark,
					trtd.wCurrCode AS wCurrCode_Org,
					trtd.wFxRate AS wFxRate,
					trtd.wCompNo AS wCompNo_Org,
					trtd.wCageCodeIn AS wCageCodeIn_Org,
					wRollingXML = '',
					wTransferXML = '',
					'I' AS RecordStage
				FROM #tmpRollTranDtl trtd
				LEFT JOIN #tmpNewRollTran tnrt ON tnrt.wTranNo = trtd.wTranNo
				WHERE @sPokerChipAmt > 0

				INSERT INTO #tmpSourceDtl
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wCurDateTime,
					    wBatchGuid,
					    wGuid,
					    wRefRid,
					    wRefNo,
					    wType,
					    wTranType,
					    wCurrCode,
					    wAmount,
					    wTotSetAmt,
					    wSourceType,
					    wStatus,
					    wRemark,
					    wCurrCode_Org,
					    wFxRate,
					    wCompNo_Org,
					    wCageCodeIn_Org,
						wRollingXML,
						wTransferXML,
						RecordStage
					)
					SELECT 0 AS RowID, 
						trtd.wCompNo AS wCompNo,
						trtd.wCageCodeIn, 
						trtd.wRollDateTime AS wCurDateTime,
						@pBatchGuid,
						trtd.wGuid AS wGuid,
						trtd.RowID AS wRefRid,
						trtd.wTranNo AS wRefNo,
						'ROLLING' AS wType,
						'' AS wTranType,
						trtd.wCurrCode,
						trtd.wRolling,
						0 AS wTotSetAmt,
						--ISNULL(trtd.wRollTypeCode,'') AS wSourceType,
						'' AS wSourceType,
						'L' AS wStatus,
						trtd.wRemark AS wRemark,
						NULL AS wCurrCode_Org,
						trtd.wFxRate AS wFxRate,
						NULL AS wCompNo_Org,
						NULL AS wCageCodeIn_Org,
						wRollingXML = CAST(@pRollTranXml AS NVARCHAR(MAX)),
						wTransferXML = IIF(LEN(CAST(@pRollTranDtlXml AS NVARCHAR(MAX))) > 3900, '',CAST(@pRollTranDtlXml AS NVARCHAR(MAX))),
						'I' AS RecordStage
					FROM #tmpRollTranDtl trtd
					LEFT JOIN #tmpNewRollTran tnrt ON tnrt.wTranNo = trtd.wTranNo
					WHERE ISNULL(tnrt.wTranNo,'') <> '' OR @sSetType = 'KEY'

				--IF @sSetType = 'KEY' OR (SELECT COUNT(1) FROM #tmpNewRollTran tnrt) > 0  BEGIN
					INSERT INTO #tmpSourceDtl
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wCurDateTime,
					    wBatchGuid,
					    wGuid,
					    wRefRid,
					    wRefNo,
					    wType,
					    wTranType,
					    wCurrCode,
					    wAmount,
					    wTotSetAmt,
					    wSourceType,
					    wStatus,
					    wRemark,
					    wCurrCode_Org,
					    wFxRate,
					    wCompNo_Org,
					    wCageCodeIn_Org,
						wRollingXML,
						wTransferXML,
						RecordStage
					)
					SELECT 0 AS RowID, 
						trtd.wCompNo AS wCompNo,
						trtd.wCageCodeIn, 
						trtd.wRollDateTime AS wCurDateTime,
						@pBatchGuid,
						trtd.wGuid AS wGuid,
						trtd.RowID AS wRefRid,
						trtd.wTranNo AS wRefNo,
						'ROLLING' AS wType,
						'' AS wTranType,
						trtd.wCurrCode,
						trtd.wRolling,
						0 AS wTotSetAmt,
						--ISNULL(trtd.wRollTypeCode,'') AS wSourceType,
						'' AS wSourceType,
						'O' AS wStatus,
						trtd.wRemark AS wRemark,
						NULL AS wCurrCode_Org,
						trtd.wFxRate AS wFxRate,
						NULL AS wCompNo_Org,
						NULL AS wCageCodeIn_Org,
						wRollingXML = '',
						wTransferXML = '',
						'I' AS RecordStage
					FROM #tmpRollTranDtl trtd
					LEFT JOIN #tmpNewRollTran tnrt ON tnrt.wTranNo = trtd.wTranNo
					WHERE ISNULL(tnrt.wTranNo,'') <> '' OR @sSetType = 'KEY'

					--要加返一條MAP 返PIT REQUEST
					IF (SELECT COUNT(1) FROM #sDataSet_SetPitTran) > 0
					BEGIN
						INSERT INTO #tmpSourceDtl
						(
							RowID,
							wCompNo,
							wCageCodeIn,
							wCurDateTime,
							wBatchGuid,
							wGuid,
							wRefRid,
							wRefNo,
							wType,
							wTranType,
							wCurrCode,
							wAmount,
							wTotSetAmt,
							wSourceType,
							wStatus,
							wRemark,
							wCurrCode_Org,
							wFxRate,
							wCompNo_Org,
							wCageCodeIn_Org,
							wRollingXML,
							wTransferXML,
							RecordStage
						)
						SELECT TOP 1
							0 AS RowID, 
							trtd.wCompNo AS wCompNo,
							trtd.wCageCodeIn, 
							trtd.wRollDateTime AS wCurDateTime,
							@pBatchGuid,
							trtd.wGuid AS wGuid,
							pt.PitTranRequestRID AS wRefRid,
							'' AS wRefNo,
							'PITREQUEST' AS wType,
							'' AS wTranType,
							trtd.wCurrCode,
							0 AS wAmount,
							0 AS wTotSetAmt,
							--ISNULL(trtd.wRollTypeCode,'') AS wSourceType,
							'' AS wSourceType,
							'C' AS wStatus,
							trtd.wRemark AS wRemark,
							'' AS wCurrCode_Org,
							0 AS wFxRate,
							'' AS wCompNo_Org,
							'' AS wCageCodeIn_Org,
							wRollingXML = '',
							wTransferXML = '',
							'I' AS RecordStage
						FROM #sDataSet_SetPitTran pt 
						INNER JOIN #tmpRollTranDtl trtd
						ON 1=1
					END


				--SELECT '##9', * FROM  #tmpSourceDtl
				
					SET @sRollCentreDtlXML = 
						(SELECT RowID,
					    wCompNo,
					    wCageCodeIn,
					    wCurDateTime,
					    wBatchGuid,
					    wGuid,
					    wRefRid,
					    wRefNo,
					    wType,
					    wTranType,
					    wCurrCode,
					    wAmount,
					    wTotSetAmt,
					    wSourceType,
					    wStatus,
					    wRemark,
					    wCurrCode_Org,
					    wFxRate,
					    wCompNo_Org,
					    wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wAmount_Org,
						wSettleRid,
						wTotSetAmt_Org,
						wRollingXML,
						wTransferXML,
						RecordStage
					FROM #tmpSourceDtl trtd
						FOR XML RAW('Record'), ROOT('DataSet'))
				--END

				SET @sRollCentreRatioXML = 
					(SELECT trcr.RowID,
					trcr.wBatchGuid, 
					trcr.wRollTypeCode, 
					trcr.wRollKey,
					trcr.wRatio,
					trcr.wRollKeyReal,
					(CASE WHEN ISNULL(trcr.RowID,0) = 0 THEN 'I' ELSE 'U' END) AS RecordStage
				FROM #tmpRollingCentreRatio trcr
				FOR XML RAW('Record'), ROOT('DataSet'))

				--SELECT * FROM #tmpRollingCentreRatio

				--SELECT 'T2',* FROM #tmpRollingCentreRatio
				--SELECT * FROM #tmpSourceDtl
				--Carey test 20190326
				--SELECT '2499', @sRollCentreDtlXML

				
					IF ((ISNULL(@sCustomerRid,0)=0 AND ISNULL(@sDepositor,'') != '')) BEGIN
						DECLARE @sXMLStr	NVARCHAR(MAX);			-- For Update Record
						SELECT @sXMLStr = (
							SELECT
							0 as RowID
							,@sCompNo AS  wCompNo
							,@sCageCodeIn AS wCageCodeIn
							,@wAgentCodeIn AS wAgentCodeIn
							,@sDepositor AS wCustCName
							--,wCustEName
							--,wNickName
							--,wFeatureRemark
							--,wLikeRemark
							--,wAddress
							--,wOccupation
							--,wPost
							--,wSex
							--,wBirthDate
							--,wBirthNationality
							--,wIDType
							--,wIDNationality
							,'A' AS wStatus
							,'CHIP' AS wType
							,@sUpdBy AS wUpdBy
							,@sUpdDt AS wUpdDt
							,@sIDNo  AS wIDNo
							--,wEliteCodeIn
							,NULL AS wGroup
							--,wImportRid
							,'N' AS wIsTelbet
							--,wTelbCustomerID
							--,wTelbPw
							--,wTelbSMS
							--,wTelbCreditType
							--,wTelbCredit
							--,wTelbExpireDate
							--,wTelbCurrCode
							--,wTelbWrittenLang						
							FOR XML RAW('Record'), ROOT('DataSet'))
							
							IF (ISNULL(@sXMLStr,'') != '' AND ISNULL(@sDepositor,'') != '')
							BEGIN
								EXEC [spa].[SetCustomer] @sXMLStr,'I',@pMainCompNo,'','N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
							END 

							IF @pErrCode > 0 BEGIN
							RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
							END			
					END
					ELSE
						BEGIN						
							IF ((SELECT TOP 1 wIDNo	FROM [dbo].[mCustomer] WITH (NOLOCK) WHERE RowID = @sCustomerRID) != ISNULL(@sIDNo,''))
							BEGIN								
									;WITH cteCustomerUpdate AS(									
										SELECT TOP 1 RowID,
                                                     wCompNo,
                                                     wCageCodeIn,
                                                     wAgentCodeIn,
                                                     wCustCName,
                                                     wCustEName,
                                                     wNickName,
                                                     wFeatureRemark,
                                                     wLikeRemark,
                                                     wAddress,
                                                     wOccupation,
                                                     wPost,
                                                     wSex,
                                                     wBirthDate,
                                                     wBirthNationality,
                                                     wIDType,
                                                     wIDNationality,
                                                     wStatus,
                                                     wType,
                                                     wUpdBy,
                                                     wUpdDt,
                                                     @sIDNo wIDNo,
                                                     wEliteCodeIn,
                                                     wGroup,
                                                     wImportRid,
                                                     wIsTelbet,
                                                     wTelbCustomerID,
                                                     wTelbPw,
                                                     wTelbSMS,
                                                     wTelbCreditType,
                                                     wTelbCredit,
                                                     wTelbExpireDate,
                                                     wTelbCurrCode,
                                                     wTelbWrittenLang,
                                                     wGameOpUserId,
                                                     wTelbBPlayRatio,
                                                     wTelbCustomerNumID,
                                                     wTelbShadowLoginID,
                                                     wTelbShadowLoginPw,
                                                     wCreateDateTime,
                                                     wTelbNotifyAgent,
                                                     wIsSysTelbPw,
                                                     wToUpdateRID,
                                                     wRemark,
                                                     wIsTelbPremiumAcc,
                                                     wUpLvlCustomerRid,
                                                     wTelbAcctVer,
                                                     wPlatform,
                                                     wIsCertification FROM [dbo].[mCustomer] WITH (NOLOCK) WHERE RowID = @sCustomerRID
									)
								SELECT @sXMLStr = (SELECT * 
									FROM cteCustomerUpdate
									FOR XML RAW('Record'), ROOT('DataSet'));
				
								IF (ISNULL(@sXMLStr,'') != '' AND ISNULL(@sIDNo,'') != '')
								BEGIN
									EXEC [spa].[SetCustomer] @sXMLStr,'U',@pMainCompNo,'','N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
								END
                            
								IF @pErrCode > 0 BEGIN
									RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
								END
							END                         
  
  						END    
				  
				IF (SELECT COUNT(1) FROM #sDataSet_SetRollTranBody sdrtb WHERE ISNULL(sdrtb.wProgramCentreRID,0)!=0 )>0  BEGIN 
					
					IF (SELECT COUNT(1) FROM #sDataSet_SetRollTranBody dssrtb
						INNER JOIN sunerp.dbo.ProgramCentre pc ON pc.RowID=dssrtb.wProgramCentreRID					
						INNER JOIN sunerp.dbo.Program p ON pc.ProgramRID=p.RowID 
						 WHERE p.CapitalType='CASH_OTO')   >0  BEGIN 
							SET @sIsOneToOneProgram='Y'

					 END	
				END


				EXEC [spa].[SetProcessRollingCentre] 
					@pRollingCentreDtlXML	= @sRollCentreDtlXML,
					@pRollingCentreRatioXML	= @sRollCentreRatioXML,
					@pBatchGuid				= @pBatchGuid,
					@pSystage				= NULL,
					@pStatus				= NULL,
					@pAgentCodeIn			= @pAgentCodeIn,
					@pChipCode				= @sChipCode,
					@pCurrCode				= @sCurrCode,
					@pRateType				= @sRateType,
					@pIsSkipNation			= @sIsSkipNation,
					@pSettleCurrCode		= @sSettleCurrCode,
					@pCompNo				= @sCompNo,
					@pMainCompNo			= @pMainCompNo,
					@pUpdBy					= @sUpdBy,
					@pUpdDt					= @sUpdDt,
					@pNonceToken			= '', 
					@pRefNo					= '',
					@pPlayType				= 'A',
					@pFxRate				= null,
					@pRemark				= @sRemark,
					@pCustomerRid			= @sCustomerRid,
					@pDepositor				= @sDepositor,
					@pIDNo					= @sIDNo,
					@pIsOneToOneProgram		= @sIsOneToOneProgram,
					@pIsHiddenPlay			= @sIsHiddenPlay,
					@pErrCode				= @pErrCode OUTPUT,
					@pErrMsg				= @pErrMsg OUTPUT
			END

			--SELECT 'line2474', @sRollCentreDtlXML,@sRollCentreRatioXML

			--=================** Insert PitTran==================================
			
			DECLARE @sptTranNo varchar(14), @sptAgentStaffName nvarchar(50), @sptCurrCode varchar(3), @sptChipCode varchar(10), @sptPlayType varchar(10), @sptFxRate decimal(12,6), @sptwRefNoOperate VARCHAR(200), @sptwInDateTime DATETIME2(7)
			
			SELECT TOP 1 @sptTranNo = wTranNo
			,@sptAgentStaffName = wAgentStaffName
			,@sptCurrCode = wCurrCode
			,@sptChipCode = wChipCode
			,@sptPlayType = wPlayType
			,@sptFxRate = wFxRate
			,@sptwRefNoOperate = wRefNoOperate 
			,@sptwInDateTime = wInDateTime 
			FROM #tmpRollTran
									
			DECLARE @PitTranRowId TABLE ( PitTranRowID BIGINT )
			DECLARE @sXML_Tran XML ;

			SET @sXML_Tran = '';					
			SELECT @sXML_Tran = (
			SELECT 
					spt.RowID ,
                    spt.CompNo ,
                    spt.CageCodeIn ,
                    spt.CrtTimestamp ,
                    spt.PitDate ,
                    @sptwInDateTime AS CheckInDT,
                    spt.CheckOutDT ,
                    spt.AgentCodeIn ,
                    spt.PitAuthType ,
                    spt.AgentType ,
                    spt.MDAgentType ,
                    @sptTranNo AS RollTranNo ,
					ISNULL(@sSection, 1) AS RollTranSection,
                    @sptAgentStaffName AS AgentStaffName ,
                    @sptCurrCode AS CurrCode ,
                    @sptChipCode AS ChipCode ,
                    @sptPlayType AS PlayType ,
                    @sptFxRate AS FxRate ,
                    CASE WHEN ISNULL(@sptwRefNoOperate,'') = '' THEN '' ELSE 'OP' END  AS OperateType ,
                    spt.RouteUsrID ,
                    spt.Remark ,
                    spt.SMSRemark ,
					spt.AdmissionID,
                    spt.RecStatus ,
                    spt.UpdBy ,
                    @sUpdDT AS UpdDT
			FROM SUNERP.dbo.PitTran spt
			INNER JOIN #sDataSet_SetPitTran pt
			ON pt.RowID = spt.RowID 

			FOR XML RAW('Record'),
				ROOT('DataSet')
			);

			INSERT INTO @PitTranRowId (PitTranRowID)
            EXEC SUNERP.spa.SetPitTran @pXML = @sXML_Tran ,                 -- xml
                @pActionType = 'U', --char
				@pMainCompNo = @pMainCompNo,             -- int
                @pTestMode = 0, --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)


			--=================** END PitTran==================================

			--=================** Update PitTranRequest==================================
			DECLARE @sTotalRollingHKD DECIMAL(18,4) = (SELECT SUM(ISNULL(wRolling,0))
			                                           FROM #sDataSet_SetRollTranBody tr
			                                           )
       
            DECLARE @sTotalAmtPitRequestHKD DECIMAL(18,4) = (SELECT SUM(ISNULL(ptrd.Amt,0) * gcl.wFxRate) 
			                                          FROM  #sDataSet_SetPitTran ptri
													  INNER JOIN SUNERP.dbo.PitTranRequestDtl ptrd ON ptri.PitTranRequestRID = ptrd.PitTranRequestRID
			                                          INNER JOIN dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') gcl ON ptrd.CurrCode = gcl.wCurr
			                                           )
			DECLARE @sTotalAmtPitRequestBalHKD DECIMAL(18,4) = IIF(@sRollRounding <> 0, @sTotalAmtPitRequestHKD - (@sTotalAmtPitRequestHKD % @sRollRounding),@sTotalAmtPitRequestHKD)
		    DECLARE @sPitRequestShowType VARCHAR(MAX) = (SELECT TOP 1 (ptrd.ShowType) FROM  #sDataSet_SetPitTran ptri
													     INNER JOIN SUNERP.dbo.PitTranRequestDtl ptrd ON ptri.PitTranRequestRID = ptrd.PitTranRequestRID)
		
			IF @sTotalRollingHKD = @sTotalAmtPitRequestBalHKD AND @sPitRequestShowType = 'A'
			BEGIN
			DECLARE @sXML_Req XML

			SET @sXML_Req = '';
			SELECT @sXML_Req = (
			SELECT 
				ptr.RowID,
                ptr.CompNo,
                ptr.CageCodeIn,
                ptr.TicketNumber,
                ptr.CrtTimestamp,
                ptr.ReferTable,
                ptr.ReferRID,
                ptr.AgentCodeIn,
                ptr.CustType,
                ptr.CustReferRID,
                ptr.CustName,
                ptr.CustTel,
                ptr.TranType,
                'C' AS RecStatus,
                ptr.RequestRemark,
                ptr.ResponseRemark,
                ptr.UUID,
                ptr.SettleUUID,
                ptr.IsIVR,
				ptr.IVRPwd,
                ptr.SeqNo,
                ptr.FollowBy,
				ptr.AuthAgentCodeIn,		
		        ptr.IVRType,
		        ptr.TableTranRID,
		        ptr.AppointmentCode,
                @sUpdBy AS UpdBy,
                ptr.UpdDT,
                'U' AS RecordState
			FROM SUNERP.dbo.PitTranRequest ptr
			INNER JOIN #sDataSet_SetPitTran ptri
				ON ptri.PitTranRequestRID = ptr.RowID
				--AND ptr.ReferTable = 'PITTRAN'
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)

			EXEC SUNERP.spa.SetPitTranRequest @pXML = @sXML_Req,            -- xml
			                                  @pMainCompNo = @pMainCompNo,  -- int
			                                  @pTestMode = 0,               -- int
			                                  @pIsReturnRID = 'N',          -- char(1)
			                                  @pNonceToken = '',            -- varchar(64)
			                                  @pErrCode = @pErrCode OUTPUT, -- int
			                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		    END
			
			--=================** END PitTranRequest==================================

			--SELECT '##SetProcessRollingCentre' ,@pErrCode,@pErrMsg

			DECLARE @sCTRowNo bigint, @sUpdateCount int

			SELECT @sUpdateCount = COUNT(1) FROM #tmpRollTranDtlRatio

			exec dbo.spaGetRowID @pMainCompNo, 'eRollTranDtlRatio', @sUpdateCount, @sCTRowNo output
				set @sCTRowNo -= @sUpdateCount 

			--SELECT 'cteRollTranDtlRatio'
			--;WITH cteRollTranDtlRatio AS ( 
			--	SELECT (row_number() OVER (ORDER BY wReferRID,wRollTypeCode)) AS wRowId,
			--		wReferRID,wRollTypeCode,wRollInput,
			--		wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
			--	FROM #tmpRollTranDtlRatio rtdr
			--)
			--SELECT wRowId + @sCTRowNo, wReferRID, wRollTypeCode, wRollInput, wRollRatio,
			--	wRatio, wUpdBy, wUpdDt, wArchive
			--FROM cteRollTranDtlRatio
			
			;WITH cteRollTranDtlRatio AS ( 
				SELECT (row_number() OVER (ORDER BY wReferRID,wRollTypeCode)) AS wRowId,
					wReferRID,wRollTypeCode,wRollInput,
					wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
				FROM #tmpRollTranDtlRatio rtdr
			)
			INSERT INTO dbo.eRollTranDtlRatio
			(
			    RowID,
			    wReferRID,
			    wRollTypeCode,
			    wRollInput,
			    wRollRatio,
			    wRatio,
			    wUpdBy,
			    wUpdDt,
			    wArchive
			)
			SELECT wRowId + @sCTRowNo, wReferRID, wRollTypeCode, wRollInput, wRollRatio,
				wRatio, wUpdBy, wUpdDt, wArchive
			FROM cteRollTranDtlRatio

			IF (@sPokerChipAmt > 0)
			BEGIN
				DECLARE @sPokerRollingGUID VARCHAR(30) = (SELECT TOP 1 wGuid FROM #sDataSet_SetRollTranBody)
				 
				EXEC SUNERP.spa.SetPokerRollingCentreResponse @pBatchGuid = @pBatchGuid,             -- varchar(30)
									   @pUUID = @sPokerRollingGUID,                  -- varchar(30)
									   @pRecType = 'FUND_OUT',               -- varchar(20)
									   @pAmount = @sPokerChipAmt,              -- numeric(18, 4)
									   @pIsCheckOut = 'N',            -- varchar(1)
									   @pUpdBy = @sUpdBy,                  -- bigint
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = 0,               -- int
									   @pNonceToken = '',            -- varchar(64)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END	

			END

			----------------------------------------------------------------------------------------------------------------------

			--2018-08-29 OP#21412,月結特批Marker佣金顯示，更新 RollTranDtlIOURatio記錄
			DECLARE @sRollTranDtlIOURatioXML			XML,
					@sRollTranDtlIOURatioErrorCode		INT = 0,
					@sRollTranDtlIOURatioErrorMsg		NVARCHAR(200) = ''

			DECLARE @sTempRollTranDtlRID TABLE(
				wRollTranDtlRID   BIGINT
			)

			--因為這裡eRollTranDtl都是全新插入的，所以速度不會慢
			--需要有IOU單的轉碼才需要計算
			;WITH cteRollTranDtl AS(
				SELECT ertd.RowID,ertd.wTranNo,ertd.wSeqNo
				FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
				INNER JOIN #tmpRollTranDtl trtd ON trtd.RowID = ertd.RowID
			)
			INSERT INTO @sTempRollTranDtlRID (wRollTranDtlRID)
			SELECT crtd.RowID
			FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
			INNER JOIN dbo.eRollTranDtlIOU ertdi WITH(NOLOCK) ON ertdi.wTranNo = ertd.wTranNo AND ertdi.wReferRID = ertd.RowID
			INNER JOIN cteRollTranDtl crtd WITH(NOLOCK) ON crtd.wTranNo = ertd.wTranNo AND crtd.wSeqNo >= ertd.wSeqNo
			GROUP BY crtd.RowID

			IF EXISTS(SELECT 1 FROM @sTempRollTranDtlRID)
			BEGIN
				--插入新的記錄
				SELECT @sRollTranDtlIOURatioXML = (SELECT wRollTranDtlRID
													FROM @sTempRollTranDtlRID
													FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC spa.SetProcessRollTranDtlIOURatio @pTranNoXML = NULL, -- xml
					@pRollTranDtlRIDXML = @sRollTranDtlIOURatioXML,
					@pMainCompNo = @pMainCompNo, -- int
					@pErrCode = @sRollTranDtlIOURatioErrorCode OUTPUT, -- int
					@pErrMsg = @sRollTranDtlIOURatioErrorMsg OUTPUT -- nvarchar(200)

				IF @sRollTranDtlIOURatioErrorCode <> 0
				BEGIN
					RAISERROR (@sRollTranDtlIOURatioErrorMsg, 11, 1)
				END
			END

			----------------------------------------------------------------------------------------------------------------------

			--*/
			--INSERT INTO #tmpRollTranDtlSourceRatio
			--(
			--    RowID,
			--    wReferRID,
			--    wSourceTypeCode,
			--    wRollInput,
			--    wRollRatio,
			--    wRatio,
			--    wUpdBy,
			--    wUpdDt
			--)
			--SELECT 0,trtd.RowID, ISNULL(sdb.wRollSource,''), SUM(ISNULL(rr.wRollInput,0)) + sdb.wRolling, 
			--	SUM(ISNULL(rr.wRollRatio,0)) + sdb.wRolling, 0 , sdh.wUpdBy, sdh.wUpdDt
			--FROM #sDataSet_SetRollTranHdr sdh
			--INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn
			--INNER JOIN #tmpRollTranDtl trtd ON trtd.wNewRowID = sdb.wRowNum
			--LEFT JOIN dbo.eRollTranDtl ertd ON ertd.wTranNo = trtd.wTranNo
			--inner join eRollTranDtlSourceRatio rr on ertd.RowID=rr.wReferRID 
			--GROUP BY trtd.RowID,

			SET @pRollTranXml = 
				(SELECT 
				RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn,
			    wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,
			    wAgentStaffName,wSettleInstantTranNo,wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,wPotentialFollowUpBy,
			    wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
			    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode
				FROM #tmpRollTran trt 
				FOR XML RAW('Record'), ROOT('DataSet'))

			SET @pRollTranDtlXml = 
				(SELECT trtd.RowID,
				   trtd.wCompNo,
				   trtd.wCageCodeIn,
				   trtd.wTranNo,
				   trtd.wSeqNo,
				   trtd.wDate,
				   trtd.wShift,
				   trtd.wPeriodCodeIn,
				   trtd.wRollDateTime,
				   trtd.wCashType,
				   trtd.wRolling,
				   trtd.wDailyBal,
				   trtd.wMthBal,
				   trtd.wRemark,
				   trtd.wSetType,
				   trtd.wUpdBy,
				   trtd.wUpdDt,
				   trtd.wPrtPage,
				   trtd.wPrtRow,
				   trtd.wRollTranBal,
				   trtd.wIOURefNo,
				   trtd.wSettleInstantTranNo,
				   trtd.wYear,
				   trtd.wMonth,
				   trtd.wAgentCodeIn,
				   trtd.wCageDailyBal,
				   trtd.wCageMthBal,
				   trtd.wCurrCode,
				   trtd.wFxRate,
				   trtd.wIsMthInterestRoll,
				   trtd.wIsLocalCapital,
				   trtd.wAuthBy,
				   trtd.wFxRateChip,
				   trtd.wRollingHKD,
				   trtd.wTelbSessionID,
				   trtd.wRollSource,
				   trtd.wGuid,
				   trtd.wArchive,
				   trtd.wSettleCurrCode,
				   trt.wRefNoOperate
			FROM #tmpRollTranDtl trtd
				INNER JOIN #tmpRollTran trt
					ON trtd.wTranNo = trt.wTranNo
				FOR XML RAW('Record'), ROOT('DataSet'))


			-- New Generate佣金設定方法(2017-07-20 nick) #1
			DECLARE @sRollTypeCount INT = 0, @sCurrSettleItemSetCount INT = 0, @sCurrLineGrpSettleItemSetCount INT = 0, @sCurrShareGrpSettleItemSetCount INT = 0, @sIsExternalLineGrp CHAR(1), @sIsExternalShareGrp CHAR(1), @sLineGrp NVARCHAR(10), @sShareGrp NVARCHAR(10);

			SELECT @sLineGrp = wLineGrp, @sShareGrp = wShareGrp FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
			SET @sIsExternalLineGrp = CASE WHEN EXISTS(SELECT 1
                                FROM  dbo.mCompanyLineGrp mclg
                                WHERE mclg.wLineGrp = @sLineGrp
								AND mclg.wEffectYearMth <= @sYearMth 
								AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
								AND mclg.wIsExternalLineGrp = 'Y')
							THEN 'Y' ELSE 'N'
							END
			SET @sIsExternalShareGrp = CASE WHEN EXISTS(SELECT 1
											FROM  dbo.mCompanyLineGrp mclg
											WHERE mclg.wLineGrp = @sShareGrp
											AND mclg.wEffectYearMth <= @sYearMth 
											AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
											AND mclg.wIsExternalLineGrp = 'Y')
										THEN 'Y' ELSE 'N'
									   END
			SELECT @sRollTypeCount = COUNT(DISTINCT mrt.wRollTypeCode) FROM dbo.mRollType mrt WHERE mrt.wCompNo = @sCompNo AND mrt.wStatus = 'A'

			DECLARE @CheckChipCode VARCHAR(10), @sLocationGrp varchar(15);
			SELECT @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @sCompNo
			IF (@sShowType = 'BX') BEGIN
				SELECT @CheckChipCode = wChipCode FROM dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @sPlayType AND mrc.wCurrCode = @sCurrCode AND mrc.wShowType = ''
			END

			IF (ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N')
			BEGIN
				SELECT @sCurrSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
				WHERE 
					esis.wAgentCodeIn = @pAgentCodeIn 
					AND ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
					AND esis.wChipCode = @CheckChipCode
					AND esis.wCurrCode = @sCurrCode
					AND esis.wCompNo = @sCompNo
					AND esis.wCageCodeIn = @sCageCodeIn
					AND esis.wType = 'I' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
			END
			ELSE
			BEGIN
				SELECT @sCurrLineGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
				WHERE 
					ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
					AND esis.wChipCode = @CheckChipCode
					AND esis.wCurrCode = @sCurrCode
					AND esis.wCompNo = @sCompNo
					AND esis.wCageCodeIn = @sCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
					AND esis.wLineGrp = @sLineGrp

				SELECT @sCurrShareGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
				WHERE 
					ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
					AND esis.wChipCode = @CheckChipCode
					AND esis.wCurrCode = @sCurrCode
					AND esis.wCompNo = @sCompNo
					AND esis.wCageCodeIn = @sCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
					AND esis.wLineGrp = @sShareGrp
			END

			IF ((ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N' AND @sRollTypeCount != @sCurrSettleItemSetCount) OR
				(@sRollTypeCount != @sCurrLineGrpSettleItemSetCount OR @sRollTypeCount != @sCurrShareGrpSettleItemSetCount))
			BEGIN
				-- #2 Nick 2018-06-04, spa.SetSettleItemSetGenerate 搬入去eQueProcs
				DECLARE @vXML XML;
				SELECT @vXML=
					(SELECT 
							@sCompNo as pCompNo,
							@sCageCodeIn AS pCageCodeIn,
							@pAgentCodeIn AS pAgentCodeIn,
							@sYearMth AS pYearMth,
							@sCurrCode AS pCurrCode,
							@sFxRate AS pFxRate,
							@sChipCode AS pChipCode,
							@sPlayType AS pPlayType,
							@sShowType AS pShowType,
							@sUpdBy AS pUpdBy,
							@sUpdDt AS pUpdDt
					FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC [spa].[SetQueProcs] 'SETSETTLEITEMSET', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END

			DECLARE @qAgentCodeIn varchar(14),
					@qDate DATE,
					@qCompNo INT,
					@qCageCodeIn VARCHAR(14)

			SELECT TOP 1 @qAgentCodeIn = sdssrth.wAgentCodeIn, 
					@qDate = sdssrth.wDate, 
					@qCompNo = sdssrth.wCompNo, 
					@qCageCodeIn = sdssrth.wCageCodeIn 
			FROM #sDataSet_SetRollTranHdr AS sdssrth

			EXEC spa.SetQueProcsRecalRollDay
			@pAgentCodeIn = @qAgentCodeIn, -- varchar(14)
			@pFmDate = @qDate,			-- date
			@pToDate = @qDate,			-- date
			@pCompNo = @qCompNo,			-- int
			@pCageCodeIn = @qCageCodeIn; -- varchar(14)


			--Recal Timely iou CreditDay
			IF (@sIsCashCustomer = 'Y' AND 
				EXISTS (SELECT 1 
				FROM #sDataSet_SetRollTranHdr sdh
				INNER JOIN #sDataSet_SetRollTranBody sdb 
				ON sdh.wAgentCodeIn = sdb.wAgentCodeIn 
				AND sdh.wTmpRowID = sdb.wTmpHdrRowID
				INNER JOIN #tmpNewRollTran rt
				ON sdb.wTranNo = rt.wTranNo
				WHERE sdh.wIsRealCash = 'Y'))
			BEGIN
				DECLARE @pErrCode_RecalTimel  INT,
				        @pErrMsg_RecalTimel NVARCHAR(200),
						@sRealCashAmt NUMERIC(18, 4);
						
				SELECT TOP 1 @sRealCashAmt = sdssrth.wRealCashAmt FROM #sDataSet_SetRollTranHdr sdssrth WHERE sdssrth.wIsRealCash = 'Y'

				EXEC spa.RecalTimelyMarkerCreditDay @pAgentCodeIn = @pAgentCodeIn,           -- varchar(14)
				                                    @pDate = null,        -- date
													@pCurrCode = @sCurrCode,
													@pRealCashAmt = @sRealCashAmt,
				                                    @pTryRun = 'N',                -- varchar(1)
				                                    @pRtnTable = 'N',              -- char(1)
				                                    @pErrCode = @pErrCode_RecalTimel OUTPUT, -- int
				                                    @pErrMsg = @pErrMsg_RecalTimel OUTPUT    -- nvarchar(200)
	
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			    COMMIT 
				--ROLLBACK               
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

			SELECT trt.RowID FROM #tmpRollTran trt
		END CATCH

		IF OBJECT_ID('tempdb..#sDataSet_SetRollTranHdr') IS NOT NULL 
			DROP TABLE #sDataSet_SetRollTranHdr
		IF OBJECT_ID('tempdb..#sDataSet_SetRollTranBody') IS NOT NULL 
			DROP TABLE #sDataSet_SetRollTranBody
		IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL 
			DROP TABLE #tmpRollTran
		IF OBJECT_ID('tempdb..#tmpRollTranDtl') IS NOT NULL 
			DROP TABLE #tmpRollTranDtl
		IF OBJECT_ID('tempdb..#tmpRollTranDtlRatio') IS NOT NULL 
			DROP TABLE #tmpRollTranDtlRatio
		IF OBJECT_ID('tempdb..#tmpRollTranDtlBPlay') IS NOT NULL 
			DROP TABLE #tmpRollTranDtlBPlay
		IF OBJECT_ID('tempdb..#tmpRollTranDtlForeign') IS NOT NULL 
			DROP TABLE #tmpRollTranDtlForeign
		IF OBJECT_ID('tempdb..#tmpRollTranDtlOperate') IS NOT NULL 
			DROP TABLE #tmpRollTranDtlOperate
		IF OBJECT_ID('tempdb..#sDataSet_SetPitTran') IS NOT NULL 
			DROP TABLE #sDataSet_SetPitTran
		IF OBJECT_ID('tempdb..#tmpSourceDtl') IS NOT NULL 
			DROP TABLE #tmpSourceDtl
		IF OBJECT_ID('tempdb..#tmpTotalRollRatio') IS NOT NULL
			DROP TABLE #tmpTotalRollRatio
		IF OBJECT_ID('tempdb..#tmpNewRollTran') IS NOT NULL
			DROP TABLE #tmpNewRollTran
		IF OBJECT_ID('tempdb..#tmpRollTranDtlSourceRatio') IS NOT NULL
			DROP TABLE #tmpRollTranDtlSourceRatio
		IF OBJECT_ID('tempdb..#tmpRollingCentreRatio') IS NOT NULL
			DROP TABLE #tmpRollingCentreRatio
		IF OBJECT_ID('tempdb..#sCheckRollCombo') IS NOT NULL
			DROP TABLE #sCheckRollCombo
		IF OBJECT_ID('tempdb..#tmpSourceDtlRollType') IS NOT NULL 
			DROP TABLE #tmpSourceDtlRollType
		IF OBJECT_ID('tempdb..#sRollTranDtlIOU') IS NOT NULL 
			DROP TABLE #sRollTranDtlIOU
		IF OBJECT_ID('tempdb..#DataSet_SetOp') IS NOT NULL 
			DROP TABLE #DataSet_SetOp
		IF OBJECT_ID('tempdb..#tmpDailyBal') IS NOT NULL 
			DROP TABLE #tmpDailyBal
		IF OBJECT_ID('tempdb..#tmpMthBal') IS NOT NULL 
			DROP TABLE #tmpMthBal
		IF OBJECT_ID('tempdb..#tmpCageDailyBal') IS NOT NULL 
			DROP TABLE #tmpCageDailyBal
		IF OBJECT_ID('tempdb..#tmpCageMthBal') IS NOT NULL 
			DROP TABLE #tmpCageMthBal
		IF OBJECT_ID('tempdb..#tmpRollTranDtlSeq') IS NOT NULL 
			DROP TABLE #tmpRollTranDtlSeq
			

		EXEC sp_xml_removedocument @sDocHdrHandle
		EXEC sp_xml_removedocument @sDocBodyHandle
		EXEC sp_xml_removedocument @sDocPitHandle
END






















GO
