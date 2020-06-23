SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlSolutionUpdate]
/*
	Description:
	************
	當方案完結時JOB 判方案達標情況

	- 拎哂到期既SOLUTION
	- UPDATE STATUS
	- call 番 SetCreditControlSolution


	Remarks: 
	********
	
	Example Execution:
	******************
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200)
	EXEC [spa].[SetCreditControlSolutionUpdate] @pMainCompNo = 10,             -- int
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
	1.3 call 番 SetCreditControlSolution
	1.4 Call SetCreditControlContact

	*/

	-- 0.1 Declare Variables
	DECLARE
	@sBeginTranCount		INT = 0,
	@sNowDate				DATE = CAST(dbo.fnUTC8Now() AS DATE),
	@sBaseJson				NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
	@sUpdBy					BIGINT = 1000000000,
	@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
	@sJson					NVARCHAR(MAX)


	-- 	0.2 Declare Tables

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



	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	-- 1.1 拎哂到期既SOLUTION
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
		ccs.SolutionExpDate < DATEADD(DAY, -1, @sNowDate) -- 尋日過左期先處理
		AND 
		ccs.SolutionStatus = 'FOLLOWUP'



		-- 1.2 UPDATE STATUS
		-- 每次還MARKER, 已經計左 , RealRtnAmt, RealPenaltyRtnAmt 唔洗計
		UPDATE stccs
		SET 
		SolutionStatus = CASE WHEN stccs.RealRtnAmt >= stccs.TargetRtnAmt AND stccs.RealPenaltyRtnAmt >= stccs.TargetPenaltyRtnAmt 
							THEN 'SUCCESS' 
							ELSE 'FAIL' END
		FROM #sTmpCreditControlSolution stccs


		
		

		IF (SELECT COUNT(*) FROM #sTmpCreditControlSolution) > 0 
		BEGIN

		-- 1.3 Call SetCreditControlSolution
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
							  @sUpdDT AS UpdDT,
							  'U' AS RecordState		
							  FROM #sTmpCreditControlSolution stccs
							  INNER JOIN dbo.CreditControlSolution ccs
								ON ccs.RowID = stccs.RowID
							  FOR JSON PATH, INCLUDE_NULL_VALUES)

		

			EXEC spa.SetCreditControlSolution @pBaseJson = @sBaseJson,             -- nvarchar(max)
											@pJson = @sJson,                 -- nvarchar(max)
											@pMainCompNo = @pMainCompNo,             -- int
											@pIsReturnRID = 'N',           -- char(1)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 1, 1);
			END;

		


			-- 1.4 Call SetCreditControlContact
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
					 @sUpdDT AS UpdDT ,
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
			
		
		
			EXEC spa.SetCreditControlContact @pBaseJson = @sBaseJson ,             -- nvarchar(max)
												@pJson = @sJson ,                 -- nvarchar(max)
												@pMainCompNo = @pMainCompNo ,             -- int
												@pIsReturnRID = 'N' ,           -- char(1)
												@pErrCode = @pErrCode OUTPUT , -- int
												@pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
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


	IF OBJECT_ID('tempdb..#sTmpCreditControlSolution') IS NOT NULL
		DROP TABLE #sTmpCreditControlSolution


END
GO
