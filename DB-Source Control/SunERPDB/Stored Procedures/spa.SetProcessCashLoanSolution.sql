SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCashLoanSolution]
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
	SolutionExpDate = EndDate + postpone


	只得UPDATE --> 	
	isEditSolution --> 所有野都改得(自己CAL既唔計)
	isEditSolution --> 'N' -->只得方案內容同postpone改得
	SolutionExpDate = EndDate + postpone
	
	OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pPage			VARCHAR(20), --SOLUTION/CONTACT
	@pMainCompNo	INT,
	--@pIsReturnRID	CHAR(1),
	@pIsEditSolution CHAR(1), --可否更改方案內客咎postpone以外的DATA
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
	 -- @pJson NVARCHAR(MAX) =  N'[{"RowID":0,"RefNo":"A146156","StartDate":"2020-03-01T00:00:00Z","EndDate":"2020-04-26T00:00:00Z","Solution":"2018/9/15約見：今月先回500-600萬，老闆批6月佣扣息27.7072萬不退，8月佣扣息退返86.5025萬。然後8月佣扣86.5025萬連同截至9月底欠公司利息不收，10月起重新計息","Postpone":0,"SolutionExpDate":"2019-04-26","SolutionStatus":"SUCCESS","TargetRtnAmt":100000,"TargetPenaltyRtnAmt":20000,"OverdueAmt":0,"RealRtnAmt":0,"RealPenaltyRtnAmt":0, "RecStatus":"A", "ReturnType":"SINGLE","TotalRtnAmt":0,"CurrPeriod": 1,"TotalPeriod": 1,"UpdBy": 0 ,"UpdDT":"2020-06-08 20:06:17.3461224"}]',       -- nvarchar(max),
	 --@pPage VARCHAR(20) = 'CONTACT', --SOLUTION/CONTACT
	 --@pMainCompNo	INT  = 80,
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
    @sStartDate					DATETIME2(7), 
	@sRefNo						VARCHAR(15),
	@sJson						NVARCHAR(MAX),
	@sIsUpdateStartDate			CHAR(1) = 'N' --startDate若被UPDATE, overDueAmt會不同

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	-- added on 02/03/2020
	DECLARE @vDataSet_SetCashLoanSolution TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID  BIGINT,
		RefNo  varchar(15),
		StartDate  DATE,
		EndDate  DATE,
		Solution  nvarchar(1000),
		Postpone  INT,
		SolutionExpDate  DATE,
		SolutionStatus  varchar(15),
		TargetRtnAmt  numeric(18, 4),
		TargetPenaltyRtnAmt  numeric(18, 4),
		OverdueAmt  numeric(22, 4),
		RealRtnAmt  numeric(18, 4),
		RealPenaltyRtnAmt  numeric(18, 4),
		RecStatus  char(1),
		ReturnType  varchar(15),
		TotalRtnAmt  numeric(18, 4),
		CurrPeriod  INT,
		TotalPeriod  INT,
		UpdBy  BIGINT,
		UpdDT  datetime2(7)
		
	);

	
	CREATE TABLE #sCashLoanSolution(
		RowID  BIGINT,
		RefNo  varchar(15),
		CrtTimestamp		DATETIME2(7),
		StartDate  DATE,
		EndDate  DATE,
		Solution  nvarchar(1000),
		Postpone  INT,
		SolutionExpDate  DATE,
		SolutionStatus  varchar(15),
		TargetRtnAmt  numeric(18, 4),
		TargetPenaltyRtnAmt  numeric(18, 4),
		OverdueAmt  numeric(22, 4),
		RealRtnAmt  numeric(18, 4),
		RealPenaltyRtnAmt  numeric(18, 4),
		RecStatus  char(1),
		ReturnType  varchar(15),
		TotalRtnAmt  numeric(18, 4),
		CurrPeriod  INT,
		TotalPeriod  INT,
		UpdBy  BIGINT,
		UpdDT  datetime2(7),
		RecordState			VARCHAR(1)		
	)

	CREATE TABLE #sSolutionRowID (
		RowID BIGINT
	)


	CREATE TABLE #sAgent_IOU
	(	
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
	
	INSERT INTO @vDataSet_SetCashLoanSolution
	(
	    RowID,
	    RefNo,
	    StartDate,
	    EndDate,
	    Solution,
	    Postpone,
	    SolutionExpDate,
	    SolutionStatus,
	    TargetRtnAmt,
	    TargetPenaltyRtnAmt,
	    OverdueAmt,
	    RealRtnAmt,
	    RealPenaltyRtnAmt,
	    RecStatus,
	    ReturnType,
	    TotalRtnAmt,
	    CurrPeriod,
	    TotalPeriod,
	    UpdBy,
	    UpdDT
	)
	SELECT 
           RowID,
           RefNo,
           StartDate,
           EndDate,
           Solution,
           Postpone,
           SolutionExpDate,
           SolutionStatus,
           TargetRtnAmt,
           TargetPenaltyRtnAmt,
           OverdueAmt,
           RealRtnAmt,
           RealPenaltyRtnAmt,
           RecStatus,
           ReturnType,
           TotalRtnAmt,
           CurrPeriod,
           TotalPeriod,
           UpdBy,
           UpdDT 
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID',
		RefNo				VARCHAR(15)		'$.RefNo',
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
		RecStatus			CHAR(1)			'$.RecStatus',
		ReturnType			VARCHAR(15)		'$.ReturnType',
		TotalRtnAmt			NUMERIC(18,4)	'$.TotalRtnAmt', 
		CurrPeriod			INT				'$.CurrPeriod',
		TotalPeriod			INT				'$.TotalPeriod',
		UpdBy				BIGINT			'$.UpdBy', 
		UpdDT				DATETIME2(7)	'$.UpdDT' 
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
		FROM @vDataSet_SetCashLoanSolution
		SELECT @sHasNewRowID = 'Y'
		FROM @vDataSet_SetCashLoanSolution
		WHERE RowID = 0 

	
		--1.0 checking
		--Page = Contact唔使做, -->SetProcessCashLoanContact 做左
		IF (SELECT COUNT (1) FROM @vDataSet_SetCashLoanSolution WHERE RowID <> 0 AND @pIsEditSolution = 'N' AND @pPage = 'SOLUTION') > 0 BEGIN
			IF (SELECT 
				COUNT(1) 
				FROM dbo.CashLoanSolution AS cls
				INNER JOIN @vDataSet_SetCashLoanSolution vdsccs
				ON cls.RowID = vdsccs.RowID
				WHERE 
					vdsccs.RowID <> 0
					AND 
					(	
						vdsccs.StartDate <> cls.StartDate
						OR
						vdsccs.EndDate <> cls.EndDate
						OR
						vdsccs.TargetRtnAmt <> cls.TargetRtnAmt
						OR
						vdsccs.TargetPenaltyRtnAmt <> cls.TargetPenaltyRtnAmt
						OR
						vdsccs.OverdueAmt <> cls.OverdueAmt
						OR
						vdsccs.RealRtnAmt <> cls.RealRtnAmt
						OR
						vdsccs.RealPenaltyRtnAmt <> cls.RealPenaltyRtnAmt
						OR
						vdsccs.ReturnType <> cls.ReturnType -- added on 15/05/2020
						OR
						vdsccs.TotalRtnAmt  <> cls.TotalRtnAmt -- added on 15/05/2020
						OR
						vdsccs.CurrPeriod <> cls.CurrPeriod -- added on 15/05/2020
						OR
						vdsccs.TotalPeriod <> cls.TotalPeriod -- added on 15/05/2020
					)
				) > 0 BEGIN
					SET @pErrCode = 10; -- 為左唔同SetProcessCashLoanContact 撞ERRCODE , ErrCode由10 開始
					SET @pErrMsg = N'修改方案時, 不能修改方案延期, 方案內容以外的資料';		
					RAISERROR(@pErrMsg, 11, 1);
			END
		END

	
	
			IF (SELECT COUNT(1) FROM @vDataSet_SetCashLoanSolution
				WHERE EndDate <= StartDate
				) > 0 BEGIN
					SET @pErrCode = 11; 
					SET @pErrMsg = N'方案結束日期不能小於或等同於開始日期';		
					RAISERROR(@pErrMsg, 11, 1);
			END

			
			-- 
			IF (
				SELECT COUNT(1) FROM @vDataSet_SetCashLoanSolution vdsccs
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
				SELECT COUNT(1) FROM @vDataSet_SetCashLoanSolution vdsccs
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
				SELECT COUNT(1) FROM @vDataSet_SetCashLoanSolution vdsccs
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
			@sLatestSolutionRID = clc.SolutionRID,
			@sOrgReturnType = cls.ReturnType
			FROM dbo.CashLoanContact clc
			INNER JOIN dbo.CashLoanSolution AS cls
				ON cls.RowID = clc.SolutionRID
			INNER JOIN @vDataSet_SetCashLoanSolution vdsccs
				ON vdsccs.RefNo = cls.RefNo
			WHERE
			vdsccs.RowID = 0
			AND 
			clc.RecStatus = 'A'
			AND 
			cls.RecStatus = 'A'
			AND
            clc.HaveSolution = 'Y'

			IF 
			(
				@sLatestSolutionRID IS NULL
				AND
                (
					(SELECT COUNT(1)
					FROM @vDataSet_SetCashLoanSolution vdsccs 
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
					FROM dbo.CashLoanSolution AS cls 
					INNER JOIN @vDataSet_SetCashLoanSolution vdsccs
					ON cls.RowID = vdsccs.RowID
					WHERE 
					vdsccs.RowID <> 0
					AND 
					(vdsccs.ReturnType <> cls.ReturnType -- added on 15/05/2020
					OR
					vdsccs.TotalPeriod <> cls.TotalPeriod -- added on 15/05/2020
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
					 FROM dbo.CashLoanSolution AS cls 
					 INNER JOIN @vDataSet_SetCashLoanSolution AS vdsccs
						ON cls.RefNo = vdsccs.RefNo 
					 WHERE 
					 cls.RowID = @sLatestSolutionRID
					 AND
					 vdsccs.ReturnType = 'INSTALLMENT'
					 AND 
					 vdsccs.CurrPeriod <> cls.CurrPeriod + 1 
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
			INSERT INTO #sCashLoanSolution
			(
			    RowID,
			    RefNo,
			    CrtTimestamp,
			    StartDate,
			    EndDate,
			    Solution,
			    Postpone,
			    SolutionExpDate,
			    SolutionStatus,
			    TargetRtnAmt,
			    TargetPenaltyRtnAmt,
			    OverdueAmt,
			    RealRtnAmt,
			    RealPenaltyRtnAmt,
			    RecStatus,
			    ReturnType,
			    TotalRtnAmt,
			    CurrPeriod,
			    TotalPeriod,
			    UpdBy,
			    UpdDT,
			    RecordState
			)
				SELECT 
				0,
				vdssccs.RefNo,
				@sNow AS CrtTimestamp,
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
				'A',
				vdssccs.ReturnType, -- added on 15/05/2020
				vdssccs.TotalRtnAmt,  -- added on 15/05/2020
				vdssccs.CurrPeriod, -- added on 15/05/2020
				vdssccs.TotalPeriod, -- added on 15/05/2020			
				vdssccs.UpdBy,
				@sNow AS UpdDT,
				'I'
				FROM @vDataSet_SetCashLoanSolution vdssccs
				WHERE vdssccs.RowID = 0
			--Edit part
			IF @pIsEditSolution = 'Y' BEGIN
			
				INSERT INTO #sCashLoanSolution
				(
				    RowID,
				    RefNo,
				    CrtTimestamp,
				    StartDate,
				    EndDate,
				    Solution,
				    Postpone,
				    SolutionExpDate,
				    SolutionStatus,
				    TargetRtnAmt,
				    TargetPenaltyRtnAmt,
				    OverdueAmt,
				    RealRtnAmt,
				    RealPenaltyRtnAmt,
				    RecStatus,
				    ReturnType,
				    TotalRtnAmt,
				    CurrPeriod,
				    TotalPeriod,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
				cls.RowID AS RowID,
				cls.RefNo,
				@sNow AS CrtTimestamp,
				vdssccs.StartDate,  -- added on 18/03/2020
				vdssccs.EndDate,  -- added on 18/03/2020
				vdssccs.Solution,
				vdssccs.Postpone,  -- added on 18/03/2020
				DATEADD(DAY, ISNULL(vdssccs.Postpone, 0), vdssccs.EndDate) ,
				vdssccs.SolutionStatus,
				vdssccs.TargetRtnAmt,  -- added on 18/03/2020
				vdssccs.TargetPenaltyRtnAmt,  -- added on 18/03/2020
				cls.OverdueAmt, -- added on 18/03/2020
				cls.RealRtnAmt,  -- added on 18/03/2020
				cls.RealPenaltyRtnAmt,
				CASE WHEN @pPage = 'SOLUTION' THEN vdssccs.RecStatus WHEN @pPage = 'CONTACT' THEN (CASE WHEN @sCount > 1 THEN 'T' ELSE 'A' END) END,
				vdssccs.ReturnType, -- added on 15/05/2020
				vdssccs.TotalRtnAmt,  -- added on 15/05/2020
				vdssccs.CurrPeriod, -- added on 15/05/2020
				vdssccs.TotalPeriod, -- added on 15/05/2020
				vdssccs.UpdBy,
				@sNow AS UpdDT,
				'U'
				FROM @vDataSet_SetCashLoanSolution vdssccs
				inner JOIN dbo.CashLoanSolution AS cls 
					ON vdssccs.RowID = cls.RowID
				WHERE vdssccs.RowID != 0

				SELECT @sIsUpdateStartDate = 'Y' 
				FROM dbo.CashLoanSolution AS cls 
				INNER JOIN #sCashLoanSolution AS scls 
				ON cls.RowID = scls.RowID
				WHERE 
				scls.RowID <> 0
				AND 
				(	
					scls.StartDate <> cls.StartDate				
				)
				
				
		
			END
			ELSE IF @pIsEditSolution = 'N' BEGIN 
			INSERT INTO #sCashLoanSolution
			(
			    RowID,
			    RefNo,
			    CrtTimestamp,
			    StartDate,
			    EndDate,
			    Solution,
			    Postpone,
			    SolutionExpDate,
			    SolutionStatus,
			    TargetRtnAmt,
			    TargetPenaltyRtnAmt,
			    OverdueAmt,
			    RealRtnAmt,
			    RealPenaltyRtnAmt,
			    RecStatus,
			    ReturnType,
			    TotalRtnAmt,
			    CurrPeriod,
			    TotalPeriod,
			    UpdBy,
			    UpdDT,
			    RecordState
			)
	
				SELECT 
				cls.RowID AS RowID,
				cls.refNo,
				cls.CrtTimestamp,
				cls.StartDate,  -- added on 18/03/2020
				cls.EndDate,  -- added on 18/03/2020
				vdssccs.Solution,
				vdssccs.Postpone,  -- added on 18/03/2020
				DATEADD(DAY, ISNULL(vdssccs.Postpone, 0), cls.EndDate) ,
				cls.SolutionStatus,
				cls.TargetRtnAmt,  -- added on 18/03/2020
				cls.TargetPenaltyRtnAmt,  -- added on 18/03/2020
				cls.OverdueAmt, -- added on 18/03/2020
				cls.RealRtnAmt,  -- added on 18/03/2020
				cls.RealPenaltyRtnAmt,  -- added on 18/03/2020
				CASE WHEN (SELECT COUNT(*) FROM @vDataSet_SetCashLoanSolution ) > 1 THEN 'T' ELSE 'A' END,
				cls.ReturnType, -- added on 15/05/2020
				cls.TotalRtnAmt,  -- added on 15/05/2020
				cls.CurrPeriod, -- added on 15/05/2020
				cls.TotalPeriod, -- added on 15/05/2020				
				vdssccs.UpdBy,
				@sNow AS UpdDT,
				'U'
				FROM @vDataSet_SetCashLoanSolution AS vdssccs
				inner JOIN dbo.CashLoanSolution AS cls 
					ON vdssccs.RowID = cls.RowID
				WHERE vdssccs.RowID != 0

			END

		
			IF @sHasNewRowID = 'Y' OR @sIsUpdateStartDate = 'Y' BEGIN
			-- 1.1 於方案成立前借的未還清MARKER
				IF @sHasNewRowID = 'Y' BEGIN
					SELECT TOP 1 @sStartDate = StartDate,
					@sRefNo = RefNo
					FROM #sCashLoanSolution
					WHERE RowID = 0
				END
				ELSE IF @sIsUpdateStartDate = 'Y' BEGIN
					SELECT TOP 1 @sStartDate = StartDate,
					@sRefNo = RefNo
					FROM #sCashLoanSolution
					WHERE RowID != 0
				END	

				INSERT INTO #sAgent_IOU
				(	
				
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
			
				mai.wRefNo,
				mai.wCurrCode,			
				mai.wOutstanding,
				mai.wOutstanding - mai.wFreezeAmt,
				mai.wFreezeAmt,	
				mai.wOutstanding * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1),
				mai.wOutstanding * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1) - mai.wFreezeAmt * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1),
				mai.wFreezeAmt * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1)
			FROM RollsMary.dbo.mAgentIOU mai WITH (NOLOCK)
			LEFT JOIN #sCurrRate_IOU scr 
				ON mai.wCurrCode = scr.CurrCode
			WHERE 
			mai.wRefNo = @sRefNo
			AND  DATEADD(DAY, mai.wCreditDay, mai.wCheckOutDateTime) <= @sStartDate
			AND mai.wOutstanding - mai.wFreezeAmt > 0 
	

			-- 1.2 計方案定立時總借貸
			;WITH cteOverDueAmt AS (
			SELECT RefNo, SUM(OverdueAmtHKD) AS OverdueAmtHKD FROM #sAgent_IOU
			GROUP BY RefNo
			)
			UPDATE scls
			SET OverdueAmt = coda.OverdueAmtHKD
			FROM #sCashLoanSolution AS scls 
			INNER JOIN cteOverDueAmt coda
			ON coda.RefNo = scls.RefNo
		


		END
		
		-- 改方案日期的話 , recal 還左幾錢
		IF (
			SELECT COUNT(*)  
			FROM #sCashLoanSolution AS scls 
			INNER JOIN dbo.CashLoanSolution AS cls 
			ON scls.RowID = cls.RowID
			WHERE 
			scls.RecordState = 'U' 
			AND (scls.SolutionExpDate <> scls.SolutionExpDate OR @sIsUpdateStartDate = 'Y')
			) 
		> 0 
		BEGIN

			
			INSERT INTO #sAllRtnIOU --現金借貸出哂所有returnType
			(
			    SolutionRID,
			    AmtHKD,
			    PenaltyRtnAmountHKD
			)
			SELECT 
			scls.RowID AS SolutionRID,
			SUM(eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)) AS RealRtnAmt,
			SUM(eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)) AS RealPenaltyRtnAmt
			FROM #sCashLoanSolution AS scls 
			INNER JOIN RollsMary.dbo.eIOUTran eit
			on eit.wRefNo = scls.RefNo
			LEFT JOIN #sCurrRate_IOU scr 
				ON eit.wCurrCode = scr.CurrCode			
			WHERE
             eit.wDate BETWEEN scls.StartDate AND scls.SolutionExpDate
			AND RIGHT(eit.wTranType, 1) = 'R'	
			GROUP BY scls.RowID

			UPDATE scls
			SET 
			scls.RealRtnAmt = ISNULL(sari.AmtHKD, 0 ),
			scls.RealPenaltyRtnAmt = ISNULL(sari.PenaltyRtnAmountHKD, 0)
			FROM #sCashLoanSolution AS scls 
			LEFT JOIN #sAllRtnIOU AS sari
				ON sari.SolutionRID = scls.RowID

		END
		
		-- 1.3 方案達標情況判定 (只有佢改過Postpone/EndDate, 先會做判定)
		
		UPDATE scls 
		SET scls.SolutionStatus = 
		CASE WHEN scls.SolutionExpDate >= @sToday THEN 'FOLLOWUP' 
		ELSE CASE WHEN scls.RealRtnAmt >= scls.TargetRtnAmt AND scls.RealPenaltyRtnAmt >= scls.TargetPenaltyRtnAmt 
		THEN 'SUCCESS' ELSE 'FAIL' END END
		FROM #sCashLoanSolution AS scls 
		INNER JOIN dbo.CashLoanSolution AS cls 
		ON scls.RowID = cls.RowID
		AND cls.SolutionExpDate <> scls.SolutionExpDate 
		WHERE scls.RowID != 0

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		SET @sJson = ''
				SELECT @sJson =
				( SELECT  scls.RowID,
                          scls.RefNo,
                          scls.CrtTimestamp,
                          scls.StartDate,
                          scls.EndDate,
                          scls.Solution,
                          scls.Postpone,
                          scls.SolutionExpDate,
                          scls.SolutionStatus,
                          scls.TargetRtnAmt,
                          scls.TargetPenaltyRtnAmt,
                          scls.OverdueAmt,
                          scls.RealRtnAmt,
                          scls.RealPenaltyRtnAmt,
                          scls.RecStatus,
                          scls.ReturnType,
                          scls.TotalRtnAmt,
                          scls.CurrPeriod,
                          scls.TotalPeriod,
                          scls.UpdBy,
                          scls.UpdDT,
                          scls.RecordState
						  FROM #sCashLoanSolution AS scls
						  FOR JSON PATH, INCLUDE_NULL_VALUES)

			
		INSERT INTO #sSolutionRowID ( RowID )
		EXEC spa.SetCashLoanSolution	@pBaseJson = @pBaseJson,             -- nvarchar(max)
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
			LEFT JOIN @vDataSet_SetCashLoanSolution AS  vdssccs
			ON scr.RowID = vdssccs.RowID
			WHERE vdssccs.RowID IS NULL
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

	
	IF OBJECT_ID('tempdb..#sCashLoanSolution') IS NOT NULL
        DROP TABLE #sCashLoanSolution;

	IF OBJECT_ID('tempdb..#sAgent_IOU') IS NOT NULL
        DROP TABLE #sAgent_IOU;

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
        DROP TABLE #sCurrRate_IOU;
	
	IF OBJECT_ID('tempdb..#sAllRtnIOU') IS NOT NULL
        DROP TABLE #sAllRtnIOU;

	IF OBJECT_ID('tempdb..#sSolutionRowID') IS NOT NULL
        DROP TABLE #sSolutionRowID;
		
END


GO
