SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTeleBetApprovalAfterCallApiFundInComplete](
/*
	版面：E城出碼確認版面call api fundInComplete後update data，因為考慮到如果是不批准的情況下，曾經買碼成功，這個時候要update為303

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetTeleBetApprovalAfterCallApiFundInComplete @pTelebetTranDtlRID = 34000000010544,      -- bigint
												@pIsApproval = 'Y',
												@pIsApiSuccess = 'Y',
												@pIsUpdateSysStatus = 'N',
												@pUpdBy = 100000000,
												@pMainCompNo = 34,             -- int
												@pTestMode = 0,               -- int
												@pNonceToken = '',            -- varchar(64)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
	@pTelebetTranDtlRID BIGINT,
	@pIsApproval		VARCHAR(1),
	@pIsApiSuccess      VARCHAR(1),
	@pIsUpdateSysStatus VARCHAR(1), --判斷是否需要update TelebetTranDtl的SysStatus
	@pUpdBy				BIGINT,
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
			SET ttd.ResponseStatus = IIF(@pIsApiSuccess = 'Y','S','F'),
				ttd.SysStatus = IIF(@pIsApiSuccess = 'Y' AND @pIsUpdateSysStatus = 'Y',IIF(@pIsApproval = 'Y','C','F'),ttd.SysStatus),
				ttd.UpdBy = @pUpdBy,
				ttd.UpdDT = @sUpdDt
			FROM dbo.TelebetTranDtl ttd
			WHERE ttd.RowID = @pTelebetTranDtlRID

			IF(@pIsApiSuccess = 'Y' AND @pIsApproval = 'N') --如果是不批准成功的話，曾經買碼成功，這個時候要update為303
			BEGIN
				IF EXISTS(SELECT 1
						  FROM dbo.TelebetTranDtl ttd
						  INNER JOIN dbo.TelebetTranDtl ttdo ON ttdo.AdmissionID = ttd.AdmissionID
						  WHERE ttd.RowID = @pTelebetTranDtlRID AND
								ttdo.ActionType IN ('FUND_IN_REQUEST', 'TRANSFER_FUND_IN') AND
								ttdo.SysStatus = 'C' AND
								ttdo.ResponseStatus = 'S')
				BEGIN
					UPDATE tt
					SET tt.SysStage = '303',
						tt.UpdBy = @pUpdBy,
						tt.UpdDT = @sUpdDt
					FROM dbo.TelebetTran tt
					INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = tt.AdmissionID
					WHERE ttd.RowID = @pTelebetTranDtlRID
				END
			END
			ELSE IF(@pIsApiSuccess = 'Y' AND @pIsApproval = 'Y')
			BEGIN
				UPDATE tt
				SET tt.SysStage = '303',
					tt.UpdBy = @pUpdBy,
					tt.UpdDT = @sUpdDt
				FROM dbo.TelebetTran tt
				INNER JOIN dbo.TelebetTranDtl ttd ON ttd.AdmissionID = tt.AdmissionID
				WHERE ttd.RowID = @pTelebetTranDtlRID
			END
			
		END

		--SMS
		IF(@pIsApiSuccess = 'Y' AND @pIsApproval = 'Y') BEGIN
			DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
				@sXML_SMSQue XML;

			DECLARE @sRowID BIGINT, @sAgentCodeIn VARCHAR(14), @sCompNo int, @sCageCodeIn VARCHAR(14),  @sVarUpdBy VARCHAR(14) = CAST(@pUpdBy AS VARCHAR(14)), @sUUID VARCHAR(30)

			SELECT @sAgentCodeIn = tt.AgentCodeIn, @sCompNo = ttd.CompNo, @sCageCodeIn = ttd.CageCodeIn, @sRowID = twt.RowID, @sUUID = ttd.UUID 
			FROM dbo.TelebetTranDtl AS ttd
			INNER JOIN dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID
			INNER JOIN dbo.TelebetWalletTran AS twt ON twt.UUID = ttd.UUID
			WHERE ttd.RowID = @pTelebetTranDtlRID

			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MTB_TELB_WALLET_AGENT_ASSIGN_POINT","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + CAST(@sRowID AS VARCHAR(20)) + N',"pUUID":"' + CAST(ISNULL(@sUUID,'') AS VARCHAR(30)) + N'","pCageCName":null,"pCageEName":null,"pCompNo":'
					+ CAST(@sCompNo AS VARCHAR(10)) + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';
			
			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0								AS RowID,
					@sCompNo						AS CompNo,
					'MTB_TELB_WALLET_AGENT_ASSIGN_POINT'				AS SMSType,
					@sRowID							AS ReferRID,
					ISNULL(@sUUID,'')				AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					@pUpdBy							AS CrtBy,
					GETDATE()						AS UpdDT,
					@pUpdBy							AS UpdBy,
					''								AS Response,
					5								AS Priority,
					GETDATE()						AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			EXEC SUNERP.spa.SetSMSQueProcs
				@pXML = @sXML_SMSQue,
				@pActionType = 'I',
				@pMainCompNo = @sCompNo,
				@pTestMode = 0,
				@pIsReturnRID = 'N',
				@pNonceToken = '',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MTB_SUNPEOPLE_EASYBET_ASSIGN_POINT","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + CAST(@sRowID AS VARCHAR(20)) + N',"pUUID":"' + CAST(ISNULL(@sUUID,'') AS VARCHAR(30)) + N'","pCageCName":null,"pCageEName":null,"pCompNo":'
					+ CAST(@sCompNo AS VARCHAR(10)) + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';
			
			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0								AS RowID,
					@sCompNo						AS CompNo,
					'MTB_SUNPEOPLE_EASYBET_ASSIGN_POINT'				AS SMSType,
					@sRowID							AS ReferRID,
					ISNULL(@sUUID,'')							AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					@pUpdBy							AS CrtBy,
					GETDATE()						AS UpdDT,
					@pUpdBy							AS UpdBy,
					''								AS Response,
					5								AS Priority,
					GETDATE()						AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			
			EXEC SUNERP.spa.SetSMSQueProcs
				@pXML = @sXML_SMSQue,
				@pActionType = 'I',
				@pMainCompNo = @sCompNo,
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
