SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanSolution]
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

	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetCashLoanSolution @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
									 @pJson = N'[{"RowID":0,"RefNo":"A146156","StartDate":"2015-11-30","EndDate":"2015-11-30","Solution":"方案:每月最少回１００,有多回多,每月11號致電。","Postpone":0,"SolutionExpDate":"2015-11-30","SolutionStatus":"SUCCESS","TargetRtnAmt":0.0000,"TargetPenaltyRtnAmt":0.0000,"OverdueAmt":0.0000,"RealRtnAmt":0.0000,"RealPenaltyRtnAmt":0.0000,"RecStatus":"A","ReturnType":"SINGLE","TotalRtnAmt":0.0000,"CurrPeriod":1,"TotalPeriod":1,"UpdBy":1000000000,"UpdDT":"2020-03-23T18:00:56.9202162","RecordState":"I"}]',
									 @pMainCompNo = 10,
									 @pIsReturnRID = 'Y',
									 @pErrCode = @pErrCode OUTPUT,
									 @pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT				= 0,
		@sThisTableName			VARCHAR(50)		= 'CashLoanSolution', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanSolution TABLE(
		RowNum					BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID					BIGINT, 
		RefNo					VARCHAR(15), 
		StartDate				DATE, 
		EndDate					DATE, 
		Solution				NVARCHAR(1000), 
		Postpone				INT, 
		SolutionExpDate			DATE, 
		SolutionStatus			VARCHAR(15), 
		TargetRtnAmt			NUMERIC(18,4), 
		TargetPenaltyRtnAmt		NUMERIC(18,4), 
		OverdueAmt				NUMERIC(22,4), 
		RealRtnAmt				NUMERIC(18,4), 
		RealPenaltyRtnAmt		NUMERIC(18,4), 
		RecStatus				CHAR(1), 
		ReturnType				VARCHAR(15), 
		TotalRtnAmt				NUMERIC(18,4), 
		CurrPeriod				INT, 
		TotalPeriod				INT, 
		UpdBy					BIGINT, 
		UpdDT					DATETIME2(7),
		RecordState				VARCHAR(1)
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
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'			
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
	    UpdDT,
		RecordState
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
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID					BIGINT			'$.RowID', 
		RefNo					VARCHAR(15)		'$.RefNo', 
		StartDate				DATE			'$.StartDate', 
		EndDate					DATE			'$.EndDate', 
		Solution				NVARCHAR(1000)	'$.Solution', 
		Postpone				INT				'$.Postpone', 
		SolutionExpDate			DATE			'$.SolutionExpDate', 
		SolutionStatus			VARCHAR(15)		'$.SolutionStatus', 
		TargetRtnAmt			NUMERIC(18,4)	'$.TargetRtnAmt', 
		TargetPenaltyRtnAmt		NUMERIC(18,4)	'$.TargetPenaltyRtnAmt', 
		OverdueAmt				NUMERIC(22,4)	'$.OverdueAmt', 
		RealRtnAmt				NUMERIC(18,4)	'$.RealRtnAmt', 
		RealPenaltyRtnAmt		NUMERIC(18,4)	'$.RealPenaltyRtnAmt', 
		RecStatus				CHAR(1)			'$.RecStatus', 
		ReturnType				VARCHAR(15)		'$.ReturnType', 
		TotalRtnAmt				NUMERIC(18,4)	'$.TotalRtnAmt', 
		CurrPeriod				INT				'$.CurrPeriod', 
		TotalPeriod				INT				'$.TotalPeriod', 
		UpdBy					BIGINT			'$.UpdBy', 
		UpdDT					DATETIME2(7)	'$.UpdDT',
		RecordState				VARCHAR(1)		'$.RecordState'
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
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanSolution))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanSolution WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CashLoanSolution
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
				SELECT 
                    @sRowID,
                    vdsscls.RefNo,
					@sUpdDt AS CrtTimestamp,
                    vdsscls.StartDate,
                    vdsscls.EndDate,
                    vdsscls.Solution,
                    vdsscls.Postpone,
                    vdsscls.SolutionExpDate,
                    vdsscls.SolutionStatus,
                    vdsscls.TargetRtnAmt,
                    vdsscls.TargetPenaltyRtnAmt,
                    vdsscls.OverdueAmt,
                    vdsscls.RealRtnAmt,
                    vdsscls.RealPenaltyRtnAmt,
                    vdsscls.RecStatus,
                    vdsscls.ReturnType,
                    vdsscls.TotalRtnAmt,
                    vdsscls.CurrPeriod,
                    vdsscls.TotalPeriod,
                    vdsscls.UpdBy,
                    @sUpdDt AS UpdDT
				FROM @vDataSet_SetCashLoanSolution vdsscls
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetCashLoanSolution SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanSolution where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					cls
				SET
					cls.StartDate = tmp.StartDate, 
					cls.EndDate = tmp.EndDate, 
					cls.Solution = tmp.Solution, 
					cls.Postpone = tmp.Postpone, 
					cls.SolutionExpDate = tmp.SolutionExpDate, 
					cls.SolutionStatus = tmp.SolutionStatus, 
					cls.TargetRtnAmt = tmp.TargetRtnAmt, 
					cls.TargetPenaltyRtnAmt = tmp.TargetPenaltyRtnAmt, 
					cls.OverdueAmt = tmp.OverdueAmt, 
					cls.RealRtnAmt = tmp.RealRtnAmt, 
					cls.RealPenaltyRtnAmt = tmp.RealPenaltyRtnAmt, 
					cls.RecStatus = tmp.RecStatus, 
					cls.ReturnType = tmp.ReturnType, 
					cls.TotalRtnAmt = tmp.TotalRtnAmt, 
					cls.CurrPeriod = tmp.CurrPeriod, 
					cls.TotalPeriod = tmp.TotalPeriod, 
					cls.UpdBy = tmp.UpdBy,
					cls.UpdDT = @sUpdDt
				FROM dbo.CashLoanSolution cls
				INNER JOIN @vDataSet_SetCashLoanSolution tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = cls.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanSolution where RowNum = @sLoopStart) = 'D' 
			BEGIN											
				--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
				-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 1;
				RAISERROR('Deleted operation is not allowed', 16, 1);
			END

			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCashLoanSolution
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
