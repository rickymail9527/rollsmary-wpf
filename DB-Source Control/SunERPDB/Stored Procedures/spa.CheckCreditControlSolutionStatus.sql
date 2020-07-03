SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[CheckCreditControlSolutionStatus]
/*
	Description:
	************
	還MARKER時落QUEUE call 的SP
	- param 入 IOURefNo -> 去CreditControlSolutionRefIOU 拎番相關SOLUTION,
    - 計番 StartDate - now 還既錢 , 過左TARGET未
    - 過左TARGET -> UPDATE CreditControlSolution (status + RealRtnAmt + RealPenaltyRtnAmt), 未過 -> 只UPDATE ( RealRtnAmt + RealPenaltyRtnAmt )
	- Call SetCreditControlSolution

	OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)

	Remarks: 
	********
	
	Example Execution:
	******************

	DECLARE @pErrCode INT,
	@pErrMsg NVARCHAR(200);
	EXEC spa.CheckCreditControlSolutionStatus   @pIOURefNo = 'YS008951',                 -- varchar(15)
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

	1.1  去CreditControlSolutionRefIOU 拎番相關SOLUTION
	1.2  計番 StartDate - now 還既錢 , 過左TARGET未
	1.3  過左TARGET -> UPDATE CreditControlSolution (status + RealRtnAmt + RealPenaltyRtnAmt), 未過 -> 只UPDATE ( RealRtnAmt + RealPenaltyRtnAmt)
	1.4  Call SetCreditControlSolution
	1.5  Call SetCreditControlContact
	
	*/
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

	

	CREATE TABLE #sTmpCreditControlSolution(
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
	    UpdDT				DATETIME2(7)	
	)

	CREATE TABLE #sTmpCreditControlSolutionRefIOU (
		SolutionRID  BIGINT,
		IOURefNo	VARCHAR(15)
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


		-- 1.1 去CreditControlSolutionRefIOU 拎番相關SOLUTION
		INSERT INTO #sTmpCreditControlSolution
		(
			RowID,
			CompNo,
			CageCodeIn,
			CrtTimestamp,
			AgentCodeIn,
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
			ReturnType, -- added on 15/05/2020
			TotalRtnAmt,  -- added on 15/05/2020
			CurrPeriod, -- added on 15/05/2020
			TotalPeriod, -- added on 15/05/2020
			RecStatus,
			UpdBy,
			UpdDT
		)
		SELECT DISTINCT
			ccs.RowID,
			ccs.CompNo,
			ccs.CageCodeIn,
			ccs.CrtTimestamp,
			ccs.AgentCodeIn,
			ccs.StartDate,
			ccs.EndDate,
			ccs.Solution,
			ccs.Postpone,
			ccs.SolutionExpDate,
			ccs.SolutionStatus,
			ccs.TargetRtnAmt,
			ccs.TargetPenaltyRtnAmt,
			ccs.OverdueAmt,
			ccs.RealRtnAmt,
			ccs.RealPenaltyRtnAmt,
			ccs.ReturnType, -- added on 15/05/2020
			ccs.TotalRtnAmt,  -- added on 15/05/2020
			ccs.CurrPeriod, -- added on 15/05/2020
			ccs.TotalPeriod, -- added on 15/05/2020
			ccs.RecStatus,
			ccs.UpdBy,
			ccs.UpdDT
		FROM dbo.CreditControlSolution ccs
		INNER JOIN dbo.CreditControlSolutionRefIOU ccsri
			ON ccs.RowID = ccsri.SolutionRID
		WHERE
		ccs.RecStatus = 'A'
		AND
        ccsri.IOURefNo = @pIOURefNo

		INSERT INTO #sTmpCreditControlSolutionRefIOU
		(
			SolutionRID,
			IOURefNo
		)
		SELECT DISTINCT
		SolutionRID,
		IOURefNo
		FROM dbo.CreditControlSolutionRefIOU ccsri
		INNER JOIN	#sTmpCreditControlSolution stccs
			ON stccs.RowID = ccsri.SolutionRID

	

		-- 1.2 計番 StartDate - now 還既錢, 過左TARGET未
		INSERT INTO #sAllRtnIOU
		(
		    AmtHKD,
		    PenaltyRtnAmountHKD
		)
		SELECT 
		eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmtHKD,
		eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS PenaltyRtnAmountHKD
		FROM #sTmpCreditControlSolution stccs
		INNER JOIN #sTmpCreditControlSolutionRefIOU tccsri
			ON stccs.RowID = tccsri.SolutionRID
		INNER JOIN RollsMary.dbo.eIOUTran eit
			ON eit.wRefNo = tccsri.IOURefNo AND eit.wIOUType <> 'CH'
				AND RIGHT(eit.wTranType, 1) = 'R'	
				AND eit.wReturnType IN ('C', 'S', 'T')
		LEFT JOIN #sCurrRate_IOU scr 
			ON eit.wCurrCode = scr.CurrCode
		WHERE eit.wDate BETWEEN stccs.StartDate AND @sNowDate


		INSERT INTO #sAllRtnIOU
		(
		    AmtHKD,
		    PenaltyRtnAmountHKD
		)
		SELECT
		esit.wAmount * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS AmtHKD,
		esit.wPenaltyRtnAmount * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS PenaltyRtnAmountHKD
		FROM  #sTmpCreditControlSolution stccs
		INNER JOIN #sTmpCreditControlSolutionRefIOU tccsri
			ON stccs.RowID = tccsri.SolutionRID
		INNER JOIN RollsMary.dbo.eSpecialIOUTran esit
			ON esit.wRefNo = tccsri.IOURefNo AND esit.wIOUType <> 'CH'
				AND RIGHT(esit.wTranType, 1) = 'R'	
				AND esit.wReturnType IN ('C', 'S', 'T')
		LEFT JOIN #sCurrRate_IOU scr 
			ON esit.wCurrCode = scr.CurrCode
		WHERE esit.wDate BETWEEN stccs.StartDate AND @sNowDate



		-- 1.3 過左TARGET -> UPDATE CreditControlSolution (status + RealRtnAmt + RealPenaltyRtnAmt), 未過 -> 只UPDATE ( RealRtnAmt + RealPenaltyRtnAmt )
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
		FROM #sTmpCreditControlSolution stccs, cteSumRtnIOU csri

		-- 1.4  Call SetCreditControlSolution
		SET @sJson = ''
				SELECT @sJson =
				( SELECT  stccs.RowID,
						  stccs.CompNo,
						  stccs.CageCodeIn,
						  stccs.CrtTimestamp,
						  stccs.AgentCodeIn,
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
						  stccs.ReturnType, -- added on 15/05/2020
						  stccs.TotalRtnAmt,  -- added on 15/05/2020
						  stccs.CurrPeriod, -- added on 15/05/2020
						  stccs.TotalPeriod, -- added on 15/05/2020
						  stccs.RecStatus,
						  ccs.UpdBy,
						  @pUpdDT AS UpdDT,
						  'U' AS RecordState		
						  FROM #sTmpCreditControlSolution stccs
						  INNER JOIN dbo.CreditControlSolution ccs
							ON ccs.RowID = stccs.RowID
						  FOR JSON PATH, INCLUDE_NULL_VALUES)	
						  

		EXEC spa.SetCreditControlSolution @pBaseJson = @pBaseJson,             -- nvarchar(max)
										@pJson = @sJson,                 -- nvarchar(max)
										@pMainCompNo = @pMainCompNo,             -- int
										@pIsReturnRID = 'N',           -- char(1)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 1, 1);
		END;

		-- 1.5 
		SET @sJson = ''
		SELECT @sJson =
		( SELECT ccc.RowID ,
                 ccc.CompNo ,
                 ccc.CageCodeIn ,
                 ccc.CrtTimestamp ,
                 ccc.AgentCodeIn ,
                 ccc.ContactType ,
                 ccc.ContactDate ,
                 ccc.Response ,
                 ccc.Solution ,
                 ccc.Remark ,
                 ccc.NextFollowDate ,
                 ccc.RecStatus ,
                 ccc.UpdBy ,
                 @pUpdDT AS UpdDT ,
                 ccc.AppointmentStatus ,
                 ccc.AppointmentContactDate ,
                 ccc.AppointmentDate ,
                 ccc.AppointmentCount ,
                 ccc.SolutionExpDate ,
                 stccs.SolutionStatus , -- update SolutionStatus
                 ccc.ResponseStatus ,
                 ccc.CannotContactDate ,
                 ccc.IsNotice ,
                 ccc.IOUOutstanding ,
                 ccc.IOUOverdue ,
                 ccc.Penalty ,
                 ccc.IOUOutstandingF ,
                 ccc.IOUOutstandingY ,
                 ccc.DayPassed ,
				 ccc.SolutionRID, -- added on 02/03/2020
				 ccc.HaveSolution, -- added on 18/03/2020
				 ccc.PresidentAppointment,
                 'U' AS RecordState 
				 FROM #sTmpCreditControlSolution stccs
				 INNER JOIN dbo.CreditControlContact ccc
					ON ccc.SolutionRID = stccs.RowID
			FOR JSON PATH, INCLUDE_NULL_VALUES)
			
 
				
		EXEC spa.SetCreditControlContact @pBaseJson = @pBaseJson ,             -- nvarchar(max)
				                            @pJson = @sJson ,                 -- nvarchar(max)
				                            @pMainCompNo = @pMainCompNo ,             -- int
				                            @pIsReturnRID = 'N' ,           -- char(1)
				                            @pErrCode = @pErrCode OUTPUT , -- int
				                            @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;	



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
	IF OBJECT_ID('tempdb..#sTmpCreditControlSolution') IS NOT NULL
		DROP TABLE #sTmpCreditControlSolution
	IF OBJECT_ID('tempdb..#sTmpCreditControlSolutionRefIOU') IS NOT NULL
			DROP TABLE #sTmpCreditControlSolutionRefIOU
	IF OBJECT_ID('tempdb..#sAllRtnIOU') IS NOT NULL
		DROP TABLE #sAllRtnIOU
		
		

END
GO
