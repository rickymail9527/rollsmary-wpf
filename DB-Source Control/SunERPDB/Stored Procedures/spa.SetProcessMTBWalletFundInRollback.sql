SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMTBWalletFundInRollback](
/*
	版面：綜合理財Rollback 存入公司戶口, 點數rollback

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC [spa].[SetProcessMTBWalletFundInRollback] @pUUID = '20210915145637977_4300_TWI',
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
	@pAuthBy				BIGINT,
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
		@sXMLStr						NVARCHAR(MAX) = ''

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF((SELECT COUNT(1) FROM dbo.TelebetWalletTran twt WHERE twt.UUID = @pUUID AND twt.SysStatus = 'C') = 1 AND ISNULL(@pUUID_CHIPB,'') <> '')
		BEGIN
			SET @sXMLStr = '';
					
			SELECT @sXMLStr = (
						SELECT 0 AS RowID,
							twt.CompNo AS CompNo,
							twt.CageCodeIn AS CageCodeIn,
							ecs.wDate AS CageDate,
							ecs.wShift AS CageShift,
						    ps.PitDate,
							dbo.fnUTC8Now() AS CrtTimestamp,
							twt.AgentCodeIn AS AgentCodeIn,
							'CR' AS TranType,
							'CASH_IN_ROLLBACK' AS ActionType,
							twt.StoreType AS StoreType,
							twt.CapitalType AS CapitalType,
							twt.CurrCode AS CurrCode,
							0 AS Ratio,
							twt.Amount AS Amount, -- 點數
							twt.AmountC AS AmountC,
							twt.AmountS AS AmountS,
							twt.AmountI AS AmountI,
							twt.AmountCI AS AmountCI,
							twt.AmountI AS AmountMI,
							N'' AS Remark,
							RollsMary.dbo.fnGetGuid(@pMainCompNo,'TWR') AS UUID,	
							@pUUID_CHIPB AS UUIDChipB,
							'' AS UUIDMarker,
							@pUpdBy AS UpdBy,
							@pAuthBy AS AuthBy,
							'C' AS SysStatus,
							'I' AS RecordState
						FROM dbo.TelebetWalletTran twt
						INNER JOIN RollsMary.dbo.eCompShift ecs
							ON ecs.wCompNo = twt.CompNo
							AND ecs.wCageCodeIn = twt.CageCodeIn
							AND ecs.wComplete = 0
						LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
							ON ps.CompNo = twt.CompNo
								AND ps.CageCodeIn = twt.CageCodeIn
								AND ps.EndDT = '2099-12-31 00:00:00'
						WHERE twt.UUID = @pUUID
							AND twt.SysStatus = 'C'
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)
			EXEC [spa].[SetTelebetWalletTran] 
				@pXML = @sXMLStr, -- xml
			    @pMainCompNo = @pMainCompNo, -- int
			    @pTestMode = 0, -- int
			    @pNonceToken = '', -- varchar(64)
			    @pReturnResultSet = 'N', -- char(1)
			    @pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)	
				
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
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
