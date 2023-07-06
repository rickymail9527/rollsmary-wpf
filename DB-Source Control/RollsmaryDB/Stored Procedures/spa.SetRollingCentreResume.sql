SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spa].[SetRollingCentreResume]

	/*
		版面:一條龍- 再入場 
				
	*/

	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pCompNo				INT,
	@pCageCodeIn			VARCHAR(14),
	@pCounter				VARCHAR(2),
	@pBatchGuid				VARCHAR(30),
	@pTranNo				VARCHAR(14),
	@sUpdBy					BIGINT,
	@pNonceToken			VARCHAR(64), 
	@pGUID					VARCHAR(30) OUTPUT,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

As
BEGIN
	SET NOCOUNT ON;
	--DECLARE @dbml AS TABLE(
	--		wResult VARCHAR(10)
	--	)
	--	SELECT * FROM  @dbml
	--	RETURN 
	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'RRR') ELSE @pGUID END

	
	DECLARE 
		@sBeginTranCount			INT = 0,
		@sBatchGuid					VARCHAR(30) = @pBatchGuid,
		@sCompNo					INT = @pCompNo,
		@sCageCodeIn				VARCHAR(14) = @pCageCodeIn,
		@sCounter					VARCHAR(1) = @pCounter,
		@sAgentCodeIn				VARCHAR(14),
		@sRollTranTranNo			VARCHAR(14),
		@sXMLStr					NVARCHAR(MAX),
		@sXMLStr_RollingCentreDtl	NVARCHAR(MAX),
		@sUpdDt						DATETIME2

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';	
	SELECT @sUpdDt = SYSDATETIME();

			
	CREATE TABLE #sRollingCentreDtl_Update (
		[RunID]	INT IDENTITY,
		[RowID] BIGINT,
		[wCompNo] INT,
		[wCageCodeIn] VARCHAR(14),
		[wCurDateTime] DATETIME2(7),
		[wBatchGuid] VARCHAR(30),
		[wGuid] VARCHAR(30),
		[wRefRid] BIGINT,
		[wRefNo] VARCHAR(50),
		[wType] VARCHAR(20),
		[wTranType] VARCHAR(5),
		[wCurrCode] VARCHAR(3),
		[wAmount] DECIMAL(18, 4),
		[wTotSetAmt] DECIMAL(19, 4),
		[wSourceType] VARCHAR(15),
		[wStatus] VARCHAR(1),
		[wRemark] NVARCHAR(200),
		[wCurrCode_Org] VARCHAR(3),
		[wFxRate] DECIMAL(12, 6),
		[wCompNo_Org] INT,
		[wCageCodeIn_Org] VARCHAR(14),
		[wAgentCodeIn_Org] VARCHAR(14),
		[wAmount_Org] DECIMAL(18, 4),
		[wSettleRid] BIGINT,
		[wTotSetAmt_Org] DECIMAL(19, 4),
		[wRollingXML] NVARCHAR(4000) DEFAULT '',
		[wTransferXML] NVARCHAR(4000) DEFAULT '',
		[RecordStage] VARCHAR(1),

	)

	
	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

			BEGIN --Checking
				IF (SELECT COUNT(1) FROM dbo.eRollTran ert WHERE ert.wTranNo = @pTranNo AND ert.wStatus = 'C') > 0
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'客人已離場,請檢查記錄'
					RAISERROR (@pErrMsg, 16, 1);
				END

			END 					
			
			SELECT 	@sAgentCodeIn = wAgentCodeIn FROM eRollTran WHERE wTranNo = @pTranNo
			
			--UPDATE BACK eRollingCentreDtl

			INSERT INTO #sRollingCentreDtl_Update
            SELECT 
			RowID = -1
			,wCompNo = @sCompNo
			,wCageCodeIn = @sCageCodeIn
			,wCurDateTime = dbo.fnUTC8Now()
			,wBatchGuid = @sBatchGuid
			,wGuid = @pGUID
			,wRefRid = 0
			,wRefNo = ''
			,wType = 'NO_CHIP_R'
			,wTranType = ''
			,wCurrCode = ''
			,wAmount = 0
			,wTotSetAmt = 0
			,wSourceType = ''
			,wStatus = 'L'
			,wRemark = ''
			,wCurrCode_Org = '' 
			,wFxRate = null
			,wCompNo_Org = null
			,wCageCodeIn_Org = null
			,wAgentCodeIn_Org = null
			,wAmount_Org = null
			,wSettleRid = NULL
			,wTotSetAmt_Org = 0
			,wRollingXML = ''
			,wTransferXML = ''
			,RecordStage = 'I'

			--UPDATE 舊RECORD										
			INSERT INTO #sRollingCentreDtl_Update
			SELECT 
			ercd.RowID 
			,ercd.wCompNo 
			,ercd.wCageCodeIn 
			,ercd.wCurDateTime 
			,ercd.wBatchGuid 
			,ercd.wGuid
			,ercd.wRefRid
			,ercd.wRefNo 
			,ercd.wType 
			,ercd.wTranType 
			,ercd.wCurrCode
			,ercd.wAmount 
			,ercd.wTotSetAmt
			,ercd.wSourceType 
			,wStatus = 'C' 
			,ercd.wRemark
			,ercd.wCurrCode_Org 
			,ercd.wFxRate 
			,ercd.wCompNo_Org 
			,ercd.wCageCodeIn_Org 
			,ercd.wAgentCodeIn_Org 
			,ercd.wAmount_Org
			,ercd.wSettleRid
			,ercd.wTotSetAmt_Org
			,wRollingXML = ''
			,wTransferXML = ''
			,RecordStage = 'U'
			FROM dbo.eRollingCentreDtl ercd
			WHERE ercd.wBatchGuid = @pBatchGuid
			AND ercd.wType = 'R_SUSPEND'
			AND wRefNo = @pTranNo

			;WITH ctexml (xmlstr) AS (
				select  (
					
				SELECT RunID,
                        RowID,
                        wCompNo,
                        wCageCodeIn,
                        wCurDateTime,
                        wBatchGuid,
                        wGuid,
                        wRefRid,
                        wRefNo,
                        wType,
                        wTranType,
                        wCurrCode,
                        wAmount,
                        wTotSetAmt,
                        wSourceType,
                        wStatus,
                        wRemark,
                        wCurrCode_Org,
                        wFxRate,
                        wCompNo_Org,
                        wCageCodeIn_Org,
                        wAgentCodeIn_Org,
                        wAmount_Org,
                        wSettleRid,
                        wTotSetAmt_Org,
                        wRollingXML,
                        wTransferXML,
                        RecordStage
						FROM #sRollingCentreDtl_Update

				FOR XML RAW('Record'), TYPE)
				FOR XML PATH('DataSet') 
			)

			SELECT @sXMLStr_RollingCentreDtl = ctexml.xmlstr FROM ctexml
			EXEC spa.SetProcessRollingCentre @pRollingCentreDtlXML = @sXMLStr_RollingCentreDtl, -- xml
			@pRollingCentreRatioXML = NULL,
			@pBatchGuid = @sBatchGuid, -- varchar(30)
			@pSystage = 0, -- int
			@pStatus = 'O', -- char(1)
			@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
			@pChipCode = null, -- varchar(10)
			@pCurrCode = null, -- varchar(3)
			@pRateType = null, -- char(1)
			@pIsSkipNation = null, -- char(1)
			@pSettleCurrCode = null, --varchar(3)
			@pCompNo = @sCompNo,
			@pMainCompNo = @pMainCompNo, -- int
			@pUpdBy=@sUpdBy,
			@pUpdDt=@sUpdDt,
			@pNonceToken = '', -- varchar(64)
			@pRefNo		= '',-- varchar(30)
			@pPlayType	= '',-- varchar(15)
			@pFxRate = NULL,
			@pRemark = NULL,
			@pCustomerRid=0,
			@pDepositor='',
			@pIDNo='',
			@pIsOneToOneProgram='N',
			@pIsHiddenPlay='N',
			@pErrCode = @pErrCode output,
			@pErrMsg = @pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE Rolling Centre ERROR', 16, 1);
			END	
						
			UPDATE ert SET ert.wStatus_SMS = NULL
			FROM dbo.eRollTran ert
			WHERE ert.wTranNo = @pTranNo

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        	COMMIT
		END	

		SELECT CAST('OK'AS VARCHAR(10)) AS wResult

	END TRY
	BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @sCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH


	IF OBJECT_ID('tempdb..#sDataSet_RollingCentreChipI') IS NOT NULL
	DROP TABLE #sDataSet_RollingCentreChipI;
	IF OBJECT_ID('tempdb..#sRollingCentreDtl_Update') IS NOT NULL
	DROP TABLE #sRollingCentreDtl_Update

END














GO
