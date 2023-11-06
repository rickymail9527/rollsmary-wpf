SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalChipTranForInt] (
	/*
		Remark: OP#38520,凍結存款現金回贈處理, Recal eChipTranForInt&eChipTranBalForInt

		DECLARE @sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)

		EXEC [util].[RecalChipTranForInt] '1000050268', '2020-04-30', NULL, 0, @sErrCode OUTPUT, @sErrMsg OUTPUT

		SELECT @sErrCode AS pErrCode, @sErrMsg AS pErrMsg

		--2020-06-14 data换db
					 RollsMary.dbo.eChipTranBalForInt --> Rollsmary_Archive.dbo.eChipTranBalForInt
					 RollsMary.dbo.eChipTranCalForInt --> Rollsmary_Archive.dbo.eChipTranCalForInt
					 RollsMary.dbo.eChipTranCalDtlForInt --> Rollsmary_Archive.dbo.eChipTranCalDtlForInt 

		--2020-07-24 特別Skip AK966某條存款回贈,eChipTran的RowID是95000006651385,95000006658424 
	*/
	@pAgentCodeIn			VARCHAR(14),
	@pDate					DATE, --如果有传pDate的话, pFromDateTime和pToDateTime會以pDate的開始時間和結束時間為主
	@pFromDateTime			DATETIME2(7), --這個開始時間是一个月份的開始時間，每次最多一個Gen一個月的数据，開始gen的時候這個日期開始的所有數據都會清空
	@pTestMode				INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sThisTableName							VARCHAR(50) = 'eChipTranForInt', -- For RowID
			@sBeginTranCount						INT = 0,
			@sTableRecCount							INT = 0,

			@sRowID									BIGINT = 0,

			@sRowNum								BIGINT = 0,
			@sAgentCodeIn							VARCHAR(14),
			@sCompNo								INT,
			@sCageCodeIn							VARCHAR(14),
			@sCurDateTime							DATETIME2(7),
			@sDate									DATE,
			@sShift									CHAR(1),
			@sRefTableName							VARCHAR(20),
			@sRefRID								BIGINT,
			@sRefTranType							VARCHAR(2),
			@sRefAmt								NUMERIC(18,6),
			@sRefCurrCode							VARCHAR(3),
			@sGuid									VARCHAR(30) = '',

			@sPriority								INT,
			@sSeqNo									INT = 1,

			@sStoreCashChip_RowID					BIGINT,
			@sStoreCashChip_CompNo					INT,
			@sStoreCashChip_CageCodeIn				VARCHAR(14),
			@sStoreCashChip_CurrCode				VARCHAR(3),
			@sStoreCashChip_LocationGrp				VARCHAR(15),
			@sStoreCashChip							NUMERIC(18,6),
			@sStoreCashChip_ToHoldChipCurrCode		NUMERIC(18,6),

			@sHoldChip_RowID						BIGINT,
			@sHoldChip_CompNo						INT,
			@sHoldChip_CageCodeIn					VARCHAR(14),
			@sHoldChip_CurrCode						VARCHAR(3),
			@sHoldChip_LocationGrp					VARCHAR(15),
			@sHoldChipAmt							NUMERIC(18,6),
			@sHoldChipAmtOutstanding				NUMERIC(18,6),
			@sHoldChipAmt_ToStoreCashChipCurrCode	NUMERIC(18,6),

			@sFxRateDivide_Mth						NUMERIC(12,6),

			@sMainCompNo							INT = 95,
			@sMainCageCodeIn						VARCHAR(14) = '9500000001',
			@sFromDateTime							DATETIME2(7),
			@sToDateTime							DATETIME2(7),
			@sMinRecalDateTime						DATETIME2(7) = '2020-04-30', --最小的Recal時間,因為2020-04-30之前的數據第一次上Live的時候，這個月開始才需要計算司警凍結存款單
			@sYear									VARCHAR(4),
			@sMonth									VARCHAR(2)
			

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	IF @pDate IS NOT NULL --如果有传pDate的话, pFromDateTime和pToDateTime會以pDate的開始時間和結束時間為主
	BEGIN
		SET @sFromDateTime = @pDate
		SET @sToDateTime = DATEADD(DAY,1,@pDate)
	END
	ELSE
	BEGIN
		IF @pFromDateTime IS NULL
		BEGIN
			SET @sFromDateTime = @sMinRecalDateTime;
		END
		ELSE
		BEGIN
			SET @sFromDateTime = @pFromDateTime
		END
	END

	--不能Recal比最小的時間還小
	IF @sFromDateTime < @sMinRecalDateTime
	BEGIN
		SET @pErrCode = 999;
		SET @pErrMsg = CONCAT('FromDateTime Can Not Recal Before',FORMAT(@sMinRecalDateTime,'yyyy-MM-dd'))
		RAISERROR(@pErrMsg,16,1)
	END

	CREATE TABLE #sRecal_Delete_Records(
		wGuid VARCHAR(30) PRIMARY KEY
	)

	CREATE TABLE #sRecal_BeforeFromDateTime_StoreCashChip(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wStoreCashChip NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sRecal_BeforeFromDateTime_StoreCashChip(wAgentCodeIn)

	CREATE TABLE #sRecal_BeforeFromDateTime_HoldChip(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wHoldChip NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sRecal_BeforeFromDateTime_HoldChip(wAgentCodeIn)

	CREATE TABLE #sRecal_SettlePeriod(
		wYear VARCHAR(4),
		wMonth VARCHAR(2),
		wStartDate DATE,
		wEndDate DATE
	)

	CREATE TABLE #sRecal_Company(
		wCompNo INT,
		wLocationGrp VARCHAR(15)
	)
	CREATE INDEX index_key ON #sRecal_Company(wCompNo)

	CREATE TABLE #sRecal_TmpCurrRate_YearMth 
	(
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate_Mth NUMERIC(12,6),
		wFxRateDivide_Mth NUMERIC(12,6)
	)
	CREATE INDEX index_key ON #sRecal_TmpCurrRate_YearMth(wYearMth)

	CREATE TABLE #sRecal_TmpCurrRate 
	(
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate_Mth NUMERIC(12,6),
		wFxRateDivide_Mth NUMERIC(12,6)
	)

	CREATE TABLE #sRecal_CompShift
	(
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wDate DATE,
		wShift CHAR(1),
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7)
	)
	CREATE INDEX index_key ON #sRecal_CompShift(wCompNo,wCageCodeIn)

	CREATE TABLE #sNeedRecal(
		wRowNum BIGINT PRIMARY KEY,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurDateTime DATETIME2(7),
		wDate DATE,
		wShift CHAR(1),
		wRefTableName VARCHAR(20),
		wRefRID BIGINT,
		wRefTranType VARCHAR(2),
		wRefAmt NUMERIC(18,6),
		wRefCurrCode VARCHAR(3),
		wGuid VARCHAR(30)
	)
	CREATE INDEX index_key ON #sNeedRecal(wAgentCodeIn)

	CREATE TABLE #sRecal_ChipTranForInt
	(
		wRowNum BIGINT IDENTITY(1,1),
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurDateTime DATETIME2(7),
		wDate DATE,
		wShift CHAR(1),
		wTranType VARCHAR(2),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18,6),
		wLocGrpTotAmt NUMERIC(18,6),
		wRefTableName VARCHAR(20),
		wRefRID BIGINT,
		wRefTranType VARCHAR(2),
		wRefAmt NUMERIC(18,6),
		wRefCurrCode VARCHAR(3),
		wGuid VARCHAR(30)
	)

	--這個table存扣數後的ChipTranBalForInt
	CREATE TABLE #sRecal_ChipTranBalForInt
	(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wOrgTotAmt NUMERIC(18,6),
		wNewTotAmt NUMERIC(18,6),
		wRecordStatus VARCHAR(1),
		wLocationGrp VARCHAR(15),
		wLocGrpTotAmt NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sRecal_ChipTranBalForInt(wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode)

	CREATE TABLE #sRecal_HoldChip
	(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wHoldChipAmt NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sRecal_HoldChip(wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode)

	CREATE TABLE #sRecal_ChipTranCalForInt
	(
		wRowNum BIGINT IDENTITY(1,1),
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wStoreCashChip NUMERIC(18,6),
		wHoldChipAmt NUMERIC(18,6),
		wGuid VARCHAR(30),

		wLocationGrp VARCHAR(15),

		wStoreCashChipSettle NUMERIC(18,6), 
		wHoldChipAmtSettle NUMERIC(18,6),

		wStoreCashChipOutstanding NUMERIC(18,6),
		wHoldChipAmtOutstanding NUMERIC(18,6)
	)
	CREATE INDEX index_key ON #sRecal_ChipTranCalForInt(RowID)

	CREATE TABLE #sRecal_ChipTranCalDtlForInt
	(
		wRowNum BIGINT IDENTITY(1,1),
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wStoreCashChip NUMERIC(18,6),
		wStoreCashChipSettle NUMERIC(18,6),
		wStoreCashChipOutstanding NUMERIC(18,6),
		wRefRID BIGINT,
		wHoldChipCurrCode VARCHAR(3),
		wHoldChipAmt NUMERIC(18,6),
		wFxRateDivide NUMERIC(12,6),
		wGuid VARCHAR(30),
		wPriority INT,
		wSeqNo INT,
	)

	--匯率不存在的情況
	CREATE TABLE #sRecal_NoExistCurrRate(
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wAgentCodeIn VARCHAR(14),
		wGuid VARCHAR(30)
	)

	--Skip eChipTran的某條存款
	CREATE TABLE #sSkipChipTranList(
		RowID BIGINT PRIMARY KEY
	)

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--------------------------------------------------------------------------------------------------------------------------------
		IF @pDate IS NOT NULL 
		BEGIN
			IF EXISTS(SELECT 1 
				      FROM dbo.eChipTranForIntQueProcs qp
					  WHERE qp.wStatus <> 'C' AND
					        qp.wAgentCodeIn = @pAgentCodeIn AND
							qp.wDate < @pDate)
			BEGIN
				SET @pErrCode = 999;
				SET @pErrMsg = CONCAT(N'Exists Records UnCompleted Before ',CONVERT(VARCHAR(10), @pDate, 120));
				RAISERROR(@pErrMsg,16,1)
			END
		END

		--------------------------------------------------------------------------------------------------------------------------------

		--Skip eChipTran的某條存款
		INSERT INTO #sSkipChipTranList
		(
		    RowID
		)
		VALUES
		(95000006651385),
		(95000006658424)

		--------------------------------------------------------------------------------------------------------------------------------

		INSERT INTO #sRecal_Company
		(
		    wCompNo,
		    wLocationGrp
		)
		SELECT mc.wCompNo,
			   mc.wLocationGrp
		FROM RollsMary.dbo.mCompany mc
		GROUP BY mc.wCompNo, mc.wLocationGrp

		--------------------------------------------------------------------------------------------------------------------------------

		;WITH cteChipTranForInt AS(
			SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurDateTime, ect.wDate, ect.wShift, ect.wTranType AS wRefTranType,
				   'eChipTran' AS wRefTableName, ect.RowID AS wRefRID, ect.wCashChip AS wRefAmt, ect.wCurrCode AS wRefCurrCode
			FROM dbo.eChipTran ect WITH(NOLOCK)
			WHERE ect.wType = 'B' AND
				  ect.wCashChip <> 0 AND
			      ect.wAgentCodeIn = @pAgentCodeIn AND
				  ect.wCurDateTime >= @sFromDateTime AND
				  (ect.wCurDateTime < @sToDateTime OR @sToDateTime IS NULL) AND
				  ect.RowID NOT IN(SELECT RowID FROM #sSkipChipTranList)
			  
			UNION ALL
		
			SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurDateTime, ect.wDate, ect.wShift, ect.wTranType AS wRefTranType,
				   'eCapitalTran' AS wRefTableName, ect.RowID AS wRefRID, ect.wAmount AS wRefAmt, ect.wCurrCode AS wRefCurrCode
			FROM dbo.eCapitalTran ect WITH(NOLOCK)
			WHERE ect.wType = 'H' AND
				  ect.wIsInterest = 'Y' AND
				  ect.wAmount <> 0 AND 
				  ect.wAgentCodeIn = @pAgentCodeIn AND
				  ect.wCurDateTime >= @sFromDateTime AND
				  (ect.wCurDateTime < @sToDateTime OR @sToDateTime IS NULL)
		)
		INSERT INTO #sNeedRecal
		(
			wRowNum,
			wAgentCodeIn,
			wCompNo,
			wCageCodeIn,
			wCurDateTime,
			wDate,
			wShift,
			wRefTableName,
			wRefRID,
			wRefTranType,
			wRefAmt,
			wRefCurrCode,
			wGuid
		)
		SELECT ROW_NUMBER() OVER (ORDER BY cctfi.wCurDateTime,cctfi.wRefRID),
			   cctfi.wAgentCodeIn,
			   cctfi.wCompNo,
			   cctfi.wCageCodeIn,
			   cctfi.wCurDateTime,
			   cctfi.wDate,
			   cctfi.wShift,
			   cctfi.wRefTableName,
			   cctfi.wRefRID,
			   cctfi.wRefTranType,
			   cctfi.wRefAmt,
			   cctfi.wRefCurrCode,
			   CONCAT(IIF(cctfi.wRefTableName = 'eChipTran','CHIP','CAPITAL'),'_',cctfi.wRefRID,'_CTI') 
		FROM cteChipTranForInt cctfi

		IF EXISTS(SELECT 1 FROM #sNeedRecal)
		BEGIN
			
			--清空需要Recal的數據，不需要Filter @sToDateTime是因為@sFromDateTime之後的數據已經沒用了，需要重新Recal
			INSERT INTO #sRecal_Delete_Records
			(
			    wGuid
			)
			SELECT ectfi.wGuid
			FROM dbo.eChipTranForInt ectfi
			WHERE ectfi.wAgentCodeIn = @pAgentCodeIn AND
				  ectfi.wCurDateTime >= @sFromDateTime
			GROUP BY ectfi.wGuid

			--存在刪除的記錄，重新Recal
			IF EXISTS(SELECT 1 FROM #sRecal_Delete_Records)
			BEGIN
				DELETE ectfi
				FROM dbo.eChipTranForInt ectfi
				INNER JOIN #sRecal_Delete_Records sdr ON sdr.wGuid = ectfi.wGuid

				DELETE ectcdfi
				FROM Rollsmary_Archive.dbo.eChipTranCalDtlForInt ectcdfi
				INNER JOIN #sRecal_Delete_Records sdr ON sdr.wGuid = ectcdfi.wGuid

				DELETE ectcfi
				FROM Rollsmary_Archive.dbo.eChipTranCalForInt ectcfi
				INNER JOIN #sRecal_Delete_Records sdr ON sdr.wGuid = ectcfi.wGuid
			
				--還原
				DELETE ectbfi
				FROM Rollsmary_Archive.dbo.eChipTranBalForInt ectbfi
				WHERE ectbfi.wAgentCodeIn = @pAgentCodeIn

				INSERT INTO Rollsmary_Archive.dbo.eChipTranBalForInt
				(
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wTotAmt
				)
				SELECT ectfi.wAgentCodeIn, ectfi.wCompNo, ectfi.wCageCodeIn, ectfi.wCurrCode, SUM(IIF(ectfi.wTranType = 'CS',ectfi.wAmount,ectfi.wAmount * (-1))) AS wTotAmt
				FROM dbo.eChipTranForInt ectfi
				WHERE ectfi.wAgentCodeIn = @pAgentCodeIn
				GROUP BY ectfi.wAgentCodeIn, ectfi.wCompNo, ectfi.wCageCodeIn, ectfi.wCurrCode
			END
			--------------------------------------------------------------------------------------------------------------------------------

			DECLARE @sMinDate DATE

			SELECT @sMinDate = MIN(snr.wDate)
			FROM #sNeedRecal snr

			INSERT INTO #sRecal_SettlePeriod
			(
				wYear,
				wMonth,
				wStartDate,
				wEndDate
			)
			SELECT msp.wYear,
				   msp.wMonth,
				   msp.wStartDate,
				   msp.wEndDate
			FROM dbo.mSettlePeriod msp
			WHERE msp.wCompNo = @sMainCompNo AND --因為計算罰息的sp: spa.CalcChipTranInterest 正常是以95為准
				  msp.wCageCodeIn= @sMainCageCodeIn AND
				  msp.wStartDate <= @sMinDate AND
				  msp.wStartDate <= GETDATE() AND
				  msp.wEndDate >= @sMinDate 

			--------------------------------------------------------------------------------------------------------------------------------

			--拿到所有月份的匯率先
			DECLARE cuCurrRate CURSOR FORWARD_ONLY FOR
			SELECT ssp.wYear, ssp.wMonth
			FROM #sRecal_SettlePeriod ssp
			GROUP BY ssp.wYear, ssp.wMonth
			ORDER BY ssp.wYear, ssp.wMonth
			OPEN cuCurrRate
			FETCH NEXT FROM cuCurrRate INTO @sYear, @sMonth
			WHILE (@@FETCH_STATUS = 0) BEGIN
				INSERT INTO #sRecal_TmpCurrRate_YearMth
				(
				    wYearMth,
				    wCurrCode,
				    wToCurrCode,
				    wFxRate_Mth,
				    wFxRateDivide_Mth
				)
				SELECT @sYear + @sMonth,
					   wCurrCode,
					   wToCurrCode,
					   wFxRate_Mth,
					   wFxRateDivide_Mth
				FROM dbo.fnGetCurrList_All('','',@sYear + @sMonth,'')
			FETCH NEXT FROM cuCurrRate INTO @sYear, @sMonth
			END
			CLOSE cuCurrRate
			DEALLOCATE cuCurrRate

			--------------------------------------------------------------------------------------------------------------------------------

			--為了提升效率，這個table只存住需要部分的eCompShift
			INSERT INTO #sRecal_CompShift
			(
				wCompNo,
				wCageCodeIn,
				wDate,
				wShift,
				wStartDateTime,
				wEndDateTime
			)
			SELECT ecs.wCompNo,
				   ecs.wCageCodeIn,
				   ecs.wDate,
				   ecs.wShift,
				   ecs.wStartDateTime,
				   ecs.wEndDateTime
			FROM dbo.eCompShift ecs 
			WHERE (ecs.wEndDateTime > @sFromDateTime OR ecs.wEndDateTime IS NULL)

			--------------------------------------------------------------------------------------------------------------------------------
			--@sFromDateTime 之前的存卡
			INSERT INTO #sRecal_BeforeFromDateTime_StoreCashChip
			(
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wStoreCashChip
			)
			SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, SUM(IIF(ect.wTranType = 'CS',ect.wCashChip,ect.wCashChip * (-1)))
			FROM dbo.eChipTran ect WITH(NOLOCK)
			WHERE ect.wType = 'B' AND
				  ect.wAgentCodeIn = @pAgentCodeIn AND
				  ect.wCurDateTime < @sFromDateTime AND
				  ect.RowID NOT IN(SELECT RowID FROM #sSkipChipTranList)
			GROUP BY ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode

			--@sFromDateTime 之前的司警凍結
			INSERT INTO #sRecal_BeforeFromDateTime_HoldChip
			(
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wHoldChip
			)
			SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, SUM(IIF(ect.wTranType = 'CS',ect.wAmount,ect.wAmount * (-1)))
			FROM dbo.eCapitalTran ect WITH(NOLOCK)
			WHERE ect.wType = 'H' AND
				  ect.wIsInterest = 'Y' AND
				  ect.wAgentCodeIn = @pAgentCodeIn AND
				  ect.wCurDateTime < @sFromDateTime
			GROUP BY ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode
			--------------------------------------------------------------------------------------------------------------------------------

			--開始Recal
			DECLARE cuRecal CURSOR FORWARD_ONLY FOR
			SELECT wRowNum, wAgentCodeIn, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wRefTableName, wRefRID, wRefTranType, wRefAmt, wRefCurrCode, wGuid
			FROM #sNeedRecal
			ORDER BY wRowNum
			OPEN cuRecal
			FETCH NEXT FROM cuRecal INTO @sRowNum, @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sCurDateTime, @sDate, @sShift, @sRefTableName, @sRefRID, @sRefTranType, @sRefAmt, @sRefCurrCode, @sGuid
			WHILE (@@FETCH_STATUS = 0) BEGIN
				--------------------------------------------------------------------------------------------------------------------------------
				SET @sYear = ''
				SET @sMonth = ''

				SELECT @sYear = ssp.wYear,
					   @sMonth = ssp.wMonth
				FROM #sRecal_SettlePeriod ssp
				WHERE @sDate BETWEEN ssp.wStartDate AND ssp.wEndDate

				TRUNCATE TABLE #sRecal_TmpCurrRate

				INSERT INTO #sRecal_TmpCurrRate
				(
				    wCurrCode,
				    wToCurrCode,
				    wFxRate_Mth,
				    wFxRateDivide_Mth
				)
				SELECT stcym.wCurrCode,
					   stcym.wToCurrCode,
					   stcym.wFxRate_Mth,
					   stcym.wFxRateDivide_Mth
				FROM #sRecal_TmpCurrRate_YearMth stcym
				WHERE stcym.wYearMth = (@sYear + @sMonth)

				--------------------------------------------------------------------------------------------------------------------------------

				--當前戶口的總司警凍結存款單
				TRUNCATE TABLE #sRecal_HoldChip

				;WITH cteHoldChip AS(
					SELECT hc.wAgentCodeIn, hc.wCompNo, hc.wCageCodeIn, hc.wCurrCode, hc.wHoldChip 
					FROM #sRecal_BeforeFromDateTime_HoldChip hc
					WHERE hc.wAgentCodeIn = @sAgentCodeIn

					UNION ALL

					SELECT nr.wAgentCodeIn, nr.wCompNo, nr.wCageCodeIn, nr.wRefCurrCode AS wCurrCode, IIF(nr.wRefTranType = 'CS',nr.wRefAmt,nr.wRefAmt * (-1)) AS wHoldChip
					FROM #sNeedRecal nr
					WHERE nr.wAgentCodeIn = @sAgentCodeIn AND
						  nr.wRowNum <= @sRowNum AND
						  nr.wRefTableName = 'eCapitalTran'
				)
				INSERT INTO #sRecal_HoldChip
				(
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wHoldChipAmt
				)
				SELECT chc.wAgentCodeIn, chc.wCompNo, chc.wCageCodeIn, chc.wCurrCode, SUM(chc.wHoldChip)
				FROM cteHoldChip chc
				GROUP BY chc.wAgentCodeIn, chc.wCompNo, chc.wCageCodeIn, chc.wCurrCode
				HAVING SUM(chc.wHoldChip) > 0

				--------------------------------------------------------------------------------------------------------------------------------

				TRUNCATE TABLE #sRecal_ChipTranCalForInt
				DBCC CHECKIDENT(#sRecal_ChipTranCalForInt,RESEED,1) --重置RowNum從1開始

				--當前戶口的總存卡和凍結存款單
				;WITH cteStoreCashChip AS(
					SELECT hc.wAgentCodeIn, hc.wCompNo, hc.wCageCodeIn, hc.wCurrCode, hc.wStoreCashChip
					FROM #sRecal_BeforeFromDateTime_StoreCashChip hc
					WHERE hc.wAgentCodeIn = @sAgentCodeIn

					UNION ALL

					SELECT nr.wAgentCodeIn, nr.wCompNo, nr.wCageCodeIn, nr.wRefCurrCode AS wCurrCode, IIF(nr.wRefTranType = 'CS',nr.wRefAmt,nr.wRefAmt * (-1)) AS wStoreCashChip 
					FROM #sNeedRecal nr
					WHERE nr.wAgentCodeIn = @sAgentCodeIn AND
						  nr.wRowNum <= @sRowNum AND
						  nr.wRefTableName = 'eChipTran'
				), cteTotalStoreCashChip AS(
					SELECT cscc.wAgentCodeIn, cscc.wCompNo, cscc.wCageCodeIn, cscc.wCurrCode, SUM(cscc.wStoreCashChip) AS wStoreCashChip
					FROM cteStoreCashChip cscc
					GROUP BY cscc.wAgentCodeIn, cscc.wCompNo, cscc.wCageCodeIn, cscc.wCurrCode
					HAVING SUM(cscc.wStoreCashChip) <> 0
				)
				INSERT INTO #sRecal_ChipTranCalForInt
				(
					RowID,
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wStoreCashChip,
					wHoldChipAmt,
					wGuid,
					wLocationGrp,
					wStoreCashChipSettle,
					wHoldChipAmtSettle,
					wStoreCashChipOutstanding,
					wHoldChipAmtOutstanding
				)
				SELECT 0,
					   ISNULL(ctscc.wAgentCodeIn,hc.wAgentCodeIn),
					   ISNULL(ctscc.wCompNo,hc.wCompNo) AS wCompNo,
					   ISNULL(ctscc.wCageCodeIn,hc.wCageCodeIn) AS wCageCodeIn,
					   ISNULL(ctscc.wCurrCode,hc.wCurrCode) AS wCurrCode,
					   ISNULL(ctscc.wStoreCashChip,0) AS wStoreCashChip,
					   ISNULL(hc.wHoldChipAmt,0) AS wHoldChipAmt,
					   @sGuid,
					   ISNULL(mc.wLocationGrp,''),
					   0,
					   0,
					   ISNULL(ctscc.wStoreCashChip,0) AS wStoreCashChip,
					   ISNULL(hc.wHoldChipAmt,0) AS wHoldChipAmt
				FROM cteTotalStoreCashChip ctscc
				FULL JOIN #sRecal_HoldChip hc ON hc.wAgentCodeIn = ctscc.wAgentCodeIn AND hc.wCompNo = ctscc.wCompNo AND hc.wCageCodeIn = ctscc.wCageCodeIn AND hc.wCurrCode = ctscc.wCurrCode
				LEFT JOIN #sRecal_Company mc ON mc.wCompNo = ISNULL(ctscc.wCompNo,hc.wCompNo)
				WHERE ctscc.wStoreCashChip <> 0 OR
					  hc.wHoldChipAmt <> 0
				ORDER BY wCompNo, wCageCodeIn, wCurrCode

				--先提前Gen好RowID先，方便下面的處理
				IF EXISTS(SELECT 1 FROM #sRecal_ChipTranCalForInt)
				BEGIN
					SET @sThisTableName = 'eChipTranCalForInt'
				
					SELECT @sTableRecCount = COUNT(1)
					FROM #sRecal_ChipTranCalForInt

					EXEC spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
										  @pTableName = @sThisTableName,                 -- varchar(50)
										  @pRecNum = @sTableRecCount,                     -- bigint
										  @pReturnRID = @sRowID OUTPUT -- bigint

					SET @sRowID = @sRowID - @sTableRecCount

					UPDATE ctcfi
					SET ctcfi.RowID = @sRowID + ctcfi.wRowNum
					FROM #sRecal_ChipTranCalForInt ctcfi

					--------------------------------------------------------------------------------------------------------------------------------
					--1.同地區同貨幣同公司同賬房
					--2.同地區同貨幣同公司
					--3.同地區同貨幣
					--4.不同地區同貨幣
					--5.不同地區不同貨幣
					TRUNCATE TABLE #sRecal_ChipTranCalDtlForInt
					DBCC CHECKIDENT(#sRecal_ChipTranCalDtlForInt,RESEED,1) --重置RowNum從1開始

					SET @sSeqNo = 1;

					SET @sPriority = 1
					WHILE @sPriority < 6
					BEGIN
						--1.同地區同貨幣同公司同賬房
						--2.同地區同貨幣同公司
						--3.同地區同貨幣
						--4.不同地區同貨幣
						IF @sPriority <= 4 AND
						   EXISTS(SELECT 1
								  FROM #sRecal_ChipTranCalForInt ctcfi
								  WHERE ctcfi.wHoldChipAmtOutstanding > 0) AND
						   EXISTS(SELECT 1
								  FROM #sRecal_ChipTranCalForInt ctcfi
								  WHERE ctcfi.wStoreCashChipOutstanding > 0)
						BEGIN
							DECLARE cuSeq1 CURSOR FORWARD_ONLY FOR
							SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wHoldChipAmtOutstanding
							FROM #sRecal_ChipTranCalForInt ctcfi
							LEFT JOIN #sRecal_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = 'HKD' --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
							WHERE ctcfi.wHoldChipAmtOutstanding > 0
							ORDER BY ctcfi.wHoldChipAmtOutstanding * (1/ISNULL(tcr.wFxRateDivide_Mth,1)) DESC --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
							OPEN cuSeq1
							FETCH NEXT FROM cuSeq1 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
							WHILE (@@FETCH_STATUS = 0) BEGIN
					
								SET @sHoldChipAmtOutstanding = @sHoldChipAmt

								DECLARE cuSubSeq1 CURSOR FORWARD_ONLY FOR
								SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wStoreCashChipOutstanding
								FROM #sRecal_ChipTranCalForInt ctcfi
								WHERE ((ctcfi.wLocationGrp = @sHoldChip_LocationGrp AND @sPriority <= 3) OR @sPriority > 3) AND
										ctcfi.wCurrCode = @sHoldChip_CurrCode AND
										((ctcfi.wCompNo = @sHoldChip_CompNo AND @sPriority <= 2) OR @sPriority > 2) AND
										((ctcfi.wCageCodeIn = @sHoldChip_CageCodeIn AND @sPriority <= 1) OR @sPriority > 1) AND
										ctcfi.wStoreCashChipOutstanding > 0
								ORDER BY ctcfi.wStoreCashChipOutstanding DESC
								OPEN cuSubSeq1
								FETCH NEXT FROM cuSubSeq1 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip
								WHILE (@@FETCH_STATUS = 0) BEGIN
									IF @sHoldChipAmtOutstanding > 0
									BEGIN
										IF @sStoreCashChip > @sHoldChipAmtOutstanding
										BEGIN
											UPDATE ctcfi
											SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sHoldChipAmtOutstanding,
												ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sHoldChipAmtOutstanding
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sStoreCashChip_RowID

											UPDATE ctcfi
											SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sHoldChipAmtOutstanding,
												ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sHoldChipAmtOutstanding
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sHoldChip_RowID 

											INSERT INTO #sRecal_ChipTranCalDtlForInt
											(
												RowID,
												wAgentCodeIn,
												wCompNo,
												wCageCodeIn,
												wCurrCode,
												wStoreCashChip,
												wStoreCashChipSettle,
												wStoreCashChipOutstanding,
												wRefRID,
												wHoldChipCurrCode,
												wHoldChipAmt,
												wFxRateDivide,
												wGuid,
												wPriority,
												wSeqNo
											)
											VALUES
											(   0,    -- RowID - bigint
												@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
												@sStoreCashChip_CompNo,    -- wCompNo - int
												@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
												@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
												@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
												@sHoldChipAmtOutstanding, -- wStoreCashChipSettle - numeric(18, 6)
												@sStoreCashChip - @sHoldChipAmtOutstanding, -- wStoreCashChipOutstanding - numeric(18, 6)
												@sHoldChip_RowID,    -- wRefRID - bigint
												@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
												@sHoldChipAmtOutstanding, -- wHoldChipAmt - numeric(18, 6)
												1, -- wFxRateDivide - numeric(12, 6)
												@sGuid,   -- wGuid - varchar(30)
												@sPriority, --wPriority  - int
												@sSeqNo     -- wSeqNo - int
												)

											SET @sHoldChipAmtOutstanding = 0
										END
										ELSE
										BEGIN
											UPDATE ctcfi
											SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sStoreCashChip,
												ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sStoreCashChip
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sStoreCashChip_RowID

											UPDATE ctcfi
											SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sStoreCashChip,
												ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sStoreCashChip
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sHoldChip_RowID 

											INSERT INTO #sRecal_ChipTranCalDtlForInt
											(
												RowID,
												wAgentCodeIn,
												wCompNo,
												wCageCodeIn,
												wCurrCode,
												wStoreCashChip,
												wStoreCashChipSettle,
												wStoreCashChipOutstanding,
												wRefRID,
												wHoldChipCurrCode,
												wHoldChipAmt,
												wFxRateDivide,
												wGuid,
												wPriority,
												wSeqNo
											)
											VALUES
											(   0,    -- RowID - bigint
												@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
												@sStoreCashChip_CompNo,    -- wCompNo - int
												@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
												@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
												@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
												@sStoreCashChip, -- wStoreCashChipSettle - numeric(18, 6)
												0, -- wStoreCashChipOutstanding - numeric(18, 6)
												@sHoldChip_RowID,    -- wRefRID - bigint
												@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
												@sStoreCashChip, -- wHoldChipAmt - numeric(18, 6)
												1, -- wFxRateDivide - numeric(12, 6)
												@sGuid,   -- wGuid - varchar(30)
												@sPriority, -- wPriority - int
												@sSeqNo     -- wSeqNo - int
												)

											SET @sHoldChipAmtOutstanding = @sHoldChipAmtOutstanding - @sStoreCashChip
										END
									END
									ELSE
									BEGIN
										BREAK;
									END
						
									FETCH NEXT FROM cuSubSeq1 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip
								END
								CLOSE cuSubSeq1
								DEALLOCATE cuSubSeq1

								IF @sHoldChipAmtOutstanding <> @sHoldChipAmt --表示沒有任何動作，不需要修改wSeqNo
								BEGIN
									SET @sSeqNo = @sSeqNo + 1; --一次凍結存款單扣到不能再扣就算一次SeqNo
								END

								FETCH NEXT FROM cuSeq1 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
							END
							CLOSE cuSeq1
							DEALLOCATE cuSeq1
						END

						--5.不同地區不同貨幣
						IF @sPriority = 5 AND
						   EXISTS(SELECT 1
								  FROM #sRecal_ChipTranCalForInt ctcfi
								  WHERE ctcfi.wHoldChipAmtOutstanding > 0)
						BEGIN
							DECLARE cuSeq2 CURSOR FORWARD_ONLY FOR
							SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wHoldChipAmtOutstanding
							FROM #sRecal_ChipTranCalForInt ctcfi
							LEFT JOIN #sRecal_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = 'HKD' --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
							WHERE ctcfi.wHoldChipAmtOutstanding > 0
							ORDER BY ctcfi.wHoldChipAmtOutstanding * (1/ISNULL(tcr.wFxRateDivide_Mth,1)) DESC --統一折算為港幣之後由大到小排序，這樣可以減少生成的記錄
							OPEN cuSeq2
							FETCH NEXT FROM cuSeq2 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
							WHILE (@@FETCH_STATUS = 0) BEGIN
					
								SET @sHoldChipAmtOutstanding = @sHoldChipAmt

								IF EXISTS(SELECT 1
										  FROM #sRecal_ChipTranCalForInt ctcfi
										  LEFT JOIN #sRecal_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = @sHoldChip_CurrCode
										  WHERE ctcfi.wStoreCashChipOutstanding > 0 AND
											    tcr.wCurrCode IS NULL)
								BEGIN
									;WITH cteCurrCodeList AS(
										SELECT ctcfi.wCurrCode
										FROM #sRecal_ChipTranCalForInt ctcfi
										LEFT JOIN #sRecal_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = @sHoldChip_CurrCode
										WHERE ctcfi.wStoreCashChipOutstanding > 0 AND
											  tcr.wCurrCode IS NULL
										GROUP BY ctcfi.wCurrCode
									)
									INSERT INTO #sRecal_NoExistCurrRate
									(
									    wYearMth,
									    wCurrCode,
									    wToCurrCode,
									    wAgentCodeIn,
									    wGuid
									)
									SELECT @sYear + @sMonth,
									       cccl.wCurrCode,
										   @sHoldChip_CurrCode,
										   @sAgentCodeIn,
										   @sGuid
									FROM cteCurrCodeList cccl
									LEFT JOIN #sRecal_NoExistCurrRate necr ON necr.wYearMth = (@sYear + @sMonth) AND necr.wCurrCode = cccl.wCurrCode AND necr.wToCurrCode = @sHoldChip_CurrCode AND necr.wAgentCodeIn = @sAgentCodeIn AND necr.wGuid = @sGuid
									WHERE necr.wAgentCodeIn IS NULL
								END

								DECLARE cuSubSeq2 CURSOR FORWARD_ONLY FOR
								SELECT ctcfi.RowID, ctcfi.wCompNo, ctcfi.wCageCodeIn, ctcfi.wCurrCode, ctcfi.wLocationGrp, ctcfi.wStoreCashChipOutstanding, ctcfi.wStoreCashChipOutstanding * (1/tcr.wFxRateDivide_Mth), tcr.wFxRateDivide_Mth
								FROM #sRecal_ChipTranCalForInt ctcfi
								INNER JOIN #sRecal_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = @sHoldChip_CurrCode --匯率不存在的不參與計算先
								WHERE ctcfi.wStoreCashChipOutstanding > 0
								ORDER BY ctcfi.wStoreCashChipOutstanding * (1/tcr.wFxRateDivide_Mth) DESC
								OPEN cuSubSeq2
								FETCH NEXT FROM cuSubSeq2 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip, @sStoreCashChip_ToHoldChipCurrCode, @sFxRateDivide_Mth
								WHILE (@@FETCH_STATUS = 0) BEGIN
									IF @sHoldChipAmtOutstanding > 0
									BEGIN
										IF @sStoreCashChip_ToHoldChipCurrCode > @sHoldChipAmtOutstanding
										BEGIN
											SET @sHoldChipAmt_ToStoreCashChipCurrCode = @sHoldChipAmtOutstanding * @sFxRateDivide_Mth --用同一個匯率(匯率除)

											UPDATE ctcfi
											SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sHoldChipAmt_ToStoreCashChipCurrCode,
												ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sHoldChipAmt_ToStoreCashChipCurrCode
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sStoreCashChip_RowID

											UPDATE ctcfi
											SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sHoldChipAmtOutstanding,
												ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sHoldChipAmtOutstanding
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sHoldChip_RowID 

											INSERT INTO #sRecal_ChipTranCalDtlForInt
											(
												RowID,
												wAgentCodeIn,
												wCompNo,
												wCageCodeIn,
												wCurrCode,
												wStoreCashChip,
												wStoreCashChipSettle,
												wStoreCashChipOutstanding,
												wRefRID,
												wHoldChipCurrCode,
												wHoldChipAmt,
												wFxRateDivide,
												wGuid,
												wPriority,
												wSeqNo
											)
											VALUES
											(   0,    -- RowID - bigint
												@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
												@sStoreCashChip_CompNo,    -- wCompNo - int
												@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
												@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
												@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
												@sHoldChipAmt_ToStoreCashChipCurrCode, -- wStoreCashChipSettle - numeric(18, 6)
												@sStoreCashChip - @sHoldChipAmt_ToStoreCashChipCurrCode, -- wStoreCashChipOutstanding - numeric(18, 6)
												@sHoldChip_RowID,    -- wRefRID - bigint
												@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
												@sHoldChipAmtOutstanding, -- wHoldChipAmt - numeric(18, 6)
												@sFxRateDivide_Mth, -- wFxRateDivide - numeric(12, 6)
												@sGuid,   -- wGuid - varchar(30)
												@sPriority, --wPriority - int
												@sSeqNo     -- wSeqNo - int
												)

											SET @sHoldChipAmtOutstanding = 0
										END
										ELSE
										BEGIN
											UPDATE ctcfi
											SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sStoreCashChip,
												ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sStoreCashChip
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sStoreCashChip_RowID

											UPDATE ctcfi
											SET ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sStoreCashChip_ToHoldChipCurrCode,
												ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sStoreCashChip_ToHoldChipCurrCode
											FROM #sRecal_ChipTranCalForInt ctcfi
											WHERE ctcfi.RowID = @sHoldChip_RowID 

											INSERT INTO #sRecal_ChipTranCalDtlForInt
											(
												RowID,
												wAgentCodeIn,
												wCompNo,
												wCageCodeIn,
												wCurrCode,
												wStoreCashChip,
												wStoreCashChipSettle,
												wStoreCashChipOutstanding,
												wRefRID,
												wHoldChipCurrCode,
												wHoldChipAmt,
												wFxRateDivide,
												wGuid,
												wPriority,
												wSeqNo
											)
											VALUES
											(   0,    -- RowID - bigint
												@sAgentCodeIn,   -- wAgentCodeIn - varchar(14)
												@sStoreCashChip_CompNo,    -- wCompNo - int
												@sStoreCashChip_CageCodeIn,   -- wCageCodeIn - varchar(14)
												@sStoreCashChip_CurrCode,   -- wCurrCode - varchar(3)
												@sStoreCashChip, -- wStoreCashChip - numeric(18, 6)
												@sStoreCashChip, -- wStoreCashChipSettle - numeric(18, 6)
												0, -- wStoreCashChipOutstanding - numeric(18, 6)
												@sHoldChip_RowID,    -- wRefRID - bigint
												@sHoldChip_CurrCode,   -- wHoldChipCurrCode - varchar(3)
												@sStoreCashChip_ToHoldChipCurrCode, -- wHoldChipAmt - numeric(18, 6)
												@sFxRateDivide_Mth, -- wFxRateDivide - numeric(12, 6)
												@sGuid,   -- wGuid - varchar(30)
												@sPriority, --wPriority - int
												@sSeqNo     -- wSeqNo - int
												)

											SET @sHoldChipAmtOutstanding = @sHoldChipAmtOutstanding - @sStoreCashChip_ToHoldChipCurrCode
										END
									END
									ELSE
									BEGIN
										BREAK;
									END
						
									FETCH NEXT FROM cuSubSeq2 INTO @sStoreCashChip_RowID, @sStoreCashChip_CompNo, @sStoreCashChip_CageCodeIn, @sStoreCashChip_CurrCode, @sStoreCashChip_LocationGrp, @sStoreCashChip, @sStoreCashChip_ToHoldChipCurrCode, @sFxRateDivide_Mth
								END
								CLOSE cuSubSeq2
								DEALLOCATE cuSubSeq2

								--rule跑完之後還有凍結存款單未扣，直接扣StoreCashChip為負數
								IF @sHoldChipAmtOutstanding > 0
								BEGIN
									INSERT INTO #sRecal_ChipTranCalDtlForInt
									(
										RowID,
										wAgentCodeIn,
										wCompNo,
										wCageCodeIn,
										wCurrCode,
										wStoreCashChip,
										wStoreCashChipSettle,
										wStoreCashChipOutstanding,
										wRefRID,
										wHoldChipCurrCode,
										wHoldChipAmt,
										wFxRateDivide,
										wGuid,
										wPriority,
										wSeqNo
									)
									SELECT 0,
											ctcfi.wAgentCodeIn,
											ctcfi.wCompNo,
											ctcfi.wCageCodeIn,
											ctcfi.wCurrCode,
											ctcfi.wStoreCashChipOutstanding,
											@sHoldChipAmtOutstanding,
											ctcfi.wStoreCashChipOutstanding - @sHoldChipAmtOutstanding,
											ctcfi.RowID,
											ctcfi.wCurrCode,
											@sHoldChipAmtOutstanding,
											1,
											ctcfi.wGuid,
											@sPriority,
											@sSeqNo
									FROM #sRecal_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sHoldChip_RowID

									UPDATE ctcfi
									SET ctcfi.wStoreCashChipSettle = ctcfi.wStoreCashChipSettle + @sHoldChipAmtOutstanding,
										ctcfi.wStoreCashChipOutstanding = ctcfi.wStoreCashChipOutstanding - @sHoldChipAmtOutstanding,
										ctcfi.wHoldChipAmtSettle = ctcfi.wHoldChipAmtSettle + @sHoldChipAmtOutstanding,
										ctcfi.wHoldChipAmtOutstanding = ctcfi.wHoldChipAmtOutstanding - @sHoldChipAmtOutstanding
									FROM #sRecal_ChipTranCalForInt ctcfi
									WHERE ctcfi.RowID = @sHoldChip_RowID 

									SET @sHoldChipAmtOutstanding = 0
								END

								IF @sHoldChipAmtOutstanding <> @sHoldChipAmt --表示沒有任何動作，不需要修改wSeqNo
								BEGIN
									SET @sSeqNo = @sSeqNo + 1; --一次凍結存款單扣到不能再扣就算一次SeqNo
								END

								FETCH NEXT FROM cuSeq2 INTO @sHoldChip_RowID, @sHoldChip_CompNo, @sHoldChip_CageCodeIn, @sHoldChip_CurrCode, @sHoldChip_LocationGrp, @sHoldChipAmt
							END
							CLOSE cuSeq2
							DEALLOCATE cuSeq2
						END

						SET @sPriority = @sPriority + 1;
					END
				END

				--------------------------------------------------------------------------------------------------------------------------------
				TRUNCATE TABLE #sRecal_ChipTranBalForInt

				;WITH cteChipTranBalForInt AS(
					SELECT ectbfi.wAgentCodeIn,
						   ectbfi.wCompNo,
						   ectbfi.wCageCodeIn,
						   ectbfi.wCurrCode,
						   ectbfi.wTotAmt
					FROM Rollsmary_Archive.dbo.eChipTranBalForInt ectbfi
					WHERE ectbfi.wAgentCodeIn = @sAgentCodeIn
				)
				INSERT INTO #sRecal_ChipTranBalForInt
				(
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurrCode,
					wOrgTotAmt,
					wNewTotAmt,
					wRecordStatus,
					wLocationGrp,
					wLocGrpTotAmt
				)
				SELECT ISNULL(ctcfi.wAgentCodeIn,cctbfi.wAgentCodeIn) AS wAgentCodeIn,
					   ISNULL(ctcfi.wCompNo,cctbfi.wCompNo) AS wCompNo,
					   ISNULL(ctcfi.wCageCodeIn,cctbfi.wCageCodeIn) AS wCageCodeIn,
					   ISNULL(ctcfi.wCurrCode,cctbfi.wCurrCode) AS wCurrCode,
					   ISNULL(cctbfi.wTotAmt,0) AS wOrgTotAmt,
					   ISNULL(ctcfi.wStoreCashChipOutstanding,0) AS wNewTotAmt,
					   IIF(cctbfi.wAgentCodeIn IS NULL,'I','U') AS wRecordStatus,
					   ISNULL(mc.wLocationGrp,'') AS wLocationGrp,
					   0 AS wLocGrpTotAmt
				FROM #sRecal_ChipTranCalForInt ctcfi
				FULL JOIN cteChipTranBalForInt cctbfi ON cctbfi.wAgentCodeIn = ctcfi.wAgentCodeIn AND cctbfi.wCompNo = ctcfi.wCompNo AND cctbfi.wCageCodeIn = ctcfi.wCageCodeIn AND cctbfi.wCurrCode = ctcfi.wCurrCode
				LEFT JOIN #sRecal_Company mc ON mc.wCompNo = ISNULL(ctcfi.wCompNo,cctbfi.wCompNo)
				ORDER BY wCompNo, wCageCodeIn, wCurrCode

				;WITH cteLocGrpTotAmt AS(
					SELECT ctbfi.wAgentCodeIn, ctbfi.wCurrCode, mc.wLocationGrp, SUM(ctbfi.wNewTotAmt) AS wLocGrpTotAmt
					FROM #sRecal_ChipTranBalForInt ctbfi
					INNER JOIN #sRecal_Company mc ON mc.wCompNo = ctbfi.wCompNo
					GROUP BY ctbfi.wAgentCodeIn, ctbfi.wCurrCode, mc.wLocationGrp
				)
				UPDATE ctbfi
				SET ctbfi.wLocGrpTotAmt = clgta.wLocGrpTotAmt
				FROM #sRecal_ChipTranBalForInt ctbfi
				INNER JOIN cteLocGrpTotAmt clgta ON clgta.wAgentCodeIn = ctbfi.wAgentCodeIn AND clgta.wCurrCode = ctbfi.wCurrCode AND clgta.wLocationGrp = ctbfi.wLocationGrp

				--------------------------------------------------------------------------------------------------------------------------------
				TRUNCATE TABLE #sRecal_ChipTranForInt
				DBCC CHECKIDENT(#sRecal_ChipTranForInt,RESEED,1) --重置RowNum從1開始

				;WITH cteCompShift AS(
					SELECT cs.wCompNo, cs.wCageCodeIn, MAX(cs.wDate) AS wDate, MAX(cs.wShift) AS wShift
					FROM #sRecal_CompShift cs
					WHERE @sCurDateTime >= cs.wStartDateTime AND 
					      (@sCurDateTime <= cs.wEndDateTime OR cs.wEndDateTime IS NULL)
					GROUP BY cs.wCompNo, cs.wCageCodeIn
				)
				INSERT INTO #sRecal_ChipTranForInt
				(
					RowID,
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wCurDateTime,
					wDate,
					wShift,
					wTranType,
					wCurrCode,
					wAmount,
					wLocGrpTotAmt,
					wRefTableName,
					wRefRID,
					wRefTranType,
					wRefAmt,
					wRefCurrCode,
					wGuid
				)
				SELECT 0,
					   ctbfi.wAgentCodeIn,
					   ctbfi.wCompNo,
					   ctbfi.wCageCodeIn,
					   @sCurDateTime,
					   ISNULL(cs.wDate,@sDate),
					   ISNULL(cs.wShift,@sShift),
					   IIF(ctbfi.wNewTotAmt > ctbfi.wOrgTotAmt,'CS','CR'),
					   ctbfi.wCurrCode,
					   ABS(ctbfi.wNewTotAmt - ctbfi.wOrgTotAmt),
					   ctbfi.wLocGrpTotAmt,
					   @sRefTableName,
					   @sRefRID,
					   @sRefTranType,
					   @sRefAmt,
					   @sRefCurrCode,
					   @sGuid
				FROM #sRecal_ChipTranBalForInt ctbfi
				LEFT JOIN cteCompShift cs ON cs.wCompNo = ctbfi.wCompNo AND cs.wCageCodeIn = ctbfi.wCageCodeIn
				WHERE ctbfi.wOrgTotAmt <> ctbfi.wNewTotAmt --金額不變的不需要記錄
				ORDER BY ctbfi.wCompNo, ctbfi.wCageCodeIn, ctbfi.wCurrCode

				--------------------------------------------------------------------------------------------------------------------------------
				--insert data into eChipTranCalForInt
				IF EXISTS(SELECT 1 FROM #sRecal_ChipTranCalForInt)
				BEGIN
					INSERT INTO Rollsmary_Archive.dbo.eChipTranCalForInt
					(
						RowID,
						wAgentCodeIn,
						wCompNo,
						wCageCodeIn,
						wCurrCode,
						wStoreCashChip,
						wStoreCashChipOutstanding,
						wHoldChipAmt,
						wGuid
					)
					SELECT ctcfi.RowID,
						   ctcfi.wAgentCodeIn,
						   ctcfi.wCompNo,
						   ctcfi.wCageCodeIn,
						   ctcfi.wCurrCode,
						   ctcfi.wStoreCashChip,
						   ctcfi.wStoreCashChipOutstanding,
						   ctcfi.wHoldChipAmt,
						   ctcfi.wGuid
					FROM #sRecal_ChipTranCalForInt ctcfi
				END
				--------------------------------------------------------------------------------------------------------------------------------
				--insert data into eChipTranCalDtlForInt
				IF EXISTS(SELECT 1 FROM #sRecal_ChipTranCalDtlForInt)
				BEGIN
					SET @sThisTableName = 'eChipTranCalDtlForInt'

					SELECT @sTableRecCount = COUNT(1)
					FROM #sRecal_ChipTranCalDtlForInt

					EXEC spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
										  @pTableName = @sThisTableName,                 -- varchar(50)
										  @pRecNum = @sTableRecCount,                     -- bigint
										  @pReturnRID = @sRowID OUTPUT -- bigint

					SET @sRowID = @sRowID - @sTableRecCount

					UPDATE ctcdfi
					SET ctcdfi.RowID = @sRowID + ctcdfi.wRowNum
					FROM #sRecal_ChipTranCalDtlForInt ctcdfi

					INSERT INTO Rollsmary_Archive.dbo.eChipTranCalDtlForInt
					(
						RowID,
						wAgentCodeIn,
						wCompNo,
						wCageCodeIn,
						wCurrCode,
						wStoreCashChip,
						wStoreCashChipSettle,
						wStoreCashChipOutstanding,
						wRefRID,
						wHoldChipCurrCode,
						wHoldChipAmt,
						wFxRateDivide,
						wGuid,
						wPriority,
						wSeqNo
					)
					SELECT ctcdfi.RowID,
						   ctcdfi.wAgentCodeIn,
						   ctcdfi.wCompNo,
						   ctcdfi.wCageCodeIn,
						   ctcdfi.wCurrCode,
						   ctcdfi.wStoreCashChip,
						   ctcdfi.wStoreCashChipSettle,
						   ctcdfi.wStoreCashChipOutstanding,
						   ctcdfi.wRefRID,
						   ctcdfi.wHoldChipCurrCode,
						   ctcdfi.wHoldChipAmt,
						   ctcdfi.wFxRateDivide,
						   ctcdfi.wGuid,
						   ctcdfi.wPriority,
						   ctcdfi.wSeqNo
					FROM #sRecal_ChipTranCalDtlForInt ctcdfi
				END
				--------------------------------------------------------------------------------------------------------------------------------
				--insert or update data into eChipTranBalForInt
				IF EXISTS(SELECT 1 FROM #sRecal_ChipTranBalForInt)
				BEGIN
					INSERT INTO Rollsmary_Archive.dbo.eChipTranBalForInt
					(
						wAgentCodeIn,
						wCompNo,
						wCageCodeIn,
						wCurrCode,
						wTotAmt
					)
					SELECT ctbfi.wAgentCodeIn,
						   ctbfi.wCompNo,
						   ctbfi.wCageCodeIn,
						   ctbfi.wCurrCode,
						   ctbfi.wNewTotAmt
					FROM #sRecal_ChipTranBalForInt ctbfi
					WHERE ctbfi.wRecordStatus = 'I'

					UPDATE ectbfi
					SET ectbfi.wTotAmt = ctbfi.wNewTotAmt
					FROM Rollsmary_Archive.dbo.eChipTranBalForInt ectbfi
					INNER JOIN #sRecal_ChipTranBalForInt ctbfi ON ctbfi.wAgentCodeIn = ectbfi.wAgentCodeIn AND ctbfi.wCompNo = ectbfi.wCompNo AND ctbfi.wCageCodeIn = ectbfi.wCageCodeIn AND ctbfi.wCurrCode = ectbfi.wCurrCode
					WHERE ctbfi.wRecordStatus = 'U'
				END
				--------------------------------------------------------------------------------------------------------------------------------
				--insert data into eChipTranForInt
				IF EXISTS(SELECT 1 FROM #sRecal_ChipTranForInt)
				BEGIN
					SET @sThisTableName = 'eChipTranForInt'

					SELECT @sTableRecCount = COUNT(1)
					FROM #sRecal_ChipTranForInt

					EXEC spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
										  @pTableName = @sThisTableName,                 -- varchar(50)
										  @pRecNum = @sTableRecCount,                     -- bigint
										  @pReturnRID = @sRowID OUTPUT -- bigint

					SET @sRowID = @sRowID - @sTableRecCount

					UPDATE ctfi
					SET ctfi.RowID = @sRowID + ctfi.wRowNum
					FROM #sRecal_ChipTranForInt ctfi

					INSERT INTO dbo.eChipTranForInt
					(
						RowID,
						wAgentCodeIn,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wDate,
						wShift,
						wTranType,
						wCurrCode,
						wAmount,
						wLocGrpTotAmt,
						wRefTableName,
						wRefRID,
						wRefTranType,
						wRefAmt,
						wRefCurrCode,
						wGuid
					)
					SELECT ctfi.RowID,
						   ctfi.wAgentCodeIn,
						   ctfi.wCompNo,
						   ctfi.wCageCodeIn,
						   ctfi.wCurDateTime,
						   ctfi.wDate,
						   ctfi.wShift,
						   ctfi.wTranType,
						   ctfi.wCurrCode,
						   ctfi.wAmount,
						   ctfi.wLocGrpTotAmt,
						   ctfi.wRefTableName,
						   ctfi.wRefRID,
						   ctfi.wRefTranType,
						   ctfi.wRefAmt,
						   ctfi.wRefCurrCode,
						   ctfi.wGuid
					FROM #sRecal_ChipTranForInt ctfi
				END
				--------------------------------------------------------------------------------------------------------------------------------

			FETCH NEXT FROM cuRecal INTO @sRowNum, @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sCurDateTime, @sDate, @sShift, @sRefTableName, @sRefRID, @sRefTranType, @sRefAmt, @sRefCurrCode, @sGuid
			END
			CLOSE cuRecal
			DEALLOCATE cuRecal

			--------------------------------------------------------------------------------------------------------------------------------

			--如果有@pDate這個參數的話，需要update eChipTranForIntQueProcs的狀態
			IF @pDate IS NOT NULL
			BEGIN
				;WITH cteNotExistFixRateList AS(
					SELECT necr1.wAgentCodeIn,
						   wNotExistFixRateList = (
								SELECT necr2.wYearMth, necr2.wCurrCode, necr2.wToCurrCode, necr2.wGuid
								FROM #sRecal_NoExistCurrRate necr2
								WHERE necr2.wAgentCodeIn = necr1.wAgentCodeIn
								FOR JSON PATH
						   )
					FROM #sRecal_NoExistCurrRate necr1
					GROUP BY necr1.wAgentCodeIn
				), cteAgentList AS(
					SELECT snr.wAgentCodeIn
					FROM #sNeedRecal snr
					GROUP BY snr.wAgentCodeIn
				)
				UPDATE qp
				SET qp.wStatus = IIF(cnefrl.wAgentCodeIn IS NULL,'C',qp.wStatus),
					qp.wNotExistFixRateList = IIF(cnefrl.wAgentCodeIn IS NULL,'',cnefrl.wNotExistFixRateList),
					qp.wErrMsg = IIF(cnefrl.wAgentCodeIn IS NULL,'',N'Not Exist FixRate')
                FROM dbo.eChipTranForIntQueProcs qp
				INNER JOIN cteAgentList cal ON cal.wAgentCodeIn = qp.wAgentCodeIn
				LEFT JOIN cteNotExistFixRateList cnefrl ON cnefrl.wAgentCodeIn = qp.wAgentCodeIn
				WHERE qp.wStatus <> 'C' AND
					  qp.wDate = @pDate
			END
		END


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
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
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sRecal_Delete_Records') IS NOT NULL
		DROP TABLE #sRecal_Delete_Records

	IF OBJECT_ID('tempdb..#sRecal_BeforeFromDateTime_StoreCashChip') IS NOT NULL
		DROP TABLE #sRecal_BeforeFromDateTime_StoreCashChip

	IF OBJECT_ID('tempdb..#sRecal_BeforeFromDateTime_HoldChip') IS NOT NULL
		DROP TABLE #sRecal_BeforeFromDateTime_HoldChip

	IF OBJECT_ID('tempdb..#sRecal_SettlePeriod') IS NOT NULL
		DROP TABLE #sRecal_SettlePeriod

	IF OBJECT_ID('tempdb..#sRecal_Company') IS NOT NULL
		DROP TABLE #sRecal_Company

	IF OBJECT_ID('tempdb..#sRecal_TmpCurrRate_YearMth') IS NOT NULL
		DROP TABLE #sRecal_TmpCurrRate_YearMth

	IF OBJECT_ID('tempdb..#sRecal_TmpCurrRate') IS NOT NULL
		DROP TABLE #sRecal_TmpCurrRate

	IF OBJECT_ID('tempdb..#sRecal_CompShift') IS NOT NULL
		DROP TABLE #sRecal_CompShift

	IF OBJECT_ID('tempdb..#sNeedRecal') IS NOT NULL
		DROP TABLE #sNeedRecal

	IF OBJECT_ID('tempdb..#sRecal_ChipTranForInt') IS NOT NULL
		DROP TABLE #sRecal_ChipTranForInt

	IF OBJECT_ID('tempdb..#sRecal_ChipTranBalForInt') IS NOT NULL
		DROP TABLE #sRecal_ChipTranBalForInt

	IF OBJECT_ID('tempdb..#sRecal_HoldChip') IS NOT NULL
		DROP TABLE #sRecal_HoldChip

	IF OBJECT_ID('tempdb..#sRecal_ChipTranCalForInt') IS NOT NULL
		DROP TABLE #sRecal_ChipTranCalForInt

	IF OBJECT_ID('tempdb..#sRecal_ChipTranCalDtlForInt') IS NOT NULL
		DROP TABLE #sRecal_ChipTranCalDtlForInt

	IF OBJECT_ID('tempdb..#sRecal_NoExistCurrRate') IS NOT NULL
		DROP TABLE #sRecal_NoExistCurrRate

	IF OBJECT_ID('tempdb..#sSkipChipTranList') IS NOT NULL
		DROP TABLE #sSkipChipTranList
		
END



GO
