SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlSolution]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditControlSolution

	Remarks: 
	********
	

	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'CreditControlSolution', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditControlSolution TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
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
	);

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
		RealPenaltyRtnAmt,  -- added on 18/03/2020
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
		RowID, 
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
		RealPenaltyRtnAmt,  -- added on 18/03/2020
		ReturnType, -- added on 15/05/2020
		TotalRtnAmt,  -- added on 15/05/2020
		CurrPeriod, -- added on 15/05/2020
		TotalPeriod, -- added on 15/05/2020
		RecStatus,
		UpdBy,
		UpdDT,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID',
		CompNo				INT				'$.CompNo',
		CageCodeIn			VARCHAR(14)		'$.CageCodeIn',
		CrtTimestamp		DATETIME2(7)	'$.CrtTimestamp',
		AgentCodeIn			VARCHAR(14)		'$.AgentCodeIn',
		StartDate			DATE			'$.StartDate',
		EndDate				DATE			'$.EndDate',
		Solution			NVARCHAR(1000)	'$.Solution',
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

		RecStatus			CHAR(1)			'$.RecStatus',
		UpdBy				BIGINT			'$.UpdBy',
		UpdDt				DATETIME2(7)	'$.UpdDt',
		RecordState			VARCHAR(1)		'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditControlSolution))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditControlSolution WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.CreditControlSolution
					(
					    RowID, 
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
						UpdDT
					)
					SELECT
						@sRowID,
						CompNo,
						CageCodeIn,
					    @sUpdDt AS CrtTimestamp,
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
						@sUpdDt AS UpdDT

					FROM
						@vDataSet_SetCreditControlSolution
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditControlSolution SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlSolution where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ccs
					SET
					    StartDate = tmp.StartDate,  -- added on 18/03/2020
						EndDate = tmp.EndDate,  -- added on 18/03/2020
						Solution = tmp.Solution,
						Postpone = tmp.Postpone,  -- added on 18/03/2020
						SolutionExpDate = tmp.SolutionExpDate,
						SolutionStatus = tmp.SolutionStatus,
						TargetRtnAmt = tmp.TargetRtnAmt,  -- added on 18/03/2020
						TargetPenaltyRtnAmt = tmp.TargetPenaltyRtnAmt,  -- added on 18/03/2020
						OverdueAmt = tmp.OverdueAmt, -- added on 18/03/2020
						RealRtnAmt = tmp.RealRtnAmt,  -- added on 18/03/2020
						RealPenaltyRtnAmt = tmp.RealPenaltyRtnAmt,
						ReturnType = tmp.ReturnType, -- added on 15/05/2020
						TotalRtnAmt = tmp.TotalRtnAmt,  -- added on 15/05/2020
						CurrPeriod = tmp.CurrPeriod, -- added on 15/05/2020
						TotalPeriod = tmp.TotalPeriod, -- added on 15/05/2020
					    RecStatus = tmp.RecStatus,
						UpdBy = tmp.UpdBy,
						UpdDt = @sUpdDt

					FROM dbo.CreditControlSolution ccs
					INNER JOIN @vDataSet_SetCreditControlSolution tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ccs.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlSolution where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
							ccs
						SET
							RecStatus = 'T',
							UpdBy = tmp.UpdBy,
							UpdDt = @sUpdDt						
					FROM dbo.CreditControlSolution ccs
						INNER JOIN @vDataSet_SetCreditControlSolution tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ccs.RowID
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditControlSolution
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
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



END
GO
