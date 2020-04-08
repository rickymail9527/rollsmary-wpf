SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [telb].[SCMv3_ActionExtGrpConfirm] (
	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pTelebetTranDtlRID		BIGINT,
	@pUpdBy					BIGINT,
	@pAuthBy				BIGINT,
	@pTryRun				CHAR(1) = 'Y',
	@pNonceToken			VARCHAR(64),
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pUUID					VARCHAR(30) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (SELECT ttd.SysStatus FROM SUNERP.dbo.TelebetTranDtl ttd WHERE ttd.RowID = @pTelebetTranDtlRID) <> 'O'
	BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'記錄不正確'
		RETURN;
	END

	DECLARE	@Result AS TABLE (
		TranID INT,
		DtlID INT,
		wTranSeq INT,
		wTranSubSeq INT,
		wTransferTranType VARCHAR(6),
		wTranType VARCHAR(6),
		wTransferType VARCHAR(20),
		wType VARCHAR(10),
		wStoreType VARCHAR(10),
		wRefNo VARCHAR(20),
		RowID BIGINT,
		wTranAgentCodeIn VARCHAR(14),
		wTranAgentCode NVARCHAR(20),
		wTranAgentCode_Display NVARCHAR(30),
		wRelateAgentCodeIn VARCHAR(14),
		wRelateAgentCode NVARCHAR(20),
		wCompNo INT,
		wCompCName NVARCHAR(20),
		wLocationGrp VARCHAR(15),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),
		wCounter VARCHAR(2),
		wCurrCode VARCHAR(3),
		wCurDateTime DATETIME2,
		wRemark NVARCHAR(1500),
		wSysRemark NVARCHAR(1500),
		wIsInternalTran CHAR(1),
		wAmount NUMERIC(18, 4),
		wAmountHKD NUMERIC(18, 4),
		wFxRate NUMERIC(12, 6),
		wFxRateToHKD NUMERIC(12, 6),
		wPenalty NUMERIC(18, 4),
		wPenaltyHKD NUMERIC(18, 4),
		wAction CHAR(1),
		wCustomerRID BIGINT,
		wCustomer NVARCHAR(50),
		wPrtPage INT
	);
	--SELECT * FROM  @Result	RETURN

	Create table #sCurrList_Telebet
	(	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr varchar(3)		
	);

	Insert into #sCurrList_Telebet (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	EXEC dbo.spqGetCurrList '', 'HKD', '', '';	

	DECLARE 
		@sBeginTranCount INT = 0,
		@sTransferAgentCodeIn VARCHAR(14) = '',
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sUUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TBE'),
		@sXMLStr NVARCHAR(MAX) = '',
		@sAdmissionID BIGINT = 0,
		@sAdmissionIDRemark NVARCHAR(30) = N'',
		@sNow DATETIME2 = dbo.fnUTC8Now();

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
		SELECT @sTransferAgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SCMV3_STORE_CARD'

		SELECT 
			@sCustomerRID = tt.CustomerRID,
			@sCustomerCName = mc.wCustCName,
			@sAdmissionID = tt.AdmissionID
		FROM SUNERP.dbo.TelebetTranDtl ttd
		INNER JOIN SUNERP.dbo.TelebetTran tt
			ON tt.AdmissionID = ttd.AdmissionID
		INNER JOIN dbo.mCustomer mc
			ON mc.RowID = tt.CustomerRID
		WHERE ttd.RowID = @pTelebetTranDtlRID

		SET @sAdmissionIDRemark = N' [入場編號:' + CAST(@sAdmissionID AS NVARCHAR(10)) + ']'

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		BEGIN --提取團M, 轉入公司戶口
			SET @sXMLStr = '';
				
			SET @sXMLStr = (SELECT																																																																											 
			(SELECT 
			wMainCompNo	= @pMainCompNo
			,wMainCageCodeIn = @pMainCageCodeIn
			,wMainCounter = @pMainCounter
			,wCompNo = ttd.CompNo
			,wCageCodeIn = ttd.CageCodeIn
			,wCounter = '1'
			,wUpdBy	= @pUpdBy	
			,wAuthBy = @pAuthBy
			,wDepositor	= @sCustomerCName
			,wCustomerRid = @sCustomerRid
			,wIDNo = ''
			,wFuncCd = 'telb.SCMv3_ActionExtGrpConfirm'	
			,wAgentCodeIn = tt.AgentCodeIn
			FROM SUNERP.dbo.TelebetTranDtl ttd 
			INNER JOIN SUNERP.dbo.TelebetTran tt
				ON tt.AdmissionID = ttd.AdmissionID
			WHERE ttd.RowID = @pTelebetTranDtlRID
			FOR XML RAW('TransferModel'), TYPE) ,

			(SELECT 
			RunData = 'Y'					
			,TranID = 1
			,DtlID = 1
			,wTranSeq = '1'
			,RowID = 0
			,wAgentCodeIn = tt.AgentCodeIn
			,wTransferTranType = 'FROM'
			,wTransferType = 'CAPITAL'
			,wType = 'G'
			,wCompNo = ttd.CompNo
			,wCageCodeIn = ttd.CageCodeIn
			,wCounter = '1'
			,wAmount = ttd.Amount
			,wCurrCode = tt.CurrCode
			,wFxRate = 1
			,wFxRateToHKD = cl.wFxRate
			,wRefNo = ''
			,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(ttd.Amount / 10000 AS NUMERIC(18, 4)))) + N' 萬' + tt.CurrCode + @sAdmissionIDRemark
			,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(ttd.Amount / 10000 AS NUMERIC(18, 4)))) + N' 萬' + tt.CurrCode + @sAdmissionIDRemark
			FROM SUNERP.dbo.TelebetTranDtl ttd 
			INNER JOIN SUNERP.dbo.TelebetTran tt
				ON tt.AdmissionID = ttd.AdmissionID
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = tt.AgentCodeIn
			INNER JOIN #sCurrList_Telebet cl
				ON tt.CurrCode = cl.wCurr
			WHERE ttd.RowID = @pTelebetTranDtlRID
			FOR XML RAW('TransferModelDtl'), TYPE), 

			(SELECT 
			DtlID = '1'
			,wStoreType = 'STORE_C'  
			FROM SUNERP.dbo.TelebetTranDtl ttd 
			WHERE ttd.RowID = @pTelebetTranDtlRID
			FOR XML RAW('ChipTranDtl'), TYPE), 

			(SELECT 
			RunData = 'Y'					
			,TranID = 1
			,DtlID = 2
			,wTranSeq = '2'
			,RowID = 0
			,wAgentCodeIn = @sTransferAgentCodeIn
			,wTransferTranType = 'TO'
			,wTransferType = 'CHIP'
			,wType = 'B'
			,wCompNo = ttd.CompNo
			,wCageCodeIn = ttd.CageCodeIn
			,wCounter = '1'
			,wAmount = ttd.Amount 
			,wCurrCode = tt.CurrCode			
			,wFxRate = 1
			,wFxRateToHKD = cl.wFxRate
			,wRefNo = ''
			,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(ttd.Amount / 10000 AS NUMERIC(18, 4)))) + N' 萬' + tt.CurrCode + @sAdmissionIDRemark
			,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(ttd.Amount / 10000 AS NUMERIC(18, 4)))) + N' 萬' + tt.CurrCode + @sAdmissionIDRemark

			FROM SUNERP.dbo.TelebetTranDtl ttd 
			INNER JOIN SUNERP.dbo.TelebetTran tt
				ON tt.AdmissionID = ttd.AdmissionID
			INNER JOIN #sCurrList_Telebet cl
				ON tt.CurrCode = cl.wCurr
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = @sTransferAgentCodeIn
			WHERE ttd.RowID = @pTelebetTranDtlRID
			FOR XML RAW('TransferModelDtl'), TYPE),

			(SELECT 
			DtlID = '2'
			,wStoreType = 'STORE_C'  
			FROM SUNERP.dbo.TelebetTranDtl ttd 
			WHERE ttd.RowID = @pTelebetTranDtlRID
			FOR XML RAW('ChipTranDtl'), TYPE)

			FOR XML PATH('DataSet'))
				
			--SELECT @sXMLStr

			INSERT INTO @Result
			exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sUUID output,@pErrCode output,@pErrMsg OUTPUT
				
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END 
		END 
		
		SET @pUUID = @sUUID;

		SELECT * FROM @Result --這個放在前面，是為了dbml不被下面的sp影響到return

		DECLARE @sTestMode INT = 0,
				@sSetProcessTelebetTranDtlFundInRefXML XML

		SET @sTestMode = IIF(@pTryRun='Y',1,0)

		--插入數據到TelebetTranDtlFundInRef完成Binding
		SET @sSetProcessTelebetTranDtlFundInRefXML = (SELECT  0 AS RowID, 
																@sAdmissionID AS AdmissionID, 
																@pTelebetTranDtlRID AS TelebetTranDtlRID, 
																'CHIPB' AS ActionType, 
																@sUUID AS UUID, 
																@pUpdBy AS UpdBy, 
																@sNow AS UpdDT,
																'I' AS RecordState  
													  FOR XML RAW('Record'),ROOT('DataSet'));

		EXEC SUNERP.spa.SetProcessTelebetTranDtlFundInRef @pXML = @sSetProcessTelebetTranDtlFundInRefXML,                 -- xml
		                                                  @pMainCompNo = @pMainCompNo,             -- int
		                                                  @pTestMode = @sTestMode,               -- int
		                                                  @pNonceToken = @pNonceToken,            -- varchar(64)
		                                                  @pReturnResultSet = 'N',       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END 
		

		--需要生成轉碼卡和場面記錄
		EXEC SUNERP.spa.SetProcessTeleBetApprovalFundInComplete @pTelebetTranDtlRID = @pTelebetTranDtlRID,      -- bigint
		                                                        @pUpdBy = @pUpdBy,                  -- bigint
		                                                        @pMainCompNo = @pMainCompNo,             -- int
		                                                        @pTestMode = @sTestMode,               -- int
		                                                        @pNonceToken = @pNonceToken,            -- varchar(64)
		                                                        @pErrCode = @pErrCode OUTPUT, -- int
		                                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH
	
	IF OBJECT_ID('tempdb..#sCurrList_Telebet') IS NOT NULL
	DROP TABLE #sCurrList_Telebet

	IF OBJECT_ID('tempdb..#sSetTelebetExchange_BPlayResult') IS NOT NULL
	DROP TABLE #sSetTelebetExchange_BPlayResult
	IF OBJECT_ID('tempdb..#sTeleBetOverfloatPointData') IS NOT NULL
	DROP TABLE #sTeleBetOverfloatPointData
	IF OBJECT_ID('tempdb..#sTeleBetCapitalData') IS NOT NULL
	DROP TABLE #sTeleBetCapitalData
	IF OBJECT_ID('tempdb..#sTeleBetMarkerData') IS NOT NULL
	DROP TABLE #sTeleBetMarkerData
	IF OBJECT_ID('tempdb..#sTeleBetTranData') IS NOT NULL
	DROP TABLE #sTeleBetTranData
	IF OBJECT_ID('tempdb..#sTeleBetInternalTran') IS NOT NULL
	DROP TABLE #sTeleBetInternalTran
	IF OBJECT_ID('tempdb..#stmpTeleBetTranData') IS NOT NULL
	DROP TABLE #stmpTeleBetTranData
END



GO
