SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMTBWalletFundInComplete] (
/*
	版面：好E投錢包做完綜合理財後最後的更新動作

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC [spa].[SetProcessMTBWalletFundInComplete] @pUUID = '20210915145637977_4300_TWI',
												@pUUID_CHIPB = '20210915145641664_4300_EBC',
												@pUpdBy = 1000000000,
												@pMainCompNo = 43,             -- int
												@pTestMode = 0,               -- int
												@pNonceToken = '',            -- varchar(64)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
	@pUUID					VARCHAR(30),
	@pUUID_CHIPB			VARCHAR(30),
	@pUpdBy					BIGINT,
    @pMainCompNo			INT,
	@pTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount				INT = 0,
		@sUpdDt							DATETIME2(7) = dbo.fnUTC8Now(),
		@sXMLProcessTelebetWalletTran	XML

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF((SELECT COUNT(1) FROM dbo.TelebetWalletTran twt WHERE twt.UUID = @pUUID AND twt.SysStatus = 'O') = 1 AND ISNULL(@pUUID_CHIPB,'') <> '')
		BEGIN
			-- @pUUID_CHIPB 代表存入公司戶口的GUID, 如果CapitalType = "MARKER", UUIDMarker = @pUUID_CHIPB
			SET @sXMLProcessTelebetWalletTran = (
				SELECT  twt.RowID,
						twt.CompNo,
						twt.CageCodeIn,
						twt.CageDate,
						twt.CageShift,
						twt.PitDate,
						twt.CrtTimestamp,
						twt.AgentCodeIn,
						twt.TranType,
						twt.ActionType,
						twt.StoreType,
						twt.CapitalType,
						twt.CurrCode,
						twt.Ratio,
						twt.Amount,
						twt.AmountC,
						twt.AmountS,
						twt.AmountI,
						twt.AmountCI,
						twt.AmountMI,
						'C' AS SysStatus,
						twt.Remark,
						twt.UUID,
						@pUUID_CHIPB AS UUIDChipB,
						IIF(twt.CapitalType = 'MARKER', @pUUID_CHIPB, '') AS UUIDMarker,
						@pUpdBy AS UpdBy,
						@sUpdDt AS UpdDT,
						twt.AuthBy,
						'U' AS RecordState,
						0 AS TelebetTranDtlRID
				FROM dbo.TelebetWalletTran twt
				WHERE twt.UUID = @pUUID
					AND twt.SysStatus = 'O'
				FOR XML RAW('Record'),ROOT('DataSet')
			)

			--更新錢包記錄，錢包操作完成
			EXEC spa.SetProcessTelebetWalletTran @pXML = @sXMLProcessTelebetWalletTran,                 -- xml
													@pMainCompNo = @pMainCompNo,             -- int
													@pTestMode = @pTestMode,               -- int
													@pNonceToken = @pNonceToken,            -- varchar(64)
													@pReturnResultSet = 'N',       -- char(1)
													@pErrCode = @pErrCode OUTPUT, -- int
													@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--SMS
			DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
				@sXML_SMSQue XML;

			DECLARE @sRowID BIGINT, @sAgentCodeIn VARCHAR(14), @sCompNo int, @sCageCodeIn VARCHAR(14), @sVarUpdBy VARCHAR(14) = CAST(@pUpdBy AS VARCHAR(14))

			SELECT @sRowID = twt.RowID,
				@sAgentCodeIn = twt.AgentCodeIn,
				@sCompNo = ISNULL(twt.CompNo, ISNULL(@pMainCompNo,99)),
				@sCageCodeIn = twt.CageCodeIn
			FROM dbo.TelebetWalletTran twt
				WHERE twt.UUID = @pUUID
					AND twt.SysStatus = 'C'

			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MTB_TELB_WALLET","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + CAST(@sRowID AS VARCHAR(20)) + N',"pUUID":"' + CAST(@pUUID AS VARCHAR(30)) + N'","pCageCName":null,"pCageEName":null,"pCompNo":'
					+ CAST(@sCompNo AS VARCHAR(10)) + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';
			
			SET @sXML_SMSQue =
			(
				SELECT --TOP 1
					0								AS RowID,
					@sCompNo						AS CompNo,
					'MTB_TELB_WALLET'				AS SMSType,
					@sRowID							AS ReferRID,
					@pUUID							AS UUID,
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
			
			EXEC spa.SetSMSQueProcs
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
		ELSE
		BEGIN
			RAISERROR (N'Error Parameter', 16, 1);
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
