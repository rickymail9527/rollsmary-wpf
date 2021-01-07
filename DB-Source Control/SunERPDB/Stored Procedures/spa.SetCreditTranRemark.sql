SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditTranRemark]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditTranRemark

	Remarks: 
	********
	

	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U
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
	@sThisTableName			VARCHAR(50) = 'CreditTranRemark', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sRecCount				INT = 0,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditTranRemark TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CreditTranRID		BIGINT,
		CrtTimestamp		DATETIME2(7),
		AmountHKD			NUMERIC(18,4),
		OutstandingHKD		NUMERIC(18,4),
		PenaltyHKD			NUMERIC(18,4),
		DayPassed			INT,
		Remark				NVARCHAR(500),
		IsSMS				CHAR(1),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7)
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



	INSERT INTO @vDataSet_SetCreditTranRemark
	(
	    RowID,
		CreditTranRID,
		CrtTimestamp,
		AmountHKD,
		OutstandingHKD,
		PenaltyHKD,
		DayPassed,
		Remark,
		IsSMS,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID,
		CreditTranRID,
		CrtTimestamp,
		AmountHKD,
		OutstandingHKD,
		PenaltyHKD,
		DayPassed,
		Remark,
		IsSMS,
		RecStatus,
		UpdBy,
		UpdDT
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID', 
		CreditTranRID		BIGINT			'$.CreditTranRID',
		CrtTimestamp		DATETIME2(7)	'$.CrtTimestamp',
		AmountHKD			NUMERIC(18,4)	'$.AmountHKD',
		OutstandingHKD		NUMERIC(18,4)	'$.OutstandingHKD',
		PenaltyHKD			NUMERIC(18,4)	'$.PenaltyHKD',
		DayPassed			INT				'$.DayPassed',
		Remark				NVARCHAR(500)	'$.Remark',
		IsSMS				CHAR(1)			'$.IsSMS',
		RecStatus			CHAR(1)			'$.RecStatus',
		UpdBy				BIGINT			'$.UpdBy',
		UpdDT				DATETIME2(7)	'$.UpdDT'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetCreditTranRemark SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetCreditTranRemark
			WHILE @sLoopStart <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetCreditTranRemark SET RowID = @sRowID WHERE wRowNum = @sLoopStart
                SET @sLoopStart = @sLoopStart + 1;
			END    		        

			INSERT INTO dbo.CreditTranRemark
			(
				RowID,
				CreditTranRID,
				CrtTimestamp,
				AmountHKD,
				OutstandingHKD,
				PenaltyHKD,
				DayPassed,
				Remark,
				IsSMS,
				RecStatus,
				UpdBy,
				UpdDT
			)
			SELECT
				RowID,
				CreditTranRID,
				@sUpdDt AS CrtTimestamp,
				AmountHKD,
				OutstandingHKD,
				PenaltyHKD,
				DayPassed,
				Remark,
				IsSMS,
				RecStatus,
				UpdBy,
				@sUpdDt AS UpdDT
			FROM @vDataSet_SetCreditTranRemark AS vdssctr

		END
		ELSE IF @pActionType = 'U' BEGIN
			
			UPDATE 
				ctr
            SET
				AmountHKD = tmp.AmountHKD,
				OutstandingHKD = tmp.OutstandingHKD,
				PenaltyHKD = tmp.PenaltyHKD,
				DayPassed = tmp.DayPassed,
				Remark = tmp.Remark,
				IsSMS = tmp.IsSMS,
				RecStatus = tmp.RecStatus, 
				UpdBy = tmp.UpdBy, 
				UpdDT = tmp.UpdDT
            FROM
            	dbo.CreditTranRemark ctr
            INNER JOIN
            	@vDataSet_SetCreditTranRemark tmp ON ctr.RowID = tmp.RowID

		END
		ELSE IF @pActionType = 'D' BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditTranRemark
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
