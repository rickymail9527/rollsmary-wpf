SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetCreditApplicationChange]
	@pMainCompNo	INT,
    @pRowID  BIGINT,
	@pIsStateUpdate BIT,
	@pUUID VARCHAR(30) OUTPUT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sThisTableName     VARCHAR(50) = 'CreditApplicationActionLog' , -- For RowID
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
		IF @pIsStateUpdate = 1
		BEGIN
			SET @pUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'CA')
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
			INSERT INTO 
				dbo.CreditApplicationActionLog
				(RowID,
				CreditApplicationRID,
				CreditTranRID,
				RefNo,
				CurDateTime,	
				CreatedBy,
				AgentCodeIn,
				RecStatus,
				CreditType,
				EffectiveDate,
				CreditExpiryDate,
				AppliedAmt,
				CurrCode,
				AppliedReason,
				ExaminedReason,
				ExaminedDt,
				ExaminedBy,
				UpdDt,
				UpdBy,
				UUID,
				AppliedDt,
				AppliedBy,
				CageRemark,
				CageBy,
				CageDt,
				NoticeGrp)
			SELECT 
				RowID = @sRowID,
				CreditApplicationRID = c.RowID,
				CreditTranRID = c.CreditTranRID,
				RefNo = c.RefNo,
				CurDateTime = c.CurDateTime,	
				CreatedBy = c.CreatedBy,
				AgentCodeIn = c.AgentCodeIn,
				RecStatus = c.RecStatus,
				CreditType = c.CreditType,
				EffectiveDate = c.EffectiveDate,
				CreditExpiryDate = c.CreditExpiryDate,
				AppliedAmt = c.AppliedAmt,
				CurrCode = c.CurrCode,
				AppliedReason = c.AppliedReason,
				ExaminedReason = c.ExaminedReason,
				ExaminedDt = c.ExaminedDt,
				ExaminedBy = c.ExaminedBy,
				UpdDt = c.UpdDt,
				UpdBy = c.UpdBy,
				UUID = @pUUID,
				AppliedDt = c.AppliedDt,
				AppliedBy = c.AppliedBy,
				CageRemark = c.CageRemark,
				CageBy = c.CageBy,
				CageDt = c.CageDt,
				NoticeGrp = c.NoticeGrp
			FROM dbo.CreditApplication c
			WHERE c.RowID = @pRowID;
		END
		ELSE
		BEGIN
			DECLARE @sLatestActionLogID BIGINT = NULL
			SELECT TOP 1 @sLatestActionLogID = RowID FROM dbo.CreditApplicationActionLog WHERE CreditApplicationRID = @pRowID ORDER BY RowID DESC
			IF @sLatestActionLogID IS NULL
			BEGIN
				SET @pUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'CA')
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				INSERT INTO 
					dbo.CreditApplicationActionLog
					(RowID,
					CreditApplicationRID,
					CreditTranRID,
					RefNo,
					CurDateTime,	
					CreatedBy,
					AgentCodeIn,
					RecStatus,
					CreditType,
					EffectiveDate,
					CreditExpiryDate,
					AppliedAmt,
					CurrCode,
					AppliedReason,
					ExaminedReason,
					ExaminedDt,
					ExaminedBy,
					UpdDt,
					UpdBy,
					UUID,
					AppliedDt,
					AppliedBy,
					CageRemark,
					CageBy,
					CageDt,
					NoticeGrp)
				SELECT 
					RowID = @sRowID,
					CreditApplicationRID = c.RowID,
					CreditTranRID = c.CreditTranRID,
					RefNo = c.RefNo,
					CurDateTime = c.CurDateTime,	
					CreatedBy = c.CreatedBy,
					AgentCodeIn = c.AgentCodeIn,
					RecStatus = c.RecStatus,
					CreditType = c.CreditType,
					EffectiveDate = c.EffectiveDate,
					CreditExpiryDate = c.CreditExpiryDate,
					AppliedAmt = c.AppliedAmt,
					CurrCode = c.CurrCode,
					AppliedReason = c.AppliedReason,
					ExaminedReason = c.ExaminedReason,
					ExaminedDt = c.ExaminedDt,
					ExaminedBy = c.ExaminedBy,
					UpdDt = c.UpdDt,
					UpdBy = c.UpdBy,
					UUID = @pUUID,
					AppliedDt = c.AppliedDt,
					AppliedBy = c.AppliedBy,
					CageRemark = c.CageRemark,
					CageBy = c.CageBy,
					CageDt = c.CageDt,
					NoticeGrp = c.NoticeGrp
				FROM dbo.CreditApplication c
				WHERE c.RowID = @pRowID;
			END
			ELSE
			BEGIN
				UPDATE 
					actionLog
				SET
					CreditTranRID = c.CreditTranRID,
					RefNo = c.RefNo,
					CurDateTime = c.CurDateTime,	
					CreatedBy = c.CreatedBy,
					AgentCodeIn = c.AgentCodeIn,
					RecStatus = c.RecStatus,
					CreditType = c.CreditType,
					EffectiveDate = c.EffectiveDate,
					CreditExpiryDate = c.CreditExpiryDate,
					AppliedAmt = c.AppliedAmt,
					CurrCode = c.CurrCode,
					AppliedReason = c.AppliedReason,
					ExaminedReason = c.ExaminedReason,
					ExaminedDt = c.ExaminedDt,
					ExaminedBy = c.ExaminedBy,
					UpdDt = c.UpdDt,
					UpdBy = c.UpdBy,
					AppliedDt = c.AppliedDt,
					AppliedBy = c.AppliedBy,
					CageRemark = c.CageRemark,
					CageBy = c.CageBy,
					CageDt = c.CageDt,
					NoticeGrp = c.NoticeGrp
				FROM
					dbo.CreditApplicationActionLog actionLog
				INNER JOIN
					dbo.CreditApplication c
				ON actionlog.CreditApplicationRID = c.RowID
				WHERE 
					actionLog.RowID = @sLatestActionLogID
			END
		END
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
