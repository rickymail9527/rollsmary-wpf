SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SetPitTranRequest_ApiCancel]
	/*
		exec [apiSet].[SetPitTranRequest_ApiCancel] '546,547', N'Cancel Reason' 0, ''
	*/
    @pImportRID		VARCHAR(2000),
	@pCancelReason	NVARCHAR(2000),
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
		@sMainCompNo     INT		  = 99

    SET @sBeginTranCount = @@trancount;
		
	CREATE TABLE #sImportLst (
	ImportRID  BIGINT
	)
    BEGIN TRY
        IF @sBeginTranCount = 0 
        BEGIN
	
        	BEGIN TRAN		
		
			INSERT INTO #sImportLst
			(
			    ImportRID
			)
			SELECT value  FROM STRING_SPLIT(@pImportRID, ',')
			
			UPDATE ptr
			SET 
			RecStatus = 'T',
			CancelReason = @pCancelReason,
			UpdBy = 1000000000,
			UpdDT = @sUpdDT
			FROM dbo.PitTranRequest_Api ptr
			INNER JOIN #sImportLst sil 
			ON ptr.ImportRID = sil.ImportRID


					
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				   COMMIT;		
			END	
		END
				
		SELECT
		COUNT(1) AS RecCount
		FROM #sImportLst 
		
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
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	
	
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sImportLst') IS NOT NULL 
		DROP TABLE #sImportLst
END


GO
