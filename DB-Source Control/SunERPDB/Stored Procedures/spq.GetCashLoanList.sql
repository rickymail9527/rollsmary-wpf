SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanList]
(
	/*
		現金借貸List
		exec [spq].[GetCashLoanList]
		@pFilterJson = N'
		{
			"AgentCodeIn": "",
			"Dept": "",
			"RecStatus": "",
			"RefNo": "",
			"AmtFm": 0,
			"AmtTo": 0,
			"OutstandingFm": 0,
			"OutstandingTo": 0,
			"LastContactDateFm": null,
			"LastContactDateTo": null,
			"DueDateFm": null,
			"DueDateTo": null,
			"LastReturnDateFm": null,
			"LastReturnDateTo": null
		}',
		@pAgentJson = N'[{"AgentCodeIn":"1000010099"},{"AgentCodeIn":"1000010106"},{"AgentCodeIn":"1000010180"},{"AgentCodeIn":"1000010317"},{"AgentCodeIn":"1000031235"},{"AgentCodeIn":"2100031812"},{"AgentCodeIn":"2800020003"}]',
		@pRefNoJson = N'[{"RefNo":"97798"},{"RefNo":"a06331"},{"RefNo":"A33164"}]',
		@pIsShowPhoto = 'N'
	*/
	@pFilterJson					NVARCHAR(MAX)	= '',					-- 普通Filter Json
	@pAgentJson						NVARCHAR(MAX)	= '',					-- 資產相關Agent
	@pRefNoJson						NVARCHAR(MAX)	= '',					-- 資產相關IOU單
	@pIsShowPhoto					VARCHAR(1)		= 'N'					
)
AS
BEGIN 
	SET NOCOUNT ON;

	/*
		DECLARE @RtnResult TABLE  (
			AgentCodeIn				VARCHAR(14),
			AgentCodeDisplay		NVARCHAR(30),
			AgentName				NVARCHAR(100),
			Dept					VARCHAR(20),
			Recstatus				VARCHAR(15),
			CreditStage				NVARCHAR(100),
			FollowStatus			CHAR(1),
			SignStatus				CHAR(1),
			LastContactDate			DATE,
			LoanDate				DATE,
			RefNo					VARCHAR(15),
			CurrCode				VARCHAR(3),
			Amount					NUMERIC(18,4),
			Outstanding				NUMERIC(18,4),
			FreezeAmt				NUMERIC(18,4),
			PenaltyRate				NUMERIC(18,4),
			DueDate					DATE,
			LastSettleDate			DATE,
			PenaltyDueDate			DATE,
			LastPenaltySettleDate	DATE,
			PenaltyOutStanding		NUMERIC(18,4),
			CurrMthPenalty			NUMERIC(18,4),
			TotSettlePenaltyAmt		NUMERIC(18,4),
			Response				NVARCHAR(2000),
			RefRowID				BIGINT,
			Photo					VARBINARY(MAX)
		)
	*/

	CREATE TABLE #sTmpIOUList (
		AgentCodeIn			VARCHAR(14),
		RefRowID			BIGINT,
        RefNo				VARCHAR(15),
		LoanDate			DATE,
        CurrCode			VARCHAR(3),
        Amount				NUMERIC(18,4),
		TotSetAmt			NUMERIC(18,4),
		Outstanding			NUMERIC(18,4),
		FreezeAmt			NUMERIC(18,4),
		AmountHKD			NUMERIC(18,4),
		TotSetAmtHKD		NUMERIC(18,4),
		OutstandingHKD		NUMERIC(18,4),
		FreezeAmtHKD		NUMERIC(18,4),
        PenaltyRate			NUMERIC(18,4),
        LastSettleDate		DATE,
		CheckOutDateTime	DATETIME2(7),
		PeriodCodeIn		VARCHAR(14),
		CreditDay			INT
	)

	CREATE TABLE #sTmpRtnList (
		AgentCodeIn			VARCHAR(14),
		RefRowID			BIGINT,
        RefNo				VARCHAR(15),
		LoanDate			DATE,
        CurrCode			VARCHAR(3),
        Amount				NUMERIC(18,4),
		TotSetAmt			NUMERIC(18,4),
		Outstanding			NUMERIC(18,4),
		FreezeAmt			NUMERIC(18,4),
		AmountHKD			NUMERIC(18,4),
		TotSetAmtHKD		NUMERIC(18,4),
		OutstandingHKD		NUMERIC(18,4),
		FreezeAmtHKD		NUMERIC(18,4),
        PenaltyRate			NUMERIC(18,4),
        LastSettleDate		DATE,
		LastContactDate		DATE,
		NextFollowDate		DATE,
		DueDate				DATE,
		SignStatus			CHAR(1),
		Response			NVARCHAR(2000),
		SolutionStatus		VARCHAR(15),
		SolutionExpDate		DATE,
		Postpone			INT,
		CheckOutDateTime	DATETIME2(7),		
		CreditDay			INT
	)

	CREATE TABLE #sRtnTable (
		AgentCodeIn				VARCHAR(14),
		AgentCodeDisplay		NVARCHAR(30),
		AgentName				NVARCHAR(100),
		Dept					VARCHAR(20),
		Recstatus				VARCHAR(15),
		CreditStage				NVARCHAR(100),
		FollowStatus			CHAR(1),
		SignStatus				CHAR(1),
		LastContactDate			DATE,
		LoanDate				DATE,
        RefNo					VARCHAR(15),
        CurrCode				VARCHAR(3),
        Amount					NUMERIC(18,4),
		AmountHKD				NUMERIC(18,4),
		Outstanding				NUMERIC(18,4),
		FreezeAmt				NUMERIC(18,4),
		OutstandingHKD			NUMERIC(18,4),
		FreezeAmtHKD			NUMERIC(18,4),
		PenaltyRate				NUMERIC(18,4),
		DueDate					DATE,
		LastSettleDate			DATE,
		PenaltyDueDate			DATE,
		LastPenaltySettleDate	DATE,
		PenaltyOutStanding		NUMERIC(18,4),
		CurrMthPenalty			NUMERIC(18,4),
		TotSettlePenaltyAmt		NUMERIC(18,4),
		Response				NVARCHAR(2000),
		AgentCodeIn_Photo		VARCHAR(14),
		SeqNo					INT,
		RefRowID				BIGINT
	)

	CREATE TABLE #sPenaltyList (
		RefNo					VARCHAR(15),
		PenaltyOutStanding		NUMERIC(18,4),		
		LastPenaltySettleDate	DATE,
		TotSettlePenaltyAmt		NUMERIC(18,4),
		PenaltyPeriodDiff		DATETIME2(7)
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)

	CREATE TABLE #sAgentPhotoList (
		AgentCodeIn_Photo		VARCHAR(14),
		FileData				VARBINARY(MAX)
	)

	CREATE TABLE #sAssetAgentList (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sAssetIOUList (
		RefNo			VARCHAR(15)
	)

	CREATE TABLE #sCreditStageList (
		RefNo			VARCHAR(15),
		CreditStage		NVARCHAR(100)
	)

	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter
		@sAgentJson						NVARCHAR(MAX)	= ISNULL(@pAgentJson, ''),		-- 要拎走既Agent
		@sRefNoJson						NVARCHAR(MAX)	= ISNULL(@pRefNoJson, ''),		-- 要拎走既IOU
		@sIsShowPhoto					VARCHAR(1)		= ISNULL(@pIsShowPhoto, 'N'),
		@sCurrDate						DATE			= dbo.fnUTC8Now(),

		-- Filter
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼
		@sDept							VARCHAR(20) = '',		-- 部門
		@sRecStatus						VARCHAR(15) = '',		-- 狀態
		@sRefNo							VARCHAR(15) = '',		-- 單號
		@sAmtFm							NUMERIC(18,4) = 0,		-- 借貸金額Fm
		@sAmtTo							NUMERIC(18,4) = 0,		-- 借貸金額To
		@sOutstandingFm					NUMERIC(18,4) = 0,		-- 尚欠金額Fm
		@sOutstandingTo					NUMERIC(18,4) = 0,		-- 尚欠金額Fm
		@sLastContactDateFm				DATE = NULL,			-- 最後聯絡日期Fm
		@sLastContactDateTo				DATE = NULL,			-- 最後聯絡日期To
		@sDueDateFm						DATE = NULL,			-- 到期日期Fm
		@sDueDateTo						DATE = NULL,			-- 到期日期To
		@sLastReturnDateFm				DATE = NULL,			-- 最後回款日期Fm
		@sLastReturnDateTo				DATE = NULL				-- 最後回款日期To


	IF (@sFilterJson <> '') BEGIN
		SELECT 
			-- ***基本
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''), --
			@sDept = ISNULL(Dept, ''), --
			@sRecStatus = ISNULL(RecStatus, ''),
			@sRefNo = ISNULL(RefNo, ''),
			@sAmtFm = ISNULL(AmtFm, 0),
			@sAmtTo = ISNULL(AmtTo, 0),
			@sOutstandingFm = ISNULL(OutstandingFm, 0),
			@sOutstandingTo = ISNULL(OutstandingTo, 0),
			@sLastContactDateFm = LastContactDateFm,
			@sLastContactDateTo = LastContactDateTo,
			@sDueDateFm = DueDateFm,
			@sDueDateTo = DueDateTo,
			@sLastReturnDateFm = LastReturnDateFm,
			@sLastReturnDateTo = LastReturnDateTo
		FROM OPENJSON(@sFilterJson) 
		WITH (			 	  
			-- ***基本
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
			Dept					VARCHAR(20)		'$.Dept', 	
			RecStatus				VARCHAR(15)		'$.RecStatus', 	
			RefNo					VARCHAR(15)		'$.RefNo',
			AmtFm					NUMERIC(18,4)	'$.AmtFm', 
			AmtTo					NUMERIC(18,4)	'$.AmtTo', 
			OutstandingFm			NUMERIC(18,4)	'$.OutstandingFm', 
			OutstandingTo			NUMERIC(18,4)	'$.OutstandingTo', 
			LastContactDateFm		DATE			'$.LastContactDateFm', 
			LastContactDateTo		DATE			'$.LastContactDateTo', 
			DueDateFm				DATE			'$.DueDateFm', 
			DueDateTo				DATE			'$.DueDateTo', 
			LastReturnDateFm		DATE			'$.LastReturnDateFm', 
			LastReturnDateTo		DATE			'$.LastReturnDateTo'
		);
	END

	IF (@sAgentJson <> '') BEGIN
		INSERT INTO #sAssetAgentList
		(
		    AgentCodeIn
		)
		SELECT 
			AgentCodeIn
		FROM OPENJSON(@sAgentJson) 
		WITH (
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn'
		);
	END

	IF (@sRefNoJson <> '') BEGIN
		INSERT INTO #sAssetIOUList
		(
		    RefNo
		)
		SELECT 
			RefNo
		FROM OPENJSON(@sRefNoJson) 
		WITH (
			RefNo				VARCHAR(15)		'$.RefNo'
		);
	END

	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', @sCurrDate)

	-- Get 資產相關Agent個人借貸單
	INSERT INTO #sAssetIOUList
	(
		RefNo
	)
	SELECT 
		eit.wRefNo
	FROM #sAssetAgentList saal
	INNER JOIN RollsMary.dbo.eIOUTran eit
		ON eit.wAgentCodeIn = saal.AgentCodeIn
	LEFT JOIN #sAssetIOUList sail
		ON eit.wRefNo = sail.RefNo
	WHERE 
		eit.wIOUType = 'CH'
		AND RIGHT(eit.wTranType, 1) = 'O'
		AND sail.RefNo IS NULL

	;WITH cteTmpIOUList AS (
		SELECT
			eit.wAgentCodeIn AS AgentCodeIn,
			eit.RowID AS RefRowID,
			eit.wRefNo AS RefNo,
			eit.wDate AS LoanDate,
			eit.wCurrCode AS CurrCode,
			eit.wAmount AS Amount,
			eit.wTotSetAmt AS TotSetAmt,
			(eit.wAmount - eit.wTotSetAmt - ISNULL(mai.wFreezeAmt, 0)) AS Outstanding,
			ISNULL(mai.wFreezeAmt, 0) AS FreezeAmt,
			eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD,
			eit.wTotSetAmt * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS TotSetAmtHKD,
			(eit.wAmount - eit.wTotSetAmt) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) - ISNULL(mai.wFreezeAmtHKD, 0) AS OutstandingHKD,
			ISNULL(mai.wFreezeAmtHKD, 0) AS FreezeAmtHKD,
			eit.wPenaltyRate AS PenaltyRate,        
			eit.wLastSettleDate AS LastSettleDate,
			ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) AS CheckOutDateTime,
			eit.wPeriodCodeIn AS PeriodCodeIn,
			eit.wCreditDay AS CreditDay
		FROM RollsMary.dbo.eIOUTran eit WITH (NOLOCK)
		LEFT JOIN RollsMary.dbo.mAgentIOU mai
			ON mai.wRefNo = eit.wRefNo
		LEFT JOIN #sCurrRate_IOU scr 
			ON eit.wCurrCode = scr.CurrCode
		LEFT JOIN dbo.CashLoanExcludeLst clel
			ON eit.wRefNo = clel.RefNo
			AND clel.RecStatus = 'A'
		WHERE 
			eit.wIOUType = 'CH'
			AND RIGHT(eit.wTranType, 1) = 'O'
			AND clel.RowID IS NULL
			AND (@sAgentCodeIn = '' OR eit.wAgentCodeIn = @sAgentCodeIn)
			AND (@sRefNo = '' OR eit.wRefNo = @sRefNo)
			AND 
				((@sLastReturnDateFm IS NULL AND @sLastReturnDateTo IS NULL)
				OR eit.wLastSettleDate BETWEEN @sLastReturnDateFm AND @sLastReturnDateTo)
	)
	INSERT INTO #sTmpIOUList
	(
	    AgentCodeIn,
	    RefRowID,
	    RefNo,
	    LoanDate,
	    CurrCode,
	    Amount,
	    TotSetAmt,
	    Outstanding,
	    FreezeAmt,
	    AmountHKD,
	    TotSetAmtHKD,
	    OutstandingHKD,
	    FreezeAmtHKD,
	    PenaltyRate,
	    LastSettleDate,
	    CheckOutDateTime,
	    PeriodCodeIn,
		CreditDay
	)
	SELECT 
		eit.AgentCodeIn,
		eit.RefRowID,
        eit.RefNo,
		eit.LoanDate,
        eit.CurrCode,
        eit.Amount,
        eit.TotSetAmt,
        eit.Outstanding,
		eit.FreezeAmt,
        eit.AmountHKD,
        eit.TotSetAmtHKD,
        eit.OutstandingHKD,
		eit.FreezeAmtHKD,
        eit.PenaltyRate,
        eit.LastSettleDate,
		eit.CheckOutDateTime,
		eit.PeriodCodeIn,
		eit.CreditDay
	FROM cteTmpIOUList eit
	WHERE 
		((@sAmtFm = 0 AND @sAmtTo = 0) 
			OR eit.AmountHKD BETWEEN @sAmtFm AND @sAmtTo)
		AND 
			((@sOutstandingFm = 0 AND @sOutstandingTo = 0) 
			OR OutstandingHKD BETWEEN @sOutstandingFm AND @sOutstandingTo)


	;WITH cteTmpPenaltyList AS (
		SELECT 
			eip.RowID,
			eip.wRefNo,
			eip.wCurPenalty,
			DATEADD(MONTH, DATEDIFF(MONTH, CAST(SUBSTRING(stil.PeriodCodeIn,4,6) +'01' AS DATE),CAST(SUBSTRING(eip.wPeriodCodeIn,4,6) + '01' AS DATE)), stil.CheckOutDateTime) AS wPenaltyPeriodDiff
		FROM RollsMary.dbo.eIOUPenalty eip WITH (NOLOCK)
		INNER JOIN #sTmpIOUList stil
			ON eip.wRefNo = stil.RefNo
		WHERE 
			eip.wActionType = '' 
			AND eip.wStatus = 'O'
			AND eip.wDisable_Current != 1 
			AND eip.wDisable_Permanent != 1			
	),
	ctePenaltyRtnList AS (
		SELECT 
			eips.wPenaltyRID,
			SUM(eips.wAmount) AS wTotSettleAmt,
			MAX(eip.wDate) AS wLastSettleDate
		FROM RollsMary.dbo.eIOUPenaltySettle eips WITH (NOLOCK)
		INNER JOIN cteTmpPenaltyList ctpl
			ON ctpl.RowID = eips.wPenaltyRID
		INNER JOIN RollsMary.dbo.eIOUPenalty eip WITH (NOLOCK)
			ON eips.wSettleRID = eip.RowID
		GROUP BY
			eips.wPenaltyRID
	)
	INSERT INTO #sPenaltyList
	(
	    RefNo,
	    PenaltyOutStanding,
	    LastPenaltySettleDate,
	    TotSettlePenaltyAmt,
		PenaltyPeriodDiff
	)
	SELECT 		
        ctpl.wRefNo AS RefNo,
        SUM(ctpl.wCurPenalty - ISNULL(cprl.wTotSettleAmt, 0)) AS PenaltyOutStanding,
        MAX(cprl.wLastSettleDate) AS LastPenaltySettleDate,
        SUM(ISNULL(cprl.wTotSettleAmt, 0)) AS TotSettlePenaltyAmt,
		MIN(ctpl.wPenaltyPeriodDiff) AS PenaltyPeriodDiff
	FROM cteTmpPenaltyList ctpl
	LEFT JOIN ctePenaltyRtnList cprl
		ON ctpl.RowID = cprl.wPenaltyRID
	GROUP BY
		ctpl.wRefNo

		
	-- Get相關Data	
	INSERT INTO #sTmpRtnList
	(
	    AgentCodeIn,
	    RefRowID,
	    RefNo,
	    LoanDate,
	    CurrCode,
	    Amount,
	    TotSetAmt,
	    Outstanding,
	    FreezeAmt,
	    AmountHKD,
	    TotSetAmtHKD,
	    OutstandingHKD,
	    FreezeAmtHKD,
	    PenaltyRate,
	    LastSettleDate,
	    LastContactDate,
	    NextFollowDate,
	    DueDate,
	    SignStatus,
	    Response,
	    SolutionStatus,
	    SolutionExpDate,
	    Postpone,
		CheckOutDateTime,
		CreditDay
	)
	SELECT 
		stil.AgentCodeIn,
		stil.RefRowID,
        stil.RefNo,
		stil.LoanDate,
        stil.CurrCode,
        stil.Amount,
        stil.TotSetAmt,
        stil.Outstanding,
		stil.FreezeAmt,
        stil.AmountHKD,
        stil.TotSetAmtHKD,
        stil.OutstandingHKD,
		stil.FreezeAmtHKD,
        stil.PenaltyRate,
        stil.LastSettleDate,
		clc.ContactDate AS LastContactDate,
		clc.NextFollowDate,
		clcc.DueDate,
		clcc.SignStatus,
		clcd.RecRemark AS Response,
		cls.SolutionStatus,
		cls.SolutionExpDate,
		cls.Postpone,
		stil.CheckOutDateTime,
		stil.CreditDay
	FROM #sTmpIOUList stil
	LEFT JOIN dbo.CashLoanControl clcc
		ON clcc.RefNo = stil.RefNo
		AND clcc.RecStatus = 'A'
	LEFT JOIN dbo.CashLoanContact clc
		ON clc.RefNo = stil.RefNo
		AND clc.RecStatus = 'A'
	LEFT JOIN dbo.CashLoanContactDtl clcd
		ON clcd.ContactRID = clc.RowID
		AND clcd.RecType = 'RESPONSE'
	LEFT JOIN dbo.CashLoanSolution cls
		ON cls.RefNo = stil.RefNo
		AND cls.RecStatus = 'A'

	-- Get 信貸系統狀態分類
	;WITH cteTmpStageSnapshot AS (
		SELECT 
			DISTINCT
			strl.RefNo,
			css.StageCode
		FROM dbo.CreditStageSnapshot css
		INNER JOIN #sTmpRtnList strl
			ON strl.AgentCodeIn = css.AgentCodeIn
			AND css.RefNo = ''
		WHERE 
			css.RecType = 'CASHLOAN'
			AND css.RecDate = @sCurrDate

		UNION ALL

		SELECT 
			strl.RefNo,
			css.StageCode
		FROM dbo.CreditStageSnapshot css
		INNER JOIN #sTmpRtnList strl
			ON strl.AgentCodeIn = css.AgentCodeIn
			AND strl.RefNo = css.RefNo
		WHERE 
			css.RecType = 'CASHLOAN'
			AND css.RecDate = @sCurrDate
	)
	INSERT INTO #sCreditStageList
	(
	    RefNo,
	    CreditStage
	)
	SELECT 
		cts.RefNo,
        STRING_AGG(lui.Title, ' ,') WITHIN GROUP (ORDER BY lui.SeqNo) AS CreditStage
	FROM cteTmpStageSnapshot cts
	INNER JOIN dbo.LookUpItem lui
		ON cts.StageCode = lui.RecCode
		AND lui.RecType = 'CREDIT_STAGE'
	GROUP BY cts.RefNo


	;WITH cteAgentBoss AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY stil.AgentCodeIn ORDER BY ab.wCreateDate )AS RowNum,
			stil.AgentCodeIn AS AgentCodeIn,
			ab.wAgentCodeIn AS AgentCodeIn_Boss
		FROM #sTmpIOUList stil
		INNER JOIN RollsMary.dbo.mAgent ab
			ON stil.AgentCodeIn = ab.wUpLvlAgentCodeIn 
			AND ab.wAuthIdentity = 'BOSS'
			AND ab.wStatus = 'A'	
	),
	cteTmpResult AS (
		SELECT 
			strl.AgentCodeIn,
			ma.wAgentCode_Display AS AgentCodeDisplay,
			ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE ' (' + ISNULL(ma.wNickName, '') + ')' END AS AgentName,
			CASE WHEN sail.RefNo IS NULL THEN 'CREDIT' ELSE 'CASHLOAN' END AS Dept,
			CASE WHEN strl.SolutionStatus IS NULL THEN 'NOSOLUTION' ELSE
				CASE WHEN strl.SolutionStatus = 'FOLLOWUP' AND ISNULL(strl.Postpone, 0) > 0 THEN 
					'DELAY'
				ELSE
					strl.SolutionStatus
				END
			END AS Recstatus,
			ISNULL(scsl.CreditStage, '') AS CreditStage,
			CASE WHEN NextFollowDate IS NULL THEN 'N' ELSE
				CASE WHEN ISNULL(NextFollowDate, @sCurrDate) <= @sCurrDate THEN 
					'W' 
				ELSE 
					'T' 
				END
			END AS FollowStatus,
			ISNULL(strl.SignStatus, '') AS SignStatus,
			strl.LastContactDate,
			strl.RefRowID,
			strl.LoanDate,
			strl.RefNo,
			strl.CurrCode,
			strl.Amount,
			strl.AmountHKD,
			strl.Outstanding,
			strl.FreezeAmt,
			strl.OutstandingHKD,
			strl.FreezeAmtHKD,
			strl.PenaltyRate,
			strl.DueDate,
			strl.LastSettleDate,
			DATEADD(MONTH, 1, DATEADD(DAY, strl.CreditDay, ISNULL(spl.PenaltyPeriodDiff, strl.CheckOutDateTime))) AS PenaltyDueDate,
			spl.LastPenaltySettleDate,
			ISNULL(spl.PenaltyOutStanding, 0) AS PenaltyOutStanding,
			0 AS CurrMthPenalty,
			ISNULL(spl.TotSettlePenaltyAmt, 0) AS TotSettlePenaltyAmt,
			ISNULL(strl.Response, '') AS Response,
			CASE WHEN aboss.AgentCodeIn_Boss IS NULL THEN strl.AgentCodeIn ELSE aboss.AgentCodeIn_Boss END AS AgentCodeIn_Photo,
			CASE WHEN NextFollowDate IS NULL THEN 99 ELSE
				CASE WHEN ISNULL(NextFollowDate, @sCurrDate) <= @sCurrDate THEN 
					1 
				ELSE 
					2 
				END
			END AS SeqNo
		FROM #sTmpRtnList strl
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = strl.AgentCodeIn
		LEFT JOIN #sPenaltyList spl
			ON spl.RefNo = strl.RefNo
		LEFT JOIN cteAgentBoss aboss 
			ON aboss.AgentCodeIn = strl.AgentCodeIn
			AND aboss.RowNum = 1
		LEFT JOIN #sAssetIOUList sail
			ON sail.RefNo = spl.RefNo
		LEFT JOIN #sCreditStageList scsl
			ON scsl.RefNo = strl.RefNo
	)
	INSERT INTO #sRtnTable
	(
	    AgentCodeIn,
	    AgentCodeDisplay,
	    AgentName,
	    Dept,
	    Recstatus,
	    CreditStage,
	    FollowStatus,
	    SignStatus,
	    LastContactDate,
	    LoanDate,
	    RefNo,
	    CurrCode,
	    Amount,
	    AmountHKD,
	    Outstanding,
	    FreezeAmt,
	    OutstandingHKD,
	    FreezeAmtHKD,
	    PenaltyRate,
	    DueDate,
	    LastSettleDate,
	    PenaltyDueDate,
	    LastPenaltySettleDate,
	    PenaltyOutStanding,
	    CurrMthPenalty,
	    TotSettlePenaltyAmt,
	    Response,
	    AgentCodeIn_Photo,
	    SeqNo,
	    RefRowID
	)
	SELECT 
		ctp.AgentCodeIn,
        ctp.AgentCodeDisplay,
        ctp.AgentName,
        ctp.Dept,
        ctp.Recstatus,
        ctp.CreditStage,
        ctp.FollowStatus,
        ctp.SignStatus,
        ctp.LastContactDate,
		ctp.LoanDate,
        ctp.RefNo,
        ctp.CurrCode,
        ctp.Amount,
        ctp.AmountHKD,
        ctp.Outstanding,
		ctp.FreezeAmt,
        ctp.OutstandingHKD,
		ctp.FreezeAmtHKD,
        ctp.PenaltyRate,
        ctp.DueDate,
        ctp.LastSettleDate,
        ctp.PenaltyDueDate,
        ctp.LastPenaltySettleDate,
        ctp.PenaltyOutStanding,
        ctp.CurrMthPenalty,
        ctp.TotSettlePenaltyAmt,
        ctp.Response,
        ctp.AgentCodeIn_Photo,
        ctp.SeqNo,
		ctp.RefRowID
	FROM cteTmpResult ctp
	WHERE
		(ctp.Outstanding > 0 OR ctp.FreezeAmt > 0 OR ctp.PenaltyOutStanding > 0)
		AND (@sDept = '' OR @sDept = ctp.Dept)
		AND (@sRecStatus = '' OR @sRecStatus = ctp.Recstatus)
		AND 
			((@sLastContactDateFm IS NULL AND @sLastContactDateTo IS NULL)
			OR ctp.LastContactDate BETWEEN @sLastContactDateFm AND @sLastContactDateTo)
		AND 
			((@sDueDateFm IS NULL AND @sDueDateTo IS NULL)
			OR ctp.DueDate BETWEEN @sDueDateFm AND @sDueDateTo)

	IF (@sIsShowPhoto = 'Y') BEGIN
		 ;WITH cteAgentPhoto AS (
			SELECT 
				ROW_NUMBER() OVER (PARTITION BY doc.wRefRID ORDER BY doc.wUpdDt DESC) AS RowNum,
				rtn.AgentCodeIn_Photo,
				doc.wFileData AS FileData
			FROM RollsMary_Doc.dbo.eDocument doc
			INNER JOIN #sRtnTable rtn 
				ON rtn.AgentCodeIn_Photo = doc.wRefRID
			WHERE
				doc.wCategory = 'AGENT'
				AND doc.wType = 'PHOTO'
				AND doc.wStatus = 'A'
				AND (doc.wSizeType = 'S' OR doc.wGuid is null OR doc.wGuid = '')
		 )
		 INSERT INTO #sAgentPhotoList
		 (
			 AgentCodeIn_Photo,
			 FileData
		 )
		 SELECT 		
			cap.AgentCodeIn_Photo,
			cap.FileData 
		 FROM cteAgentPhoto cap
		 WHERE cap.RowNum = 1
	 END 

	SELECT 
		srt.AgentCodeIn,
        srt.AgentCodeDisplay,
        srt.AgentName,
        srt.Dept,
        srt.Recstatus,
        srt.CreditStage,
        srt.FollowStatus,
        srt.SignStatus,
        srt.LastContactDate,
		srt.LoanDate,
        srt.RefNo,
        srt.CurrCode,
        srt.Amount,
        srt.Outstanding,
		srt.FreezeAmt,
        srt.PenaltyRate,
        srt.DueDate,
        srt.LastSettleDate,
        srt.PenaltyDueDate,
        srt.LastPenaltySettleDate,
        srt.PenaltyOutStanding,
        srt.CurrMthPenalty,
        srt.TotSettlePenaltyAmt,
        srt.Response,
		srt.RefRowID,
		sapl.FileData AS Photo
	FROM #sRtnTable srt
	LEFT JOIN #sAgentPhotoList sapl
		ON sapl.AgentCodeIn_Photo = srt.AgentCodeIn_Photo
	ORDER BY
		srt.SeqNo, srt.OutstandingHKD DESC

	IF OBJECT_ID('tempdb..#sTmpIOUList') IS NOT NULL
		DROP TABLE #sTmpIOUList	
	IF OBJECT_ID('tempdb..#sTmpRtnList') IS NOT NULL
		DROP TABLE #sTmpRtnList
	IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
		DROP TABLE #sRtnTable
	IF OBJECT_ID('tempdb..#sPenaltyList') IS NOT NULL
		DROP TABLE #sPenaltyList
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
	IF OBJECT_ID('tempdb..#sAgentPhotoList') IS NOT NULL
		DROP TABLE #sAgentPhotoList
	IF OBJECT_ID('tempdb..#sAssetAgentList') IS NOT NULL
		DROP TABLE #sAssetAgentList
	IF OBJECT_ID('tempdb..#sAssetIOUList') IS NOT NULL
		DROP TABLE #sAssetIOUList
	IF OBJECT_ID('tempdb..#sCreditStageList') IS NOT NULL
		DROP TABLE #sCreditStageList
END
GO
