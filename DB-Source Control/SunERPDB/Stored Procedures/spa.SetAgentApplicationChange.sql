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
			-- OP#42114
			@sRecTypeKeyALA INT = 9,
			@sRecTypeKeyRA  INT = 10,
			@sRecTypeKeyAIA INT = 11,
			@sRecTypeKeyRBA INT = 12,
			@sRecTypeKeyCCA INT = 13,
			-- OP#44272
			@sRecTypeKeyIRA INT = 14,
			@sRecTypeKeyMCA INT = 15,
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
			ISNULL(AppliedAmt, 0) AS AppliedAmt,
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
			FOR JSON AUTO) AS Dtl
			--(SELECT
			--	sad.RowID,
			--	sad.ShareAppRID,
			--	sad.CapitalTranRID,
			--	sad.RecStatus,
			--	sad.CrtTimestamp,
			--	sad.CreatedBy,
			--	sad.UpdDt,
			--	sad.UpdBy
			--FROM
			--	dbo.ShareApplicationCapitalTran sad
			--WHERE
			--	sad.ShareAppRID = @pAppRID
			--FOR JSON AUTO) AS TranDtl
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
				scad.SubType,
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
			FOR JSON AUTO) AS Dtl,
			(SELECT scar.RowID, scar.RollSourceType
				FROM SpecificCommissionApplicationRollSource scar
				WHERE scar.RefRID = @pAppRID 
				AND scar.RecStatus = 'A'
				FOR JSON AUTO) AS RollSourceDtl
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
	-- OP#42114
	ELSE IF @pRecTypeKey = @sRecTypeKeyALA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				alad.RowID,
                alad.RefRID,
                alad.MainType,
                alad.RecStatus,
                alad.CrtTimestamp,
                alad.CreatedBy,
                alad.UpdDt,
                alad.UpdBy
			FROM
				dbo.AgentLabelApplicationDtl AS alad
			WHERE
				alad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.AgentLabelApplication AS rca
		WHERE rca.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyRA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				rad.RowID,
                rad.RefRID,
                rad.MainType,
                rad.RecStatus,
                rad.CrtTimestamp,
                rad.CreatedBy,
                rad.UpdDt,
                rad.UpdBy
			FROM
				dbo.RollingApplicationDtl AS rad
			WHERE
				rad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl,
            ra.CompNo,
            ra.CurrCode,
            ra.AppliedAmt,
            ra.StartDateTime,
            ra.EndDateTime,
            ra.TokenStatus,
            ra.TokenUpdBy,
            ra.TokenUpdDt
		FROM dbo.RollingApplication AS ra
		WHERE ra.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyAIA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				aiad.RowID,
                aiad.RefRID,
                aiad.MainType,
                aiad.SubType,
                aiad.RecStatus,
                aiad.CrtTimestamp,
                aiad.CreatedBy,
                aiad.UpdDt,
                aiad.UpdBy
			FROM
				dbo.AccountInfoApplicationDtl AS aiad
			WHERE
				aiad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl,
            aia.AgentUpdateJson,
			aia.AgentExtUpdateJson,
            aia.AllAlteredStr,
            aia.AllAlteredManageStr,
            aia.SensitiveAlteredStr,
            aia.NegativeSMSJson,
            aia.AgentTypeSMSStr,
			aia.AgentAuthAccessJson,
			aia.AgentTelUpdateJson,
            aia.CompNo,
            aia.CageCodeIn
		FROM dbo.AccountInfoApplication AS aia
		WHERE aia.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyRBA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				rad.RowID,
                rad.RefRID,
                rad.MainType,
                rad.RecStatus,
                rad.CrtTimestamp,
                rad.CreatedBy,
                rad.UpdDt,
                rad.UpdBy
			FROM
				dbo.RebateApplicationDtl AS rad
			WHERE
				rad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.RebateApplication AS ra
		WHERE ra.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyCCA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				ccad.RowID,
				ccad.MainType,
				ccad.SubType,
				ccad.RecStatus,
				ccad.CrtTimestamp,
				ccad.CreatedBy,
				ccad.UpdDt,
				ccad.UpdBy
			FROM
				dbo.CreditControlApplicationDtl ccad
			WHERE
				ccad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.CreditControlApplication AS cca
		WHERE cca.RowID = @pAppRID
		FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	ELSE IF @pRecTypeKey = @sRecTypeKeyIRA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				irad.RowID,
                irad.RefRID,
                irad.MainType,
                irad.RecStatus,
                irad.CrtTimestamp,
                irad.CreatedBy,
                irad.UpdDt,
                irad.UpdBy
			FROM
				dbo.InstantRebateApplicationDtl AS irad
			WHERE
				irad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl,
            ira.CompNo,
            ira.CurrCode,
            ira.AppliedAmt,
			ira.CustomerRID,
			-- OP#44522
			CASE 
				WHEN	ira.CustType = 'CUST' 
				THEN	ISNULL(c.CustName, N'') 
						+ CASE WHEN c.NickName <> '' THEN N' (' + c.NickName + N') ' ELSE ' ' END 
						+ N'(客人)'
				WHEN	ira.CustType IN ('BOSS','OWNER') 
				THEN	ISNULL(ma.wCName, N'')
						+ CASE WHEN ma.wNickName <> '' AND ma.wNickName IS NOT NULL THEN N' (' + ma.wNickName + N') ' ELSE ' ' END 
						+ N'(' + CASE WHEN CustType = 'OWNER' THEN N'戶主' WHEN CustType = 'BOSS' THEN N'幕老' END + N')' 
				ELSE ''
		   END AS CustName,
            ira.TokenStatus,
            ira.TokenUpdBy,
            ira.TokenUpdDt,
			ira.ReferRID,
			ira.CustType
		FROM dbo.InstantRebateApplication AS ira
		LEFT JOIN dbo.Customer AS c ON c.RowID = ira.CustomerRID
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.RowID = ira.ReferRID AND ira.CustType IN ('BOSS', 'OWNER')
		WHERE ira.RowID = @pAppRID
		FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
	END
	-- OP#44264
	ELSE IF @pRecTypeKey = @sRecTypeKeyMCA
	BEGIN
		SET @sContent = (SELECT 
			(SELECT
				mecad.RowID,
                mecad.RefRID,
                mecad.MainType,
                mecad.RecStatus,
                mecad.CrtTimestamp,
                mecad.CreatedBy,
                mecad.UpdDt,
                mecad.UpdBy
			FROM
				dbo.MthEndCommissionApplicationDtl AS mecad
			WHERE
				mecad.RefRID = @pAppRID
			FOR JSON AUTO) AS Dtl
		FROM dbo.MthEndCommissionApplication AS meca
		WHERE meca.RowID = @pAppRID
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
