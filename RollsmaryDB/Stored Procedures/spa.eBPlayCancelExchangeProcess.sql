SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- SP for Update back settle Amount to AGENT / COMP / Participant
CREATE PROCEDURE [spa].[eBPlayCancelExchangeProcess]
	@pBPlayTranRID BIGINT,
	@pUpdBy BIGINT,
	@pRtnCode INT OUTPUT,
	@pErrMessage NVARCHAR(2000) OUTPUT,
	@pMainCompNo INT
	/*
		

		-- for insert
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec [spa].[eBPlayCancelExchangeProcess] '10558',1000000124,@sRtnCode output,@sErrMessage output,10
		Select @sRtnCode,@sErrMessage

		-- For Checking
		Select * from eChipTran where wRefNo = 'BTA00292' --and wAgentCodeIn = '1000048719'
		Select * from eCapitalTran where wBPlayRefNo = 'BTA00292'
		Select * from eIOUTran where wBPlayRefNo = 'BTA00292'
	*/
AS
BEGIN
	SET NOCOUNT ON;

	--FOR EDMX
	--declare  @ResulteChipTran as TABLE
	--(
	--	RowID int primary key
	--	,wTranType nvarchar(2)
	--	,wAgentCodeIn varchar(18)
	--	,wCashChip numeric(18,9)
	--	,wRemark nvarchar(1000)
	--	,wAgentCode nvarchar(20)
	--	,wCName nvarchar(30)
	--);
	--select * from @ResulteChipTran
	--return
	DECLARE @sVoidGuid AS VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo, 'BCP')--FORMAT(DATEADD(HOUR, 8, GETUTCDATE()), 'yyyyMMddHHmmssfff')
	DECLARE @sGuid AS VARCHAR(30) = ''
	DECLARE @sBPlayRefNo AS VARCHAR(20)

	SELECT @sBPlayRefNo = vbtd.wRefNo
	FROM dbo.vwBPlayTranDtl vbtd
	WHERE vbtd.wBPlayTranRID = @pBPlayTranRID

	SELECT TOP 1 @sGuid = ebel.wGuidGen
	FROM dbo.eBPlayExchangeLog ebel
	WHERE ebel.wBPlayRefNo = @sBPlayRefNo
		AND ebel.wStatus = 'A'

	IF (@sGuid != '')
	BEGIN
		SELECT *
		INTO #TmpBFTran
		FROM eBFTran eb
		WHERE eb.wGuid = @sGuid

		SELECT *
		INTO #TmpChipTran
		FROM eChipTran ect
		WHERE ect.wGuid = @sGuid

		SELECT *
		INTO #TmpCapitalTran
		FROM eCapitalTran ect
		WHERE ect.wGuid = @sGuid

		SELECT *
		INTO #TmpIOUTran
		FROM eIOUTran ei
		WHERE ei.wGuid = @sGuid
	END

	DECLARE @sLocationGrp VARCHAR(15)
	DECLARE @sCurrCode VARCHAR(3)
	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sCapital NUMERIC(18, 4)
	DECLARE @sCntOverWithDraw INT = 0
	DECLARE @sCntHoldStoreChecking INT = 0
	DECLARE @sCntHoldStoreCashChip INT = 0
	DECLARE @sCntBFTran INT = 0

	CREATE TABLE #sCurrList (
		wCurr VARCHAR(3),
		wCName NVARCHAR(20),
		wEName NVARCHAR(20),
		wFxRate NUMERIC(12,6) DEFAULT 0,
		wFxRateDivide NUMERIC(12,6) DEFAULT 0,
		wToCurr VARCHAR(3)
		);

	INSERT INTO #sCurrList (
		wCurr,
		wCName,
		wEName,
		wFxRate,
		wFxRateDivide,
		wToCurr
		)
	EXEC dbo.spqGetCurrList '',
		'HKD',
		'',
		'';

	SET @pRtnCode = 0
	SET @pErrMessage = ''

	IF @sGuid != ''
	BEGIN
		-- Check Settle Status before start
		IF NOT EXISTS (
				SELECT *
				FROM vwBPlayTranDtl
				WHERE wBPlayTranRID = @pBPlayTranRID
					AND wStatusBPlay = '11'
				)
		BEGIN
			SET @pRtnCode = 1
			SET @pErrMessage = 'Not yet settle'
		END

		-- Check Exchange Status before start
		IF EXISTS (
				SELECT *
				FROM eBPlayTran
				WHERE RowID = @pBPlayTranRID
					AND isnull(wExchangeStatus, 'N') = 'N'
				)
		BEGIN
			SET @pRtnCode = 2
			SET @pErrMessage = 'Already Cancel Exchange'
		END

		IF EXISTS (
				SELECT *
				FROM #TmpChipTran tct
				)
		BEGIN
			UPDATE #TmpChipTran
			SET wTranType = CASE WHEN wTranType = 'CS' THEN 'CR' ELSE 'CS' END -- nvarchar
				;

			WITH cteThisTranWithdraw
			AS (
				SELECT ct.wCompNo,
					ct.wAgentCodeIn,
					a.wAgentCode_Display,
					ct.wCurrCode,
					SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * wCashChip) AS wCashChip
				FROM #TmpChipTran ct
				INNER JOIN mAgent a
					ON ct.wAgentCodeIn = a.wAgentCodeIn
						AND a.wType IN ('AGENT', 'STORE')
						AND a.wStoreNegative != 'Y'
				INNER JOIN (
					SELECT wAgentCodeIn
					FROM #TmpChipTran
					WHERE wTranType = 'CR'
					GROUP BY wAgentCodeIn
					) AS aFil
					ON aFil.wAgentCodeIn = a.wAgentCodeIn
				GROUP BY ct.wCompNo,
					ct.wAgentCodeIn,
					a.wAgentCode_Display,
					ct.wCurrCode
				)
			SELECT TOP 1 @sCntOverWithDraw = 1
			FROM cteThisTranWithdraw cte
			LEFT JOIN mAgentBal ab
				ON cte.wAgentCodeIn = ab.wAgentCodeIn
					AND cte.wCompNo = ab.wCompNo
					AND cte.wCurrCode = ab.wCurrCode
			WHERE ISNULL(cte.wCashChip, 0) + ISNULL(ab.wStoreCashChip, 0) < 0

			IF isnull(@sCntOverWithDraw, 0) > 0
			BEGIN
				SET @pRtnCode = 3;
				SET @pErrMessage = N'存卡餘款不足,不能取消交易';
			END
					--Check Out of Hold Store Cash Chip And Out of StoreNegativeAmt
					;

			WITH cteChipTranBalance
			AS (
				SELECT ct.wAgentCodeIn AS wAgentCodeIn,
					ct.wCurrCode,
					SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) AS wCashChip
				FROM #TmpChipTran ct
				INNER JOIN mAgent a
					ON ct.wAgentCodeIn = a.wAgentCodeIn
						AND a.wType IN ('AGENT', 'STORE')
				WHERE ct.wType = 'B'
				GROUP BY ct.wAgentCodeIn,
					ct.wCurrCode
				)
			SELECT @sCntHoldStoreChecking = COUNT(*)
			FROM cteChipTranBalance AS ctb
			GROUP BY ctb.wAgentCodeIn,
				ctb.wCurrCode
			HAVING SUM(ISNULL(wCashChip, 0)) < 0

			IF (@sCntHoldStoreChecking > 0)
			BEGIN
					;

				WITH cteChipTranBalance
				AS (
					SELECT ct.wAgentCodeIn,
						ct.wCurrCode,
						wCashChip = SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip)
					FROM #TmpChipTran ct
					INNER JOIN mAgent a
						ON ct.wAgentCodeIn = a.wAgentCodeIn
							AND a.wType IN ('AGENT', 'STORE')
							AND a.wStoreNegative != 'Y'
					WHERE ct.wType = 'B'
					GROUP BY ct.wAgentCodeIn,
						ct.wCurrCode
					HAVING SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) < 0
					),
				cteAgentBal
				AS (
					SELECT ab.wAgentCodeIn,
						ab.wCurrCode,
						wStoreCashChip = SUM(wStoreCashChip),
						wHoldChipAmt = SUM(ISNULL(wHoldChipAmt, 0))
					FROM mAgentBal ab WITH (NOLOCK)
					INNER JOIN mCompany mc
						ON ab.wCompNo = mc.wCompNo
					INNER JOIN cteChipTranBalance ctb
						ON ab.wAgentCodeIn = ctb.wAgentCodeIn
							AND ab.wCurrCode = ctb.wCurrCode
					GROUP BY ab.wAgentCodeIn,
						ab.wCurrCode
					HAVING SUM(ISNULL(wHoldChipAmt, 0)) != 0
					)
				SELECT @sCntHoldStoreCashChip = COUNT(*)
				FROM cteChipTranBalance AS ctb
				INNER JOIN cteAgentBal ab WITH (NOLOCK)
					ON ctb.wAgentCodeIn = ab.wAgentCodeIn
						AND ctb.wCurrCode = ab.wCurrCode
				GROUP BY ab.wAgentCodeIn,
					ab.wCurrCode
				HAVING SUM(ISNULL(wHoldChipAmt, 0)) > SUM(ISNULL(ab.wStoreCashChip, 0)) + SUM(ISNULL(ctb.wCashChip, 0))

				IF @sCntHoldStoreCashChip > 0
				BEGIN
					SET @pRtnCode = 5;
					SET @pErrMessage = N'存卡結餘不可少於Hold存卡數,不能取消交易';
				END
			END
		END

		IF EXISTS (
				SELECT *
				FROM #TmpCapitalTran
				)
		BEGIN
			UPDATE #TmpCapitalTran
			SET wTranType = CASE WHEN wTranType = 'CS' THEN 'CR' ELSE 'CS' END -- nvarchar

			SELECT TOP 1 @sLocationGrp = mc.wLocationGrp,
				@sCurrCode = tct.wCurrCode,
				@sCapital = tct.wAmount,
				@sAgentCodeIn = tct.wAgentCodeIn
			FROM #TmpCapitalTran tct
			INNER JOIN mCompany mc
				ON tct.wCompNo = mc.wCompNo

			SET @sCntHoldStoreCashChip = 0

			SELECT @sCntHoldStoreCashChip = COUNT(*)
			FROM dbo.mAgentBal mab
			WHERE mab.wCurrCode = @sCurrCode
				AND mab.wAgentCodeIn = @sAgentCodeIn
			HAVING sum(mab.wStoreCashChip) < @sCapital

			IF @sCntHoldStoreCashChip > 0
			BEGIN
				SET @pRtnCode = 6;
				SET @pErrMessage = N'凍結存款不可少於存卡數,不能取消交易';
			END

			PRINT @sCurrCode + ',' + @sAgentCodeIn + ',' + @sLocationGrp + ',' + CONVERT(NVARCHAR(20), @sCapital)
		END

		IF EXISTS (
				SELECT *
				FROM #TmpBFTran
				)
		BEGIN
			SELECT @sCntBFTran = COUNT(*)
			FROM eBFTran eb
			WHERE eb.wGuid = @sGuid
				AND eb.wTotSetAmt != 0

			IF @sCntBFTran > 0
			BEGIN
				SET @pRtnCode = 7;
				SET @pErrMessage = N'消費數已還,不能取消交易';
			END
		END
	END
	ELSE
	BEGIN
		SET @pRtnCode = 8;
		SET @pErrMessage = N'不能取消交易';
	END

	
	-------------------------------------------------------------------------------------------------------------
	--Create Tran Record
	IF (@pRtnCode = 0)
	BEGIN TRY
		BEGIN TRAN ExchangeTran

		DECLARE @sGameSite BIGINT = '0',
			@sCurDate DATETIME2 = DATEADD(HOUR, 8, GETUTCDATE()),
			@sPeriodCodeIn VARCHAR(14),
			@sShiftDate DATETIME2,
			@sShift INT,
			@sRID BIGINT,
			@sStartRID BIGINT = 0,
			@sYearMth VARCHAR(6)
		DECLARE @sUpdateCount AS INT,
			@sCTRowNo AS BIGINT

		SELECT @sGameSite = bpd.wGameSite
		FROM vwBPlayTranDtl bpd
		INNER JOIN eBPlayTranAgent bpa
			ON bpd.wBPlayTranRID = bpa.wBPlayTranRID
				AND bpd.wAgentCodeIn = bpa.wAgentCodeIn
		INNER JOIN mAgent ma
			ON bpa.wAgentCodeIn = ma.wAgentCodeIn
		WHERE bpd.wBPlayTranRID = @pBPlayTranRID

		SELECT @sPeriodCodeIn = isnull(sp.wPeriodCodeIn, ''),
			@sYearMth = sp.wYear + sp.wMonth,
			@sShiftDate = cs.wDate,
			@sShift = cs.wShift
		FROM mSettlePeriod sp
		INNER JOIN eCompShift cs
			ON cs.wCompNo = sp.wCompNo
		WHERE cs.wCompno = @sGameSite
			AND cs.wComplete = 0
			AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate

		--Void eIOUTran
		IF EXISTS (
				SELECT *
				FROM #TmpIOUTran
				)
		BEGIN
			UPDATE ei
			SET ei.wIsVoid = 'Y',
				ei.wStatus = 'C'
			FROM dbo.eIOUTran ei
			INNER JOIN #TmpIOUTran ti
				ON ei.RowID = ti.RowID
		END

		--Void eCapitalTran
		IF EXISTS (
				SELECT *
				FROM #TmpCapitalTran
				)
		BEGIN
			INSERT INTO eCapitalTran (
				wCompNo,
				wCageCodeIn,
				wDate,
				wCurDateTime,
				wShift,
				wOrgDate,
				wTranType,
				wAgentCodeIn,
				wDepositor,
				wRefNo,
				wChipCode,
				wAmount,
				wAmount_ToNew,
				wDayIssueInterest,
				wType,
				wRemark,
				wStatus,
				wLastSettleDate,
				wTotSetAmt,
				wPeriodCodeIn,
				wPrtPage,
				wPrtRow,
				wLinkRefNo,
				wGuid,
				wUpdBy,
				wUpdDt,
				wIsInternal,
				wIsInterest,
				wInterestYearMth,
				wAuthBy,
				wCustomerRid,
				wRate,
				wIsIncludeCredit,
				wVoidRid,
				wIsVoid,
				wIOURid,
				wIOUType,
				wIOURefNo,
				wFreezeType,
				wOperateRefNo,
				wForeignRefNo,
				wForeignTourNo,
				wCurrCode,
				wFxRate,
				wAmountHKD,
				wAmount_ToNewHKD,
				wTotSetAmtHKD,
				wMType,
				wBPlayRefNo
				)
			SELECT wCompNo,
				wCageCodeIn,
				@sShiftDate AS wDate,
				DATEADD(HOUR, 8, GETUTCDATE()) AS wCurDateTime,
				@sShift AS wShift,
				DATEADD(HOUR, 8, GETUTCDATE()) AS wOrgDate,
				'CS',
				wAgentCodeIn,
				wDepositor,
				wRefNo,
				wChipCode,
				wAmount,
				wAmount_ToNew,
				wDayIssueInterest,
				wType,
				N'取消交易 ' + wRemark,
				wStatus,
				wLastSettleDate,
				wTotSetAmt,
				@sPeriodCodeIn AS wPeriodCodeIn,
				wPrtPage,
				wPrtRow,
				wLinkRefNo,
				@sVoidGuid,
				@pUpdBy,
				@sCurDate,
				wIsInternal,
				wIsInterest,
				wInterestYearMth,
				wAuthBy,
				wCustomerRid,
				wRate,
				wIsIncludeCredit,
				wVoidRid,
				wIsVoid,
				wIOURid,
				wIOUType,
				wIOURefNo,
				wFreezeType,
				wOperateRefNo,
				wForeignRefNo,
				wForeignTourNo,
				wCurrCode,
				wFxRate,
				wAmountHKD,
				wAmount_ToNewHKD,
				wTotSetAmtHKD,
				wMType,
				wBPlayRefNo
			FROM #TmpCapitalTran
		END

		PRINT 'eCapitalTran'

		--Void eChipTran
		IF EXISTS (
				SELECT *
				FROM #TmpChipTran
				)
		BEGIN
			SELECT @sUpdateCount = COUNT(*)
			FROM #TmpChipTran

			EXEC dbo.spaGetRowID @pMainCompNo,
				'eChipTran',
				@sUpdateCount,
				@sCTRowNo OUTPUT

			SET @sCTRowNo = @sCTRowNo - @sUpdateCount
				-------------------
				;

			WITH UpdList
			AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY wAgentCodeIn
						) AS wRecNum,
					*
				FROM #TmpChipTran
				)
			INSERT INTO eChipTran (
				RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wCurDateTime,
				wShift,
				wOrgDate,
				wCounter,
				wTranType,
				wAgentCodeIn,
				wDepositor,
				wRefNo,
				wChipCode,
				wCashChip,
				wNNChip,
				wStoreType,
				wType,
				wRemark,
				wStatus,
				wTotSetAmt_Cash,
				wTotSetAmt_NN,
				wPeriodCodeIn,
				wPrtPage,
				wPrtRow,
				wGuid,
				wUpdBy,
				wUpdDt,
				wGrpTotAmt_Cash,
				wIsInternal,
				wIsInterest,
				wAuthBy,
				wCustomerRid,
				wCurrCode,
				wFxRate,
				wToken
				)
			SELECT u.wRecNum + @sCTRowNo,
				u.wCompNo,
				wCageCodeIn,
				@sShiftDate,
				dateadd(millisecond, u.wRecNum, @sCurDate),
				@sShift,
				@sCurDate,
				'1',
				u.wTranType,
				u.wAgentCodeIn,
				'',
				wRefNo,
				'HKD',
				u.wCashChip,
				0,
				wStoreType,
				wType,
				N'取消交易' + u.wRemark,
				'O',
				wTotSetAmt_Cash,
				0,
				@sPeriodCodeIn,
				1,
				1,
				@sVoidGuid,
				@pUpdBy,
				@sCurDate,
				wGrpTotAmt_Cash,
				wIsInternal,
				wIsInterest,
				0,
				wCustomerRid,
				wCurrCode,
				wFxRate,
				NULL
			FROM UpdList u
		END

		PRINT 'eChipTran'

		--Void eBFTran (Add Once Settle to Void)
		IF EXISTS (
				SELECT *
				FROM #TmpBFTran
				)
		BEGIN
			DECLARE @sBFTranRowID AS BIGINT

			SELECT @sBFTranRowID
			FROM dbo.eBFTran eb
			WHERE eb.wGuid = @sGuid

			UPDATE dbo.eBFTran
			SET wTotSetAmt = wInAmt,
				wStatus = N'C',
				wUpdBy = @pUpdBy,
				wUpdDt = @sCurDate,
				wTotSetAmtHKD = wInAmtHKD
			WHERE wGuid = @sGuid

			--Add BFTranSettle    
			SELECT @sUpdateCount = COUNT(*)
			FROM #TmpBFTran

			EXEC dbo.spaGetRowID @pMainCompNo,
				'eBFTranSettle',
				@sUpdateCount,
				@sCTRowNo OUTPUT

			SET @sCTRowNo = @sCTRowNo - @sUpdateCount;

			WITH UpdList
			AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY wAgentCodeIn
						) AS wRecNum,
					*
				FROM #TmpBFTran
				)
			INSERT INTO eBFTranSettle (
				RowID,
				wCompNo,
				wCageCodeIn,
				wBFRID,
				wSettleRID,
				wAmount,
				wUpdBy,
				wUpdDt,
				wSettleInstantTranNo,
				wCurrCode,
				wFxRate,
				wAmountHKD,
				wGuId
				)
			SELECT u.wRecNum + @sCTRowNo,
				wCompNo,
				wCageCodeIn,
				u.RowID,
				@sBFTranRowID,
				u.wInAmt,
				@pUpdBy,
				@sCurDate,
				'',
				wCurrCode,
				wFxRate,
				wInAmtHKD,
				@sVoidGuid
			FROM UpdList u

			--Add BFTran 
			SELECT @sUpdateCount = COUNT(*)
			FROM #TmpBFTran

			EXEC dbo.spaGetRowID @pMainCompNo,
				'eBFTran',
				@sUpdateCount,
				@sCTRowNo OUTPUT

			SET @sCTRowNo = @sCTRowNo - @sUpdateCount;

			WITH UpdList
			AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY wAgentCodeIn
						) AS wRecNum,
					*
				FROM #TmpBFTran
				)
			INSERT INTO eBFTran (
				RowID,
				wCompNo,
				wCageCodeIn,
				wPeriodCodeIn,
				wDate,
				wShift,
				wCurDateTime,
				wTranNo,
				wAgentCodeIn,
				wFrAgentCodeIn,
				wCurrCode,
				wInAmt,
				wOutAmt,
				wExpirePeriod,
				wActionType,
				wItemGrp,
				wRemark,
				wTotSetAmt,
				wLastSettleDate,
				wStatus,
				wUpdBy,
				wUpdDt,
				wSettleTranNo,
				wPeriodCodeIn_Process,
				wBFRID,
				wSettleInstantTranNo,
				wFxRate,
				wInAmtHKD,
				wOutAmtHKD,
				wTotSetAmtHKD,
				wExpGroup,
				wGuid
				)
			SELECT u.wRecNum + @sCTRowNo,
				wCompNo,
				wCageCodeIn,
				wPeriodCodeIn,
				wDate,
				wShift,
				wCurDateTime,
				wTranNo,
				wAgentCodeIn,
				wFrAgentCodeIn,
				wCurrCode,
				0,
				wInAmt,
				wExpirePeriod,
				wActionType,
				wItemGrp,
				N'取消交易 ' + wRemark,
				0,
				wLastSettleDate,
				wStatus,
				@pUpdBy,
				@sCurDate,
				wSettleTranNo,
				wPeriodCodeIn_Process,
				wBFRID,
				wSettleInstantTranNo,
				wFxRate,
				0,
				wInAmtHKD,
				0,
				wExpGroup,
				@sVoidGuid
			FROM UpdList u
		END

		PRINT 'eBFTran'

		UPDATE dbo.eBPlayExchangeLog
		SET wGuidVoid = @sVoidGuid, -- varchar
			wStatus = 'T' -- varchar 
		WHERE wBPlayRefNo = @sBPlayRefNo
			AND wStatus = 'A'

		UPDATE eBPlayTran
		SET wExchangeStatus = 'N'
		WHERE RowID = @pBPlayTranRID

		COMMIT TRAN ExchangeTran
	END TRY

	BEGIN CATCH
		DECLARE @sA NVARCHAR(50);

		SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));

		IF XACT_STATE() != 0
			AND @@trancount > 0
		BEGIN
			ROLLBACK TRANSACTION;
		END

		DECLARE @vLogInfo NVARCHAR(MAX),
			@sProc NVARCHAR(100)
		DECLARE @sRtnCodeLog INT;
		DECLARE @sErrMessageLog NVARCHAR(MAX)

		SET @vLogInfo = '<SessionInfo: BPlay Cancel ExChange>'

		SELECT @sProc = OBJECT_NAME(@@PROCID)

		SET @pRtnCode = - 1;
		SET @pErrMessage = 'UNHANDLED_EXCEPTION';

		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProc,
			@vLogInfo,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT

		SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
	END CATCH

	IF object_id('tempdb..#TmpBFTran') IS NOT NULL
		DROP TABLE #TmpBFTran

	IF object_id('tempdb..#TmpChipTran') IS NOT NULL
		DROP TABLE #TmpChipTran

	IF object_id('tempdb..#TmpCapitalTran') IS NOT NULL
		DROP TABLE #TmpCapitalTran

	IF object_id('tempdb..#TmpIOUTran') IS NOT NULL
		DROP TABLE #TmpIOUTran
END

GO
