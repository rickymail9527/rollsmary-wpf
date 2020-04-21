SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetApi_FundInBPlayInfo] (
/*
	版面：E城電投確認完成後的處理的最後步驟

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC [spa].[SetApi_FundInBPlayInfo] @pAdmissionID = 10010410,      -- bigint
										@pMainCompNo = 34,             -- int
										@pTestMode = 0,				  -- int
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
	@pAdmissionID		BIGINT,
    @pMainCompNo		INT,
	@pTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF(@pAdmissionID > 0)
		BEGIN
			DECLARE @sEndPoint NVARCHAR(3000)

			SELECT @sEndPoint = wValue
			FROM RollsMary.dbo.mSysTable
			WHERE wItemCode = 'SCMv3_API_URL'

			EXEC RollsMary.spa.WriteApiLog @pCompNo = @pMainCompNo,                       -- int
					                        @pApiName = 'SUNERP_API_FundInBPlayInfo',                     -- varchar(50)
					                        @pQueryStr = @sEndPoint,                   -- nvarchar(max)
					                        @pPostData = N'',                   -- nvarchar(max)
					                        @pTranType = 'O',                   -- varchar(1)
					                        @pSrc = 'SUNERP',                   -- varchar(10)
					                        @pResponse = N'',                   -- nvarchar(max)
					                        @pFailCnt = 0,                      -- int
					                        @pReferRID = @pAdmissionID,                     -- bigint
					                        @pStatus = 'O',                      -- varchar(1)
					                        @pActionDt = NULL,					-- datetime2(7)
					                        @pType = '',                        -- varchar(10)
					                        @pRtnCode = @pErrCode OUTPUT,       -- int
					                        @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(2000)
			IF @pErrCode > 0 
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END
		ELSE
		BEGIN
			SET @pErrCode = '999'
			RAISERROR (N'AdmissionID Is Null Or Zero', 16, 1);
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
