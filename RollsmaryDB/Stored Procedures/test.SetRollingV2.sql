SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SetRollingV2]
	/*版面:轉碼管理,轉碼管理,即出*/
(
	@pMainCompNo			INT,
	@pAgentCodeIn			varchar(14),
	@pBatchGuid             varchar(30),
	@pRollTranXml			XML,
	@pRollTranDtlXml		XML,
	@pErrCode				int OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE @sBeginTranCount	INT = 0,
		 @sDocHdrHandle				INT,
		 @sDocBodyHandle			INT


		DECLARE @sTotalSource_C numeric(22,4),
				@sTotalSource_S numeric(22,4),
				@sTotalSource_I numeric(22,4),
				@sTotalSource_CI numeric(22,4),
				@sTotalSource_MI numeric(22,4)

		DECLARE @sRollingSource_C numeric(22,4),
				@sRollingSource_S numeric(22,4),
				@sRollingSource_I numeric(22,4),
				@sRollingSource_CI numeric(22,4),
				@sRollingSource_MI numeric(22,4)

		DECLARE @sRollingSourceRatio_C numeric(18,4),
				@sRollingSourceRatio_S numeric(18,4),
				@sRollingSourceRatio_I numeric(18,4),
				@sRollingSourceRatio_CI numeric(18,4),
				@sRollingSourceRatio_MI numeric(18,4)

		DECLARE @sRollCentreDtlXML XML
		DECLARE @sRollCentreRatioXML XML

		/*
		DECLARE @dbml AS TABLE(
			RowID bigint
		)
		SELECT * FROM  @dbml
		RETURN 
		--*/

		EXEC sp_xml_preparedocument @sDocHdrHandle OUTPUT, @pRollTranXml;
		EXEC sp_xml_preparedocument @sDocBodyHandle OUTPUT, @pRollTranDtlXml;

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
			wCashAmt NUMERIC(22,4), 
			wCapitalAmt NUMERIC(22,4), 
			wIOUAmt NUMERIC(22,4), 
			wCIOUAmt NUMERIC(22,4), 
			wMIOUAmt NUMERIC(22,4),
			wSetType varchar(5),
			wRateType varchar(14)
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
			wCashAmt, 
			wCapitalAmt, 
			wIOUAmt, 
			wCIOUAmt, 
			wMIOUAmt,
			wSetType,
			wRateType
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
			wCashAmt, 
			wCapitalAmt, 
			wIOUAmt, 
			wCIOUAmt, 
			wMIOUAmt,
			wSetType,
			wRateType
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
			wCashAmt NUMERIC(22,4), 
			wCapitalAmt NUMERIC(22,4), 
			wIOUAmt NUMERIC(22,4), 
			wCIOUAmt NUMERIC(22,4), 
			wMIOUAmt NUMERIC(22,4),
			wSetType varchar(5),
			wRateType varchar(14)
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
			wRecordStage char(1))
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
		    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode
		INTO #tmpRollTran
		FROM dbo.eRollTran ert (NOLOCK) WHERE 1 <> 1

		SELECT 
		    @sNewRowID as wTranNewRowID,@sNewRowID as wNewRowID, RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,wShift,wPeriodCodeIn,wRollDateTime,wCashType,wRolling,wDailyBal,
			wMthBal,wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,wIOURefNo,wSettleInstantTranNo,wYear,wMonth,
			wAgentCodeIn,wCageDailyBal,wCageMthBal,wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital,wAuthBy,wFxRateChip,
			wRollingHKD,wTelbSessionID,wRollSource,wGuid,wArchive,wSettleCurrCode,CAST(0 AS NUMERIC(18,4)) AS  wCashAmt, 
			CAST(0 AS NUMERIC(22,4)) as wCapitalAmt, CAST(0 AS NUMERIC(22,4)) as wIOUAmt, CAST(0 AS NUMERIC(22,4)) as wCIOUAmt, CAST(0 AS NUMERIC(22,4)) as wMIOUAmt, CAST('' AS VARCHAR(5)) AS wRollTypeCode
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

		SELECT 
			RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt 
		INTO #tmpRollTranDtlSourceRatio 
		FROM eRollTranDtlSourceRatio 
		WHERE 1 = 0
		
		--#tmpSourceDtl replaced
		--SELECT RowID,wCompNo,wCageCodeIn,wCurDateTime,wBatchGuid,wGuid,wRefRid,wRefNo,wType,
		--    wTranType,wCurrCode,wAmount,wTotSetAmt,wSourceType,wStatus,wRemark,wCurrCode_Org,wFxRate,wCompNo_Org,wCageCodeIn_Org, 'I' as RecordStage
		--INTO #tmpRollingCentreDtl
		--FROM dbo.eRollingCentreDtl ercd WHERE 1 <> 1

		SELECT RowID,wBatchGuid, wRollTypeCode,wRollKey AS wCurrRollKey, wRollKey,wRatio as wCurrRatio, wRatio,'I' as RecordStage, wRollKey AS wUsedRollKey
		INTO #tmpRollingCentreRatio
		FROM dbo.eRollingCentreRatio ercr WHERE 1 <> 1
		
		BEGIN TRY
		--====End Declare Temp Table======================================

		--======Check Rolling wGuid========================================


		--=====Check Zero Rolling============================================
		IF (SELECT count(1) FROM #sDataSet_SetRollTranBody sdb
		WHERE sdb.wCashAmt = 0 AND sdb.wCapitalAmt = 0 AND sdb.wIOUAmt = 0 AND sdb.wCIOUAmt = 0 AND sdb.wMIOUAmt = 0 AND sdb.wRolling = 0) > 0 
		BEGIN
			set @pErrCode = 1
			set @pErrMsg = (N'Zero Rolling for Key record is not allowed. ')
			RETURN
		END

		--=====Update ShowType==============================================
		-- Special(做手腳) for 即出 B 數

			
		--/*
		;WITH cteCheckBPlay AS ( 
			SELECT sdb.wRowNum, sdb.wAgentCodeIn, SUM(ISNULL(ebta.wRatio+ebta.wShareRatio,0)) AS wRatio
			FROM #sDataSet_SetRollTranBody sdb
			LEFT JOIN dbo.eBPlayTran ebt ON ebt.wRefNo IN (SELECT item FROM dbo.fnSplit_VARCHAR(sdb.wRefNoBPlay, ','))
			LEFT JOIN dbo.eBPlayTranAgent ebta ON ebta.wBPlayTranRID = ebt.RowID AND ebta.wAgentCodeIn = sdb.wAgentCodeIn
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
		--=======Check RollCombo============================================
		SELECT sdh.wAgentCodeIn,sdh.wCompNo,sdh.wChipCode,sdh.wCurrCode,sdh.wPlayType,sdb.wShowType,count(vmrc.wPlayType) AS wComboCount
		INTO #sCheckRollCombo
		FROM #sDataSet_SetRollTranHdr sdh 
		INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
		INNER JOIN dbo.mCompany mc ON sdh.wCompNo = mc.wCompNo
		LEFT JOIN dbo.vwManilaRollCombo vmrc ON 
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

		--Check card code

		--==============Check Source In Rolling Centre Sum
		IF ISNULL(@pBatchGuid,'') <> '' BEGIN
			SELECT ercd.RowID, wCompNo, wCageCodeIn, wCurDateTime, wBatchGuid, wGuid, wRefRid, wRefNo, 
				wType, wTranType, wCurrCode, wAmount, wTotSetAmt, wSourceType, 'C' AS wStatus, wRemark, wCurrCode_Org, 
				wFxRate, wCompNo_Org, wCageCodeIn_Org, CAST(0 AS numeric(18,4)) AS wUsedAmount, 'U' AS RecordStage
			INTO #tmpSourceDtl
			FROM dbo.eRollingCentreDtl ercd 
			WHERE ercd.wBatchGuid = @pBatchGuid AND ISNULL(@pBatchGuid,'') <> ''
			AND ercd.wStatus = 'O' AND ISNULL(ercd.wTranType,'') IN ('','CR','CIO','IO','SO')
			AND ercd.wType NOT IN ('ROLLING','R_SUSPEND','R_ROLLING')

			--將現金寫入Rolling Centre
			--INSERT INTO #tmpRollingCentreDtl
			--(
			--    RowID,
			--    wCompNo,
			--    wCageCodeIn,
			--    wCurDateTime,
			--    wBatchGuid,
			--    wGuid,
			--    wRefRid,
			--    wRefNo,
			--    wType,
			--    wTranType,
			--    wCurrCode,
			--    wAmount,
			--    wTotSetAmt,
			--    wSourceType,
			--    wStatus,
			--    wRemark,
			--    wCurrCode_Org,
			--    wFxRate,
			--    wCompNo_Org,
			--    wCageCodeIn_Org,
			--	RecordStage
			--)
			--SELECT 0, sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, @pBatchGuid, '', 0, '', 'CASH', 'CS',sdh.wCurrCode, SUM(sdh.wRealCashAmt),0,
			--	'','Y','','',1,'','','I'
			--FROM #sDataSet_SetRollTranHdr sdh
			--WHERE sdh.wIsRealCash = 'Y'
			--GROUP BY sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, sdh.wCurrCode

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
				RecordStage
			)
			SELECT 0, sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, @pBatchGuid, '', 0, '', 'CASH', 'CS',sdh.wCurrCode, SUM(sdh.wRealCashAmt),0,
				'','C','','',1,'','',0,'I'
			FROM #sDataSet_SetRollTranHdr sdh
			WHERE sdh.wIsRealCash = 'Y'
			GROUP BY sdh.wCompNo, sdh.wCageCodeIn, sdh.wRollDateTime, sdh.wCurrCode

			--計算本次加彩各type的source 總值
			SELECT 
				@sTotalSource_C = SUM(CASE WHEN sd.wType = 'CASH' OR (sd.wType = 'CHIP_B' AND sd.wTranType = 'CR') OR 
					(sd.wType = 'EIOU' AND sd.wSourceType = 'HOLD_STORE' ) THEN wAmount ELSE 0 END),
				@sTotalSource_I = SUM(CASE WHEN sd.wType IN ('EIOU','ESPIOU') AND sd.wSourceType IN ('IOU') THEN wAmount ELSE 0 END),
				@sTotalSource_CI = SUM(CASE WHEN sd.wType = 'EIOU' AND sd.wSourceType IN ('CIO','HOLD_MAXIOU') THEN wAmount ELSE 0 END),
				@sTotalSource_MI = SUM(CASE WHEN sd.wType = 'EIOU' AND sd.wSourceType = 'MTHINT' THEN sd.wAmount ELSE 0  END),
				@sTotalSource_S = SUM(CASE WHEN sd.wType = 'EIOU' AND sd.wSourceType IN ('CAPITAL', 'CAPITAL_M', 'CREDIT', 'HOLD_COMM', 'MTHINT_M') THEN sd.wAmount ELSE 0 END) 
			FROM #tmpSourceDtl sd

			--舊寫法 由body 計算Source 加彩總值 
			--SELECT @sRollingSource_C = SUM(sdb.wCashAmt), 
			--	@sRollingSource_CI = SUM(sdb.wCIOUAmt), 
			--	@sRollingSource_I = SUM(sdb.wIOUAmt), 
			--	@sRollingSource_MI = SUM(sdb.wMIOUAmt), 
			--	@sRollingSource_S = SUM(sdb.wCapitalAmt)
			--FROM #sDataSet_SetRollTranBody sdb

			SELECT @sRollingSource_C = ISNULL(sdh.wCashAmt,0), 
				@sRollingSource_CI = ISNULL(sdh.wCIOUAmt,0), 
				@sRollingSource_I = ISNULL(sdh.wIOUAmt,0), 
				@sRollingSource_MI = ISNULL(sdh.wMIOUAmt,0), 
				@sRollingSource_S = ISNULL(sdh.wCapitalAmt,0)
			FROM #sDataSet_SetRollTranHdr sdh
			WHERE sdh.wSetType = 'KEY'

			IF  ISNULL(@sTotalSource_C,0) <> @sRollingSource_C OR 
				ISNULL(@sTotalSource_I,0) <> @sRollingSource_I OR 
				ISNULL(@sTotalSource_CI,0) <> @sRollingSource_CI OR 
				ISNULL(@sTotalSource_MI,0) <> @sRollingSource_MI OR
				ISNULL(@sTotalSource_S,0) <> @sRollingSource_S
				BEGIN

				SET @pErrCode = 4
				SET @pErrMsg = N'資金組合不正確'

				RETURN;
			END

			DECLARE @sRollingSource_Total numeric(22,4)
			SET @sRollingSource_Total = @sRollingSource_C + @sRollingSource_CI + @sRollingSource_I + @sRollingSource_MI + @sRollingSource_S

			SET @sRollingSourceRatio_C = round((@sRollingSource_C / @sRollingSource_Total),4)
			SET @sRollingSourceRatio_CI = round((@sRollingSource_CI / @sRollingSource_Total),4)
			SET @sRollingSourceRatio_I = round((@sRollingSource_I / @sRollingSource_Total),4)
			SET @sRollingSourceRatio_MI = round((@sRollingSource_MI / @sRollingSource_Total),4)
			SET @sRollingSourceRatio_S = round((@sRollingSource_S / @sRollingSource_Total),4)

			if round(@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_CI + @sRollingSourceRatio_MI, 4) > 1 BEGIN
				IF @sRollingSourceRatio_C > 0.1 BEGIN
					SET @sRollingSourceRatio_C = 1 - ( @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSource_CI + @sRollingSourceRatio_MI)
				END
				ELSE IF @sRollingSourceRatio_S > 0.1 BEGIN
					SET @sRollingSourceRatio_S = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_I + @sRollingSource_CI + @sRollingSourceRatio_MI)
				END
				ELSE IF @sRollingSourceRatio_I > 0.1 BEGIN
					SET @sRollingSourceRatio_I = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S +  @sRollingSource_CI + @sRollingSourceRatio_MI)
				END
				ELSE IF @sRollingSource_CI > 0.1 BEGIN
					SET @sRollingSource_CI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_MI)
				END
                   ELSE IF @sRollingSourceRatio_MI > 0.1 BEGIN
					SET @sRollingSourceRatio_MI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSource_CI )
				END
			END
			ELSE IF ROUND(@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSource_CI + @sRollingSourceRatio_MI, 4) < 1 BEGIN
				IF @sRollingSourceRatio_I > 0.1 begin
					set @sRollingSourceRatio_I = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S +  @sRollingSource_CI + @sRollingSourceRatio_MI)
				end
				ELSE IF @sRollingSource_CI > 0.1 begin
					set @sRollingSource_CI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSourceRatio_MI)
				end
				ELSE IF @sRollingSourceRatio_C > 0.1 begin
					set @sRollingSourceRatio_C = 1 - ( @sRollingSourceRatio_S + @sRollingSourceRatio_I + @sRollingSource_CI + @sRollingSourceRatio_MI)
				end
				ELSE IF @sRollingSourceRatio_S > 0.1 begin
					set @sRollingSourceRatio_S = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_I + @sRollingSource_CI + @sRollingSourceRatio_MI)
				END
                   ELSE IF @sRollingSourceRatio_MI > 0.1 BEGIN
					SET @sRollingSourceRatio_MI = 1 - (@sRollingSourceRatio_C + @sRollingSourceRatio_I + @sRollingSource_CI + @sRollingSourceRatio_S)
				END
			END

			INSERT INTO #tmpRollingCentreRatio
			(
			    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey
			)
			VALUES
			(
				0,@pBatchGuid,'C',@sRollingSource_C,@sRollingSourceRatio_C,'I',0
			)

			INSERT INTO #tmpRollingCentreRatio
			(
			    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey
			)
			VALUES
			(
				0,@pBatchGuid,'I',@sRollingSource_I,@sRollingSourceRatio_I,'I',0
			)

			INSERT INTO #tmpRollingCentreRatio
			(
			    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey
			)
			VALUES
			(
				0,@pBatchGuid,'CI',@sRollingSource_CI,@sRollingSourceRatio_CI,'I',0
			)

			INSERT INTO #tmpRollingCentreRatio
			(
			    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey
			)
			VALUES
			(
				0,@pBatchGuid,'S',@sRollingSource_S,@sRollingSourceRatio_S,'I',0
			)

			INSERT INTO #tmpRollingCentreRatio
			(
			    RowID,wBatchGuid,wRollTypeCode,wCurrRollKey,wCurrRatio,RecordStage,wUsedRollKey
			)
			VALUES
			(
				0,@pBatchGuid,'MI',@sRollingSource_MI,@sRollingSourceRatio_MI,'I',0
			)

			UPDATE rcr SET
				rcr.RowID = ISNULL(ercr.RowID,0),
				rcr.wRollKey = ISNULL(ercr.wRollKey,0) + rcr.wCurrRollKey,
				rcr.RecordStage = (CASE WHEN ISNULL(ercr.RowID,0) <> 0 THEN 'U' ELSE 'I' END)
			FROM #tmpRollingCentreRatio rcr
			LEFT JOIN dbo.eRollingCentreRatio ercr ON rcr.wBatchGuid = ercr.wBatchGuid
			AND rcr.wRollTypeCode = ercr.wRollTypeCode

			DECLARE @sTotalRollKey numeric(22,4)

			SELECT @sTotalRollKey = SUM(wRollKey) FROM #tmpRollingCentreRatio trcr

			UPDATE rcr SET
				rcr.wRatio = round((ISNULL(rcr.wRollKey,0) / @sTotalRollKey),4)
			FROM #tmpRollingCentreRatio rcr

			--IF (SELECT ROUND(SUM(wRatio),4) FROM #tmpRollingCentreRatio rcr) > 1 BEGIN

			--END
			--ELSE IF (SELECT ROUND(SUM(wRatio),4) FROM #tmpRollingCentreRatio rcr) < 1 BEGIN

			--END
		END
		--SET Source Dtl
		 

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

		;WITH cteRollingSum AS (
			SELECT rtd.wTranNo, SUM(rtd.wRolling) AS wTotalRolling, 
			SUM(CASE WHEN rtd.wSetType = 'KEY' THEN rtd.wRolling ELSE 0 END) AS wTotalRollingKey, 
			(CASE WHEN sdh.wSetType = 'KEY' THEN sdb.wRolling ELSE 0 END) AS wRolling
			FROM #sDataSet_SetRollTranHdr sdh 
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			INNER JOIN dbo.eRollTranDtl rtd (NOLOCK) ON rtd.wTranNo = sdb.wTranNo
			WHERE ISNULL(sdb.wTranNo,'') <> ''
			GROUP BY rtd.wTranNo,rtd.wSetType,sdb.wRolling,sdh.wSetType
		)UPDATE sdb SET 
			wTotalRolling = crs.wTotalRolling + sdb.wTotalRolling,
			wTotalRollingKey = crs.wTotalRollingKey + crs.wRolling
		FROM #sDataSet_SetRollTranBody sdb
		INNER JOIN cteRollingSum crs ON crs.wTranNo = sdb.wTranNo

		-- Insert into TmpRollTran for new RollTran
		INSERT INTO #tmpRollTran
		(
		    wNewRowID, RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn,
		    wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,
		    wAgentStaffName,wSettleInstantTranNo,wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,wPotentialFollowUpBy,
		    wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
		    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode
		)
		SELECT sdb.wRowNum, sdb.wTranRowID, sdh.wCompNo, sdh.wCageCodeIn, sdb.wTranNo, sdh.wDate, sdh.wShift, sdh.wRollDateTime, NULL AS wOutDateTime, sdh.wCounter, 1, sdh.wChipCode, sdh.wAgentCodeIn,
			sdh.wCurrCode, sdb.wCardCode, sdb.wTotalRolling, sdb.wTotalRollingKey, NULL AS wCustWinLoss, sdh.wStatus, NULL AS wStatus_Place, NULL AS wStatus_SMS, sdh.wPeriodCodeIn, sdh.wUpdBy, sdh.wUpdDt,
			'' AS wAgentStaffName, NULL AS wSettleInstantTranNo, sdb.wIsOperateTran, 'N', 'N', sdh.wFxRate, 'N' AS wIsPotentialAgent, NULL AS wPotentialFollowUpBy,
			NULL AS wPotentialFollowUpDt, '' AS wTableType, sdb.wRefNoOperate, sdb.wRefNoForeign, sdb.wRefNoBPlay, sdb.wShowType, NULL AS wTelbSessionID, sdh.wCustType, sdh.wPlayType,
			'Y' AS wIsSCGunner, '' AS wPointSettleType, 0 AS wTableCheckOutAmt, 0 AS wTips, 0 AS wWinLoss, '', 'N', sdh.wIsSkipNation, sdh.wSettleCurrCode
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
		    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode
		)
		SELECT sdb.wRowNum, ert.RowID,ert.wCompNo,ert.wCageCodeIn,ert.wTranNo,ert.wDate,ert.wShift,ert.wInDateTime,ert.wOutDateTime,ert.wCounter,ert.wRollCount,ert.wChipCode,ert.wAgentCodeIn,
		    ert.wCurrCode,ert.wCardCode,sdb.wTotalRolling,sdb.wTotalRollingKey,ert.wCustWinLoss,ert.wStatus,ert.wStatus_Place,ert.wStatus_SMS,ert.wPeriodCodeIn, sdh.wUpdBy, sdh.wUpdDt,
		    ert.wAgentStaffName,ert.wSettleInstantTranNo,ert.wIsOperateTran,ert.wIsGrpFirst,ert.wIsCageFirst,ert.wFxRate,ert.wIsPotentialAgent,ert.wPotentialFollowUpBy,
		    ert.wPotentialFollowUpDt,ert.wTableType,ert.wRefNoOperate,ert.wRefNoForeign,ert.wRefNoBPlay,ert.wShowType,ert.wTelbSessionID,ert.wCustType,ert.wPlayType,
		    ert.wIsSCGunner,ert.wPointSettleType,ert.wTableCheckOutAmt,ert.wTips,ert.wWinLoss,ert.wGuid,ert.wArchive,ert.wIsSkipNation,ert.wSettleCurrCode
		FROM #sDataSet_SetRollTranHdr sdh
		INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
		INNER JOIN dbo.eRollTran ert (NOLOCK) ON sdb.wTranRowID = ert.RowID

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
			DECLARE @wNewRowID int, @wTranNo varchar(14)

			DECLARE cuRollTran CURSOR FORWARD_ONLY
			FOR
			SELECT 
				trt.wNewRowID, trt.wTranNo
			FROM #tmpRollTran trt

			OPEN cuRollTran

			FETCH NEXT
			FROM cuRollTran
			INTO @wNewRowID, @wTranNo

			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				SET @sActionType = CASE WHEN ISNULL(@wTranNo,'') <> '' THEN 'U' ELSE 'I' END

				SET @sRollTranXML = 
				(SELECT 
				RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn,
			    wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,
			    wAgentStaffName,wSettleInstantTranNo,wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,wPotentialFollowUpBy,
			    wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
			    wIsSCGunner,wPointSettleType,wTableCheckOutAmt,wTips,wWinLoss,wGuid,wArchive,wIsSkipNation,wSettleCurrCode
				FROM #tmpRollTran trt WHERE trt.wNewRowID = @wNewRowID
				FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC [spa].[SetRollTran]
					@pXML = @sRollTranXML,
				    @pActionType = @sActionType,
				    @pMainCompNo = @pMainCompNo,
				    @pNonceToken = '', 
					@pRtnTable = 'N',
				    @pRtnRowID = @sRollTranRID OUTPUT,
					@pErrCode = @sRollTranErrorCode OUTPUT,	
				    @pErrMsg = @sRollTranErrorMsg OUTPUT

				UPDATE trt SET
					trt.RowID = @sRollTranRID,
					wTranNo = cast(@sRollTranRID AS varchar(14))
				FROM #tmpRollTran trt 
				WHERE trt.wNewRowID = @wNewRowID
				AND RowID = 0

				UPDATE trt SET
					trt.wTranRowID = @sRollTranRID,
					trt.wTranNo = cast(@sRollTranRID AS varchar(14))
				FROM #sDataSet_SetRollTranBody trt 
				WHERE trt.wRowNum = @wNewRowID
				AND wTranRowID = 0

				--SELECT @sRollTranRID, @sRollTranErrorCode, @sRollTranErrorMsg
				--RETURN

				fetch next from cuRollTran into @wNewRowID,@wTranNo
			END

			CLOSE cuRollTran

			DEALLOCATE cuRollTran
			--==========End Insert RollTran========================================================

			--==========Insert TmpRollTranDetail===================================================
			DECLARE @cuNewRowID int, @cuRowID bigint, @cuCompNo int, @cuCageCodeIn varchar(14),@cuTranNo varchar(14),@cuSeqNo int,@cuDate date,@cuShift char(1),
			@cuPeriodCodeIn varchar(14),@cuRollDateTime datetime2(7),@cuCashType varchar(5),@cuRolling numeric(22,4),@cuDailyBal numeric(22,4),
			@cuMthBal numeric(22,4),@cuRemark nvarchar(100),@cuSetType varchar(5), @cuUpdBy bigint, @cuUpdDt datetime2(7),@cuPrtPage int,@cuPrtRow int,@cuRollTranBal numeric(22,4),@cuIOURefNo varchar(50),
			@cuSettleInstantTranNo varchar(20),@cuYear varchar(4),@cuMonth varchar(2),
			@cuAgentCodeIn varchar(14),@cuCageDailyBal numeric(22,4),@cuCageMthBal numeric(22,4),@cuCurrCode varchar(3),@cuFxRate numeric(12,6),@cuIsMthInterestRoll char(1),@cuIsLocalCapital char(1),
			@cuAuthBy bigint,@cuFxRateChip numeric(12,6),
			@cuRollingHKD numeric(22,4),@cuTelbSessionID varchar(35),@cuRollSource varchar(15),@cuGuid varchar(30),@cuArchive varchar(1),@cuSettleCurrCode varchar(3)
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
			
			DECLARE @cuSource_RowID bigint, @cuSource_OutstandingAmount NUMERIC(18,4), @cuSource_Type varchar(10), @cuSource_SourceType varchar(15), @cuSource_UsedAmount NUMERIC(18,4),
				@cuSource_RefNo varchar(50)

			DECLARE @sDtlAmount NUMERIC(18,4), @sRollTypeCode varchar(5)

			CREATE TABLE #tmpTranDtlCount(
				wTranNo varchar(14),
				wSeqNo int,
				wDailyBal numeric(22,4),
				wMthBal numeric(22,4),
				wRollTranBal numeric(22,4),
				wCageDailyBal numeric(22,4),
				wCageMthBal numeric(22,4)
			)

			DECLARE cuSetRollTranDtl CURSOR FORWARD_ONLY
			FOR
			SELECT 
				sdb.wRowNum AS wNewRowID, 0 AS RowID, sdh.wCompNo, sdh.wCageCodeIn, sdb.wTranNo, 0 AS wSeqNo, sdh.wDate,
					sdh.wShift, sdh.wPeriodCodeIn, sdh.wRollDateTime, 'N' AS wCashType, sdb.wRolling, 0 AS wDailyBal, 0 AS wMthBal,
					sdb.wRemark, sdh.wSetType, sdh.wUpdBy, sdh.wUpdDt, 0 AS wPrtPage, 0 AS wPrtRow, sdb.wTotalRolling AS wRollTranBal, '' AS wIOURefNo,
					sdb.wSettleInstantTranNo, sdh.wYear, sdh.wMonth, sdh.wAgentCodeIn, 0 AS wCageDailyBal, 0 AS wCageMthBal,
					sdh.wCurrCode, sdh.wFxRate, sdh.wIsMthInterestRoll, sdh.wIsLocalCapital, 0 AS wAuthBy, sdh.wFxRateChip,
					(sdb.wRolling * sdh.wFxRateChip * sdh.wFxRate) as wRollingHKD, 
					'' AS wTelbSessionID, '' AS wRollSource, sdb.wGuid, 'N' AS wArchive, sdh.wSettleCurrCode
					--, sdb.wCashAmt, sdb.wCapitalAmt, sdb.wIOUAmt, sdb.wCIOUAmt, sdb.wMIOUAmt
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID
			WHERE sdb.wRolling <> 0

			OPEN cuSetRollTranDtl

			FETCH NEXT
			FROM cuSetRollTranDtl
			INTO @cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,@cuShift ,
			@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@cuRolling,@cuDailyBal ,
			@cuMthBal,@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuIOURefNo ,
			@cuSettleInstantTranNo,@cuYear,@cuMonth,
			@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,
			@cuAuthBy ,@cuFxRateChip,
			@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode
			--, @cuCashAmt, @cuCapitalAmt, @cuIOUAmt, @cuCIOUAmt, @cuMIOUAmt

			--SELECT '##4', MIN(tsd.RowID), SUM(tsd.wAmount) - SUM(tsd.wUsedAmount), tsd.wType, tsd.wSourceType , SUM(tsd.wUsedAmount), tsd.wRefNo
			--		FROM #tmpSourceDtl tsd
			--		GROUP BY tsd.wType, tsd.wSourceType, tsd.wRefNo

			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					DECLARE cuSource CURSOR FORWARD_ONLY
					FOR
					SELECT MIN(tsd.RowID), SUM(tsd.wAmount) - SUM(tsd.wUsedAmount), tsd.wType, tsd.wSourceType , SUM(tsd.wUsedAmount), tsd.wRefNo
					FROM #tmpSourceDtl tsd
					GROUP BY tsd.wType, tsd.wSourceType, tsd.wRefNo

					OPEN cuSource

					FETCH NEXT
					FROM cuSource
					INTO
						@cuSource_RowID, @cuSource_OutstandingAmount, @cuSource_Type, @cuSource_SourceType, @cuSource_UsedAmount, @cuSource_RefNo

					WHILE (@@FETCH_STATUS = 0)
					BEGIN
						--IF (@cuSource_Type = 'CASH' OR @cuSource_Type = 'ECHIP_B') AND @cuSource_OutstandingAmount >= @cuCashAmt BEGIN
						--	SET @sDtlAmount = @cuCashAmt
						--	SET @sRollTypeCode = 'C'
						--END ELSE IF (@cuSource_Type = 'CASH' OR @cuSource_Type = 'ECHIP_B')  AND @cuSource_OutstandingAmount < @cuCashAmt BEGIN
						--	SET @sDtlAmount = @cuSource_OutstandingAmount
						--	SET @sRollTypeCode = 'C'
						--END ELSE IF @cuSource_Type IN ('EIOU','ESPIOU') BEGIN
						--	IF @cuSource_SourceType = 'HOLD_STORE' BEGIN
						--		IF @cuSource_OutstandingAmount >= @cuCashAmt BEGIN
						--			SET @sDtlAmount = @cuCashAmt
						--			SET @sRollTypeCode = 'C'
						--		END 
						--		ELSE BEGIN
						--			SET @sDtlAmount = @cuSource_OutstandingAmount
						--			SET @sRollTypeCode = 'C'
						--		END
						--	END
						--	ELSE IF @cuSource_SourceType IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M') BEGIN
						--		IF @cuSource_OutstandingAmount >= @cuCapitalAmt BEGIN
						--			SET @sDtlAmount = @cuCapitalAmt
						--			SET @sRollTypeCode = 'S'
						--		END 
						--		ELSE BEGIN
						--			SET @sDtlAmount = @cuSource_OutstandingAmount
						--			SET @sRollTypeCode = 'S'
						--		END
						--	END
						--	ELSE IF @cuSource_SourceType = 'IOU' BEGIN
						--		IF @cuSource_OutstandingAmount >= @cuIOUAmt BEGIN
						--			SET @sDtlAmount = @cuIOUAmt
						--			SET @sRollTypeCode = 'I'
						--		END 
						--		ELSE BEGIN
						--			SET @sDtlAmount = @cuSource_OutstandingAmount
						--			SET @sRollTypeCode = 'I'
						--		END
						--	END
						--	ELSE IF @cuSource_SourceType IN ('CIO','HOLD_MAXIOU') BEGIN
						--		IF @cuSource_OutstandingAmount >= @cuCIOUAmt BEGIN
						--			SET @sDtlAmount = @cuCIOUAmt
						--			SET @sRollTypeCode = 'CI'
						--		END 
						--		ELSE BEGIN
						--			SET @sDtlAmount = @cuSource_OutstandingAmount
						--			SET @sRollTypeCode = 'CI'
						--		END
						--	END
						--	ELSE IF @cuSource_SourceType = 'MTHINT' BEGIN
						--		IF @cuSource_OutstandingAmount >= @cuMIOUAmt BEGIN
						--			SET @sDtlAmount = @cuMIOUAmt
						--			SET @sRollTypeCode = 'I'
						--		END 
						--		ELSE BEGIN
						--			SET @sDtlAmount = @cuSource_OutstandingAmount
						--			SET @sRollTypeCode = 'I'
						--		END
						--	END
						--END

						--UPDATE tsd SET 
						--	tsd.wUsedAmount = tsd.wUsedAmount + @sDtlAmount
						--FROM #tmpSourceDtl tsd
						--WHERE tsd.RowID = @cuSource_RowID

						--IF @sRollTypeCode = 'C' BEGIN
						--	SET @cuCashAmt = @cuCashAmt - @sDtlAmount
						--END
						--ELSE IF @sRollTypeCode = 'I' BEGIN
						--	SET @cuIOUAmt = @cuIOUAmt - @sDtlAmount
						--END
						--ELSE IF @sRollTypeCode = 'CI' BEGIN
						--	SET @cuCIOUAmt = @cuCIOUAmt - @sDtlAmount
						--END
						--ELSE IF @sRollTypeCode = 'MI' BEGIN
						--	SET @cuMIOUAmt = @cuMIOUAmt - @sDtlAmount
						--END
						--ELSE IF @sRollTypeCode = 'S' BEGIN
						--	SET @cuCapitalAmt = @cuCapitalAmt - @sDtlAmount
						--END

						IF ISNULL(@cuRolling,0) <> 0 BEGIN
							IF (@cuSource_Type = 'CASH' OR @cuSource_Type = 'ECHIP_B') AND @cuSource_OutstandingAmount >= @cuRolling BEGIN
								SET @sDtlAmount = @cuRolling
								SET @sRollTypeCode = 'C'
							END ELSE IF (@cuSource_Type = 'CASH' OR @cuSource_Type = 'ECHIP_B')  AND @cuSource_OutstandingAmount < @cuRolling BEGIN
								SET @sDtlAmount = @cuSource_OutstandingAmount
								SET @sRollTypeCode = 'C'
							END ELSE IF @cuSource_Type IN ('EIOU','ESPIOU') BEGIN
								IF @cuSource_SourceType = 'HOLD_STORE' BEGIN
									IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
										SET @sDtlAmount = @cuRolling
										SET @sRollTypeCode = 'C'
									END 
									ELSE BEGIN
										SET @sDtlAmount = @cuSource_OutstandingAmount
										SET @sRollTypeCode = 'C'
									END
								END
								ELSE IF @cuSource_SourceType IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M') BEGIN
									IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
										SET @sDtlAmount = @cuRolling
										SET @sRollTypeCode = 'S'
									END 
									ELSE BEGIN
										SET @sDtlAmount = @cuSource_OutstandingAmount
										SET @sRollTypeCode = 'S'
									END
								END
								ELSE IF @cuSource_SourceType = 'IOU' BEGIN
									IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
										SET @sDtlAmount = @cuRolling
										SET @sRollTypeCode = 'I'
									END 
									ELSE BEGIN
										SET @sDtlAmount = @cuSource_OutstandingAmount
										SET @sRollTypeCode = 'I'
									END
								END
								ELSE IF @cuSource_SourceType IN ('CIO','HOLD_MAXIOU') BEGIN
									IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
										SET @sDtlAmount = @cuRolling
										SET @sRollTypeCode = 'CI'
									END 
									ELSE BEGIN
										SET @sDtlAmount = @cuSource_OutstandingAmount
										SET @sRollTypeCode = 'CI'
									END
								END
								ELSE IF @cuSource_SourceType = 'MTHINT' BEGIN
									IF @cuSource_OutstandingAmount >= @cuRolling BEGIN
										SET @sDtlAmount = @cuRolling
										SET @sRollTypeCode = 'I'
									END 
									ELSE BEGIN
										SET @sDtlAmount = @cuSource_OutstandingAmount
										SET @sRollTypeCode = 'I'
									END
								END
							END
						END
						
						UPDATE tsd SET 
							tsd.wUsedAmount = tsd.wUsedAmount + @sDtlAmount
						FROM #tmpSourceDtl tsd
						WHERE tsd.RowID = @cuSource_RowID

						IF @sDtlAmount <> 0 BEGIN
							SET @cuRolling = @cuRolling - @sDtlAmount
						END

						INSERT INTO #tmpRollTranDtl
						(
						    wNewRowID,RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,
							wShift,wPeriodCodeIn,wRollDateTime,wCashType,wRolling,wDailyBal,wMthBal,
							wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,wIOURefNo,
							wSettleInstantTranNo,wYear,wMonth,wAgentCodeIn,wCageDailyBal,wCageMthBal,
							wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital,wAuthBy,wFxRateChip,
							wRollingHKD,wTelbSessionID,wRollSource,wGuid,wArchive,wSettleCurrCode,
							wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOUAmt,wRollTypeCode
						)VALUES(
							@cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,
							@cuShift ,@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@sDtlAmount,@cuDailyBal ,@cuMthBal,
							@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuSource_RefNo ,
							@cuSettleInstantTranNo,@cuYear,@cuMonth,@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,
							@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,@cuAuthBy ,@cuFxRateChip,
							@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode, 
							(CASE WHEN @sRollTypeCode = 'C' THEN @sDtlAmount ELSE 0 END), 
							(CASE WHEN @sRollTypeCode = 'S' THEN @sDtlAmount ELSE 0 END),
							(CASE WHEN @sRollTypeCode = 'I' THEN @sDtlAmount ELSE 0 END),
							(CASE WHEN @sRollTypeCode = 'CI' THEN @sDtlAmount ELSE 0 END),
							(CASE WHEN @sRollTypeCode = 'MI' THEN @sDtlAmount ELSE 0 END),
							@sRollTypeCode
						)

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
							
						fetch next from cuSource into @cuSource_RowID, @cuSource_OutstandingAmount, @cuSource_Type, @cuSource_SourceType, @cuSource_UsedAmount, @cuSource_RefNo
					END

					CLOSE cuSource

					DEALLOCATE cuSource

				fetch next from cuSetRollTranDtl into @cuNewRowID, @cuRowID, @cuCompNo, @cuCageCodeIn,@cuTranNo,@cuSeqNo ,@cuDate ,@cuShift ,
					@cuPeriodCodeIn,@cuRollDateTime,@cuCashType,@cuRolling,@cuDailyBal ,
					@cuMthBal,@cuRemark,@cuSetType, @cuUpdBy, @cuUpdDt,@cuPrtPage ,@cuPrtRow ,@cuRollTranBal,@cuIOURefNo ,
					@cuSettleInstantTranNo,@cuYear,@cuMonth,
					@cuAgentCodeIn,@cuCageDailyBal,@cuCageMthBal,@cuCurrCode,@cuFxRate,@cuIsMthInterestRoll,@cuIsLocalCapital,
					@cuAuthBy ,@cuFxRateChip,
					@cuRollingHKD,@cuTelbSessionID,@cuRollSource,@cuGuid,@cuArchive,@cuSettleCurrCode
					--, @cuCashAmt, @cuCapitalAmt, @cuIOUAmt, @cuCIOUAmt, @cuMIOUAmt
			END

			CLOSE cuSetRollTranDtl

			DEALLOCATE cuSetRollTranDtl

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
				
				SET @sRollTranDtlXML = 
				(SELECT 
				RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,
				wShift,wPeriodCodeIn,wRollDateTime,wCashType,wRolling,wDailyBal,wMthBal,
				wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wRollTranBal,wIOURefNo,
				wSettleInstantTranNo,wYear,wMonth,wAgentCodeIn,wCageDailyBal,wCageMthBal,
				wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital,wAuthBy,wFxRateChip,
				wRollingHKD,wTelbSessionID,wRollSource,wGuid,wArchive,wSettleCurrCode
				FROM #tmpRollTranDtl trtd WHERE trtd.wNewRowID = @wNewRowID
				FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC [spa].[SetRollTranDtl]
				@pXML = @sRollTranDtlXML,
				@pActionType = 'I',
				@pMainCompNo = @pMainCompNo,
				@pNonceToken = '', 
				@pRtnTable = 'N',
				@pRtnRowID = @sRollTranDtlRID OUTPUT,
				@pErrCode = @sRollTranDtlErrorCode OUTPUT,
				@pErrMsg = @sRollTranDtlErrorMsg OUTPUT

				UPDATE trtd SET
					trtd.RowID = @sRollTranDtlRID
				FROM #tmpRollTranDtl trtd 
				WHERE trtd.wNewRowID = @wNewRowID

				--SELECT '##7', @sRollTranDtlRID, @sRollTranDtlErrorCode, @sRollTranDtlErrorMsg

				fetch next from cuRollTranDtl into @wNewRowID
			END

			CLOSE cuRollTranDtl

			DEALLOCATE cuRollTranDtl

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

		--=================** Insert Rolling Centre==================================
		IF ISNULL(@pBatchGuid,'') <> '' BEGIN
			DECLARE @sRateType varchar(14),
					@sChipCode varchar(10),  
					@sCurrCode varchar(3), 
					@sIsSkipNation CHAR(1)

			SELECT @sRateType = sdh.wRateType, @sChipCode = sdh.wChipCode, @sCurrCode = sdh.wCurrCode, @sIsSkipNation = sdh.wIsSkipNation
			FROM #sDataSet_SetRollTranHdr sdh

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
				trtd.wRollTypeCode AS wSourceType,
				'O' AS wStatus,
				trtd.wRemark AS wRemark,
				NULL AS wCurrCode_Org,
				trtd.wFxRate AS wFxRate,
				NULL AS wCompNo_Org,
				NULL AS wCageCodeIn_Org,
				'I' AS RecordStage
			FROM #tmpRollTranDtl trtd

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
				RecordStage
			FROM #tmpSourceDtl trtd
				FOR XML RAW('Record'), ROOT('DataSet'))



			--SET @sRollCentreRatioXML = 

			EXEC [spa].[SetProcessRollingCentre] 
				@pRollingCentreDtlXML	= @sRollCentreDtlXML,
				@pRollingCentreRatioXML	= NULL,
				@pBatchGuid				= @pBatchGuid,
				@pSystage				= NULL,
				@pStatus				= NULL,
				@pAgentCodeIn			= @pAgentCodeIn,
				@pChipCode				= @sChipCode,
				@pCurrCode				= @sCurrCode,
				@pRateType				= @sRateType,
				@pIsSkipNation			= @sIsSkipNation,
				@pMainCompNo			= @pMainCompNo,
				@pNonceToken			='', 
				@pErrCode				=@pErrCode OUTPUT,
				@pErrMsg				=@pErrMsg OUTPUT
		END
		--/*
			INSERT INTO #tmpTotalRollRatio
			(
			    wTranNo,
			    wTotalCash,
			    wTotalCapital,
			    wTotalIOU,
			    wTotalCIOU,
			    wTotalMIO,
			    wTotalAll,
			    wCashRatio,
			    wCapitalRatio,
			    wIOURatio,
			    wCIOURatio,
			    wMIRatio
			)
			SELECT 
				trtd.wTranNo,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ISNULL(ertdr.wRollInput,0) ELSE 0 END) + sdb.wCashAmt,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ISNULL(ertdr.wRollInput,0) ELSE 0 END) + sdb.wCapitalAmt,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ISNULL(ertdr.wRollInput,0) ELSE 0 END) + sdb.wIOUAmt,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ISNULL(ertdr.wRollInput,0) ELSE 0 END) + sdb.wCIOUAmt,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ISNULL(ertdr.wRollInput,0) ELSE 0 END) + sdb.wMIOUAmt,
				SUM(ISNULL(ertdr.wRollInput,0)) + sdb.wCashAmt + sdb.wCIOUAmt + sdb.wIOUAmt + sdb.wMIOUAmt + sdb.wCapitalAmt,
				0,
				0,
				0,
				0,
				0
			FROM #sDataSet_SetRollTranBody sdb
			INNER JOIN #tmpRollTranDtl trtd ON trtd.wNewRowID = sdb.wRowNum
			LEFT JOIN dbo.eRollTranDtl ertd ON ertd.wTranNo = trtd.wTranNo
			LEFT JOIN dbo.eRollTranDtlRatio ertdr ON ertd.RowID = ertdr.wReferRID
			WHERE sdb.wRolling <> 0 
			GROUP BY trtd.wTranNo, sdb.wRolling, sdb.wCashAmt, sdb.wCIOUAmt, sdb.wIOUAmt,sdb.wMIOUAmt,sdb.wCapitalAmt

			UPDATE trr SET
				trr.wCashRatio = round((wTotalCash / wTotalAll),4),
				trr.wCapitalRatio = round((wTotalCapital / wTotalAll),4),
				trr.wIOURatio = round((wTotalIOU / wTotalAll),4),
				trr.wCIOURatio = round((wTotalCIOU / wTotalAll),4),
				trr.wMIRatio = round((wTotalMIO / wTotalAll),4)
			FROM #tmpTotalRollRatio trr

			UPDATE trr
			SET trr.wCashRatio = CASE WHEN wCashRatio > 0.1 THEN 1 - ( wCapitalRatio + wIOURatio + wCIOURatio + wMIRatio) ELSE wCashRatio END,
				trr.wCapitalRatio = CASE WHEN wCashRatio <= 0.1 AND wCapitalRatio > 0.1 THEN 1 - (wCashRatio + wIOURatio + wCIOURatio + wMIRatio) ELSE wCapitalRatio END,
				trr.wIOURatio = CASE WHEN wCashRatio <= 0.1 AND wCapitalRatio <= 0.1 AND wIOURatio > 0.1 THEN 1 - (wCashRatio + wCapitalRatio + wCIOURatio + wMIRatio) ELSE wIOURatio END,
				trr.wCIOURatio = CASE WHEN wCashRatio <= 0.1 AND wCapitalRatio <= 0.1 AND wIOURatio <= 0.1 AND wCIOURatio > 0.1 THEN 1 - (wCashRatio + wCapitalRatio + wIOURatio + wMIRatio) ELSE wCIOURatio END,
				trr.wMIRatio = CASE WHEN wCashRatio <= 0.1 AND wCapitalRatio <= 0.1 AND wIOURatio <= 0.1 AND wCIOURatio <= 0.1 THEN 1 - (wCashRatio + wCapitalRatio + wIOURatio + wCIOURatio) ELSE wMIRatio END
			FROM #tmpTotalRollRatio trr 
			WHERE (trr.wCashRatio + trr.wCapitalRatio + trr.wIOURatio + trr.wCIOURatio + trr.wMIRatio) > 1

			UPDATE trr
			SET 
				trr.wIOURatio = CASE WHEN wIOURatio > 0.1 THEN 1 - (wCashRatio + wCapitalRatio + wCIOURatio + wMIRatio) ELSE wIOURatio END,
				trr.wCIOURatio = CASE WHEN wIOURatio <= 0.1 AND wCIOURatio > 0.1 THEN 1 - (wCashRatio + wCapitalRatio + wIOURatio + wMIRatio) ELSE wCIOURatio END,
				trr.wCashRatio = CASE WHEN wIOURatio <= 0.1 AND wCIOURatio <= 0.1 AND wCashRatio > 0.1 THEN 1 - ( wCapitalRatio + wIOURatio + wCIOURatio + wMIRatio) ELSE wCashRatio END,
				trr.wCapitalRatio = CASE WHEN wIOURatio <= 0.1 AND wCIOURatio <= 0.1 AND wCashRatio <= 0.1 AND wCapitalRatio > 0.1 THEN 1 - (wCashRatio + wIOURatio + wCIOURatio + wMIRatio) ELSE wCapitalRatio END,
				trr.wMIRatio = CASE WHEN wIOURatio <= 0.1 AND wCIOURatio <= 0.1 AND wCashRatio <= 0.1 AND wCapitalRatio <= 0.1 THEN 1 - (wCashRatio + wCapitalRatio + wIOURatio + wCIOURatio) ELSE wMIRatio END
			FROM #tmpTotalRollRatio trr 
			WHERE (trr.wCashRatio + trr.wCapitalRatio + trr.wIOURatio + trr.wCIOURatio + trr.wMIRatio) < 1

			-- Insert TmpRollTranDtlRatio C Type
			INSERT INTO #tmpRollTranDtlRatio
			(
			    wNewRowID,
			    RowID,wReferRID,wRollTypeCode,wRollInput,
			    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
			)
			SELECT 0 AS wNewRowID,
				0 AS RowID, trtd.RowID AS wReferRID, 'C' AS wRollTypeCode, sdb.wCashAmt AS wRollInput,
				sdb.wCashAmt AS wRollRatio, trr.wCashRatio AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID 
			INNER JOIN #tmpRollTranDtl trtd ON trtd.wNewRowID = sdb.wRowNum
			LEFT JOIN #tmpTotalRollRatio trr ON trr.wTranNo = trtd.wTranNo
			WHERE sdb.wRolling <> 0 

			-- Insert TmpRollTranDtlRatio CI Type
			INSERT INTO #tmpRollTranDtlRatio
			(
			    wNewRowID,
			    RowID,wReferRID,wRollTypeCode,wRollInput,
			    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
			)
			SELECT 0 AS wNewRowID,
				0 AS RowID, trtd.RowID AS wReferRID, 'CI' AS wRollTypeCode, sdb.wCIOUAmt AS wRollInput,
				sdb.wCIOUAmt AS wRollRatio, trr.wCIOURatio AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID 
			INNER JOIN #tmpRollTranDtl trtd ON trtd.wNewRowID = sdb.wRowNum
			LEFT JOIN #tmpTotalRollRatio trr ON trr.wTranNo = trtd.wTranNo
			WHERE sdb.wRolling <> 0 

			-- Insert TmpRollTranDtlRatio I Type
			INSERT INTO #tmpRollTranDtlRatio
			(
			    wNewRowID,
			    RowID,wReferRID,wRollTypeCode,wRollInput,
			    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
			)
			SELECT 0 AS wNewRowID,
				0 AS RowID, trtd.RowID AS wReferRID, 'I' AS wRollTypeCode, sdb.wIOUAmt AS wRollInput,
				sdb.wIOUAmt AS wRollRatio, trr.wIOURatio AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID 
			INNER JOIN #tmpRollTranDtl trtd ON trtd.wNewRowID = sdb.wRowNum
			LEFT JOIN #tmpTotalRollRatio trr ON trr.wTranNo = trtd.wTranNo
			WHERE sdb.wRolling <> 0 

			-- Insert TmpRollTranDtlRatio MI Type
			INSERT INTO #tmpRollTranDtlRatio
			(
			    wNewRowID,
			    RowID,wReferRID,wRollTypeCode,wRollInput,
			    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
			)
			SELECT 0 AS wNewRowID,
				0 AS RowID, trtd.RowID AS wReferRID, 'MI' AS wRollTypeCode, sdb.wMIOUAmt AS wRollInput,
				sdb.wMIOUAmt AS wRollRatio, trr.wMIRatio AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID 
			INNER JOIN #tmpRollTranDtl trtd ON trtd.wNewRowID = sdb.wRowNum
			LEFT JOIN #tmpTotalRollRatio trr ON trr.wTranNo = trtd.wTranNo
			WHERE sdb.wRolling <> 0 

			-- Insert TmpRollTranDtlRatio S Type
			INSERT INTO #tmpRollTranDtlRatio
			(
			    wNewRowID,
			    RowID,wReferRID,wRollTypeCode,wRollInput,
			    wRollRatio,wRatio,wUpdBy,wUpdDt,wArchive
			)
			SELECT 0 AS wNewRowID,
				0 AS RowID, trtd.RowID AS wReferRID, 'S' AS wRollTypeCode, sdb.wCapitalAmt AS wRollInput,
				sdb.wCapitalAmt AS wRollRatio, trr.wCapitalRatio AS wRatio, sdh.wUpdBy, sdh.wUpdDt, 'N' AS wArchive
			FROM #sDataSet_SetRollTranHdr sdh
			INNER JOIN #sDataSet_SetRollTranBody sdb ON sdh.wAgentCodeIn = sdb.wAgentCodeIn AND sdh.wTmpRowID = sdb.wTmpHdrRowID 
			INNER JOIN #tmpRollTranDtl trtd ON trtd.wNewRowID = sdb.wRowNum
			LEFT JOIN #tmpTotalRollRatio trr ON trr.wTranNo = trtd.wTranNo
			WHERE sdb.wRolling <> 0 

			DECLARE @sCTRowNo bigint, @sUpdateCount int

			SELECT @sUpdateCount = COUNT(1) FROM #tmpRollTranDtlRatio

			exec dbo.spaGetRowID @pMainCompNo, 'eRollTranDtlRatio', @sUpdateCount, @sCTRowNo output
				set @sCTRowNo -= @sUpdateCount 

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

		EXEC sp_xml_removedocument @sDocHdrHandle
		EXEC sp_xml_removedocument @sDocBodyHandle
END
GO
