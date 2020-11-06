SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetCreditControlNoticeChange]
	@pMainCompNo	INT,
    @pRowID  BIGINT,
	@pUUID VARCHAR(30) OUTPUT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sThisTableName     VARCHAR(50) = 'CreditControlNoticeActionLog' , -- For RowID
			@sRowID             BIGINT = 0, 
			@sBeginTranCount	INT = 0;
	SET @sBeginTranCount = @@trancount;
	SELECT  @pErrCode = 0 ,
			@pErrMsg = '';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;
		SET @pUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'CCN')
		EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
			INSERT INTO 
				dbo.CreditControlNoticeActionLog
				(
				    RowID,
				    CreditControlNoticeRID,
				    CompNo,
				    CageCodeIn,
				    CrtTimestamp,
				    AgentCodeIn,
				    NoticeGrp,
				    Notice,
				    NoticeDate,
				    ApprovalRemark,
				    ApprovalStatus,
				    ApprovedBy,
				    UpdBy,
				    UpdDT,
				    NoticeTitle,
				    ApproverSuggestion,
				    SupervisorSuggestion,
				    SupervisorStatus,
				    PresidentSuggestion,
					RecType,
					UUID
				)
			SELECT 
				@sRowID,
				c.RowID,
				c.CompNo,
				c.CageCodeIn,	
				c.CrtTimestamp,
				c.AgentCodeIn,
				c.NoticeGrp,
				c.Notice,
				c.NoticeDate,
				c.ApprovalRemark,
				c.ApprovalStatus,
				c.ApprovedBy,			
				c.UpdBy,
				c.UpdDT,
				c.NoticeTitle,
				c.ApproverSuggestion,
				c.SupervisorSuggestion,
				c.SupervisorStatus,
				c.PresidentSuggestion,
				c.RecType,
				@pUUID
			FROM dbo.CreditControlNotice c
			WHERE c.RowID = @pRowID;

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT;
		END;
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
				@xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
		SET @sErrorNum = ERROR_NUMBER();
		SET @sCatchErrorMessage = ERROR_MESSAGE();
		SET @xstate = XACT_STATE();
        

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END;
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0
		BEGIN
			IF @xstate <> 0
				ROLLBACK;

			-- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo,
									@pMainCompNo,
									'DB',
									'ERROR',
									@sProcedureName,
									@pErrMsg,
									@sRtnCodeLog OUTPUT,
									@sErrMessageLog OUTPUT;
		END;
		ELSE
			THROW;
	END CATCH;
END
GO
