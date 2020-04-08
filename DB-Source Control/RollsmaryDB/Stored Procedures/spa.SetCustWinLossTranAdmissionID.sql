SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustWinLossTranAdmissionID]
(
	/*
		版面：場面管理-->客人入場-->Call Api穫取到入場編號之後更新到eCustWinLossTran
			  OP#24349, 海外場館現場路址機

		DECLARE @sCustWinLossTranRID BIGINT = 10000000022153,
		@sAdmissionID BIGINT = 4,
		@sErrCode INT = 0,
		@sErrMsg NVARCHAR(200)

		EXEC spa.SetCustWinLossTranAdmissionID @pCustWinLossTranRID = @sCustWinLossTranRID,     -- bigint
											   @pAdmissionID = @sAdmissionID,            -- bigint
											   @pTestMode = 0,               -- int
											   @pErrCode = @sErrCode OUTPUT, -- int
											   @pErrMsg = @sErrMsg OUTPUT    -- nvarchar(200)


		SELECT @sErrCode, @sErrMsg
	*/
	@pCustWinLossTranRID BIGINT,
	@pAdmissionID BIGINT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0

	BEGIN TRY
		IF NOT EXISTS(SELECT 1 FROM dbo.eCustWinLossTran ecwt WITH (NOLOCK) WHERE ecwt.RowID = @pCustWinLossTranRID )
		BEGIN
			--Check CustWinLossTranRID validate
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_INVALID_CUSTWINLOSSTRANRID'
		END
		ELSE IF(ISNULL(@pAdmissionID,0) = 0)
		BEGIN
			--Check AdmissionID validate
			SET @pErrCode = 1002
			SET @pErrMsg = 'ERR_INVALID_ADMISSIONID'
		END
		ELSE
		BEGIN
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			UPDATE ecwt
			SET ecwt.wAdmissionID = @pAdmissionID, ecwt.wUpdDt = dbo.fnUTC8Now()
			FROM dbo.eCustWinLossTran ecwt
			WHERE ecwt.RowID = @pCustWinLossTranRID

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
GO
