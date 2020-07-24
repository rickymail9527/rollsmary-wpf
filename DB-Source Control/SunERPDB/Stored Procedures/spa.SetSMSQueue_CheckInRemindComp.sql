SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueue_CheckInRemindComp] (
	/*
		Remark: R#67491,OP#35492 [新會籍] 客人入場提示會籍部SMS

		DECLARE @sErrCode INT, 
			    @sErrMsg NVARCHAR(200);

		EXEC [spa].[SetSMSQueue_CheckInRemindComp] '33000000010211', 'N', @sErrCode OUTPUT, @sErrMsg OUTPUT

		SELECT @sErrCode,@sErrMsg
	*/
	@pRollTranNo	VARCHAR(14),
	@pHasBenefit	VARCHAR(1), --是否有禮遇未兌換
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount		INT = 0,
			@sCurrDateTime			DATETIME2(7) = dbo.fnUTC8Now(),
			@sAgentCodeIn			VARCHAR(14),
			@sCompNo				INT,
			@sHasPurchase			VARCHAR(1) = 'N',
			@sJsonSMSQueRequest		NVARCHAR(MAX),
			@sXMLSMSQueProcs		NVARCHAR(MAX)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		
		SELECT @sAgentCodeIn = ert.wAgentCodeIn, @sCompNo = ert.wCompNo
		FROM RollsMary.dbo.eRollTran ert
		WHERE ert.wTranNo = @pRollTranNo

		IF EXISTS(SELECT 1
				  FROM CRM.dbo.eStockInventory es
				  INNER JOIN CRM.dbo.ePurchase ep ON es.wPurchaseRid =ep.RowID
				  INNER JOIN CRM.dbo.mWarehouse mw ON ep.wInWarehouseRid =mw.RowID
				  INNER JOIN CRM.dbo.mServiceCounter ms ON ms.RowID=mw.wCounterRid
				  WHERE ep.wAgentCodeIn = @sAgentCodeIn AND
						ms.wRollexCompNo = @sCompNo AND
						ep.wPurchaseStatus = 'COMPLETE' --現存倉庫
				  HAVING SUM(ISNULL(es.wQty,0)) > 0)
		BEGIN
			SET @sHasPurchase = 'Y'
		END

		IF @pHasBenefit = 'Y' OR @sHasPurchase = 'Y'
		BEGIN
			SET @sJsonSMSQueRequest = (
				SELECT  'CHECKIN_REMIND_COMP' AS pSMSType,
						@sAgentCodeIn AS pAgentCodeIn,
						@pRollTranNo AS pRollTranNo,
						@pHasBenefit AS pHasBenefit,
						@sHasPurchase AS pHasPurchase
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			)


			SET @sXMLSMSQueProcs = (
				SELECT			0								AS RowID,
								95								AS CompNo, --因為CompNo為10會卡到Pit的SMS，所以改為95先
								'CHECKIN_REMIND_COMP'			AS SMSType,
								CONVERT(BIGINT,@sAgentCodeIn)   AS ReferRID,
								''								AS UUID,
								@sJsonSMSQueRequest				AS JsonRequest,
								''								AS JsonContent,
								'O'								AS RecStatus,
								@sCurrDateTime					AS CrtDT,
								1000000000						AS CrtBy,
								@sCurrDateTime					AS UpdDT,
								1000000000						AS UpdBy,
								''								AS Response,
								5								AS Priority,
								@sCurrDateTime					AS ActionDT
				FOR XML RAW('Record'), ROOT('DataSet')
			)

			EXEC SUNERP.spa.SetSMSQueProcs  @pXML = @sXMLSMSQueProcs,                 -- xml
											@pActionType = 'I',            -- char(1)
											@pMainCompNo = 10,             -- int
											@pTestMode = 0,               -- int
											@pIsReturnRID = 'N',           -- char(1)
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode <> 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);	
			END	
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

	 --  IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
		--       ROLLBACK;
		--END
		
		-- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH
		
END
GO
