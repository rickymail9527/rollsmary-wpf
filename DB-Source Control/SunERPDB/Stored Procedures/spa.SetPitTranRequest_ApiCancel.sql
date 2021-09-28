SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRequest_ApiCancel]
	/*
		exec [spa].[SetPitTranRequest_ApiCancel] 337, N'入錯DATA', 36000000010000, '2020-02-17 09:58:34.5887544', 'Y', 10, 0, 0, ''
	*/
    @pImportRID		BIGINT,
	@pCancelReason	NVARCHAR(2000), -- added on 08/04/2020
	@pUpdBy			BIGINT ,
	@pUpdDT			DATETIME2(7),
	@pIsReturnRID	CHAR(1),
    @pMainCompNo    INT,
    @pTestMode      INT, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT

AS
BEGIN
	 --SET NOCOUNT ON added to prevent extra result sets from
	 --interfering with SELECT statements.
	SET NOCOUNT ON;
    
    SET @pErrCode = 0;
    SET @pErrMsg  = '';
    

    DECLARE  
        @sBeginTranCount INT          = 0,               
        @sUpdDT          DATETIME2(7) = dbo.fnUTC8Now(),
		@sUUID			 VARCHAR(30) = '';

    SET @sBeginTranCount = @@trancount;
		
    BEGIN TRY
        IF @sBeginTranCount = 0 
        BEGIN
        	BEGIN TRAN
		
			SELECT @sUUID = UUID FROM dbo.PitTranRequest_Api
			WHERE ImportRID = @pImportRID

			UPDATE ptr
			SET 
			RecStatus = 'T',
			CancelReason = @pCancelReason, -- added on 08/04/2020
			UpdBy = @pUpdBy, 
			UpdDT = @sUpdDT
			FROM dbo.PitTranRequest_Api ptr
			WHERE ptr.UUID = @sUUID	

					
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
				   COMMIT;
		
			END	
		END
		
		IF (@pIsReturnRID = 'Y') BEGIN
				SELECT
				RowID
				FROM PitTranRequest_Api WHERE UUID = @sUUID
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
