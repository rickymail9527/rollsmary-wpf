SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditApprover]

	/*
	DECLARE 
		@pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetCreditApprover 
					@pJson = N'[{"RowID":0, 
									"UserID":10000010124
									"RecStatus":"A",
									"ApproverType":"APPROVER",
									"RecordState":"I"}]',
                     @pMainCompNo = 10,             -- int	
					 @pUpdBy = 10000010124,
					 @pTestMode = 0,
                     @pErrCode = @pErrCode OUTPUT, -- int
                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	--*/
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@pTestMode		INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE 
		@sBeginTranCount INT = 0,
		@sApproverJson	NVARCHAR(MAX)

	DECLARE @sDataSet_SetApprover TABLE
	(
		RowID BIGINT,
		UserID BIGINT,
		RecStatus CHAR(1),
		ApproverType VARCHAR(20),
		RecordState CHAR(1) 
	)
	
	INSERT INTO @sDataSet_SetApprover(
		RowID,
		UserID,
		RecStatus,
		ApproverType,
		RecordState
	)
	SELECT  
        RowID,		
		UserID,
		RecStatus,
		ApproverType,
		RecordState
    FROM OPENJSON(@pJson) WITH 
	(
		RowID			BIGINT '$.RowID', 
		UserID			BIGINT '$.UserID',
		RecStatus		CHAR '$.RecStatus',
		ApproverType	VARCHAR(20) '$.ApproverType',
		RecordState		CHAR(1) '$.RecordState'
	)
	
    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
			
		SELECT @sApproverJson = 
			(
				SELECT 
                    sdssa.RowID,
					'CREDITNOTICEV2' AS GroupType,
                    sdssa.UserID,
                    sdssa.RecStatus,
                    sdssa.ApproverType,
                    sdssa.RecordState 
				FROM @sDataSet_SetApprover sdssa
				FOR JSON PATH
			)

		EXEC spa.SetApprover @pJson = @sApproverJson,                 -- nvarchar(max)
		                     @pMainCompNo = @pMainCompNo,             -- int
		                     @pUpdBy = @pUpdBy,                  -- bigint
		                     @sTestMode = @pTestMode,               -- int
		                     @pErrCode = @pErrCode OUTPUT, -- int
		                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0 
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END
		
       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
			BEGIN
                ROLLBACK;
			END
            ELSE
			BEGIN
                COMMIT;
			END
        END
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
END
GO
