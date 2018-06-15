SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessUsrMonthlyInterest]
	(
	  @pGuid VARCHAR(30),
	  @pCompNo INT,
	  @pRtnRowID BIGINT OUTPUT,
	  @pErrCode INT OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE
			@sXML XML,
			@sBeginTranCount INT = 0,
			@sAgentCodeIn VARCHAR(14);

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';

		SELECT
			@sAgentCodeIn = mst.wValue
		FROM
			dbo.mSysTable AS mst
		WHERE
			mst.wItemCode = 'AGENTFORUSR';

		BEGIN TRY			
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			SET @sXML = (
						  SELECT
							0 AS RowID,
							ect.wCompNo,
							ect.wCageCodeIn,
							ect.wDate,
							ect.wCurDateTime,
							ect.wShift,
							ect.wOrgDate,
							ect.wCounter,
							ect.wTranType,
							mucm.wUsrRid,
							ect.wAgentCodeIn,
							mu.wCName AS wDepositor,
							ect.wRefNo,
							ect.wCashChip,
							ect.wType,
							ect.wSysRemark,
							ect.wRemark,
							ect.wStatus,
							ect.wTotSetAmt_Cash,
							ect.wPeriodCodeIn,
							ect.wLinkRefNo,
							ect.wGuid,
							ect.wUpdBy,
							ect.wUpdDt,
							ect.wGrpTotAmt_Cash,
							ect.wIsInternal,
							ect.wAuthBy,
							ect.wCurrCode,
							ect.wFxRate,
							ect.wLocGrpTotAmt_Cash,
							ect.wLineGrp,
							ect.wCashChip AS wActualAmount
						  FROM
							dbo.eChipTran AS ect
							INNER JOIN dbo.eMonthlyInterest AS emi
							ON emi.wGuid = ect.wGuid
							   AND ect.wTranType = 'CS'
							   AND ect.wAgentCodeIn = @sAgentCodeIn
							   AND ect.wGuid = @pGuid
							INNER JOIN dbo.mUsrCapitalMapping AS mucm
							ON mucm.wCapitalTranRefNo = emi.wRefNo AND mucm.wIsVoid = 'N'
							INNER JOIN dbo.mUsr AS mu
							ON mu.RowID = mucm.wUsrRid
						FOR
						  XML RAW('Record'),
							  ROOT('DataSet')
						);

			--SELECT @sXML;

			EXEC spa.SetUsrChipTran @sXML, 'I', @pGuid, @pCompNo, '', 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT;

			IF @pErrCode != 0
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END;

			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;
			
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
			EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

	END;



GO
