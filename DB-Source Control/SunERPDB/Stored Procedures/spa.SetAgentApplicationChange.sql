SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentApplicationChange]
	@pRecTypeKey INT,
	@pMainCompNo	INT,
    @pRowID  BIGINT,
	@pAppRID BIGINT,
	@pIsStateUpdate BIT,
	@pUUID VARCHAR(30) OUTPUT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sThisTableName     VARCHAR(50) = 'AgentApplicationActionLog' , -- For RowID
			@sRowID             BIGINT = 0, 
			@sContent			NVARCHAR(MAX),
			@sRecTypeKeyAA INT = 1,
			@sRecTypeKeyCA INT = 2,
			@sRecTypeKeyPNA INT = 4,
			@sRecTypeKeySA INT = 5,
			@sRecTypeKeyPA INT = 6,
			@sRecTypeKeySCA INT = 7,
			@sRecTypeKeyRCA INT = 8,
			@sBeginTranCount	INT = 0;
	SET @sBeginTranCount = @@trancount;
	SELECT  @pErrCode = 0 ,
			@pErrMsg = '';
	IF @pRecTypeKey = @sRecTypeKeyAA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				aad.RowID,
				aad.MainType,
				aad.SubType,
				aad.RecStatus,
				aad.CrtTimestamp,
				aad.CreatedBy,
				aad.UpdDt,
				aad.UpdBy
			FROM
				dbo.AccountApplicationDtl aad
			WHERE
				aad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.AccountApplication AS aa
		WHERE aa.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyCA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				cad.RowID,
				cad.MainType,
				cad.SubType,
				cad.RecStatus,
				cad.CrtTimestamp,
				cad.CreatedBy,
				cad.UpdDt,
				cad.UpdBy
			FROM
				dbo.CreditApplicationDtl cad
			WHERE
				cad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl,
			CreditExpiryDate,
			AppliedAmt,
			CurrCode,
			CreditTranRID
		FROM dbo.CreditApplication AS ca
		WHERE ca.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyPNA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				pad.RowID,
				pad.CreditControlExtRID,
				pad.MainType,
				pad.AppliedAmt,
				pad.CurrCode,
				pad.RecStatus,
				pad.CrtTimestamp,
				pad.CreatedBy,
				pad.UpdDt,
				pad.UpdBy
			FROM
				dbo.PenaltyApplicationDtl pad
			WHERE
				pad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.PenaltyApplication AS pa
		WHERE pa.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeySA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				sad.RowID,
				sad.MainType,
				sad.Quantity,
				sad.RecStatus,
				sad.CrtTimestamp,
				sad.CreatedBy,
				sad.UpdDt,
				sad.UpdBy
			FROM
				dbo.ShareApplicationDtl sad
			WHERE
				sad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl,
			(SELECT
				sad.RowID,
				sad.ShareAppRID,
				sad.CapitalTranRID,
				sad.RecStatus,
				sad.CrtTimestamp,
				sad.CreatedBy,
				sad.UpdDt,
				sad.UpdBy
			FROM
				dbo.ShareApplicationCapitalTran sad
			WHERE
				sad.ShareAppRID = @pAppRID
			FOR JSON AUTO) AS TranDtl,
			sa.CapitalTranRID
		FROM dbo.ShareApplication AS sa
		WHERE sa.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyPA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				pad.RowID,
				pad.MainType,
				pad.SubType,
				pad.[Period],
				pad.RecStatus,
				pad.CrtTimestamp,
				pad.CreatedBy,
				pad.UpdDt,
				pad.UpdBy
			FROM
				dbo.PointApplicationDtl pad
			WHERE
				pad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.PointApplication AS pa
		WHERE pa.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeySCA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				scad.RowID,
				scad.MainType,
				scad.AppliedAmt,
				scad.CurrCode,
				scad.ExtraPoint,
				scad.RecStatus,
				scad.CrtTimestamp,
				scad.CreatedBy,
				scad.UpdDt,
				scad.UpdBy
			FROM
				dbo.SpecificCommissionApplicationDtl scad
			WHERE
				scad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.SpecificCommissionApplication AS sca
		WHERE sca.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyRCA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				rcad.RowID,
				rcad.AppliedAmt,
				rcad.CurrCode,
				rcad.RecStatus,
				rcad.CrtTimestamp,
				rcad.CreatedBy,
				rcad.UpdDt,
				rcad.UpdBy
			FROM
				dbo.ReturnedCommissionApplicationDtl rcad
			WHERE
				rcad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.ReturnedCommissionApplication AS rca
		WHERE rca.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;
		IF @pIsStateUpdate = 1
		BEGIN
			SET @pUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'AGA')
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

				INSERT INTO 
					dbo.AgentApplicationActionLog
				SELECT 
					@sRowID,
					c.RowID,
					c.AppRID,
					c.RefNo,
					c.RecType,
					c.SubRecType,
					c.CrtTimestamp,	
					c.CreatedBy,
					c.AgentCodeIn,
					c.RecStatus,
					@sContent,
					c.AppliedReason,
					c.ExaminedReason,
					c.ExaminedDt,
					c.ExaminedBy,
					c.UpdDt,
					c.UpdBy,
					@pUUID,
					c.AppliedDt,
					c.AppliedBy,
					c.DeptRemark,
					c.DeptBy,
					c.DeptDt,
					c.NoticeGrp
				FROM 
					dbo.AgentApplication c
				WHERE 
					c.RowID = @pRowID;
		END
		ELSE
		BEGIN
			DECLARE @sLatestActionLogID BIGINT = NULL
			SELECT TOP 1 @sLatestActionLogID = RowID FROM dbo.AgentApplicationActionLog WHERE AgentApplicationRID = @pRowID ORDER BY RowID DESC
			IF @sLatestActionLogID IS NULL
			BEGIN
				SET @pUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'AGA')
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

				INSERT INTO 
						dbo.AgentApplicationActionLog
					SELECT 
						@sRowID,
						c.RowID,
						c.AppRID,
						c.RefNo,
						c.RecType,
						c.SubRecType,
						c.CrtTimestamp,	
						c.CreatedBy,
						c.AgentCodeIn,
						c.RecStatus,
						@sContent,
						c.AppliedReason,
						c.ExaminedReason,
						c.ExaminedDt,
						c.ExaminedBy,
						c.UpdDt,
						c.UpdBy,
						@pUUID,
						c.AppliedDt,
						c.AppliedBy,
						c.DeptRemark,
						c.DeptBy,
						c.DeptDt,
						c.NoticeGrp
					FROM dbo.AgentApplication c
					WHERE c.RowID = @pRowID;
			END
			ELSE
			BEGIN
				UPDATE 
					actionLog
				SET
					AppRID = c.AppRID,
					RefNo = c.RefNo,
					RecType = c.RecType,
					SubRecType = c.SubRecType,
					CrtTimestamp = c.CrtTimestamp,	
					CreatedBy = c.CreatedBy,
					AgentCodeIn = c.AgentCodeIn,
					RecStatus = c.RecStatus,
					Content = @sContent,
					AppliedReason = c.AppliedReason,
					ExaminedReason = c.ExaminedReason,
					ExaminedDt = c.ExaminedDt,
					ExaminedBy = c.ExaminedBy,
					UpdDt = c.UpdDt,
					UpdBy = c.UpdBy,
					AppliedDt = c.AppliedDt,
					AppliedBy = c.AppliedBy,
					DeptRemark = c.DeptRemark,
					DeptBy = c.DeptBy,
					DeptDt = c.DeptDt,
					NoticeGrp = c.NoticeGrp
				FROM
					dbo.AgentApplicationActionLog actionLog
				INNER JOIN
					dbo.AgentApplication c
				ON actionlog.AgentApplicationRID = c.RowID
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
