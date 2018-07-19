SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[UpdateMSYSValueByRowID]
	@pMainCompNo INT,
	@pYearMth VARCHAR(6),
	@pUserLineGrp VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pRowId BIGINT, 
	@pValue NVARCHAR(3000),
	@pErrMsg VARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		IF (SELECT COUNT(*) FROM eSettleTran 
				WHERE wLocationGrp = @pLocationGrp AND (ISNULL(@pUserLineGrp,'')='' OR wSettleLineGrp = @pUserLineGrp) AND wYearMth = @pYearMth) > 0
		BEGIN
			SET @pErrMsg = 'global_msgInfoInvalidPeriod';
			RETURN;
		END

		UPDATE mSysTable SET wValue = @pValue WHERE RowID = @pRowId

		SET @pErrMsg = 'OK';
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
			
		--IF ISNULL(@pErrCode, 0) = 0 BEGIN
		--	SET @pErrCode = 999;
		--END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
		--IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
		--	ROLLBACK;
		--END
	        
		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
