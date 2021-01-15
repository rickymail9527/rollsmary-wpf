SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranLimoStatusUpdate]
	@pOrderRID		BIGINT,
	@pLimoStatus 	VARCHAR(20),	-- status comes in 4 types: SCHEDULED --> P, COMPLETED --> C, CANCELLED --> T, FAILED --> R
	@pTestMode	INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode	INT = 0 OUTPUT,
	@pErrMsg	NVARCHAR(200) OUTPUT
	
AS
BEGIN
	SET NOCOUNT ON;
	-- TOASK: Any checking before Executing the whole SP?
	DECLARE	
		@sRequest				XML,	
		@sBeginTranCount		INT = 0
    
	SET @sBeginTranCount = @@trancount;

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		-- TODO: convert pLimoStatus inline in SELECT
		SET @sRequest = ''
		SELECT @sRequest = (
			SELECT
				ptl.RowID,
				ptl.CompNo,
				ptl.CageCodeIn,
				ptl.LimoTranNo,
				ptl.CrtTimestamp,
				ptl.BookingAgentCodeIn,
				ptl.CustType,
				ptl.ReferRID,
				ptl.CustName,
				ptl.BookingCustName,
				ptl.BookingTelNo,
				ptl.BookingDT,
				ptl.RequestUsrRID,
				ptl.Remark,
				CASE
					WHEN @pLimoStatus = 'New' THEN 'W'
					WHEN @pLimoStatus = 'SCHEDULED' THEN 'P'
					WHEN @pLimoStatus = 'COMPLETED' THEN 'C'
					WHEN @pLimoStatus = 'CANCELLED' THEN 'T'
					WHEN @pLimoStatus = 'FAILED' THEN 'R'
				END AS RecStatus,
				ptl.UUID,
				ptl.OrderRID,
				1000000000 AS UpdBy,
				ptl.UpdDT
			FROM dbo.PitTranLimo ptl
			WHERE ptl.OrderRID = @pOrderRID
			FOR XML RAW('Record'),
			ROOT('DataSet')
		);
		-- pMainCompNo is hard-coded to 10 for the following internal SP call
		EXEC spa.SetPitTranLimo @sRequest, 'U', 10, @pTestMode,'Y', NULL , @pErrCode OUTPUT, @pErrMsg OUTPUT

		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        	IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
        END
	END TRY
	BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
		
	END CATCH

END --  end of procedure

GO
