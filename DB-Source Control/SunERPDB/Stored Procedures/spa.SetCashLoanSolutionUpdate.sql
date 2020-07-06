SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanSolutionUpdate]
/*
	Description:
	************
	現金借貸 -> 當方案完結時JOB 判方案達標情況

	- 拎哂到期既SOLUTION
	- UPDATE STATUS
	- call 番 SetCashLoanSolution

	Remarks: 
	********
	
	Example Execution:
	******************
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200)
	EXEC [spa].[SetCashLoanSolutionUpdate] @pMainCompNo = 10,             -- int
			                                    @pTestMode = 0,               -- int
			                                    @pNonceToken = '',            -- varchar(64)
			                                    @pErrCode = @pErrCode OUTPUT, -- int
			                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

	*/
	@pMainCompNo	INT,
	@pTestMode		INT,
	@pNonceToken	VARCHAR(64),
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


	1.1 拎哂到期既SOLUTION
	1.2 UPDATE STATUS
	1.3 call 番 SetCashLoanSolution
	

	*/

	-- 0.1 Declare Variables
	DECLARE
	@sBeginTranCount		INT = 0,
	@sNowDate				DATE = CAST(dbo.fnUTC8Now() AS DATE),
	@sBaseJson				NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
	@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
	@sJson					NVARCHAR(MAX)


	-- 	0.2 Declare Tables

	CREATE TABLE #sTmpCashLoanSolution(
		RowID				BIGINT, 
		RefNo			VARCHAR(15),
		CrtTimestamp		DATETIME2(7),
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
		RecStatus			CHAR(1),
		-- OP# 38519  分期方案管理
		ReturnType			VARCHAR(15), -- added on 15/05/2020
		TotalRtnAmt			NUMERIC(18,4),  -- added on 15/05/2020
		CurrPeriod			INT, -- added on 15/05/2020
		TotalPeriod			INT, -- added on 15/05/2020
		--
		
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7)	
	)



	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	-- 1.1 拎哂到期既SOLUTION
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
			ReturnType, -- added on 15/05/2020
			TotalRtnAmt,  -- added on 15/05/2020
			CurrPeriod, -- added on 15/05/2020
			TotalPeriod, -- added on 15/05/2020
			
			UpdBy,
			UpdDT
		)
		SELECT DISTINCT
			cls.RowID,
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
			cls.ReturnType, -- added on 15/05/2020
			cls.TotalRtnAmt,  -- added on 15/05/2020
			cls.CurrPeriod, -- added on 15/05/2020
			cls.TotalPeriod, -- added on 15/05/2020
			cls.UpdBy,
			cls.UpdDT
		FROM dbo.CashLoanSolution AS cls 
		WHERE
		cls.SolutionExpDate < DATEADD(DAY, -1, @sNowDate) -- 尋日過左期先處理
		AND 
		cls.SolutionStatus = 'FOLLOWUP'



		-- 1.2 UPDATE STATUS
		-- 每次還MARKER, 已經計左 , RealRtnAmt, RealPenaltyRtnAmt 唔洗計
		UPDATE stccs
		SET 
		SolutionStatus = CASE WHEN stccs.RealRtnAmt >= stccs.TargetRtnAmt AND stccs.RealPenaltyRtnAmt >= stccs.TargetPenaltyRtnAmt 
							THEN 'SUCCESS' 
							ELSE 'FAIL' END
		FROM #sTmpCashLoanSolution stccs


		
		

		IF (SELECT COUNT(*) FROM #sTmpCashLoanSolution) > 0 
		BEGIN

		-- 1.3 Call SetCashLoanSolution
			SET @sJson = ''
					SELECT @sJson =
					( SELECT  stcls.RowID,
							  stcls.RefNo,
							  stcls.CrtTimestamp,
							  stcls.StartDate,
							  stcls.EndDate,
							  stcls.Solution,
							  stcls.Postpone,
							  stcls.SolutionExpDate,
							  stcls.SolutionStatus,
							  stcls.TargetRtnAmt,
							  stcls.TargetPenaltyRtnAmt,
							  stcls.OverdueAmt,
							  ISNULL(stcls.RealRtnAmt, 0 ) AS RealRtnAmt,
							  ISNULL(stcls.RealPenaltyRtnAmt, 0 ) AS RealPenaltyRtnAmt,
							  stcls.RecStatus,
							  stcls.ReturnType, -- added on 15/05/2020
							  stcls.TotalRtnAmt,  -- added on 15/05/2020
							  stcls.CurrPeriod, -- added on 15/05/2020
							  stcls.TotalPeriod, -- added on 15/05/2020
							  ccs.UpdBy,
							  @sUpdDT AS UpdDT,
							  'U' AS RecordState		
							  FROM #sTmpCashLoanSolution stcls
							  INNER JOIN dbo.CashLoanSolution ccs
								ON ccs.RowID = stcls.RowID
							  FOR JSON PATH, INCLUDE_NULL_VALUES)

		

			EXEC spa.SetCashLoanSolution @pBaseJson = @sBaseJson,             -- nvarchar(max)
											@pJson = @sJson,                 -- nvarchar(max)
											@pMainCompNo = @pMainCompNo,             -- int
											@pIsReturnRID = 'N',           -- char(1)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 1, 1);
			END;

		

		END;



		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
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


	IF OBJECT_ID('tempdb..#sTmpCashLoanSolution') IS NOT NULL
		DROP TABLE #sTmpCashLoanSolution


END
GO
