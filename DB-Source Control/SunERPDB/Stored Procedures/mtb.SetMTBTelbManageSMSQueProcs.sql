SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[SetMTBTelbManageSMSQueProcs]
	@pRowID			BIGINT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE
		@sBeginTranCount	INT = 0

		SET @sBeginTranCount = @@trancount;
		SELECT @pErrCode = 0, @pErrMsg = '';

		--SMS
		DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
			@sXML_SMSQue XML;

		--DECLARE @sRowID BIGINT, @sAgentCodeIn VARCHAR(14), @sCompNo int, @sCageCodeIn VARCHAR(14), @sVarUpdBy VARCHAR(14) = CAST(@pUpdBy AS VARCHAR(14))

		--SELECT @sRowID = twt.RowID,
		--	@sAgentCodeIn = twt.AgentCodeIn,
		--	@sCompNo = twt.CompNo,
		--	@sCageCodeIn = twt.CageCodeIn
		--FROM dbo.TelebetWalletTran twt
		--	WHERE twt.UUID = @pUUID
		--		AND twt.SysStatus = 'O'

		SET @sJsonSMSQueRequest
			= N'{"pSMSType":"MTB_TELB_MANAGE","pRowID":' + CAST(@pRowID AS VARCHAR(20)) + N',"pCageCName":null,"pCageEName":null,"pCompNo":97,"pCageCodeIn":null,"pUpdBy":null}';
		
		SET @sXML_SMSQue =
		(
			SELECT --TOP 1
				0								AS RowID,
				97								AS CompNo,
				'MTB_TELB_MANAGE'				AS SMSType,
				@pRowID							AS ReferRID,
				''								AS UUID,
				@sJsonSMSQueRequest				AS JsonRequest,
				''								AS JsonContent,
				'O'								AS RecStatus,
				GETDATE()						AS CrtDT,
				0								AS CrtBy,
				GETDATE()						AS UpdDT,
				0								AS UpdBy,
				''								AS Response,
				5								AS Priority,
				GETDATE()						AS ActionDT
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN;
		END;
		
		EXEC spa.SetSMSQueProcs
			@pXML = @sXML_SMSQue,
			@pActionType = 'I',
			@pMainCompNo = 97,
			@pTestMode = 0,
			@pIsReturnRID = 'N',
			@pNonceToken = '',
			@pErrCode = @pErrCode OUTPUT,
			@pErrMsg = @pErrMsg OUTPUT;
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
		--end sms
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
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
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;

                -- Write Log
				EXEC spa.WriteErrorLog 97, 97, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW; 
	END CATCH
	--*/
END






GO
