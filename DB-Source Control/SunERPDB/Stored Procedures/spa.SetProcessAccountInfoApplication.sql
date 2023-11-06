SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessAccountInfoApplication] (
	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pAgentCodeIn			VARCHAR(14),
	@pAlteredAgentCodeIn	VARCHAR(14),
	@pAgentDataJson			NVARCHAR(MAX)= '',
	@pAgentExtDataJson		NVARCHAR(MAX) = '',
	@pAgentAuthAccessJson	NVARCHAR(MAX) = '',
	@pAllAlteredStr			NVARCHAR(MAX)= '',
	@pAllAlteredManageStr	NVARCHAR(MAX)= '',
	@pAppliedReason			NVARCHAR(MAX)= '',
	@pDataChangedFieldJson	NVARCHAR(MAX)= '',
	@pAgentTelUpdateJson	NVARCHAR(MAX)= '',
	@pUpdBy					BIGINT,
	@pAuthBy				BIGINT,
	@pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
		--/*
		BEGIN TRY
			DECLARE
				@sBeginTranCount INT = 0

			--Check CF_INACTIVE Label
			IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @pAgentCodeIn AND mai.wType = 'CF_INACTIVE' AND mai.wValue = 'Y') > 0
			BEGIN
				SET @pErrCode = 9048;
				SET @pErrMsg = N'合資不活躍不能修改';
					RETURN;
				--RAISERROR (N'合資不活躍不能修改', 16, 1);		
			END

			IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAlteredAgentCodeIn AND ma.wType = 'AUTH') > 0
			BEGIN
				IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @pAgentCodeIn AND mai.wType = 'CF_INACTIVE' AND mai.wValue = 'Y') > 0
					 OR (SELECT COUNT(1) FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wStatus <> 'A') > 0
				BEGIN
					SET @pErrCode = 9049;
					SET @pErrMsg = N'戶口不活躍不能修改';
					RETURN;
					--RAISERROR (N'戶口不活躍不能修改', 16, 1);		
				END
			END

			DECLARE @sSetIndividualJson NVARCHAR(MAX),
				@sDtlJson NVARCHAR(MAX)
	
			SET @pAgentDataJson = ISNULL(@pAgentDataJson, '')
			SET @pAgentExtDataJson = ISNULL(@pAgentExtDataJson, '')
			SET @pAgentAuthAccessJson = ISNULL(@pAgentAuthAccessJson, '')
			SET @pDataChangedFieldJson = ISNULL(@pDataChangedFieldJson, '')
			SET @pAgentTelUpdateJson = ISNULL(@pAgentTelUpdateJson, '')

			DECLARE @sIndividualDataSet AS TABLE (
				CompNo INT,
				CageCodeIn VARCHAR(14), 
				AgentCodeIn VARCHAR(14),
				AgentUpdateJson Nvarchar(MAX),
				AgentExtUpdateJson Nvarchar(MAX),
				AgentAuthAccessJson　Nvarchar(MAX),
				AllAlteredStr Nvarchar(MAX),
				AllAlteredManageStr Nvarchar(MAX),
				SensitiveAlteredStr Nvarchar(MAX),
				AgentTelUpdateJson Nvarchar(MAX),
				NegativeSMSJson Nvarchar(MAX),
				AgentTypeSMSStr Nvarchar(MAX),
				AuthBy BIGINT
			)
			INSERT INTO @sIndividualDataSet
			(
				CompNo,
				CageCodeIn,
				AgentCodeIn,
				AgentUpdateJson,
				AgentExtUpdateJson,
				AgentAuthAccessJson,
				AllAlteredStr,
				AllAlteredManageStr,
				SensitiveAlteredStr,
				AgentTelUpdateJson,
				NegativeSMSJson,
				AgentTypeSMSStr,
				AuthBy
			)
			VALUES
			(   @pMainCompNo,  -- CompNo - int
				@pMainCageCodeIn, -- CageCodeIn - varchar(14)
				@pAlteredAgentCodeIn,
				@pAgentDataJson, -- AgentUpdateJson - varchar(max)
				@pAgentExtDataJson,
				@pAgentAuthAccessJson,
				@pAllAlteredStr, -- AllAlteredStr - varchar(max)
				@pAllAlteredManageStr, -- AllAlteredManageStr - varchar(max)
				@pDataChangedFieldJson, -- SensitiveAlteredStr - varchar(max)
				@pAgentTelUpdateJson,-- AgentTelUpdateJson - varchar(max)
				'', -- NegativeSMSJson - varchar(max)
				'', -- AgentTypeSMSStr - varchar(max)
				@pAuthBy   -- AuthBy - bigint
				)

			-----------------------------------------------------------------
			SET @sSetIndividualJson = (
							SELECT tals.CompNo,
								   tals.CageCodeIn,
								   tals.AgentCodeIn,
								   tals.AgentUpdateJson,
								   tals.AgentExtUpdateJson,
								   tals.AgentAuthAccessJson,
								   tals.AllAlteredStr,
								   tals.AllAlteredManageStr,
								   tals.SensitiveAlteredStr,
								   tals.AgentTelUpdateJson,
								   tals.NegativeSMSJson,
								   tals.AgentTypeSMSStr,
								   tals.AuthBy
							FROM @sIndividualDataSet tals
							FOR JSON PATH
						);
			SET @sDtlJson = (
				SELECT 0 AS RowID,	
					   'SENSITIVE_INFO' AS MainType,
					   'MODIFICATION' AS SubType,
					   'I' AS RecordState
					   FOR JSON PATH
			)
			--SELECT @pAppliedReason,@sSetIndividualJson, @sDtlJson
			EXEC apiSet.SUN_SetAgentApplication @pAgARowID = 0,
												@pAgARecType = 'ACCTINFO_APP',
												@pAgASubRecType = 'ACCTINFO_APP',
												@pAgAExecutedBy = @pUpdBy,
												@pAgAAgentCodeIn = @pAgentCodeIn,
												@pAgARecStatus = 'W',
												@pAgAAppliedReason = @pAppliedReason,
												@pAgAExaminedReason = NULL,
												@pAgADeptRemark = N'',
												@pActionType = 'I',
												@pIsExamined = 0,
												@pMainCompNo = @pMainCompNo,
												@pIndividualJson = @sSetIndividualJson,
												@pDtlJson = @sDtlJson,
												@pNeedReturnResult = 0,
												@pTestMode = 0,
												@pErrCode = @pErrCode OUTPUT,
												@pErrMsg = @pErrMsg OUTPUT
	
		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);
	        
			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC Rollsmary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;
		--*/
END



GO
