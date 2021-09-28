SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCreditControlSolution]
/*
	Description:
	************
	版面 : @pPage = 'Contact' -- 通報(聯絡紀錄更新入面) 
				  = 'Solution' 

	Remarks: 
	********
	
	isEditSolution --> 'Y' 所有野都改得(自己CAL既唔計)
	isEditSolution --> 'N' -->只得方案內容同postpone改得
	OverdueAmt -->計方案定立時總借貸
	SolutionStatus判定	
	SolutionExpDate = EndDate + postpone
	call Set CreditControlSolutionRefIOU
	

	只得UPDATE --> 	
	isEditSolution --> 所有野都改得(自己CAL既唔計)
	isEditSolution --> 'N' -->只得方案內容同postpone改得
	SolutionStatus判定
	SolutionExpDate = EndDate + postpone
	
	OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pPage			VARCHAR(20), --SOLUTION/CONTACT
	@pMainCompNo	INT,
	@pIsReturnRID	CHAR(1),
	@pIsEditSolution CHAR(1), --可否更改方案內客咎postpone以外的DATA
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
	@pNewRowID		BIGINT OUTPUT,
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN



	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT,
	*/
	/*
	-- 1.0 checking
	-- 1.1 於方案成立前借的未還清MARKER
	-- 1.2 計方案定立時總借貸
	-- 1.3 方案達標情況判定

	*/
	 --SET NOCOUNT ON added to prevent extra result sets from
	 --interfering with SELECT statements.
	 --DECLARE 
	 --@pBaseJson NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
	 -- @pJson NVARCHAR(MAX) =  N'[{"RowID":95000000010000,"CompNo":10,"CageCodeIn":"1000000001","AgentCodeIn":"2500030538","StartDate":"2020-03-01T00:00:00Z","EndDate":"2020-04-26T00:00:00Z","Solution":"2018/9/15約見：今月先回500-600萬，老闆批6月佣扣息27.7072萬不退，8月佣扣息退返86.5025萬。然後8月佣扣86.5025萬連同截至9月底欠公司利息不收，10月起重新計息","Postpone":0,"SolutionExpDate":"2019-04-26","SolutionStatus":"SUCCESS","TargetRtnAmt":100000,"TargetPenaltyRtnAmt":20000,"OverdueAmt":0,"RealRtnAmt":0,"RealPenaltyRtnAmt":0, "ReturnType":"SINGLE","TotalRtnAmt":100000,"CurrPeriod": 1,"TotalPeriod": 1, "RecStatus":"A"},
	 --{"RowID":0,"CompNo":10,"CageCodeIn":"1000000001","AgentCodeIn":"2500030538","StartDate":"2020-03-02T00:00:00Z","EndDate":"2020-04-26T00:00:00Z","Solution":"2018/9/15約見：今月先回500-600萬，老闆批6月佣扣息27.7072萬不退，8月佣扣息退返86.5025萬。然後8月佣扣86.5025萬連同截至9月底欠公司利息不收，10月起重新計息","Postpone":0,"SolutionExpDate":"2019-04-26","SolutionStatus":"SUCCESS","TargetRtnAmt":100000,"TargetPenaltyRtnAmt":20000,"OverdueAmt":0,"RealRtnAmt":0,"RealPenaltyRtnAmt":0,"ReturnType":"SINGLE","TotalRtnAmt":100000,"CurrPeriod": 1,"TotalPeriod": 1, "RecStatus":"A"}]',       -- nvarchar(max),
	 --@pPage VARCHAR(20) = 'CONTACT', --SOLUTION/CONTACT
	 --@pMainCompNo	INT  = 80,
	 --@pIsReturnRID	CHAR(1) = 'Y',
	 --@pIsEditSolution CHAR(1) = 'Y',
	 --@pUpdBy		BIGINT = 1000000124,
	 --@pUpdDT			DATETIME2(7) = '2020-03-05 14:58:10 +00:00',
	 --@pNewRowID    BIGINT = 0,
  --   @pErrCode		INT = 0 ,
  --   @pErrMsg		NVARCHAR(200) 


	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount			INT = 0,
	@sNewSolutionRowID			BIGINT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken				VARCHAR(64) ,
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
	@sHasNewRowID				CHAR(1) = 'N',
	@sCount						INT = 0,
	@sToday						DATE = dbo.fnUTC8Now(),
	@sOrgReturnType				VARCHAR(15), -- added on 19/05/2020
	@sLatestSolutionRID			BIGINT, -- added on 19/05/2020
	@sRefIOUJson				NVARCHAR(MAX) = '',
	@sJson						NVARCHAR(MAX),
	@sIsUpdateStartDate			CHAR(1) = 'N' --startDate若被UPDATE, overDueAmt和CreditControlSolutionRefIOU 亦會不同


	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	-- added on 02/03/2020
	DECLARE @vDataSet_SetCreditControlSolution TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
		StartDate			DATE, -- added on 18/03/2020
		EndDate				DATE, -- added on 18/03/2020
		Solution			NVARCHAR(1000),
		Postpone			INT, -- added on 18/03/2020
		SolutionExpDate		DATE,
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- added on 18/03/2020
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- added on 18/03/2020
		OverdueAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealRtnAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- added on 18/03/2020
		-- OP# 38519  分期方案管理
		ReturnType			VARCHAR(15), -- added on 15/05/2020
		TotalRtnAmt			NUMERIC(18,4),  -- added on 15/05/2020
		CurrPeriod			INT, -- added on 15/05/2020
		TotalPeriod			INT, -- added on 15/05/2020
		--
		RecStatus			VARCHAR(1) 
		
	);

	CREATE TABLE #sCreditControlSolution(
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		StartDate			DATE, -- added on 18/03/2020
		EndDate				DATE, -- added on 18/03/2020
		Solution			NVARCHAR(1000),
		Postpone			INT, -- added on 18/03/2020
		SolutionExpDate		DATE,
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- added on 18/03/2020
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- added on 18/03/2020
		OverdueAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealRtnAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- added on 18/03/2020
		-- OP# 38519  分期方案管理
		ReturnType			VARCHAR(15), -- added on 15/05/2020
		TotalRtnAmt			NUMERIC(18,4),  -- added on 15/05/2020
		CurrPeriod			INT, -- added on 15/05/2020
		TotalPeriod			INT, -- added on 15/05/2020
		--
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)		
	)

	CREATE TABLE #sSolutionRowID (
		RowID BIGINT
	)


	CREATE TABLE #sAgent_IOU
	(	RowID				BIGINT,	
		AgentCodeIn			VARCHAR(14),
		RefNo				VARCHAR(15),
		CurrCode			VARCHAR(3),
		Amt					NUMERIC(22,4),
		OverdueAmt			NUMERIC(22,4),
		FreezeAmt			NUMERIC(22,4) DEFAULT 0,
		AmtHKD				NUMERIC(22,4),
		OverdueAmtHKD		NUMERIC(22,4),
		FreezeAmtHKD		NUMERIC(22,4) DEFAULT 0,
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)

	-- added on 08/04/2020
	CREATE TABLE #sAllRtnIOU(
		SolutionRID			BIGINT,
		AmtHKD				NUMERIC(18,4),
		PenaltyRtnAmountHKD NUMERIC(18,4)
	)

	-- added on 08/04/2020
	CREATE TABLE #sTmpCreditControlSolutionRefIOU (
		SolutionRID  BIGINT,
		IOURefNo	VARCHAR(15)
	)
	
	CREATE TABLE #sCreditRefIOUUpdateList(
		RowID		BIGINT,
		SolutionRID BIGINT,
		IOURefNo	VARCHAR(15),
		RecordState	VARCHAR(1)				
	)

	----------------------------------------------------------------------------
    -- Exclude LineGrp (HaveCounter = -2, 無counter 但當外線)
    ----------------------------------------------------------------------------       
	
	-- insert baseJson and Json into temp tables 

	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END
	
	INSERT INTO @vDataSet_SetCreditControlSolution
	(
	    RowID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		StartDate, -- added on 18/03/2020
		EndDate, -- added on 18/03/2020
	    Solution,
		Postpone, -- added on 18/03/2020
	    SolutionExpDate,
	    SolutionStatus,
		TargetRtnAmt, -- added on 18/03/2020
		TargetPenaltyRtnAmt, -- added on 18/03/2020
		OverdueAmt, -- added on 18/03/2020
		RealRtnAmt, -- added on 18/03/2020
		RealPenaltyRtnAmt,
		ReturnType, -- added on 15/05/2020
		TotalRtnAmt,  -- added on 15/05/2020
		CurrPeriod, -- added on 15/05/2020
		TotalPeriod, -- added on 15/05/2020
		RecStatus
	)
	SELECT 
		RowID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		StartDate, -- added on 18/03/2020
		EndDate, -- added on 18/03/2020
		Solution,
		Postpone, -- added on 18/03/2020
		SolutionExpDate,
		SolutionStatus,
		TargetRtnAmt, -- added on 18/03/2020
		TargetPenaltyRtnAmt, -- added on 18/03/2020
		OverdueAmt, -- added on 18/03/2020
		RealRtnAmt, -- added on 18/03/2020
		RealPenaltyRtnAmt,
		ReturnType, -- added on 15/05/2020
		TotalRtnAmt,  -- added on 15/05/2020
		CurrPeriod, -- added on 15/05/2020
		TotalPeriod, -- added on 15/05/2020
		RecStatus
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID',
		CompNo				INT				'$.CompNo',
		CageCodeIn			VARCHAR(14)		'$.CageCodeIn',
		AgentCodeIn         VARCHAR(14)		'$.AgentCodeIn',
		StartDate			DATE			'$.StartDate',
		EndDate				DATE			'$.EndDate',
		Solution            nvarchar(1000)  '$.Solution', 
		Postpone			INT				'$.Postpone',
		SolutionExpDate		DATE			'$.SolutionExpDate',
		SolutionStatus		VARCHAR(15)		'$.SolutionStatus',
		TargetRtnAmt		NUMERIC(18,4)	'$.TargetRtnAmt',
		TargetPenaltyRtnAmt	NUMERIC(18,4)	'$.TargetPenaltyRtnAmt',
		OverdueAmt			NUMERIC(18,4)	'$.OverdueAmt',
		RealRtnAmt			NUMERIC(18,4)	'$.RealRtnAmt',
		RealPenaltyRtnAmt	NUMERIC(18,4)	'$.RealPenaltyRtnAmt',
		ReturnType			VARCHAR(15)		'$.ReturnType', -- added on 15/05/2020
		TotalRtnAmt			NUMERIC(18,4)	'$.TotalRtnAmt',  -- added on 15/05/2020
		CurrPeriod			INT				'$.CurrPeriod', -- added on 15/05/2020
		TotalPeriod			INT				'$.TotalPeriod', -- added on 15/05/2020
		RecStatus			CHAR(1)			'$.RecStatus'
	)
	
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
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sToday)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking


		SELECT @sCount = COUNT(1) 
		FROM @vDataSet_SetCreditControlSolution
		SELECT @sHasNewRowID = 'Y'
		FROM @vDataSet_SetCreditControlSolution
		WHERE RowID = 0 

	
		--1.0 checking
		--Page = Contact唔使做, -->SetProcessCreditControlContact 做左
		IF (SELECT COUNT (1) FROM @vDataSet_SetCreditControlSolution WHERE RowID <> 0 AND @pIsEditSolution = 'N' AND @pPage = 'SOLUTION') > 0 BEGIN
			IF (SELECT 
				COUNT(1) 
				FROM dbo.CreditControlSolution ccs
				INNER JOIN @vDataSet_SetCreditControlSolution vdsccs
				ON ccs.RowID = vdsccs.RowID
				WHERE 
					vdsccs.RowID <> 0
					AND 
					(	
						vdsccs.StartDate <> ccs.StartDate
						OR
						vdsccs.EndDate <> ccs.EndDate
						OR
						vdsccs.TargetRtnAmt <> ccs.TargetRtnAmt
						OR
						vdsccs.TargetPenaltyRtnAmt <> ccs.TargetPenaltyRtnAmt
						OR
						vdsccs.OverdueAmt <> ccs.OverdueAmt
						OR
						vdsccs.RealRtnAmt <> ccs.RealRtnAmt
						OR
						vdsccs.RealPenaltyRtnAmt <> ccs.RealPenaltyRtnAmt
						OR
						vdsccs.ReturnType <> ccs.ReturnType -- added on 15/05/2020
						OR
						vdsccs.TotalRtnAmt  <> ccs.TotalRtnAmt -- added on 15/05/2020
						OR
						vdsccs.CurrPeriod <> ccs.CurrPeriod -- added on 15/05/2020
						OR
						vdsccs.TotalPeriod <> ccs.TotalPeriod -- added on 15/05/2020
					)
				) > 0 BEGIN
					SET @pErrCode = 8;
					SET @pErrMsg = N'修改方案時, 不能修改方案延期, 方案內容以外的資料';		
					RAISERROR(@pErrMsg, 11, 1);
			END
		END

	
	
			IF (SELECT COUNT(1) FROM @vDataSet_SetCreditControlSolution
				WHERE EndDate <= StartDate
				) > 0 BEGIN
					SET @pErrCode = 11; -- 為左唔同SetProcessCreditControlContact 撞ERRCODE , ErrCode由11 開始
					SET @pErrMsg = N'方案結束日期不能小於或等同於開始日期';		
					RAISERROR(@pErrMsg, 11, 1);
			END


			-- 
			IF (
				SELECT COUNT(1) FROM @vDataSet_SetCreditControlSolution vdsccs
				WHERE 
				vdsccs.ReturnType = 'SINGLE'
				AND
				(vdsccs.TotalRtnAmt <> 0 
				OR
				vdsccs.CurrPeriod <> 1 
				OR
				vdsccs.TotalPeriod <> 1 )
			) > 0 BEGIN
				SET @pErrCode = 12;
				SET @pErrMsg = N'方案回款模式為單次時, 總回款金額 需入0 , 回款總期數及回款現期數需入1';		
				RAISERROR(@pErrMsg, 11, 1);
			END

			IF (
				SELECT COUNT(1) FROM @vDataSet_SetCreditControlSolution vdsccs
				WHERE 
				vdsccs.ReturnType = 'INSTALLMENT'
				AND
				(vdsccs.TotalRtnAmt <= 0.000 
				OR
				vdsccs.CurrPeriod <= 0 
				OR
				vdsccs.TotalPeriod <= 0 )
			) > 0 BEGIN
				SET @pErrCode = 13;
				SET @pErrMsg = N'方案回款模式為分期時, 總回款金額 需大於0 , 回款總期數需大於0 及 回款現期數需大於0';		
				RAISERROR(@pErrMsg, 11, 1);
			END


			IF (
				SELECT COUNT(1) FROM @vDataSet_SetCreditControlSolution vdsccs
				WHERE 
				vdsccs.CurrPeriod > vdsccs.TotalPeriod
			) > 0 BEGIN
				SET @pErrCode = 14;
				SET @pErrMsg = N'回款現期數不能大於回款總期數';		
				RAISERROR(@pErrMsg, 11, 1);
			END


			-- get latest solution RowID
			-- condition: 有新方案 AND 有舊方案
			SELECT 
			@sLatestSolutionRID = ccc.SolutionRID,
			@sOrgReturnType = ccs.ReturnType
			FROM dbo.CreditControlContact ccc
			INNER JOIN dbo.CreditControlSolution AS ccs
				ON ccs.RowID = ccc.SolutionRID
			INNER JOIN @vDataSet_SetCreditControlSolution vdsccs
				ON vdsccs.AgentCodeIn = ccc.AgentCodeIn
			WHERE
			vdsccs.RowID = 0
			AND 
			ccc.RecStatus = 'A'
			AND 
			ccs.RecStatus = 'A'
			AND
            ccc.HaveSolution = 'Y'

			IF 
			(
				@sLatestSolutionRID IS NULL
				AND
                (
					(SELECT COUNT(1)
					FROM @vDataSet_SetCreditControlSolution vdsccs 
					WHERE vdsccs.RowID = 0
					AND vdsccs.ReturnType = 'INSTALLMENT'
					AND vdsccs.CurrPeriod <> 1
					) > 0
				)
            )
			BEGIN
				SET @pErrCode = 15;
				SET @pErrMsg = N'新方案回款模式為分期時, 回款現期數需入1';		
				RAISERROR(@pErrMsg, 11, 1);

			END




			IF(
				(   SELECT COUNT(1)
					FROM dbo.CreditControlSolution ccs
					INNER JOIN @vDataSet_SetCreditControlSolution vdsccs
					ON ccs.RowID = vdsccs.RowID
					WHERE 
					vdsccs.RowID <> 0
					AND 
					(vdsccs.ReturnType <> ccs.ReturnType -- added on 15/05/2020
					OR
					vdsccs.TotalPeriod <> ccs.TotalPeriod -- added on 15/05/2020
					)
				) > 0 
			)
			BEGIN
				SET @pErrCode = 16;
				SET @pErrMsg = N'修改舊方案時不能更改舊方案的回款模式/回款總期數';		
				RAISERROR(@pErrMsg, 11, 1);

			END


			IF 
			(
				@sLatestSolutionRID IS NOT NULL AND @sLatestSolutionRID <> 0
				AND
                (
					@sOrgReturnType = 'INSTALLMENT'
					AND
					(SELECT COUNT(1)
					 FROM dbo.CreditControlSolution AS ccs
					 INNER JOIN @vDataSet_SetCreditControlSolution AS vdsccs
						ON ccs.AgentCodeIn = vdsccs.AgentCodeIn 
					 WHERE 
					 ccs.RowID = @sLatestSolutionRID
					 AND
					 vdsccs.ReturnType = 'INSTALLMENT'
					 AND 
					 vdsccs.CurrPeriod <> ccs.CurrPeriod + 1 
					 AND 
					 vdsccs.RowID = 0
					) > 0
				)
            )
			BEGIN
				SET @pErrCode = 17;
				SET @pErrMsg = N'回款模式為分期時, 新方案的回款現期數要是舊方案的回款現期數 +1';		
				RAISERROR(@pErrMsg, 11, 1);

			END



			--Insert part
			INSERT INTO #sCreditControlSolution
				(
					RowID,
					CompNo,
					CageCodeIn,
					CrtTimestamp,
					AgentCodeIn,
					StartDate,  -- added on 18/03/2020
					EndDate,    -- added on 18/03/2020
					Solution,
					Postpone,  -- added on 18/03/2020
					SolutionExpDate,
					SolutionStatus,
					TargetRtnAmt,  -- added on 18/03/2020
					TargetPenaltyRtnAmt,  -- added on 18/03/2020
					OverdueAmt, -- added on 18/03/2020
					RealRtnAmt,  -- added on 18/03/2020
					RealPenaltyRtnAmt,
					ReturnType, -- added on 15/05/2020
					TotalRtnAmt,  -- added on 15/05/2020
					CurrPeriod, -- added on 15/05/2020
					TotalPeriod, -- added on 15/05/2020
					RecStatus,
					UpdBy,
					UpdDT,
					RecordState
				)
				SELECT 
				0,
				vdssccs.CompNo,
				vdssccs.CageCodeIn,
				@sNow AS CrtTimestamp,
				vdssccs.AgentCodeIn,
				vdssccs.StartDate,  -- added on 18/03/2020
				vdssccs.EndDate,  -- added on 18/03/2020
				vdssccs.Solution,
				vdssccs.Postpone,  -- added on 18/03/2020
				DATEADD(DAY, ISNULL(vdssccs.Postpone, 0), vdssccs.EndDate) ,
				'FOLLOWUP',
				vdssccs.TargetRtnAmt,  -- added on 18/03/2020
				vdssccs.TargetPenaltyRtnAmt,  -- added on 18/03/2020
				vdssccs.OverdueAmt, -- added on 18/03/2020
				0,  -- added on 18/03/2020
				0,  -- added on 18/03/2020
				vdssccs.ReturnType, -- added on 15/05/2020
				vdssccs.TotalRtnAmt,  -- added on 15/05/2020
				vdssccs.CurrPeriod, -- added on 15/05/2020
				vdssccs.TotalPeriod, -- added on 15/05/2020
				'A',
				@pUpdBy AS UpdBy,
				@sNow AS UpdDT,
				'I'
				FROM @vDataSet_SetCreditControlSolution vdssccs
				WHERE vdssccs.RowID = 0
			--Edit part
			IF @pIsEditSolution = 'Y' BEGIN
			
				INSERT INTO #sCreditControlSolution
				(
					RowID,
					CompNo,
					CageCodeIn,
					CrtTimestamp,
					AgentCodeIn,
					StartDate,  -- added on 18/03/2020
					EndDate,    -- added on 18/03/2020
					Solution,
					Postpone,  -- added on 18/03/2020
					SolutionExpDate,
					SolutionStatus,
					TargetRtnAmt,  -- added on 18/03/2020
					TargetPenaltyRtnAmt,  -- added on 18/03/2020
					OverdueAmt, -- added on 18/03/2020
					RealRtnAmt,  -- added on 18/03/2020
					RealPenaltyRtnAmt,
					ReturnType, -- added on 15/05/2020
					TotalRtnAmt,  -- added on 15/05/2020
					CurrPeriod, -- added on 15/05/2020
					TotalPeriod, -- added on 15/05/2020
					RecStatus,
					UpdBy,
					UpdDT,
					RecordState
				)
				SELECT 
				ccs.RowID AS RowID,
				ccs.CompNo,
				ccs.CageCodeIn,
				@sNow AS CrtTimestamp,
				ccs.AgentCodeIn,
				vdssccs.StartDate,  -- added on 18/03/2020
				vdssccs.EndDate,  -- added on 18/03/2020
				vdssccs.Solution,
				vdssccs.Postpone,  -- added on 18/03/2020
				DATEADD(DAY, ISNULL(vdssccs.Postpone, 0), vdssccs.EndDate) ,
				vdssccs.SolutionStatus,
				vdssccs.TargetRtnAmt,  -- added on 18/03/2020
				vdssccs.TargetPenaltyRtnAmt,  -- added on 18/03/2020
				ccs.OverdueAmt, -- added on 18/03/2020
				ccs.RealRtnAmt,  -- added on 18/03/2020
				ccs.RealPenaltyRtnAmt,
				vdssccs.ReturnType, -- added on 15/05/2020
				vdssccs.TotalRtnAmt,  -- added on 15/05/2020
				vdssccs.CurrPeriod, -- added on 15/05/2020
				vdssccs.TotalPeriod, -- added on 15/05/2020
				CASE WHEN @pPage = 'SOLUTION' THEN vdssccs.RecStatus WHEN @pPage = 'CONTACT' THEN (CASE WHEN @sCount > 1 THEN 'T' ELSE 'A' END) END,
				@pUpdBy AS UpdBy,
				@sNow AS UpdDT,
				'U'
				FROM @vDataSet_SetCreditControlSolution vdssccs
				inner JOIN dbo.CreditControlSolution ccs
					ON vdssccs.RowID = ccs.RowID
				WHERE vdssccs.RowID != 0

				SELECT @sIsUpdateStartDate = 'Y' 
				FROM dbo.CreditControlSolution ccs
				INNER JOIN #sCreditControlSolution vdsccs
				ON ccs.RowID = vdsccs.RowID
				WHERE 
				vdsccs.RowID <> 0
				AND 
				(	
					vdsccs.StartDate <> ccs.StartDate				
				)
				
				
			
				IF @pPage = 'SOLUTION' BEGIN --CONTACT唔使, SetProcessCreditControlContact 做左
				UPDATE ccc 
				SET ccc.SolutionStatus = sccs.SolutionStatus,
				ccc.UpdBy = sccs.UpdBy,
				ccc.UpdDT = sccs.UpdDT
				FROM dbo.CreditControlContact ccc
				INNER JOIN #sCreditControlSolution sccs
				ON ccc.SolutionRID = sccs.RowID
				WHERE sccs.RowID <> 0
				AND ccc.RecStatus = 'A'
				END

			END
			ELSE IF @pIsEditSolution = 'N' BEGIN --
			INSERT INTO #sCreditControlSolution
				(
					RowID,
					CompNo,
					CageCodeIn,
					CrtTimestamp,
					AgentCodeIn,
					StartDate,  -- added on 18/03/2020
					EndDate,    -- added on 18/03/2020
					Solution,
					Postpone,  -- added on 18/03/2020
					SolutionExpDate,
					SolutionStatus,
					TargetRtnAmt,  -- added on 18/03/2020
					TargetPenaltyRtnAmt,  -- added on 18/03/2020
					OverdueAmt, -- added on 18/03/2020
					RealRtnAmt,  -- added on 18/03/2020
					RealPenaltyRtnAmt,
					ReturnType, -- added on 15/05/2020
					TotalRtnAmt,  -- added on 15/05/2020
					CurrPeriod, -- added on 15/05/2020
					TotalPeriod, -- added on 15/05/2020
					RecStatus,
					UpdBy,
					UpdDT,
					RecordState
				)
				SELECT 
				ccs.RowID AS RowID,
				ccs.CompNo,
				ccs.CageCodeIn,
				@sNow AS CrtTimestamp,
				ccs.AgentCodeIn,
				ccs.StartDate,  -- added on 18/03/2020
				ccs.EndDate,  -- added on 18/03/2020
				vdssccs.Solution,
				vdssccs.Postpone,  -- added on 18/03/2020
				DATEADD(DAY, ISNULL(vdssccs.Postpone, 0), ccs.EndDate) ,
				ccs.SolutionStatus,
				ccs.TargetRtnAmt,  -- added on 18/03/2020
				ccs.TargetPenaltyRtnAmt,  -- added on 18/03/2020
				ccs.OverdueAmt, -- added on 18/03/2020
				ccs.RealRtnAmt,  -- added on 18/03/2020
				ccs.RealPenaltyRtnAmt,  -- added on 18/03/2020
				ccs.ReturnType, -- added on 15/05/2020
				ccs.TotalRtnAmt,  -- added on 15/05/2020
				ccs.CurrPeriod, -- added on 15/05/2020
				ccs.TotalPeriod, -- added on 15/05/2020
				CASE WHEN (SELECT COUNT(*) FROM @vDataSet_SetCreditControlSolution ) > 1 THEN 'T' ELSE 'A' END,
				@pUpdBy AS UpdBy,
				@sNow AS UpdDT,
				'U'
				FROM @vDataSet_SetCreditControlSolution vdssccs
				inner JOIN dbo.CreditControlSolution ccs
					ON vdssccs.RowID = ccs.RowID
				WHERE vdssccs.RowID != 0

			END

		
			

		
			IF @sHasNewRowID = 'Y' OR @sIsUpdateStartDate = 'Y' BEGIN
			-- 1.1 於方案成立前借的未還清MARKER
			IF @sHasNewRowID = 'Y' BEGIN
				INSERT INTO #sAgent_IOU
				(	
					RowID,
					AgentCodeIn,
					RefNo,
					CurrCode,
					Amt,
					OverdueAmt,
					FreezeAmt,
					AmtHKD,
					OverdueAmtHKD,
					FreezeAmtHKD
				)
				SELECT DISTINCT
				ccs.RowID,
				ccs.AgentCodeIn,	
				mai.wRefNo,
				mai.wCurrCode,			
				mai.wOutstanding,
				mai.wOutstanding - mai.wFreezeAmt,
				mai.wFreezeAmt,	
				mai.wOutstanding * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1),
				mai.wOutstanding * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1) - mai.wFreezeAmt * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1),
				mai.wFreezeAmt * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1)
				FROM RollsMary.dbo.mAgentIOU mai WITH (NOLOCK)
				INNER JOIN #sCreditControlSolution ccs
				ON ccs.AgentCodeIn = mai.wAgentCodeIn
				AND DATEADD(DAY, mai.wCreditDay, mai.wCheckOutDateTime) <= ccs.StartDate
				LEFT JOIN #sCurrRate_IOU scr 
				ON mai.wCurrCode = scr.CurrCode
				WHERE 
				ccs.RowID = 0 
				AND mai.wMType IN ('IOU', 'Y', 'F')
				AND mai.wOutstanding - mai.wFreezeAmt > 0 
			
				END
				ELSE IF @sIsUpdateStartDate = 'Y' BEGIN
					INSERT INTO #sAgent_IOU
				(	
					RowID,
					AgentCodeIn,
					RefNo,
					CurrCode,
					Amt,
					OverdueAmt,
					FreezeAmt,
					AmtHKD,
					OverdueAmtHKD,
					FreezeAmtHKD
				)
				SELECT DISTINCT
				ccs.RowID,
				ccs.AgentCodeIn,	
				mai.wRefNo,
				mai.wCurrCode,			
				mai.wOutstanding,
				mai.wOutstanding - mai.wFreezeAmt,
				mai.wFreezeAmt,	
				mai.wOutstanding * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1),
				mai.wOutstanding * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1) - mai.wFreezeAmt * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1),
				mai.wFreezeAmt * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1)
				FROM RollsMary.dbo.mAgentIOU mai WITH (NOLOCK)
				INNER JOIN #sCreditControlSolution ccs
				ON ccs.AgentCodeIn = mai.wAgentCodeIn
				AND DATEADD(DAY, mai.wCreditDay, mai.wCheckOutDateTime) <= ccs.StartDate
				LEFT JOIN #sCurrRate_IOU scr 
				ON mai.wCurrCode = scr.CurrCode
				WHERE 
				ccs.RowID != 0 
				AND mai.wMType IN ('IOU', 'Y', 'F')
				AND mai.wOutstanding - mai.wFreezeAmt > 0 
			END	

			
			
		
		-- 1.2 計方案定立時總借貸
		;WITH cteOverDueAmt AS (
		SELECT AgentCodeIn, SUM(OverdueAmtHKD) AS OverdueAmtHKD FROM #sAgent_IOU
		GROUP BY AgentCodeIn
		)
		UPDATE ccs
		SET OverdueAmt = coda.OverdueAmtHKD
		FROM #sCreditControlSolution ccs
		INNER JOIN cteOverDueAmt coda
		ON coda.AgentCodeIn = ccs.AgentCodeIn
		


		END

		-- 改方案日期的話 , recal 還左幾錢
		IF (
			SELECT COUNT(*)  
			FROM #sCreditControlSolution sccs
			INNER JOIN dbo.CreditControlSolution ccs
			ON sccs.RowID = ccs.RowID
			WHERE 
			RecordState = 'U' 
			AND (ccs.SolutionExpDate <> sccs.SolutionExpDate OR @sIsUpdateStartDate = 'Y')
			) 
		> 0 
		BEGIN

			INSERT INTO #sTmpCreditControlSolutionRefIOU
			(
				SolutionRID,
				IOURefNo
			)
			SELECT DISTINCT
			SolutionRID,
			IOURefNo
			FROM dbo.CreditControlSolutionRefIOU ccsri
			INNER JOIN	#sCreditControlSolution stccs
				ON stccs.RowID = ccsri.SolutionRID

			INSERT INTO #sAllRtnIOU
			(
				SolutionRID,
				AmtHKD,
				PenaltyRtnAmountHKD
			)
			SELECT 
			stccs.RowID AS SolutionRID,
			eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmtHKD,
			eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS PenaltyRtnAmountHKD
			FROM #sCreditControlSolution stccs
			INNER JOIN #sTmpCreditControlSolutionRefIOU tccsri
				ON stccs.RowID = tccsri.SolutionRID
			INNER JOIN RollsMary.dbo.eIOUTran eit
				ON eit.wRefNo = tccsri.IOURefNo AND eit.wIOUType <> 'CH'
					AND RIGHT(eit.wTranType, 1) = 'R'	
					AND eit.wReturnType IN ('C', 'S', 'T')
			LEFT JOIN #sCurrRate_IOU scr 
				ON eit.wCurrCode = scr.CurrCode
			WHERE eit.wDate BETWEEN stccs.StartDate AND stccs.SolutionExpDate

			INSERT INTO #sAllRtnIOU
			(
				SolutionRID,
				AmtHKD,
				PenaltyRtnAmountHKD
			)
			SELECT
			stccs.RowID AS SolutionRID,
			esit.wAmount * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS AmtHKD,
			esit.wPenaltyRtnAmount * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS PenaltyRtnAmountHKD
			FROM  #sCreditControlSolution stccs
			INNER JOIN #sTmpCreditControlSolutionRefIOU tccsri
				ON stccs.RowID = tccsri.SolutionRID
			INNER JOIN RollsMary.dbo.eSpecialIOUTran esit
				ON esit.wRefNo = tccsri.IOURefNo AND esit.wIOUType <> 'CH'
					AND RIGHT(esit.wTranType, 1) = 'R'	
					AND esit.wReturnType IN ('C', 'S', 'T')
			LEFT JOIN #sCurrRate_IOU scr 
				ON esit.wCurrCode = scr.CurrCode
			WHERE esit.wDate BETWEEN stccs.StartDate AND stccs.SolutionExpDate

	

			-- Update #sCreditControlSolution
			;WITH cteSumRtnIOU AS (
				SELECT 
				SolutionRID,
				SUM(AmtHKD) AS RealRtnAmt,
				SUM(PenaltyRtnAmountHKD) AS RealPenaltyRtnAmt
				FROM #sAllRtnIOU sari
				GROUP BY sari.SolutionRID
			)
			UPDATE stccs
			SET 
			stccs.RealRtnAmt = ISNULL(csri.RealRtnAmt, 0 ),
			stccs.RealPenaltyRtnAmt = ISNULL(csri.RealPenaltyRtnAmt, 0)
			FROM #sCreditControlSolution stccs
			LEFT JOIN cteSumRtnIOU csri
				ON csri.SolutionRID = stccs.RowID

		END

		
		-- 1.3 方案達標情況判定 (只有佢改過Postpone/EndDate, 先會做判定)
		
		UPDATE sccs 
		SET sccs.SolutionStatus = 
		CASE WHEN sccs.SolutionExpDate >= @sToday THEN 'FOLLOWUP' 
		ELSE CASE WHEN sccs.RealRtnAmt >= sccs.TargetRtnAmt AND sccs.RealPenaltyRtnAmt >= sccs.TargetPenaltyRtnAmt 
		THEN 'SUCCESS' ELSE 'FAIL' END END
		FROM #sCreditControlSolution sccs
		INNER JOIN dbo.CreditControlSolution ccs
		ON sccs.RowID = ccs.RowID
		AND ccs.SolutionExpDate <> sccs.SolutionExpDate 
		WHERE sccs.RowID != 0

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		SET @sJson = ''
				SELECT @sJson =
				( SELECT  RowID,
						  CompNo,
						  CageCodeIn,
						  CrtTimestamp,
						  AgentCodeIn,
						  StartDate,  -- added on 18/03/2020
						  EndDate,  -- added on 18/03/2020
						  Solution,
						  Postpone,  -- added on 18/03/2020
						  SolutionExpDate,
						  SolutionStatus,
						  TargetRtnAmt,  -- added on 18/03/2020
						  TargetPenaltyRtnAmt,  -- added on 18/03/2020
						  OverdueAmt, -- added on 18/03/2020
						  RealRtnAmt,  -- added on 18/03/2020
						  RealPenaltyRtnAmt,
						  ReturnType, -- added on 15/05/2020
						  TotalRtnAmt,  -- added on 15/05/2020
						  CurrPeriod, -- added on 15/05/2020
						  TotalPeriod, -- added on 15/05/2020
						  RecStatus,
						  UpdBy,
						  UpdDT,
						  RecordState		
						  FROM #sCreditControlSolution
						  FOR JSON PATH, INCLUDE_NULL_VALUES)

		INSERT INTO #sSolutionRowID ( RowID )
		EXEC spa.SetCreditControlSolution @pBaseJson = @pBaseJson,             -- nvarchar(max)
										@pJson = @sJson,                 -- nvarchar(max)
										@pMainCompNo = @pMainCompNo,             -- int
										@pIsReturnRID = 'Y',           -- char(1)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 1, 1);
		END;


	
		IF @sHasNewRowID = 'Y' BEGIN
			
			SELECT TOP 1 @sNewSolutionRowID = scr.RowID 
			FROM #sSolutionRowID scr
			LEFT JOIN @vDataSet_SetCreditControlSolution vdssccs
			ON scr.RowID = vdssccs.RowID
			WHERE vdssccs.RowID IS NULL
			
			INSERT INTO #sCreditRefIOUUpdateList
			(
			    RowID,
			    SolutionRID,
			    IOURefNo,
			    RecordState
			)
			SELECT 0 AS RowID,
			@sNewSolutionRowID AS SolutionRID,
			RefNo AS IOURefNo,
			'I' AS RecordState
			FROM #sAgent_IOU
			WHERE RowID = 0

			
		END
		IF  @sIsUpdateStartDate = 'Y' BEGIN
		
			;WITH cteOldRefIOU AS (
			SELECT ccsr.RowID,
			ccsr.IOURefNo , 
			ccsr.SolutionRID
			FROM dbo.CreditControlSolutionRefIOU ccsr
			INNER JOIN @vDataSet_SetCreditControlSolution vdssccs
			ON vdssccs.RowID = ccsr.SolutionRID
			)

			INSERT INTO #sCreditRefIOUUpdateList
			(
			    RowID,
			    SolutionRID,
			    IOURefNo,
			    RecordState
			)
			SELECT cor.RowID,
				   cor.SolutionRID,
                   cor.IOURefNo,                  
				   'D'
				   FROM cteOldRefIOU cor
			LEFT JOIN #sAgent_IOU sa
			ON cor.IOURefNo = sa.RefNo
			AND sa.RowID != 0
			WHERE sa.RefNo IS NULL
			UNION ALL
			SELECT 0,
				   vdssccs.RowID,
                   sa.RefNo,
                   'I' FROM #sAgent_IOU sa
			INNER JOIN @vDataSet_SetCreditControlSolution vdssccs
			ON sa.AgentCodeIn = vdssccs.AgentCodeIn
			LEFT JOIN cteOldRefIOU cor
			ON cor.IOURefNo = sa.RefNo
			WHERE cor.IOURefNo IS NULL
			AND vdssccs.RowID != 0
			AND sa.RowID != 0
			
		
		END
		
		IF @sHasNewRowID = 'Y' OR @sIsUpdateStartDate = 'Y' BEGIN
	
		SET @sRefIOUJson = ''
			SELECT @sRefIOUJson = (SELECT RowID,
										  SolutionRID ,
										  IOURefNo,
										  RecordState
										  FROM #sCreditRefIOUUpdateList
										  FOR JSON PATH, INCLUDE_NULL_VALUES)
		
		EXEC spa.SetCreditControlSolutionRefIOU @pBaseJson = @pBaseJson,             -- nvarchar(max)
										@pJson = @sRefIOUJson,                 -- nvarchar(max)
										@pMainCompNo = @pMainCompNo,             -- int
										@pIsReturnRID = 'N',           -- char(1)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 2, 1);
				PRINT @pErrMsg
			END;	
		END

		SELECT @pNewRowID = @sNewSolutionRowID
		
	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
            COMMIT;
				
			
        END
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	
	IF OBJECT_ID('tempdb..#sCreditControlSolution') IS NOT NULL
        DROP TABLE #sCreditControlSolution;

	IF OBJECT_ID('tempdb..#sAgent_IOU') IS NOT NULL
        DROP TABLE #sAgent_IOU;

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
        DROP TABLE #sCurrRate_IOU;
	
	IF OBJECT_ID('tempdb..#sAllRtnIOU') IS NOT NULL
        DROP TABLE #sAllRtnIOU;
	
	IF OBJECT_ID('tempdb..#sTmpCreditControlSolutionRefIOU') IS NOT NULL
        DROP TABLE #sTmpCreditControlSolutionRefIOU;

	IF OBJECT_ID('tempdb..#sSolutionRowID') IS NOT NULL
        DROP TABLE #sSolutionRowID;

	IF OBJECT_ID('tempdb..#sCreditRefIOUUpdateList') IS NOT NULL
        DROP TABLE #sCreditRefIOUUpdateList;
		
		
END
GO
