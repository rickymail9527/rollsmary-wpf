SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[FirstLiveRecalChipTranForInt] (
	/*
		Remark: OP#38520,凍結存款現金回贈處理, 只是第一次上Live的時候使用

		DECLARE @sErrCode INT = 0,
				@sErrMsg NVARCHAR(200)

		EXEC util.FirstLiveRecalChipTranForInt @pAgentCodeIn = '1000050268',           -- varchar(14)
	                                           @pTestMode = 0,               -- int
	                                           @pErrCode = @sErrCode OUTPUT, -- int
	                                           @pErrMsg = @sErrMsg OUTPUT    -- nvarchar(200)

		SELECT @sErrCode AS pErrCode, @sErrMsg AS pErrMsg
	*/
	@pAgentCodeIn			VARCHAR(14),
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
			@sMinRecalDateTime						DATETIME2(7) = '2020-04-30', --最小的Recal時間,因為2020-04-30之前的數據第一次上Live的時候，這個月開始才需要計算司警凍結存款單
			@sRecalYearMth							VARCHAR(6) = '202005', --用於匯率
			@sYear									VARCHAR(4),
			@sMonth									VARCHAR(2)
			

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	--固定值
	SET @sCurDateTime = DATEADD(DAY,-1,@sMinRecalDateTime); --暫時用最小時間的前一日
	SET @sDate = CONVERT(DATE,DATEADD(DAY,-1,@sMinRecalDateTime));
	SET @sShift = '1';
	SET @sRefTableName = 'BF_TOTAL';
	SET @sRefRID = 0;
	SET @sRefTranType = 'CS';
	SET @sRefAmt = 0
	SET @sRefCurrCode = ''

	CREATE TABLE #sRecal_ExistsHoldChip_AgentList 
	(
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sRecal_Company(
		wCompNo INT,
		wLocationGrp VARCHAR(15)
	)
	CREATE INDEX index_key ON #sRecal_Company(wCompNo)

	CREATE TABLE #sRecal_BeforeMinRecalDateTime_StoreCashChip(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wStoreCashChip NUMERIC(18,6)
	)

	CREATE TABLE #sRecal_BeforeMinRecalDateTime_HoldChip(
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wHoldChip NUMERIC(18,6)
	)

	CREATE TABLE #sRecal_TmpCurrRate 
	(
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate_Mth NUMERIC(12,6),
		wFxRateDivide_Mth NUMERIC(12,6)
	)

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

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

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

		INSERT INTO #sRecal_TmpCurrRate
		(
		    wCurrCode,
		    wToCurrCode,
		    wFxRate_Mth,
			wFxRateDivide_Mth
		)
		SELECT wCurrCode, wToCurrCode, wFxRate_Mth, wFxRateDivide_Mth
		FROM dbo.fnGetCurrList_All('','',@sRecalYearMth,'') --用月匯率

		--------------------------------------------------------------------------------------------------------------------------------

		--拿到有司警凍結的戶口，其他戶口直接insert eChipTran的總數就可以了
		INSERT INTO #sRecal_ExistsHoldChip_AgentList
		(
		    wAgentCodeIn
		)
		SELECT ect.wAgentCodeIn
		FROM dbo.eCapitalTran ect WITH(NOLOCK) --防止deadlock
		WHERE ect.wType = 'H' AND
			  ect.wIsInterest = 'Y' AND
			  ect.wCurDateTime < @sMinRecalDateTime AND
			  (ect.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
		GROUP BY ect.wAgentCodeIn

		--------------------------------------------------------------------------------------------------------------------------------

		IF EXISTS(SELECT 1 FROM #sRecal_ExistsHoldChip_AgentList)
		BEGIN
			--@sMinRecalDateTime 之前的存卡
			INSERT INTO #sRecal_BeforeMinRecalDateTime_StoreCashChip
			(
				wAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCurrCode,
				wStoreCashChip
			)
			SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, SUM(IIF(ect.wTranType = 'CS',ect.wCashChip,ect.wCashChip * (-1))) AS wRefAmt
			FROM dbo.eChipTran ect WITH(NOLOCK) --防止deadlock
			INNER JOIN #sRecal_ExistsHoldChip_AgentList al ON al.wAgentCodeIn = ect.wAgentCodeIn
			WHERE ect.wType = 'B' AND
					ect.wCashChip <> 0 AND
					ect.wCurDateTime < @sMinRecalDateTime
			GROUP BY ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode
			HAVING SUM(IIF(ect.wTranType = 'CS',ect.wCashChip,ect.wCashChip * (-1))) <> 0

			--@sMinRecalDateTime 之前的司警凍結
			INSERT INTO #sRecal_BeforeMinRecalDateTime_HoldChip
			(
				wAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCurrCode,
				wHoldChip
			)
			SELECT ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, SUM(IIF(ect.wTranType = 'CS',ect.wAmount,ect.wAmount * (-1))) AS wRefAmt
			FROM dbo.eCapitalTran ect WITH(NOLOCK)
			INNER JOIN #sRecal_ExistsHoldChip_AgentList al ON al.wAgentCodeIn = ect.wAgentCodeIn
			WHERE ect.wType = 'H' AND
					ect.wIsInterest = 'Y' AND
					ect.wAmount <> 0 AND 
					(ect.wCurDateTime < @sMinRecalDateTime)
			GROUP BY ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode
			HAVING SUM(IIF(ect.wTranType = 'CS',ect.wAmount,ect.wAmount * (-1))) <> 0
			--------------------------------------------------------------------------------------------------------------------------------

			--開始Recal
			DECLARE cuRecal CURSOR FORWARD_ONLY FOR
			SELECT al.wAgentCodeIn, CONCAT('BF_TOTAL_',al.wAgentCodeIn,'_CTI') AS wGuid
			FROM #sRecal_ExistsHoldChip_AgentList al
			ORDER BY al.wAgentCodeIn
			OPEN cuRecal
			FETCH NEXT FROM cuRecal INTO @sAgentCodeIn, @sGuid
			WHILE (@@FETCH_STATUS = 0) BEGIN

				--------------------------------------------------------------------------------------------------------------------------------

				--當前戶口的總司警凍結存款單
				TRUNCATE TABLE #sRecal_HoldChip

				;WITH cteHoldChip AS(
					SELECT hc.wAgentCodeIn, hc.wCompNo, hc.wCageCodeIn, hc.wCurrCode, hc.wHoldChip 
					FROM #sRecal_BeforeMinRecalDateTime_HoldChip hc
					WHERE hc.wAgentCodeIn = @sAgentCodeIn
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
					FROM #sRecal_BeforeMinRecalDateTime_StoreCashChip hc
					WHERE hc.wAgentCodeIn = @sAgentCodeIn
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
						ISNULL(cscc.wAgentCodeIn,hc.wAgentCodeIn),
						ISNULL(cscc.wCompNo,hc.wCompNo) AS wCompNo,
						ISNULL(cscc.wCageCodeIn,hc.wCageCodeIn) AS wCageCodeIn,
						ISNULL(cscc.wCurrCode,hc.wCurrCode) AS wCurrCode,
						ISNULL(cscc.wStoreCashChip,0) AS wStoreCashChip,
						ISNULL(hc.wHoldChipAmt,0) AS wHoldChipAmt,
						@sGuid,
						ISNULL(mc.wLocationGrp,''),
						0,
						0,
						ISNULL(cscc.wStoreCashChip,0) AS wStoreCashChip,
						ISNULL(hc.wHoldChipAmt,0) AS wHoldChipAmt
				FROM cteStoreCashChip cscc
				FULL JOIN #sRecal_HoldChip hc ON hc.wAgentCodeIn = cscc.wAgentCodeIn AND hc.wCompNo = cscc.wCompNo AND hc.wCageCodeIn = cscc.wCageCodeIn AND hc.wCurrCode = cscc.wCurrCode
				LEFT JOIN #sRecal_Company mc ON mc.wCompNo = ISNULL(cscc.wCompNo,hc.wCompNo)
				WHERE cscc.wStoreCashChip <> 0 OR
					  hc.wHoldChipAmt <> 0
				ORDER BY wCompNo, wCageCodeIn, wCurrCode

				--先提前Gen好RowID先，方便下面的處理
				IF EXISTS(SELECT 1 FROM #sRecal_ChipTranCalForInt)
				BEGIN
					SET @sThisTableName = 'eChipTranCalForInt'
				
					SELECT @sTableRecCount = COUNT(1)
					FROM #sRecal_ChipTranCalForInt

					EXEC spa.GetRowID_Mut @pCompNo = @sMainCompNo,                     -- int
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
										SELECT tcr.wCurrCode
										FROM #sRecal_ChipTranCalForInt ctcfi
										LEFT JOIN #sRecal_TmpCurrRate tcr ON tcr.wCurrCode = ctcfi.wCurrCode AND tcr.wToCurrCode = @sHoldChip_CurrCode
										WHERE ctcfi.wStoreCashChipOutstanding > 0 AND
											  tcr.wCurrCode IS NULL
										GROUP BY tcr.wCurrCode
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
				IF EXISTS(SELECT 1 FROM #sRecal_NoExistCurrRate)
				BEGIN
					SELECT *
					FROM #sRecal_NoExistCurrRate

					SET @pErrMsg = N'Not Exist FixRate'
					RAISERROR(@pErrMsg, 16, 1);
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
						@sDate,
						@sShift,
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

					EXEC spa.GetRowID_Mut @pCompNo = @sMainCompNo,                     -- int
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

					EXEC spa.GetRowID_Mut @pCompNo = @sMainCompNo,                     -- int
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

				FETCH NEXT FROM cuRecal INTO @sAgentCodeIn, @sGuid
				END
			CLOSE cuRecal
			DEALLOCATE cuRecal

			--------------------------------------------------------------------------------------------------------------------------------
		END

		TRUNCATE TABLE #sRecal_ChipTranForInt
		DBCC CHECKIDENT(#sRecal_ChipTranForInt,RESEED,1) --重置RowNum從1開始

		;WITH cteChipTran AS(
			SELECT ect.wAgentCodeIn, ISNULL(mc.wLocationGrp,'') AS wLocationGrp, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, SUM(IIF(ect.wTranType = 'CS',ect.wCashChip,ect.wCashChip * (-1))) AS wStoreCashChip
			FROM dbo.eChipTran ect WITH(NOLOCK) --防止deadlock
			LEFT JOIN #sRecal_ExistsHoldChip_AgentList al ON al.wAgentCodeIn = ect.wAgentCodeIn
			LEFT JOIN #sRecal_Company mc ON mc.wCompNo = ect.wCompNo
			WHERE ect.wType = 'B' AND
				  ect.wCashChip <> 0 AND
				  ect.wCurDateTime < @sMinRecalDateTime AND
				  al.wAgentCodeIn IS NULL AND
				  (ect.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
			GROUP BY ect.wAgentCodeIn, mc.wLocationGrp, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode
			HAVING SUM(IIF(ect.wTranType = 'CS',ect.wCashChip,ect.wCashChip * (-1))) <> 0
		),cteLocGrpTotAmt AS(
			SELECT cct.wAgentCodeIn, cct.wCurrCode, cct.wLocationGrp, SUM(cct.wStoreCashChip) AS wLocGrpTotAmt
			FROM cteChipTran cct
			GROUP BY cct.wAgentCodeIn, cct.wCurrCode, cct.wLocationGrp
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
				cct.wAgentCodeIn,
				cct.wCompNo,
				cct.wCageCodeIn,
				@sCurDateTime,
				@sDate,
				@sShift,
				IIF(cct.wStoreCashChip > 0,'CS','CR'),
				cct.wCurrCode,
				ABS(cct.wStoreCashChip),
				ISNULL(clgta.wLocGrpTotAmt,0),
				@sRefTableName,
				@sRefRID,
				@sRefTranType,
				@sRefAmt,
				@sRefCurrCode,
				CONCAT('BF_TOTAL_',cct.wAgentCodeIn,'_CTI') AS wGuid
		FROM cteChipTran cct
		LEFT JOIN cteLocGrpTotAmt clgta ON clgta.wAgentCodeIn = cct.wAgentCodeIn AND clgta.wCurrCode = cct.wCurrCode AND clgta.wLocationGrp = cct.wLocationGrp
		ORDER BY cct.wAgentCodeIn, cct.wCompNo, cct.wCageCodeIn, cct.wCurrCode

		IF EXISTS(SELECT 1 FROM #sRecal_ChipTranForInt)
		BEGIN
			--------------------------------------------------------------------------------------------------------------------------------

			SET @sThisTableName = 'eChipTranCalForInt'
				
			SELECT @sTableRecCount = COUNT(1)
			FROM #sRecal_ChipTranForInt

			EXEC spa.GetRowID_Mut @pCompNo = @sMainCompNo,                     -- int
									@pTableName = @sThisTableName,                 -- varchar(50)
									@pRecNum = @sTableRecCount,                     -- bigint
									@pReturnRID = @sRowID OUTPUT -- bigint

			SET @sRowID = @sRowID - @sTableRecCount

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
			SELECT ctfi.wRowNum + @sRowID,
				   ctfi.wAgentCodeIn,
				   ctfi.wCompNo,
				   ctfi.wCageCodeIn,
				   ctfi.wCurrCode,
				   IIF(ctfi.wTranType = 'CS',ctfi.wAmount,ctfi.wAmount * (-1)) AS wTotAmt,
				   IIF(ctfi.wTranType = 'CS',ctfi.wAmount,ctfi.wAmount * (-1)) AS wTotAmt,
				   0,
				   ctfi.wGuid
			FROM #sRecal_ChipTranForInt ctfi

			--------------------------------------------------------------------------------------------------------------------------------

			INSERT INTO Rollsmary_Archive.dbo.eChipTranBalForInt
			(
			    wAgentCodeIn,
			    wCompNo,
			    wCageCodeIn,
			    wCurrCode,
			    wTotAmt
			)
			SELECT ctfi.wAgentCodeIn,
				   ctfi.wCompNo,
				   ctfi.wCageCodeIn,
				   ctfi.wCurrCode,
				   IIF(ctfi.wTranType = 'CS',ctfi.wAmount,ctfi.wAmount * (-1)) AS wTotAmt
			FROM #sRecal_ChipTranForInt ctfi

			--------------------------------------------------------------------------------------------------------------------------------
			SET @sThisTableName = 'eChipTranForInt'

			SELECT @sTableRecCount = COUNT(1)
			FROM #sRecal_ChipTranForInt

			EXEC spa.GetRowID_Mut @pCompNo = @sMainCompNo,                     -- int
									@pTableName = @sThisTableName,                 -- varchar(50)
									@pRecNum = @sTableRecCount,                     -- bigint
									@pReturnRID = @sRowID OUTPUT -- bigint

			SET @sRowID = @sRowID - @sTableRecCount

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
			SELECT ctfi.wRowNum + @sRowID,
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

	IF OBJECT_ID('tempdb..#sRecal_ExistsHoldChip_AgentList') IS NOT NULL
		DROP TABLE #sRecal_ExistsHoldChip_AgentList

	IF OBJECT_ID('tempdb..#sRecal_Company') IS NOT NULL
		DROP TABLE #sRecal_Company

	IF OBJECT_ID('tempdb..#sRecal_BeforeMinRecalDateTime_StoreCashChip') IS NOT NULL
		DROP TABLE #sRecal_BeforeMinRecalDateTime_StoreCashChip

	IF OBJECT_ID('tempdb..#sRecal_BeforeMinRecalDateTime_HoldChip') IS NOT NULL
		DROP TABLE #sRecal_BeforeMinRecalDateTime_HoldChip

	IF OBJECT_ID('tempdb..#sRecal_TmpCurrRate') IS NOT NULL
		DROP TABLE #sRecal_TmpCurrRate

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
		
END
GO
