SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTeleBetExtGroupApprovalFundInComplete](
/*
	版面：E城出碼電投部分團M確認完成

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetProcessTeleBetExtGroupApprovalFundInComplete @pTelebetTranDtlRID = 34000000010038,      -- bigint
														@pResponseStatus = 'S',
														@pMainCompNo = 34,             -- int
														@pTestMode = 0,               -- int
														@pNonceToken = '',            -- varchar(64)
														@pErrCode = @pErrCode OUTPUT, -- int
														@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
	@pTelebetTranDtlRID BIGINT,
	@pResponseStatus	CHAR(1),
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken		VARCHAR(64), 
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF(@pTelebetTranDtlRID > 0)
		BEGIN
			UPDATE ttd 
			SET ttd.ResponseStatus = @pResponseStatus,
				ttd.UpdDT = @sUpdDt
			FROM dbo.TelebetTranDtl ttd
			WHERE ttd.RowID = @pTelebetTranDtlRID

			IF(@pResponseStatus = 'S')
			BEGIN
				UPDATE tt
				SET tt.SysStage = '303',
					tt.UpdDT = @sUpdDt
				FROM dbo.TelebetTran tt
				INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = tt.AdmissionID
				WHERE ttd.RowID = @pTelebetTranDtlRID AND
					  ttd.SysStatus =  'C' AND
					  tt.SysStage = '302'
			END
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
