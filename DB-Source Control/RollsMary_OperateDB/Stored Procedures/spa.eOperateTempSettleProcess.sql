SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[eOperateTempSettleProcess](
	/*
		客人上/下數=((轉碼*佣金率1.8/100)+上下數) * 成數
		公司上/下數=((轉碼*佣金率2.4/100)+上下數) * 成數
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------
		/*
			-- SELECT * FROM eoperatetran WHERE wrefno='yta014044'
			SELECT * FROM eoperateTran WHERE rowid = 34067
			SELECT * FROM eOperateTranComp WHERE wOperateTranRID = 34067
			SELECT * FROM eOperateTranDtl WHERE wOperateTranRID = 34067
			SELECT * FROM eOperateTranSettle WHERE wOperateTranRID = 34067
			SELECT * FROM eOperateCompCredit 
				WHERE wOperateCompRID In (SELECT wOperateCompRID FROM eOperateTranComp WHERE wOperateTranRID=34072) 
				ORDER BY wOperateCompRID, wCurDateTime desc
		*/
		DECLARE @sRtnCode INT, @sErrMessage NVARCHAR(2000)
		-- EXEC spa.eOperateSettleProcess 10, 34067, NULL, 'Y', 'N', 'Y', 0, @sRtnCode OUTPUT , @sErrMessage OUTPUT	-- Is DELETE
		EXEC spa.eOperateTempSettleProcess 10, 34067, NULL, 'Y', 'Y', 'N', 0, @sRtnCode OUTPUT , @sErrMessage OUTPUT		-- Is Re-Gen
		SELECT @sRtnCode, @sErrMessage

		DECLARE @sRtnCode INT, @sErrMessage NVARCHAR(2000)
		
		EXEC spa.eOperateTempSettleProcess 10, 34277, NULL, 'Y', 'N', 'N', 0, @sRtnCode OUTPUT , @sErrMessage OUTPUT		
		SELECT @sRtnCode, @sErrMessage

		版面: 營運管理離場后的臨時結算,在改eOperateSettleProcess的sp時候記得同時改這個sp
	*/
	@pCompNo INT,
	@pOperateRID BIGINT,
	@pUpdBy BIGINT,	
	@pDefaultMainCompNo INT,
	@pCurSettleDate DATETIME,
	@pSettleShift CHAR(1),
    @pRtnCode INT OUTPUT,
	@pErrMessage NVARCHAR(2000) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	----------------------------------------------------------------------------------------
	PRINT('--Start--')
	CREATE TABLE #sSettleTran
    (
		wRowId INT IDENTITY(1,1) PRIMARY KEY,
		wOperateTranRID BIGINT,
		wOperateCompRID BIGINT,
		wOperateCompDtlRID BIGINT,
		wAgentCodeIn VARCHAR(14),		
		wCommRate NUMERIC(18,4) DEFAULT 0,
		wRatio NUMERIC(18,4) DEFAULT 0,
		wCapitalCurrCode VARCHAR(3), 
		wCapitalCommission NUMERIC(18,4) DEFAULT 0,
		wCapitalRealWinLoss_Org NUMERIC(18,4) DEFAULT 0,
		wCapitalRealWinLoss NUMERIC(18,4) DEFAULT 0,
		wCustCurrCode VARCHAR(3), 
		wCustCommission NUMERIC(18,4) DEFAULT 0,
		wCustRealWinLoss NUMERIC(18,4) DEFAULT 0,
		wCommissionHKD NUMERIC(18,4) DEFAULT 0,
		wRealWinLossHKD NUMERIC(18,4) DEFAULT 0,
		wRealWinLossHKD_Fin NUMERIC(18,4) DEFAULT 0,
		wRealWinLossDiffHKD NUMERIC(18,4) DEFAULT 0,
		wCommissionDiffHKD NUMERIC(18,4) DEFAULT 0,
		wExchangeDiffHKD NUMERIC(18,4) DEFAULT 0,
		wProfitRatio NUMERIC(18,4) DEFAULT 0,
		wMainComp BIT,
		wType VARCHAR(20)		--- CUST 客, COMP 公司, COMP_ALL 公司大數
    );

	DECLARE @sOperateCapitalCurrTable TABLE(
		wSeqNo INT,
		wOperateTranRID BIGINT,
		wOperateTranDtlRID BIGINT,
		wOperateTranSettleDtlRID BIGINT,
		wSectionNo INT,
		wType VARCHAR(20),
		wAgentCodeIn VARCHAR(14),
		wOperateCompRID BIGINT,
		wCommRate NUMERIC(18,4),
		wRatio NUMERIC(18,10),
		wSign INT,
		wMain INT,
		wCapitalCurrCode VARCHAR(3),
		wCapitalFxRate NUMERIC(12,6),
		wCapitalFxRateDiv NUMERIC(12,6), 
		wCapitalFxRateDivRatio NUMERIC(12,6),
		wCapitalCurr_Comm NUMERIC(18,4),
		wCapitalCurr_RealWinLoss_Org NUMERIC(18,4),
		wCapitalCurr_RealWinLoss NUMERIC(18,4),
		wRolling NUMERIC(18,4),
		wWinLoss NUMERIC(18,4),
		wCustCurrCode VARCHAR(3),
		wCustFxRate NUMERIC(12,6),
		wCustFxRateDiv NUMERIC(12,6),
		wCustFxRateDivRatio NUMERIC(12,6),
		wProfitRatio NUMERIC(18,4),
		wAllCompCapitalCurr_Comm NUMERIC(18,4),
		wAllCompCapitalCurr_RealWinLoss_Org NUMERIC(18,4),
		wAllCompCapitalCurr_RealWinLoss NUMERIC(18,4),
		wCapitalCurr_CommDiff NUMERIC(18,4),
		wCapitalCurr_RealWinLossDiff NUMERIC(18,4)
	)

	CREATE TABLE #sSettleTranDtl
    (
		wRowId INT IDENTITY(1,1) PRIMARY KEY,
		wOperateTranDtlRID BIGINT,
		wSectionNo INT,
		wOperateTranSettleDtlRID BIGINT,
		wOperateCompRID BIGINT,
		wCapitalCommission NUMERIC(18,4) DEFAULT 0,
		wCommissionHKD NUMERIC(18,4) DEFAULT 0,
		wRealWinLossHKD NUMERIC(18,4) DEFAULT 0,
		wRealWinLossDiffHKD numeric(18,4) default 0,--- 2017-3-11 eOperateTranSettleDtl加上wRealWinLossDiffHKD，wCommissionDiffHKD，wExchangeDiffHKD For Report差額 
		wCommissionDiffHKD numeric(18,4) default 0, --佣金差額 (HKD)
		wExchangeDiffHKD numeric(18,4) default 0,
		wRolling NUMERIC(18,4) DEFAULT 0,
		wWinLoss NUMERIC(18,4) DEFAULT 0,
		wType VARCHAR(20)
    );

	DECLARE @sBeginTranCount INT = 0
	SET @sBeginTranCount = @@TRANCOUNT;
	----------------------------------------------------------------------------------------
	DECLARE @sTranDate DATETIME, @sMutiplyPercentage NUMERIC(18,4), @sAgentCodeIn_Operate VARCHAR(14), @sOpearateRefNo VARCHAR(20)
	DECLARE @sCompCommRate NUMERIC(18,4), @sCustCommRate NUMERIC(18,4), @sGameSiteTax NUMERIC(18,4)
	DECLARE @sCapitalCurrCode VARCHAR(3), @sCustCurrCode VARCHAR(3) --, @sCapitalFxRate NUMERIC(18,4), @sCustFxRate NUMERIC(18,4)
	DECLARE @sDefaultMainCompNo INT, @sCurrentDt DATETIME2
	DECLARE @sSettleDate DATETIME, @sSettleShift NVARCHAR(1), @sUpdBy BIGINT,	@sSettleDateTime DATETIME2
	DECLARE @sAllCompCapitalCurr_Comm NUMERIC(18,4), @sAllCompCapitalCurr_RealWinLoss_Org NUMERIC(18,4), @sAllCompCapitalCurr_RealWinLoss NUMERIC(18,4)
	DECLARE @s2499ModeOn NVARCHAR(1), @s2499Ratio NUMERIC(18,4)
	DECLARE @sProc NVARCHAR(50) = 'OperateTempSettleProcess'
	DECLARE @sDefaultCutOffBase INT, @sBPlayCutOffBase INT, @sIsBPlayCutOff VARCHAR(1) = 'N'
	SET @sCurrentDt = GETDATE();
	--SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(@pCompNo, '')
	-- Get Current Date AND Shift	
	--SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift FROM eCompShift cs WHERE cs.wCompNo = @pCompNo AND wcomplete =0
	SET @sDefaultMainCompNo = @pDefaultMainCompNo
	SET @sSettleDate = @pCurSettleDate
	SET @sSettleShift = @pSettleShift
	SET @sSettleDateTime = @sCurrentDt;
	SET @sUpdBy = @pUpdBy;
	SET @s2499ModeOn = 'N';
	SET @s2499Ratio = 0.99;
	SET @sDefaultCutOffBase=100
	SET @sBPlayCutOffBase=10

	-- IF settle existed, it is re-generate, AND get the old settledatetime, updby, date, shift
	IF (SELECT COUNT(*) FROM eOperateTranSettle WHERE wOperateTranRID = @pOperateRID AND wType LIKE 'TEMP_%') > 0 BEGIN
		SELECT @sSettleDateTime = wSettleDateTime, @sSettleDate = wDate, @sSettleShift = wShift, @sUpdBy = wUpdBy
			FROM eOperateTranSettle WHERE wOperateTranRID = @pOperateRID AND wType = 'TEMP_COMP_ALL'
	END

	-----------------------------------------------------------------------------------------------------------
	DECLARE
		@sNow			DATETIME2 = GETDATE(),
		@sContentNew	NVARCHAR(MAX),
		@sTotalRolling	NUMERIC(18,4),
		@sCommType		VARCHAR(5),
	    @sRecCount INT, 
		@sRID BIGINT, 
		@sStartRID BIGINT, 
		@sCurRowID INT

	--- Get TranDate
	SELECT @sTranDate = wDate, @sOpearateRefNo = wRefNo FROM eOperateTran WHERE RowID =  @pOperateRID	
	PRINT('-1--')

    BEGIN TRY	

		--*************************************************************************************
		--- DELETE Settlement
		PRINT('--2---')
		IF (SELECT COUNT(*) FROM eOperateTranSettle WHERE wOperateTranRID = @pOperateRID AND wType LIKE 'TEMP_%') > 0 BEGIN
			------------------------
			--- DELETE eOperateTranSettle Transcation
			---刪除海外部的結算
			DELETE FROM eOperateTranSettleDtl WHERE wOperateTranRID = @pOperateRID AND wOperateCompRID = 99999
			DELETE FROM eOperateTranSettle WHERE wOperateTranRID = @pOperateRID AND wType LIKE 'TEMP_%'
			 
			-----
			--SET @sContentNew = 'pOperateRID:' + fns.ToString(@pOperateRID) + ',' + 
			--					--'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
			--					--'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
			--					--'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
			--					--'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  + 
			--					'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
			--					'sShift:' + fns.ToString(@sSettleShift)
			--EXEC spa.writeTableLog 10, N'1000000001', N'', @pOperateRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
			--ROLLBACK
		END		

		--- Get Total Rolling
		--SELECT @sTotalRolling= SUM(ISNULL(wRolling,0))
		--		FROM eOperateTranSettleDtl WHERE wOperateTranRID = @pOperateRID

        ;WITH cteRolling AS (
			SELECT wOperateTranDtlRID,wSectionNo,wRolling
			FROM eOperateTranSettleDtl
			WHERE wOperateTranRID = @pOperateRID
			GROUP BY wOperateTranRID,wOperateTranDtlRID,wSectionNo,wRolling
		)

		SELECT @sTotalRolling = SUM(wRolling) FROM cteRolling

		--- Get DEFAULT Company commission Rate (if Rolling < 10萬, Then Comp Commission is zero)
		SELECT @sCompCommRate = (CASE WHEN @sTotalRolling<100000 THEN 0 ELSE ISNULL(wCompCommRate, 2.2) END) FROM eOperateTran WHERE RowID = @pOperateRID
		--- Get Customer Commission Rate, Capital CurrCode, Cust CurrCode AND FxRate (IF Rolling < 10萬, THEN Cust Commission is zero)
		SELECT TOP 1 @sAgentCodeIn_Operate = wIntroducer,
					@sCustCommRate = (CASE WHEN @sTotalRolling<100000 THEN 0 ELSE ISNULL(wCommRate, 0) END), 
					@sGameSiteTax = ISNULL(wGameSiteTax,0),
					@sCapitalCurrCode = ISNULL(wCapitalCurrCode, 'HKD'),  --@sCapitalFxRate = ISNULL(wCapitalFxRate,1), 
					@sCustCurrCode = ISNULL(wCustCurrCode, 'HKD'), --@sCustFxRate = ISNULL(wCustFxRate, 1),
					--@sMutiplyPercentage = ISNULL(wMutiplyPercentage, 0),
					@sCommType = wCommType			-- 即出 2.4佣金, 扣1% profit for suncity IF customer loss
			FROM eOperateTranDtl WHERE wOperateTranRID = @pOperateRID
			ORDER BY wSeqNo
        
		--因為不同場有不同局了,所以拖數用回eOperateTranSettleDtl
		SELECT TOP 1 @sMutiplyPercentage = ISNULL(wMutiplyPercentage,0) 
		FROM eOperateTranSettleDtl 
		WHERE wOperateTranRID = @pOperateRID
		ORDER BY wSectionNo
					
		--改為  OP#4531 每場有可以轉變佔成比例 UPDATE ON 2016-10-21
		--- Calculate the Real WinLose
		;With TmpOperateDtl AS (
			SELECT otsd.wOperateTranDtlRID AS wOperateTranDtlRID, otsd.wSectionNo, otsd.wOperateTranRID, ISNULL(otsd.wRolling,0) AS wRolling, ISNULL(otsd.wWinLoss,0) AS wWinLoss, 
					otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv,
					ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate) AS wCapitalToCompFxRate, 
					ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv) AS wCapitalToCompFxRateDiv,
					ISNULL(otd.wCustToCompFxRate, otd.wCustFxRate) AS wCustToCompFxRate, 
					ISNULL(otd.wCustToCompFxRateDiv, otd.wCustFxRateDiv) AS wCustToCompFxRateDiv,
					-- check CapitalToComp have exchange diff OR not
					(CASE WHEN otd.wCapitalFxRate <> ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate) OR 
								otd.wCapitalFxRateDiv <> ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv) THEN 'Y' ELSE 'N' END) AS wHaveCapitalToCompExchangeDiff,
					-- IF CapitalToComp have exchange diff, THEN CustToComp no need to check, because can't have two exchange different
					(CASE WHEN otd.wCapitalFxRate <> ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate) OR 
								otd.wCapitalFxRateDiv <> ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv) THEN 'N' ELSE 
								(CASE WHEN otd.wCustFxRate <> ISNULL(otd.wCustToCompFxRate, otd.wCustFxRate) OR
											otd.wCustFxRateDiv <> ISNULL(otd.wCustToCompFxRateDiv, otd.wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
						END) AS wHaveCustToCompExchangeDiff
				FROM eOperateTranSettleDtl otsd
				INNER JOIN eOperateTranDtl otd ON otd.RowID = otsd.wOperateTranDtlRID 
				WHERE otsd.wOperateTranRID = @pOperateRID
				GROUP BY otsd.wOperateTranDtlRID, otsd.wSectionNo, otsd.wOperateTranRID, ISNULL(otsd.wRolling,0), ISNULL(otsd.wWinLoss,0), 
					otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv,
					ISNULL(otd.wCapitalToCompFxRate, otd.wCapitalFxRate), ISNULL(otd.wCapitalToCompFxRateDiv, otd.wCapitalFxRateDiv),
					ISNULL(otd.wCustToCompFxRate, otd.wCustFxRate),	ISNULL(otd.wCustToCompFxRateDiv, otd.wCustFxRateDiv)
		)		
		,TmpOperateComp AS (
			SELECT 1 AS wSeqNo, @pOperateRID AS wOperateTranRID, 0 AS wOperateTranDtlRID, 0 AS wSectionNo, 0 AS wOperateTranSettleDtlRID, 'TEMP_CUST' AS wType, @sAgentCodeIn_Operate AS wAgentCodeIn, NULL AS wOperateCompRID, @sCustCommRate AS wCommRate, 
					@sMutiplyPercentage AS wRatio, 1 AS wSign, 0 AS wMain				
			UNION All
			SELECT 2 AS wSeqNo, @pOperateRID, 0, 0, 0, 'TEMP_COMP_ALL', '', NULL, @sCompCommRate, @sMutiplyPercentage, -1 AS wSign, 0 AS wMain
			UNION All  
			SELECT 3 AS wSeqNo, @pOperateRID, otsd.wOperateTranDtlRID, otsd.wSectionNo, otsd.RowID, 'TEMP_COMP', '', tc.wOperateCompRID, (CASE WHEN @sTotalRolling<100000 THEN 0 ELSE tc.wCommRate END), tc.wRatio, -1 AS wSign, c.wMain 
				FROM eOperateTranComp tc
				INNER JOIN mOperateComp c ON c.RowID = tc.wOperateCompRID
				INNER JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tc.wOperateTranDtlRID AND otsd.wSectionNo = tc.wSectionNo AND otsd.wOperateCompRID = tc.wOperateCompRID
				WHERE  tc.wOperateTranRID = @pOperateRID
			UNION All
			--SELECT 4 AS wSeqNo, @pOperateRID, 0, 0, 0, 'TEMP_OVERSEA', '', NULL, 2.4, @sMutiplyPercentage, -1 AS wSign, 0 AS wMain
			--	WHERE (SELECT COUNT(*) FROM TmpOperateDtl WHERE wHaveCapitalToCompExchangeDiff = 'Y' OR wHaveCustToCompExchangeDiff = 'Y') > 0
			SELECT 4 AS wSeqNo, @pOperateRID, tc.wOperateTranDtlRID, tc.wSectionNo, 0 AS wOperateTranSettleDtlRID, 'TEMP_OVERSEA', '', NULL, 2.2, @sMutiplyPercentage, -1 AS wSign, 0 AS wMain 
				FROM eOperateTranComp tc
				INNER JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tc.wOperateTranDtlRID AND otsd.wSectionNo = tc.wSectionNo AND otsd.wOperateCompRID = tc.wOperateCompRID
				WHERE  tc.wOperateTranRID = @pOperateRID AND (SELECT COUNT(*) FROM TmpOperateDtl WHERE wHaveCapitalToCompExchangeDiff = 'Y' OR wHaveCustToCompExchangeDiff = 'Y') > 0
				GROUP BY tc.wOperateTranDtlRID,tc.wSectionNo
		)
		,TmpOperateCapitalCurr AS (
			SELECT wSeqNo, oc.wOperateTranRID, t.wOperateTranDtlRID, oc.wOperateTranSettleDtlRID, t.wSectionNo,oc.wType, oc.wAgentCodeIn, oc.wOperateCompRID, oc.wCommRate, oc.wRatio, oc.wSign, oc.wMain,
					@sCapitalCurrCode AS wCapitalCurrCode, 
					---
					(CASE WHEN wType In ('TEMP_CUST','TEMP_COMP_ALL') THEN t.wCapitalFxRate 
							WHEN wType='TEMP_OVERSEA' THEN 
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' OR (t.wCapitalFxRate = t.wCapitalToCompFxRate) THEN t.wCapitalToCompFxRate
								ELSE (t.wCapitalFxRate - t.wCapitalToCompFxRate) END) 
							ELSE t.wCapitalToCompFxRate END) AS wCapitalFxRate,			
					---
					t.wCapitalFxRateDiv,
					(CASE WHEN wType In ('TEMP_CUST','TEMP_COMP_ALL') THEN 1
							WHEN wType='TEMP_OVERSEA' THEN
							(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' OR (t.wCapitalFxRateDiv = t.wCapitalToCompFxRateDiv) THEN 1
								ELSE 1 - ROUND(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END)
							ELSE ROUND(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END) AS wCapitalFxRateDivRatio,							 			   
					---
					ROUND((t.wRolling * (oc.wCommRate/100)) * (oc.wRatio/100),0) AS wCapitalCurr_Comm,
					(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) AS wCapitalCurr_RealWinLoss_Org,
					-- 即出, 2.4佣金, AND customer loss, THEN 扣1% profit for suncity
					(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100) *
							(CASE WHEN @s2499ModeOn = 'Y' AND wType = 'TEMP_COMP' AND @sCommType = 1 AND --oc.wCommRate <>0 AND 
								(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
								@s2499Ratio ELSE 1 END)
						,0) * oc.wSign) AS wCapitalCurr_RealWinLoss,
					t.wRolling, wWinLoss,
					@sCustCurrCode AS wCustCurrCode, 
					---
					(CASE WHEN wType In ('TEMP_CUST','TEMP_COMP_ALL') THEN t.wCustFxRate 
							WHEN wType='TEMP_OVERSEA' THEN 
							(CASE WHEN wHaveCustToCompExchangeDiff = 'N' OR (t.wCustFxRate = t.wCustToCompFxRate) THEN t.wCustToCompFxRate
								ELSE (t.wCustFxRate - t.wCustToCompFxRate) END)
							ELSE t.wCustToCompFxRate END) AS wCustFxRate, 
					---
					t.wCustFxRateDiv,
					(CASE WHEN wType In ('TEMP_CUST','TEMP_COMP_ALL') THEN 1
							WHEN wType='TEMP_OVERSEA' THEN
							(CASE WHEN wHaveCustToCompExchangeDiff = 'N' OR (t.wCustFxRateDiv = t.wCustToCompFxRateDiv) THEN 1
								ELSE 1 - ROUND(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END)
							ELSE ROUND(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END) AS wCustFxRateDivRatio,
					---
					-- 即出, 2.4佣金, AND customer loss, THEN 扣1% profit for suncity
					(CASE WHEN @s2499ModeOn = 'Y' AND wType = 'TEMP_COMP' AND @sCommType = 1 AND --oc.wCommRate <>0 AND 
						(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
							@s2499Ratio ELSE 1 END) AS wProfitRatio,

					(CASE WHEN wType = 'TEMP_COMP' THEN ROUND((t.wRolling * ((oc.wCommRate - @sCustCommRate)/100)) * (oc.wRatio/100),0) ELSE 0 END) AS wCapitalCurr_CommDiff, --用於計算佣金差額，用公司的佣金率減去代理佣金佣金率
						(CASE WHEN wType = 'TEMP_COMP' THEN (ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100) *
								(CASE WHEN @s2499ModeOn = 'Y' AND wType = 'TEMP_COMP' AND @sCommType = 1 AND --oc.wCommRate <>0 AND 
									(ROUND(((t.wRolling * (oc.wCommRate/100)) + wWinLoss) * (oc.wRatio/100),0) * oc.wSign) > 0 THEN	
									@s2499Ratio ELSE 1 END)
							,0) * oc.wSign) ELSE 0 END) AS wCapitalCurr_RealWinLossDiff --這裡先為final，後面轉為HKD之後再update為Diff
			FROM TmpOperateComp oc
				LEFT JOIN TmpOperateDtl t ON t.wOperateTranRID = oc.wOperateTranRID AND (t.wOperateTranDtlRID = oc.wOperateTranDtlRID OR oc.wOperateTranDtlRID = 0) AND (t.wSectionNo = oc.wSectionNo OR oc.wSectionNo =0)
		)
		INSERT INTO @sOperateCapitalCurrTable(
				wSeqNo, wOperateTranRID, wOperateTranDtlRID,wOperateTranSettleDtlRID, wSectionNo,wType, wAgentCodeIn, wOperateCompRID, 
				wCommRate, wRatio, wSign, wMain,wCapitalCurrCode, 
				wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
				wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
				wRolling, wWinLoss, wCustCurrCode, wCustFxRate, 
				wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
		)
		SELECT wSeqNo, wOperateTranRID, wOperateTranDtlRID,wOperateTranSettleDtlRID, wSectionNo,wType, wAgentCodeIn, wOperateCompRID, 
				wCommRate, wRatio, wSign, wMain,wCapitalCurrCode, 
				wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
				wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
				wRolling, wWinLoss, wCustCurrCode, wCustFxRate, 
				wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
		FROM TmpOperateCapitalCurr
		--參考舊版，做相應的改變
		--update begin
		;WITH cteAllCompCapitalCurr AS(
			SELECT occ.wOperateTranDtlRID, occ.wSectionNo, SUM(wCapitalCurr_Comm) AS wAllCompCapitalCurr_Comm, 
				 SUM(wCapitalCurr_RealWinLoss_Org) AS wAllCompCapitalCurr_RealWinLoss_Org, 
				 SUM(wCapitalCurr_RealWinLoss) AS wAllCompCapitalCurr_RealWinLoss
				FROM @sOperateCapitalCurrTable occ
			WHERE wType = 'TEMP_COMP'
			GROUP BY occ.wOperateTranDtlRID,occ.wSectionNo
		)
		UPDATE occ
		SET  occ.wCapitalCurr_Comm = accc.wAllCompCapitalCurr_Comm,
			 occ.wCapitalCurr_RealWinLoss_Org = accc.wAllCompCapitalCurr_RealWinLoss_Org,
			 occ.wCapitalCurr_RealWinLoss = accc.wAllCompCapitalCurr_RealWinLoss,
			 occ.wAllCompCapitalCurr_Comm = accc.wAllCompCapitalCurr_Comm,
			 occ.wAllCompCapitalCurr_RealWinLoss_Org = accc.wAllCompCapitalCurr_RealWinLoss_Org,
			 occ.wAllCompCapitalCurr_RealWinLoss = accc.wAllCompCapitalCurr_RealWinLoss
		FROM @sOperateCapitalCurrTable occ INNER JOIN
			 cteAllCompCapitalCurr accc ON accc.wOperateTranDtlRID = occ.wOperateTranDtlRID AND accc.wSectionNo = occ.wSectionNo	
		WHERE occ.wType = 'TEMP_COMP_ALL'
		--update end

		--END 改為  OP#4531 每場有可以轉變佔成比例 UPDATE ON 2016-10-21
--SELECT * FROM @sOperateCapitalCurrTable;return;
        ;WITH TmpOperateCapitalCurr_Profit AS (
			SELECT wSeqNo, wOperateTranRID, wType, wOperateCompRID, 
					wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
					wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
					wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wOperateTranDtlRID, wSectionNo, 
					wOperateTranSettleDtlRID, wRolling, wWinLoss, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
			FROM @sOperateCapitalCurrTable
			UNION All
			SELECT 5 AS wSeqNo, wOperateTranRID, 'TEMP_COMP_OPERATE' AS wType,wOperateCompRID,
					wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
					0 AS wCapitalCurr_Comm, 0 AS wCapitalCurr_RealWinLoss_Org, 
					wCapitalCurr_RealWinLoss_Org - wAllCompCapitalCurr_RealWinLoss AS wCapitalCurr_RealWinLoss, 
					wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wOperateTranDtlRID, wSectionNo, 
					wOperateTranSettleDtlRID, wRolling, wWinLoss, wCapitalCurr_CommDiff, wCapitalCurr_RealWinLossDiff
			FROM @sOperateCapitalCurrTable
			WHERE wType = 'TEMP_COMP_ALL' AND (SELECT COUNT(*) FROM @sOperateCapitalCurrTable WHERE wType='TEMP_COMP' AND wProfitRatio=@s2499Ratio) > 0
		)
		,TmpOperateWinLoss AS (
			SELECT wType, wOperateTranDtlRID, wSectionNo, wOperateTranSettleDtlRID, wOperateCompRID, wCapitalCurr_Comm,
					ROUND(wCapitalCurr_Comm *
								dbo.fnZeroThanOneElseValue(p.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(p.wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(p.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(p.wCustFxRateDiv) *
								wCapitalFxRateDivRatio * wCustFxRateDivRatio
								,0) AS wHKD_Comm,
					ROUND(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(p.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(p.wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(p.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(p.wCustFxRateDiv)) *
								wCapitalFxRateDivRatio * wCustFxRateDivRatio
								,0) AS wHKD_RealWinLoss, p.wRolling, p.wWinLoss,
					ROUND(wCapitalCurr_CommDiff *
								dbo.fnZeroThanOneElseValue(otd.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(otd.wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) *
								1 * 1
								,0) AS wHKD_CommDiff,
					ROUND(((wCapitalCurr_RealWinLossDiff - (wCapitalCurr_RealWinLossDiff * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(otd.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(otd.wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv)) *
								1 * 1
								,0) AS wHKD_RealWinLossDiff
				FROM TmpOperateCapitalCurr_Profit p
				INNER JOIN dbo.eOperateTranDtl otd ON otd.RowID = p.wOperateTranDtlRID
		)

		INSERT INTO #sSettleTranDtl(wOperateTranDtlRID, wSectionNo, wOperateTranSettleDtlRID, wOperateCompRID, wCapitalCommission, wCommissionHKD, wRealWinLossHKD, wRolling, wWinLoss, wType, wCommissionDiffHKD, wRealWinLossDiffHKD)
		SELECT wOperateTranDtlRID, wSectionNo, wOperateTranSettleDtlRID, (CASE WHEN wType='TEMP_OVERSEA' THEN 99999 ELSE wOperateCompRID END) AS wOperateCompRID, wCapitalCurr_Comm,ISNULL(wHKD_Comm,0) AS wCommissionHKD, ISNULL(wHKD_RealWinLoss,0) AS wRealWinLossHKD, wRolling, wWinLoss, wType, wHKD_CommDiff, ISNULL(wHKD_RealWinLossDiff,0) - ISNULL(wHKD_RealWinLoss,0) AS wRealWinLossDiffHKD --海外應該不需要顯示公司（HKD） 
		FROM TmpOperateWinLoss
		WHERE wType IN ('TEMP_COMP','TEMP_OVERSEA')

		;WITH TmpOperateCapitalCurr_Profit AS (
			SELECT wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, 
					wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
					wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
					wRolling, wWinLoss, 
					wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wProfitRatio
			FROM @sOperateCapitalCurrTable
			UNION All
			SELECT 5 AS wSeqNo, wOperateTranRID, 'TEMP_COMP_OPERATE' AS wType, wAgentCodeIn, wOperateCompRID, wCommRate, 0 AS wRatio, wSign, wMain, 
					wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,	
					0 AS wCapitalCurr_Comm, 0 AS wCapitalCurr_RealWinLoss_Org, 
					wCapitalCurr_RealWinLoss_Org - wAllCompCapitalCurr_RealWinLoss AS wCapitalCurr_RealWinLoss, 
					wRolling, wWinLoss, 
					wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, (1-@s2499Ratio) AS wProfitRatio
			FROM @sOperateCapitalCurrTable
			WHERE wType = 'TEMP_COMP_ALL' AND (SELECT COUNT(*) FROM @sOperateCapitalCurrTable WHERE wType='TEMP_COMP' AND wProfitRatio=@s2499Ratio) > 0
		)
-- SELECT * FROM TmpOperateCapitalCurr_Profit;return;
		,TmpOperateWinLoss AS (
			SELECT wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, 
					wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org, wCapitalCurr_RealWinLoss, 
					wCustCurrCode, wCustFxRate, wCustFxRateDiv,
					ROUND(wCapitalCurr_Comm * 
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
								wCapitalFxRateDivRatio
								,0) AS wCustCurr_Comm,
					ROUND(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)) *
								wCapitalFxRateDivRatio
								,0) AS wCustCurr_RealWinLoss,
					ROUND(wCapitalCurr_Comm *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
								wCapitalFxRateDivRatio * wCustFxRateDivRatio
								,0) AS wHKD_Comm,
					ROUND(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (@sGameSiteTax /100))) *
								dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
								dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) *
								wCapitalFxRateDivRatio * wCustFxRateDivRatio
								,0) AS wHKD_RealWinLoss,
					wProfitRatio
			FROM TmpOperateCapitalCurr_Profit
		)
-- SELECT * FROM TmpOperateWinLoss;return;	
        --插入eOperateTranSettle表的wCommRate(佣金率) 和 wRatio（佔成），因為每場的佔成和佣金率可以不同，所以這個佣金率和佔成其實是沒有意義的現在		
		,TmpOperateWinLoss_Sum AS (
			SELECT wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, SUM(wCommRate)/COUNT(wCommRate) AS wCommRate, SUM(wRatio)/COUNT(wRatio) AS wRatio, wSign, wMain, 
					wCapitalCurrCode, ROUND(SUM(wCapitalCurr_Comm),0) AS wCapitalCurr_Comm, 
					ROUND(SUM(wCapitalCurr_RealWinLoss_Org),0) AS wCapitalCurr_RealWinLoss_Org,
					ROUND(SUM(wCapitalCurr_RealWinLoss),0) AS wCapitalCurr_RealWinLoss,
					wCustCurrCode, ROUND(SUM(wCustCurr_Comm),0) AS wCustCurr_Comm, ROUND(SUM(wCustCurr_RealWinLoss),0) AS wCustCurr_RealWinLoss,
					ROUND(SUM(wHKD_Comm),0) AS wHKD_Comm, ROUND(SUM(wHKD_RealWinLoss),0) AS wHKD_RealWinLoss, wProfitRatio
			FROM TmpOperateWinLoss
			GROUP BY wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wSign, wMain, wCapitalCurrCode, wCustCurrCode, wProfitRatio		
			--合并不同局的wRatio
			--GROUP BY wSeqNo, wOperateTranRID, wType, wAgentCodeIn, wOperateCompRID, wCommRate, wRatio, wSign, wMain, wCapitalCurrCode, wCustCurrCode, wProfitRatio		
		)
--SELECT * FROM TmpOperateWinLoss_Sum;return;			
		INSERT INTO #sSettleTran (wOperateTranRID, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wCommRate, wRatio, wCapitalCurrCode, wCapitalCommission, 
									wCapitalRealWinLoss_Org, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD, 
									wProfitRatio, wMainComp, wType)
			SELECT wOperateTranRID, wOperateCompRID, NULL, wAgentCodeIn, wCommRate, wRatio, wCapitalCurrCode, wCapitalCurr_Comm, wCapitalCurr_RealWinLoss_Org,
					wCapitalCurr_RealWinLoss, wCustCurrCode, wCustCurr_Comm, wCustCurr_RealWinLoss, wHKD_Comm, wHKD_RealWinLoss, wProfitRatio, wMain, wType
				FROM TmpOperateWinLoss_Sum
				ORDER BY wSeqNo, wOperateTranRID, wOperateCompRID;
--SELECT * FROM #sSettleTran;return;		
		--- ROUND WinLose to Hundred Base (DEFAULT)
		--UPDATE s SET wRealWinLossHKD_Fin = ROUND(wRealWinLossHKD/100,0,0) * 100 FROM #sSettleTran s
		IF ISNULL(@sIsBPlayCutOff,'N')='N'
			UPDATE s SET wRealWinLossHKD_Fin = ROUND(wRealWinLossHKD/@sDefaultCutOffBase,0,0) * @sDefaultCutOffBase FROM #sSettleTran s
		ELSE
			UPDATE s SET wRealWinLossHKD_Fin = ROUND(wRealWinLossHKD/(CASE WHEN wType='TEMP_CUST' THEN @sBPlayCutOffBase ELSE @sDefaultCutOffBase END),0,0) * 
												(CASE WHEN wType='TEMP_CUST' THEN @sBPlayCutOffBase ELSE @sDefaultCutOffBase END) FROM #sSettleTran s

		--2017-03-13 加上用于報表的各種差額
		UPDATE std SET wCommissionDiffHKD = ROUND(std.wCommissionDiffHKD/@sDefaultCutOffBase,0,0) * @sDefaultCutOffBase,
						wRealWinLossDiffHKD = ROUND(std.wRealWinLossDiffHKD/@sDefaultCutOffBase,0,0) * @sDefaultCutOffBase
		FROM #sSettleTranDtl std

		--- Calculate the Commission Diff and RealWinLoss Diff
		DECLARE @sMainOperateCompRID BIGINT
		SELECT @sMainOperateCompRID = (SELECT wOperateCompRID FROM #sSettleTran WHERE wMainComp =1)
		IF (@sMainOperateCompRID is NULL) BEGIN
			SET @sMainOperateCompRID = (SELECT TOP 1 wOperateCompRID FROM eOperateTranComp WHERE wOperateTranRID = @pOperateRID)
		END
		---
		UPDATE s SET wCommissionDiffHKD = (SELECT ABS(SUM(wRealWinLossHKD_Fin)) FROM #sSettleTran WHERE wType In ('TEMP_CUST','TEMP_COMP_ALL')),
						wRealWinLossDiffHKD = (SELECT SUM(wRealWinLossHKD_Fin * (CASE WHEN wType IN ('TEMP_OVERSEA','TEMP_COMP','TEMP_COMP_OPERATE') THEN -1 ELSE 1 END)) 
												FROM #sSettleTran WHERE wType In ('TEMP_OVERSEA', 'TEMP_COMP', 'TEMP_COMP_OPERATE', 'TEMP_COMP_ALL')),
						wExchangeDiffHKD = 0
			FROM #sSettleTran s WHERE wOperateCompRID = @sMainOperateCompRID

		----------------------------------------------------
		DECLARE @sCustRealWinLossHKD NUMERIC(18,4), @sCompRealWinLossHKD NUMERIC(18,4), @sCommissionDiffHKD NUMERIC(18,4)
		DECLARE @sRealWinLossDiffHKD NUMERIC(18,4), @sExchangeDiffHKD NUMERIC(18,4)
		SELECT @sCommissionDiffHKD = wCommissionDiffHKD, @sRealWinLossDiffHKD = wRealWinLossDiffHKD, @sExchangeDiffHKD = wExchangeDiffHKD
			FROM #sSettleTran WHERE wMainComp = 1
		SELECT @sCustRealWinLossHKD = wRealWinLossHKD_Fin FROM #sSettleTran WHERE wType = 'TEMP_CUST'
		SELECT @sCompRealWinLossHKD = wRealWinLossHKD_Fin FROM #sSettleTran WHERE wType = 'TEMP_COMP_ALL'
		----------------------------------------------------
		--- INSERT Transaction
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRANSACTION
		END				
			------------------------
			--- delete Old Settle Record
			--DELETE FROM eOperateTranSettle WHERE wOperateTranRID = @pOperateRID	AND wType LIKE 'TEMP_%'
			--- Add Settle Record to Table eOperateTranSettle
			DECLARE @sSettleCurrCode AS VARCHAR(3)

			SELECT TOP 1 @sSettleCurrCode = ISNULL(wSettleCurrCode,'HKD')  FROM eOperateTranDtl WHERE wOperateTranRID = @pOperateRID ORDER BY wSeqNo DESC

			INSERT INTO eOperateTranSettle
					(wOperateTranRID, wCompNo, wCurDateTime, wDate, wShift, wOperateCompRID, wOperateCompDtlRID, wAgentCodeIn, wShare, wCommRate, 
						wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss_Org, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
						wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD, wProfitRatio,
						wSettleDateTime, wType, wUpdBy, wUpdDt,wSettleCurrCode,wSettleCommission,wSettleCommissionDiff,wSettleExchangeDiff,
						wSettleRealWinLoss,wSettleRealWinLossDiff)
				SELECT wOperateTranRID, @pCompNo, @sSettleDateTime, @sSettleDate, @sSettleShift,
						(CASE 
						WHEN wType='TEMP_OVERSEA' THEN 99999 
						WHEN wType='TEMP_COMP_OPERATE' THEN 99998 
						ELSE wOperateCompRID END) AS wOperateCompRID, 						 
						wOperateCompDtlRID, wAgentCodeIn, 0 AS wShare, wCommRate, 
						wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalRealWinLoss_Org, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, 
						wCustRealWinLoss, wCommissionHKD, wRealWinLossHKD_Fin, wRealWinLossDiffHKD, wCommissionDiffHKD, wExchangeDiffHKD, wProfitRatio,
						@sSettleDateTime, wType, @sUpdBy, @sCurrentDt,@sSettleCurrCode, wCommissionHKD ,
						wCommissionDiffHKD ,wExchangeDiffHKD ,wRealWinLossHKD , wRealWinLossDiffHKD 
				FROM #sSettleTran

			DECLARE @sXMLStr XML
			SELECT @sXMLStr = (
				SELECT 0 AS wOperateTranSettleRID, @pOperateRID AS wOperateTranRID, wOperateTranDtlRID AS wOperateTranDtlRID, 
				@sCurrentDt AS wCurDateTime, wSectionNo, 99999 AS wOperateCompRID, 2.2 AS wCommRate, 
				@sMutiplyPercentage AS wRatio, @sMutiplyPercentage AS wMutiplyPercentage, wRolling, wWinLoss, 
				0 AS wCapital, 0 AS wCapitalTemp, 0 AS wCapitalTempSMS, '' AS wCapitalTempSMSStr, wCapitalCommission AS wCapitalCommission,
				wCommissionHKD, wRealWinLossHKD, @sUpdBy AS wUpdBy, @sCurrentDt AS wUpdDt, @sCurrentDt AS wSettleDateTime, wCommissionDiffHKD, wRealWinLossDiffHKD
				FROM #sSettleTranDtl
				WHERE wType = 'TEMP_OVERSEA'		
				FOR XML RAW('Record'),ROOT('DataSet'));

			--PRINT(@sXMLStr)
			EXEC [spa].[SetOperateTranSettleDtl] @sXMLStr,'I',@pCompNo, NULL,@pRtnCode OUTPUT, @pErrMessage OUTPUT;

			UPDATE otsd
			SET  otsd.wOperateTranSettleRID = ots.RowID, otsd.wCapitalCommission = ISNULL(std.wCapitalCommission,0), 
				 otsd.wCommissionHKD = ISNULL(std.wCommissionHKD,0), otsd.wRealWinLossHKD = ISNULL(std.wRealWinLossHKD,0),
				 otsd.wSettleDateTime = @sCurrentDt, otsd.wCommissionDiffHKD = ISNULL(std.wCommissionDiffHKD,0),
				 otsd.wRealWinLossDiffHKD = ISNULL(std.wRealWinLossDiffHKD,0),otsd.wExchangeDiffHKD = ISNULL(std.wExchangeDiffHKD,0)
            FROM eOperateTranSettleDtl otsd
			LEFT JOIN #sSettleTranDtl std ON otsd.wOperateTranDtlRID = std.wOperateTranDtlRID AND otsd.wSectionNo = std.wSectionNo AND otsd.wOperateCompRID = std.wOperateCompRID
			LEFT JOIN eOperateTranSettle ots ON ots.wType IN ('TEMP_COMP','TEMP_OVERSEA') AND ots.wOperateTranRID = otsd.wOperateTranRID  AND ots.wOperateCompRID = otsd.wOperateCompRID
			WHERE otsd.wOperateTranRID = @pOperateRID
             
			--/*
			--- 營運單 [use credit & 現金〕
			--- 營運單暫存 [負數, if customer need return but not know which 單,need to add 暫存 AND account will settle at morning〕
			--- 凍結單 [hold 存卡]
			DECLARE @sIOUAdjustAmt NUMERIC(16, 4)
			DECLARE @sHoldAjustAmt NUMERIC(16, 4)
			--DECLARE @sMarkerDays INT
			SET @sIOUAdjustAmt = @sCustRealWinLossHKD * -1  -- IF @@sOperateIOUAdjustAmt less than zero, mean 客人未取 otherwise 客人借貸
			SET @sHoldAjustAmt = (CASE WHEN @sCustRealWinLossHKD > 0 THEN 0 ELSE @sCustRealWinLossHKD * -1 END) -- if @@sOperateHoldAjustAmt =0, mean 客人win otherwise 客人lose

		IF @sBeginTranCount = 0 AND @@trancount > 0  BEGIN
			COMMIT
		END
		--- Write Log
			SET @sContentNew = 'pOperateRID:' + fns.ToString(@pOperateRID) + ','  + 
								--'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
								--'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
								--'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								--'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  +								    
								'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								'sShift:' + fns.ToString(@sSettleShift)  + ','  + 
								'sCustRealWinLossHKD:' + fns.ToString(@sCustRealWinLossHKD)  + ','  + 
								'sCompRealWinLossHKD:' + fns.ToString(@sCompRealWinLossHKD)  + ','  + 
								'sCommissionDiffHKD:' + fns.ToString(@sCommissionDiffHKD)  + ','  + 
								'sRealWinLossDiffHKD:' + fns.ToString(@sRealWinLossDiffHKD)  + ','  + 
								'sExchangeDiffHKD:' + fns.ToString(@sExchangeDiffHKD) + ','  + 
								'sIOUAdjustAmt:' + fns.ToString(@sIOUAdjustAmt) + ','  + 
								'sHoldAjustAmt:' + fns.ToString(@sHoldAjustAmt) + ',' +
								'pIsBPlayCutOff:' +fns.ToString(@sIsBPlayCutOff)
        	EXEC spa.writeTableLog 10, N'1000000001', N'', @pOperateRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
			--ROLLBACK
		--END
		/************************************************/
		/* RESULT */
		 --SELECT * FROM #sSettleTran

		--SELECT DISTINCT od.RowID,od.wAgentCodeIn
		--FROM #sSettleTran s
		--INNER JOIN eOperateTran ot ON ot.RowID = s.wOperateTranRID
		--INNER JOIN eOperateTranDtl od ON ot.RowID = od.wOperateTranRID AND ot.wLastSeqNo = od.wSeqNo

		----------------------------------------------------
		SET @pRtnCode = 0
		SET @pErrMessage = 'OK'
		RETURN 0        
	END TRY

	BEGIN CATCH
		IF @sBeginTranCount = 0 AND @@trancount <> 0 ROLLBACK TRAN	
		PRINT('--- error')	
		SET @pRtnCode = -1
		SET @pErrMessage = ERROR_MESSAGE();

		--- Write Error Log
		DECLARE @vLogInfo NVARCHAR(max), @vErrRowNo BIGINT
		SET @vLogInfo = '<OperateRID:' + fns.ToString(@pOperateRID) + '>' 
						--'<IsSettle:' + fns.ToString(@pIsSettle) +'>' +
						--'<IsReGen:' + fns.ToString(@pIsReGen) +'>' +
						--'<IsDelete:' + fns.ToString(@pIsDelete) +'>'
		EXEC spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode OUTPUT, @pErrMessage OUTPUT
		
		RETURN -1
	END CATCH

	IF OBJECT_ID('tempdb..#sSettleTran') IS NOT NULL
		DROP TABLE #sSettleTran
	IF OBJECT_ID('tempdb..#sSettleTranDtl') IS NOT NULL
		DROP TABLE #sSettleTranDtl
		
END
GO
