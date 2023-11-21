SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.XXXXX @pTelebetTranDtlRID = 34000000010038,      -- bigint
												@pIsApproval = 'Y',
												@pIsApiSuccess = 'Y',
												@pIsUpdateSysStatus = 'N',
												@pUpdBy = 100000000,
												@pMainCompNo = 34,             -- int
												@pTestMode = 0,               -- int
												@pNonceToken = '',            -- varchar(64)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
CREATE PROCEDURE [spa].[SetTelebetPropsChipApprovalAfterCallApiFundInComplete]
(
	@pRefRID			BIGINT
	,@pRowID			BIGINT
	,@pIsApproval		VarChar(1)
	,@pIsApiSuccess		VarChar(1)
	,@pUpdBy			BIGINT
	,@pMainCompNo		INT
	,@pTestMode			INT = 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	,@pNonceToken		VarChar(64)
    ,@pErrCode			INT = 0 OUTPUT
    ,@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN

	--//============================================
	--//
	--//============================================	
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()
		
	DECLARE @input_SysStatus VARCHAR(1)
		,@input_ResponseStatus VARCHAR(1)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	--//============================================
	--//
	--//============================================	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF(@pRowID > 0)
		BEGIN

			SET @input_SysStatus ='I'
			SET @input_ResponseStatus ='I'


			IF @pIsApiSuccess = 'Y'
				BEGIN
					SET @input_ResponseStatus ='S'
				END
			ELSE IF @pIsApiSuccess = 'N'
				BEGIN
					SET @input_ResponseStatus ='F'
				END
		------------------------------------------------------------------
			IF @pIsApproval = 'Y'
				BEGIN
					IF EXISTS(SELECT 1
								FROM sunerp.dbo.TelebetPropsChipTran
								WHERE RowID = @pRowID
									AND SysStatus = 'S')
						BEGIN
								UPDATE sunerp.dbo.TelebetPropsChipTran
								SET  ResponseStatus = @input_ResponseStatus
									, UpdBy = @pUpdBy
									, UpdDT = @sUpdDt
								WHERE RowID = @pRowID
						END
				END
			ELSE IF @pIsApproval = 'N'
				BEGIN
					IF EXISTS(SELECT 1
								FROM sunerp.dbo.TelebetPropsChipTran
								WHERE RowID = @pRowID
									AND SysStatus = 'I')
						BEGIN
								UPDATE sunerp.dbo.TelebetPropsChipTran
								SET SysStatus = 'F'
									, ResponseStatus = @input_ResponseStatus
									, UpdBy = @pUpdBy
									, UpdDT = @sUpdDt
								WHERE RowID = @pRowID
						END
				END

		END

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	--//============================================
	--//
	--//============================================	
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
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	
		   

END


GO
