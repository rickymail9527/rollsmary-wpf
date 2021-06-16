SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[CheckCashLoanSolutionStatus]
/*
	Description:
	************
	還MARKER時落QUEUE call 的SP
    - 計番 StartDate - now 還既錢 , 過左TARGET未
    - 過左TARGET -> UPDATE CashLoanSolution (status + RealRtnAmt + RealPenaltyRtnAmt), 未過 -> 只UPDATE ( RealRtnAmt + RealPenaltyRtnAmt )
	- Call SetCashLoanSolution

	OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)

	Remarks: 
	********
	
	Example Execution:
	******************

	DECLARE @pErrCode INT,
	@pErrMsg NVARCHAR(200);
	EXEC spa.CheckCashLoanSolutionStatus   @pIOURefNo = 'YS008951',                 -- varchar(15)
												@pBaseJson = N'{"TestMode":0,"NonceToken":""}',                -- nvarchar(max)
												@pUpdBy = 1000000000,                     -- bigint
												@pUpdDT = '2020-03-23 09:07:12', -- datetime2(7)
												@pMainCompNo = 10,                -- int
												@pIsReturnRID = 'N',              -- char(1)
												@pErrCode = @pErrCode OUTPUT,    -- int
												@pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)

	*/
    @pIOURefNo		VARCHAR(15),
	@pBaseJson		NVARCHAR(MAX),
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
	)
	*/

	/*
	0.1 Declare Variables
	0.2 Declare Tables 


	1.1  計番 StartDate - now 還既錢 , 過左TARGET未
	1.2  過左TARGET -> UPDATE CashLoanSolution (status + RealRtnAmt + RealPenaltyRtnAmt), 未過 -> 只UPDATE ( RealRtnAmt + RealPenaltyRtnAmt)
	1.3  Call SetCashLoanSolution

	
	*/

	--DECLARE
	--@pIOURefNo		VARCHAR(15) = 'H138373',
	--@pBaseJson		NVARCHAR(MAX)=N'{"TestMode":0,"NonceToken":""}',         
	--@pUpdBy			BIGINT = 1000000000,     
	--@pUpdDT			DATETIME2(7) = '2020-03-23 09:07:12', 
 --   @pMainCompNo	INT = 10,
	--@pIsReturnRID	CHAR(1) = 'Y',
 --   @pErrCode		INT = 0 ,
 --   @pErrMsg		NVARCHAR(200) = ''

	-- 0.1 Declare Variables
	DECLARE
	@sBeginTranCount			INT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test 
	@sNonceToken				VARCHAR(64),
	@sNowDate  DATE = CAST(dbo.fnUTC8Now() AS DATE),
	@sJson						NVARCHAR(MAX);

	-- 0.2 Declare Tables 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	

	CREATE TABLE #sTmpCashLoanSolution(
		RowID  BIGINT,
		RefNo  varchar(15),
		CrtTimestamp  datetime2(7),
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
	)


	-- iouTran + special iouTran
	CREATE TABLE #sAllRtnIOU(
		AmtHKD				NUMERIC(18,4),
		PenaltyRtnAmountHKD NUMERIC(18,4)
	)

	-- base Json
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


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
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
		FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @pUpdDT)


		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		
		
		INSERT INTO #sTmpCashLoanSolution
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
		    UpdDT
		)
		SELECT cls.RowID,
               cls.RefNo,
               cls.CrtTimestamp,
               cls.StartDate,
               cls.EndDate,
               cls.Solution,
               cls.Postpone,
               cls.SolutionExpDate,
               cls.SolutionStatus,
               cls.TargetRtnAmt,
               cls.TargetPenaltyRtnAmt,
               cls.OverdueAmt,
               cls.RealRtnAmt,
               cls.RealPenaltyRtnAmt,
               cls.RecStatus,
               cls.ReturnType,
               cls.TotalRtnAmt,
               cls.CurrPeriod,
               cls.TotalPeriod,
               cls.UpdBy,
               cls.UpdDT FROM dbo.CashLoanSolution AS cls
		WHERE cls.RefNo = @pIOURefNo
		AND cls.RecStatus = 'A'
	
		-- 1.1 計番 StartDate - now 還既錢, 過左TARGET未
		INSERT INTO #sAllRtnIOU
		(
		    AmtHKD,
		    PenaltyRtnAmountHKD
		)
		SELECT 
		eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmtHKD,
		eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS PenaltyRtnAmountHKD
		FROM #sTmpCashLoanSolution stccs
		INNER JOIN RollsMary.dbo.eIOUTran eit
			ON eit.wRefNo = stccs.RefNo AND eit.wIOUType = 'CH'
				AND RIGHT(eit.wTranType, 1) = 'R'	
				AND eit.wReturnType IN ('C', 'S', 'T')
		LEFT JOIN #sCurrRate_IOU scr 
			ON eit.wCurrCode = scr.CurrCode
		WHERE eit.wDate BETWEEN stccs.StartDate AND @sNowDate

		
		-- 1.2 過左TARGET -> UPDATE CashLoanSolution (status + RealRtnAmt + RealPenaltyRtnAmt), 未過 -> 只UPDATE ( RealRtnAmt + RealPenaltyRtnAmt )
		;WITH cteSumRtnIOU AS (
			SELECT 
			SUM(AmtHKD) AS RealRtnAmt,
			SUM(PenaltyRtnAmountHKD) AS RealPenaltyRtnAmt
			FROM #sAllRtnIOU
		)
		UPDATE stccs
		SET 
		SolutionStatus =  CASE WHEN csri.RealRtnAmt >= stccs.TargetRtnAmt AND csri.RealPenaltyRtnAmt >= stccs.TargetPenaltyRtnAmt 
							THEN 'SUCCESS' 
							ELSE 'FOLLOWUP' END,
		stccs.RealRtnAmt = csri.RealRtnAmt,
		stccs.RealPenaltyRtnAmt = csri.RealPenaltyRtnAmt
		FROM #sTmpCashLoanSolution AS  stccs, cteSumRtnIOU csri

		-- 1.4  Call SetCashLoanSolution
		SET @sJson = ''
				SELECT @sJson =
				( SELECT  stccs.RowID,
                          stccs.RefNo,
                          stccs.CrtTimestamp,
                          stccs.StartDate,
                          stccs.EndDate,
                          stccs.Solution,
                          stccs.Postpone,
                          stccs.SolutionExpDate,
                          stccs.SolutionStatus,
                          stccs.TargetRtnAmt,
                          stccs.TargetPenaltyRtnAmt,
                          stccs.OverdueAmt,
                          ISNULL(stccs.RealRtnAmt, 0 ) AS RealRtnAmt,
						  ISNULL(stccs.RealPenaltyRtnAmt, 0 ) AS RealPenaltyRtnAmt,
                          stccs.RecStatus,
                          stccs.ReturnType,
                          stccs.TotalRtnAmt,
                          stccs.CurrPeriod,
                          stccs.TotalPeriod,
                          cls.UpdBy,
                          @pUpdDT AS UpdDT	,
						   'U' AS RecordState	
						  FROM #sTmpCashLoanSolution AS stccs
						  INNER JOIN dbo.CashLoanSolution AS cls 
						  ON cls.RowID = stccs.RowID
						  FOR JSON PATH, INCLUDE_NULL_VALUES)
						 
		IF @sJson IS NOT NULL 
		BEGIN
		EXEC spa.SetCashLoanSolution @pBaseJson = @pBaseJson,             -- nvarchar(max)
										@pJson = @sJson,                 -- nvarchar(max)
										@pMainCompNo = @pMainCompNo,             -- int
										@pIsReturnRID = 'N',           -- char(1)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 1, 1);
		END;
		END
	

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

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
	IF OBJECT_ID('tempdb..#sTmpCashLoanSolution') IS NOT NULL
		DROP TABLE #sTmpCashLoanSolution
	IF OBJECT_ID('tempdb..#sAllRtnIOU') IS NOT NULL
		DROP TABLE #sAllRtnIOU
		
		

END
GO
