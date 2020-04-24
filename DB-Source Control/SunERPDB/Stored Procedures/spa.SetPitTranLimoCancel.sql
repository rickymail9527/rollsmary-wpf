SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranLimoCancel]
	@pPitTranLimoRID BIGINT,
	@pOrderRID		BIGINT, -- for api setCancelRequestOrder
	@pUpdBy			BIGINT,
	@pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID	CHAR(1) = 'Y',-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE	
		@sRequest				XML,	
		@sBeginTranCount		INT = 0,
		@sUpdDT					DATETIME2 = dbo.fnUTC8Now();
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY


	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
		IF (SELECT COUNT(ptl.RowID) FROM dbo.PitTranLimo ptl WHERE ptl.RowID = @pPitTranLimoRID AND (ptl.RecStatus <> 'P' AND ptl.RecStatus <> 'W')) > 0 BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'操作處理中，不能取消'
		RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sRequest = ''
		SELECT @sRequest = (
			SELECT 
			ptl.RowID,
			ptl.CompNo,
			ptl.CageCodeIn,
			ptl.LimoTranNo,
			ptl.BookingAgentCodeIn,
			ptl.CustType,
			ptl.ReferRID,
			ptl.CustName,
			ptl.BookingCustName,
			ptl.BookingTelNo,
			ptl.BookingDT,
			ptl.RequestUsrRID,
			ptl.Remark,
			'T' AS RecStatus,
			ptl.UUID,
			ptl.OrderRID,
			@pUpdBy AS UpdBy,
			@sUpdDT AS UpdDT
			FROM dbo.PitTranLimo ptl
			WHERE ptl.RowID = @pPitTranLimoRID
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);

		
	 EXEC spa.SetPitTranLimo @pXML = @sRequest,                 -- xml
	                         @pActionType = 'U',            -- char(1)
	                         @pMainCompNo = @pMainCompNo,             -- int
	                         @pTestMode = @pTestMode,               -- int
	                         @pIsReturnRID = @pIsReturnRID,           -- char(1)
	                         @pNonceToken = '',            -- varchar(64)
	                         @pErrCode = @pErrCode OUTPUT, -- int
	                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	 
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
			 PRINT @pErrMsg         
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;	
		END
		ELSE
			THROW
    END CATCH


END







GO
