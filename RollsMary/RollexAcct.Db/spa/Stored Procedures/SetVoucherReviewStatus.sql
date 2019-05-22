CREATE PROCEDURE [spa].[SetVoucherReviewStatus]
(
	@pRowID BIGINT = 0,
	@pIsReviewed VARCHAR(1),
	@pUpdateUserRid BIGINT=0,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
    DECLARE @sBeginTranCount INT = 0
    SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY

		UPDATE v
		SET wIsReviewed = @pIsReviewed,wReviewUpdBy = @pUpdateUserRid
		FROM [dbo].[GlVou] v
		WHERE V.RowID= @pRowID
	            	
    END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
			@sCatchErrorMessage NVARCHAR(4000), 
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
			@sCatchErrorMessage = ERROR_MESSAGE(), 
			@xstate = XACT_STATE(), 
			@sProcedureName = OBJECT_NAME(@@PROCID)
			
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
		END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END
	        
		-- Write Log
	  	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
