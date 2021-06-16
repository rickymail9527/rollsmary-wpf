SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanRemoveExclude]
	/*
		exec [spa].[SetCashLoanRemoveExclude] 'A146157', 100000010000, 10, 0, 0, ''
	*/
    @pRefNo			VARCHAR(15),
	@pUpdBy			BIGINT,
    @pMainCompNo    INT,
    @pTestMode      INT, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;    
    SET @pErrCode = 0;
    SET @pErrMsg  = '';
        
	
    DECLARE  
        @sBeginTranCount	INT				= 0,               
        @sUpdDT				DATETIME2(7)	= dbo.fnUTC8Now(),  
		@sRefNo				VARCHAR(15)		= @pRefNo,
		@sUpdBy				BIGINT			= @pUpdBy,
		@sJson				NVARCHAR(MAX)

    SET @sBeginTranCount = @@trancount;
		
    BEGIN TRY
        IF @sBeginTranCount = 0 
        BEGIN
        	BEGIN TRAN
		
			SET @sJson = ''
			SELECT @sJson = (
				SELECT 
					clel.RowID,
					clel.RefNo,
					'T' AS RecStatus,
					@pUpdBy AS UpdBy,
					clel.UpdDT,
					'U' AS RecordState
				FROM dbo.CashLoanExcludeLst clel
				WHERE 
					clel.RefNo = @sRefNo
					AND clel.RecStatus = 'A'
				FOR JSON AUTO
				)
			
			EXEC spa.SetCashLoanExcludeLst @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
			                               @pJson = @sJson,                 -- nvarchar(max)
			                               @pMainCompNo = @pMainCompNo,     -- int
			                               @pIsReturnRID = 'Y',				-- char(1)
			                               @pErrCode = @pErrCode OUTPUT,	-- int
			                               @pErrMsg = @pErrMsg OUTPUT		-- nvarchar(200)
			
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
					
			IF @sBeginTranCount = 0 AND @@trancount > 0 
			BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
				   COMMIT;
			END	
		END
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			PRINT @pErrMsg  
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	
	
		END
		ELSE
			THROW
    END CATCH
END
GO
