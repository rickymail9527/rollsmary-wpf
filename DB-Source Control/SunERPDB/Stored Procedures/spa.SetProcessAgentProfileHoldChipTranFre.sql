SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetProcessAgentProfileHoldChipTranFre]
(
   /*
	  版面: Apps - 凍結下線存款- 凍結或解凍存款單
	  2019-07-30 Fix bug
	  2019-08-01 LoginAgentCodeIn空時默認上線股東
	  2019-08-05 加 RAISERROR
	  2019-08-06 因sp名稱長，改短名稱，好放入eQueProcs
	  2019-08-07 11:58:49 若APP新增的凍結為一次性凍結, 需在備註中最後添加以下文字: 凍款類型: 一次性凍結 到期日期: yyyy-mm-dd ***s***

	    DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC [spa].[SetProcessAgentProfileHoldChipTranFre]
		N'{
			"TestMode": "0",
			"NonceToken": "",
			"LastUpdDT": "2019-06-21 11:33:23.46",
			"UpdDataSource":"APPS_SC_SET_AG_HOLD_CHIP_TRAN"
	    }',
		N'{
		    "RowID": "10000000010153",
			"FreezeType": "U",
			"LoginAgentCodeIn":"1000010180"
		}',10,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 

		--FreezeType 說明: F凍結  U解凍
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
	  @pJson NVARCHAR(MAX), 
	  @pMainCompNo INT,  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------

	DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileHoldChipTran', -- For RowID
    @sBeginTranCount	INT = 0 ,
    @sRecCount			INT = 0,
	@sRowID				BIGINT = 0,
	@sFreezeType        VARCHAR(1),
	@sLoginAgentCodeIn  VARCHAR(14),
	@sNow				DATETIME2 = dbo.fnUTC8Now(),
	@sProssXML          XML,
	@sGUID              VARCHAR(30),
	@sCustomerRID       BIGINT = 0;
  
	SET @sGUID = REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(23), @sNow,21),'-',''),':',''),'.',''),' ','') + '_1000_STC';    
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

    ----------Base Param------------------------------------
	DECLARE 
		@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@sNonceToken VARCHAR(64) = '',			
		@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

	SELECT * 
	INTO #sBaseDataSet_SetProcessAgentProfileHoldChipTranFreeze
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7) 
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileHoldChipTranFreeze ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetProcessAgentProfileHoldChipTranFreeze ds
	END
	---------- END Base Param------------------------------------

	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID) ,
            *
    INTO    #sDataSet_SetProcessAgentProfileHoldChipTranFreeze 
    FROM    
		OPENJSON(@pJson)		
	WITH (RowID BIGINT, FreezeType VARCHAR(1),LoginAgentCodeIn VARCHAR(14));  
	
	SELECT @sRowID = RowID,@sFreezeType = FreezeType,@sLoginAgentCodeIn =LoginAgentCodeIn  FROM #sDataSet_SetProcessAgentProfileHoldChipTranFreeze

	CREATE TABLE #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList  (
		     wCurrCode VARCHAR(3),
			 wCName    NVARCHAR(20),
			 wEName    NVARCHAR(20),
			 wFxRate   NUMERIC(12, 6),
			 wFxRateDivide  NUMERIC(12, 6),
			 wFxRate_Mth    NUMERIC(12, 6),
			 wFxRateDivide_Mth NUMERIC(12, 6),
			 wToCurrCode VARCHAR(3),
			 wCurrCodeAvailable  VARCHAR(1)
	);
	INSERT INTO #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList
	EXEC RollsMary.[spq].[GetCurrList] '', 'HKD', '', ''  
	
	BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			IF @sFreezeType NOT IN ('U','F')
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'FreezeType must be ''U'' or ''F'''
				RAISERROR(@pErrMsg,16,1);
			END

			IF NOT EXISTS(SELECT RowID FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] WHERE RowID = @sRowID AND  RecStatus = 'A')
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'Record not exists'
				RAISERROR(@pErrMsg,16,1);
			END

			IF ISNULL(@sLoginAgentCodeIn,'') = '' BEGIN
			  SELECT @sLoginAgentCodeIn = ma.wUpLvlAgentCodeIn FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] aph  
			  INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = aph.AgentCodeIn
			  WHERE aph.RowID = @sRowID AND aph.RecStatus = 'A'
			END

			--IF NOT EXISTS(SELECT 1 FROM [RollsMary].[dbo].[mAgent] WHERE wAgentCodeIn = @sLoginAgentCodeIn AND  wStatus IN ('A','I'))
			--BEGIN
			--    SET @pErrCode = 1001;
			--	SET @pErrMsg = N'LoginAgentCodeIn not exists'
			--	RAISERROR(@pErrMsg,16,1);
			--END

			--IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTranStatus WHERE ConfirmBy NOT IN (SELECT RowID FROM [RollsMary].[dbo].[mUsr] WHERE wStatus = 'ACTIVE'))
			--BEGIN
			--    SET @pErrCode = 1001;
			--	SET @pErrMsg = N'ConfirmBy not exists'
			--	RAISERROR(@pErrMsg,16,1);
			--END

			--IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTranStatus WHERE ConfirmCompNo NOT IN (SELECT wCompNo FROM [RollsMary].[dbo].[mCompany] WHERE wStatus = 'A'))
			--BEGIN
			--    SET @pErrCode = 1001;
			--	SET @pErrMsg = N'ConfirmCompNo not exists'
			--	RAISERROR(@pErrMsg,16,1);
			--END

		   IF @sFreezeType = 'F' BEGIN
				IF NOT EXISTS(SELECT 1 FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] aph 
						WHERE aph.RecStatus = 'A' AND RowID = @sRowID
						  AND aph.HoldStatus = 'O' AND ISNULL(FreezeUUID,'') = ''  
				)
				BEGIN
					SET @pErrCode = 1001;
					SET @pErrMsg = N'本單狀態不能凍結'
					RAISERROR(@pErrMsg,16,1);
				END
		   END 
		   ELSE BEGIN
		       IF NOT EXISTS(SELECT 1 FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] aph 
						WHERE aph.RecStatus = 'A' AND RowID = @sRowID
						  AND aph.HoldStatus = 'O' AND ISNULL(FreezeUUID,'') <> '' AND ISNULL(UnFreezeUUID,'') = ''  
				)
				BEGIN
					SET @pErrCode = 1001;
					SET @pErrMsg = N'本單狀態不能解凍'
					RAISERROR(@pErrMsg,16,1);
				END

				IF NOT EXISTS (SELECT 1 FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] da  
				                INNER JOIN RollsMary.dbo.eCapitalTran ct ON ct.wGUID = da.FreezeUUID AND ct.wTranType = 'CS' AND ct.wStatus = 'O'  WHERE da.RowID = @sRowID) BEGIN 
				    SET @pErrCode = 1001;
					SET @pErrMsg = N'對應的凍結單不存在或已解凍'
					RAISERROR(@pErrMsg,16,1);
				END
		   END

		   SELECT TOP 1 @sCustomerRID = c.RowID FROM  #sDataSet_SetProcessAgentProfileHoldChipTranFreeze ds 
		   INNER JOIN [SUNERP].[dbo].[AgentProfileHoldChipTran] aph ON ds.RowID = aph.RowID 
           INNER JOIN RollsMary.dbo.mCustomer c ON c.wAgentCodeIn = @sLoginAgentCodeIn
		   INNER JOIN RollsMary.dbo.mAgent ma  ON ma.wAgentCodeIn = @sLoginAgentCodeIn
           WHERE c.wCustCName = ma.wCName AND c.wStatus = 'A' --AND c.wType = 'CHIP'

		   --找不到同名Customer就新加
		   IF ISNULL(@sCustomerRID,0) = 0 BEGIN 
			   SELECT @sProssXML = (
								SELECT 0 AS RowID,10 AS wCompNo,'1000000001' AS wCageCodeIn,@sLoginAgentCodeIn AS wAgentCodeIn,ma.wCName AS wCustCName,'A' AS wStatus
								,'CAPITAL' AS wType,1000000000 AS wUpdBy,@sNow AS wUpdDt,'' AS wIDNo,NULL AS wGroup,'N' AS wIsTelbet
								FROM RollsMary.dbo.mAgent ma  
								WHERE ma.wAgentCodeIn = @sLoginAgentCodeIn
								FOR XML RAW('Record'), ROOT('DataSet'))
			   EXEC RollsMary.[spa].[SetCustomer] @sProssXML,'I',10,@sNonceToken,'N',@sCustomerRID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
			   IF @pErrCode > 0 BEGIN
			    RAISERROR (@pErrMsg, 16, 1);
		       END
		    END

			IF @sFreezeType = 'F' BEGIN
				--生成凍結存款單
				SET @sProssXML = ( '<DataSet>' + 
				   (SELECT wStoreType = 'STORE_C',wTtlAmt = 0,DtlID = 1 FOR XML RAW('ChipTranDtl')) +
				   (SELECT wDayIssueInterest = 0 ,wRate = 0,wIOURid = 0,wTtlAmt = 0,DtlID = 2 FOR XML RAW('CapitalTranDtl')) +
				   (SELECT RunData = 'Y',TranID=1,DtlID = 1,wTranSeq = 1, RowID = 0,wAgentCodeIn = da.AgentCodeIn,wTransferTranType = 'FROM',wTransferType='CASH',
						  wType = 'CASH',wCompNo = 10,wCageCodeIn='1000000001',wCounter = 1,wAmount = da.HoldChipAmt,wPenalty = 0,wCurrCode = da.CurrCode,
						  wFxRate = CASE WHEN da.CurrCode = 'HKD' THEN 1 ELSE ISNULL(c.wFxRate,1) END,
						  wFxRateToHKD=CASE WHEN da.CurrCode = 'HKD' THEN 1 ELSE ISNULL(c.wFxRate,1) END,wRefNo = '', 
						  wRemark=N'股東下線設定 股東'+ malvl.wAgentCode_Old + N' 凍結下線存款'+ da.CurrCode + ' ' + CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) +
									(CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END),
						  wSysRemark=N'[新增凍結存款單 金額(萬) ' + CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) + ' ' + c.wCName +
						   (CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END)  + ']' 
				   FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] da
				   LEFT JOIN #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList c ON da.CurrCode = c.wCurrCode
				   LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = da.AgentCodeIn
				   LEFT JOIN RollsMary.dbo.mAgent malvl ON malvl.wAgentCodeIn = @sLoginAgentCodeIn --ma.wUpLvlAgentCodeIn 
				   WHERE da.RowID = @sRowID
				   FOR XML RAW('TransferModelDtl')) +
				   (SELECT RunData = 'Y',TranID=1,DtlID = 2,wTranSeq = 2, RowID = 0,wAgentCodeIn = da.AgentCodeIn,wTransferTranType = 'TO',wTransferType='CAPITAL',
						  wType = 'H',wCompNo = 10,wCageCodeIn='1000000001',wCounter = 1,wAmount = da.HoldChipAmt,wPenalty = 0,wCurrCode = da.CurrCode,
						  wFxRate = CASE WHEN da.CurrCode = 'HKD' THEN 1 ELSE ISNULL(c.wFxRate,1) END,
						  wFxRateToHKD=CASE WHEN da.CurrCode = 'HKD' THEN 1 ELSE ISNULL(c.wFxRate,1) END,wRefNo = '', 
						  wRemark=N'股東下線設定 股東'+ malvl.wAgentCode_Old + N' 凍結下線存款'+ da.CurrCode + ' '  + CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) +
										(CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END),
						  wSysRemark=N'[新增凍結存款單 金額(萬) '+ CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) + ' '  + c.wCName +
						   (CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END)  + ']' 
				   FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] da
				   LEFT JOIN #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList c ON da.CurrCode = c.wCurrCode
				   LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = da.AgentCodeIn
				   LEFT JOIN RollsMary.dbo.mAgent malvl ON malvl.wAgentCodeIn = @sLoginAgentCodeIn --ma.wUpLvlAgentCodeIn 
				   WHERE da.RowID = @sRowID
				   FOR XML RAW('TransferModelDtl')) +
				   (SELECT wMainCompNo = 10,wMainCageCodeIn='1000000001',wMainCounter=1,wCompNo=10,wCageCodeIn='1000000001',wCounter=1,wUpdBy=1000000000,wDepositor = ma.wCName,wCustomerRid=@sCustomerRID,
						  wIDNo = '',wFuncCd='FINANCIAL_CENTRE',wAgentCodeIn =  da.AgentCodeIn,wSearchOverSea='N',
						  wRemark = N'股東下線設定 股東'+ malvl.wAgentCode_Old + N' 凍結下線存款'+ da.CurrCode + ' '  + CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) +
									(CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END),
						  wSysRemark=N'[新增凍結存款單 金額(萬) '+ CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) + ' '  + c.wCName  +
						   (CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END) + ']',wCheckGuid ='Y',wCanVoid='Y',wRateBase='D',wType='',pSendSMS='True',
						  wWithStore='N',wWinFirst='N',wSelfTransfer='N',wDiffCurrRtnMRate='N',wHardCodeFlow1='N',wSkipSpecialIOU='N',wCRMSkipIVR='N',wRequestRID=0,wRequestSkipIVR='N'
					FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] da  
					LEFT JOIN #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList c ON da.CurrCode = c.wCurrCode
					LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = da.AgentCodeIn
					LEFT JOIN RollsMary.dbo.mAgent malvl ON malvl.wAgentCodeIn = @sLoginAgentCodeIn --ma.wUpLvlAgentCodeIn 
					WHERE da.RowID = @sRowID
					FOR XML RAW('TransferModel')) + '</DataSet>'
			   )
			   --SELECT @sProssXML;
			   EXEC RollsMary.[spa].[SetTransferCentre] @pXML = @sProssXML,
														@pTryRun = 'N',
														@pNonceToken = '',
														@pRtnTable = @pReturnResultSet,
														@pGUID = @sGUID,
														@pErrCode = @pErrCode OUTPUT,
														@pErrMsg = @pErrMsg OUTPUT

			END
			ELSE BEGIN
			   --解凍存款單
			   SET @sProssXML = ( '<DataSet>' + 
				   (SELECT wDayIssueInterest = 0 ,wRate = 0,wIOURid = 0,wTtlAmt = da.HoldChipAmt,DtlID = 1
				    FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] da
					WHERE da.RowID = @sRowID
				    FOR XML RAW('CapitalTranDtl')) +
				   (SELECT RunData = 'Y',TranID=1,DtlID = 1,wTranSeq = 1, RowID = 0,wAgentCodeIn = da.AgentCodeIn,wTransferTranType = 'FROM',wTransferType='CAPITAL',
						  wType = 'H',wCompNo = 10,wCageCodeIn='1000000001',wCounter = 1,wAmount = da.HoldChipAmt,wPenalty = 0,wCurrCode = da.CurrCode,
						  wFxRate = CASE WHEN da.CurrCode = 'HKD' THEN 1 ELSE ISNULL(c.wFxRate,1) END,
						  wFxRateToHKD=CASE WHEN da.CurrCode = 'HKD' THEN 1 ELSE ISNULL(c.wFxRate,1) END,wRefNo = ct.wRefNo, 
						  wRemark=N'股東下線設定 股東'+ malvl.wAgentCode_Old + N' 解凍下線存款'+ da.CurrCode + ' ' + CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) +
									(CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END) ,
						  wSysRemark=N'[解除凍結存款單 ' + ct.wRefNo + N' 金額(萬) ' + CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) + ' ' + c.wCName +
						   (CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END)  + ']'
				   FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] da
				   LEFT JOIN #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList c ON da.CurrCode = c.wCurrCode
				   LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = da.AgentCodeIn
				   LEFT JOIN RollsMary.dbo.mAgent malvl ON malvl.wAgentCodeIn = @sLoginAgentCodeIn --ma.wUpLvlAgentCodeIn 
				   LEFT JOIN RollsMary.dbo.eCapitalTran ct ON ct.wGUID = da.FreezeUUID AND ct.wTranType = 'CS' AND ct.wStatus = 'O' 
				   WHERE da.RowID = @sRowID
				   FOR XML RAW('TransferModelDtl')) +
				   (SELECT wMainCompNo = 10,wMainCageCodeIn='1000000001',wMainCounter=1,wCompNo=10,wCageCodeIn='1000000001',wCounter=1,wUpdBy=1000000000,wDepositor = ma.wCName,wCustomerRid=@sCustomerRID,
						  wIDNo = '',wFuncCd='FINANCIAL_CENTRE',wAgentCodeIn =  da.AgentCodeIn,wSearchOverSea='N',wRemark=N'股東下線設定 股東'+ malvl.wAgentCode_Old + N' 解凍下線存款'+ da.CurrCode + ' '+ CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) +
									(CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END) ,
						  wSysRemark=N'[解除凍結存款單 ' + ct.wRefNo + N' 金額(萬) '+ CONVERT(NVARCHAR,CONVERT(FLOAT, da.HoldChipAmt/10000)) + ' ' + c.wCName +
						   (CASE WHEN da.ExpiryType = 'ONETIME' THEN N' 凍款類型: 一次性凍結' + N' 到期日期:' + FORMAT(da.ExpiryDate,'yyyy-MM-dd') ELSE '' END) + ']',wCheckGuid ='Y',wCanVoid='Y',wRateBase='D',wType='',pSendSMS='True',
						  wWithStore='N',wWinFirst='N',wSelfTransfer='N',wDiffCurrRtnMRate='N',wHardCodeFlow1='N',wSkipSpecialIOU='N',wCRMSkipIVR='N',wRequestRID=0,wRequestSkipIVR='N'
					FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] da  
					LEFT JOIN #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList c ON da.CurrCode = c.wCurrCode
					LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = da.AgentCodeIn
					LEFT JOIN RollsMary.dbo.mAgent malvl ON malvl.wAgentCodeIn = @sLoginAgentCodeIn --ma.wUpLvlAgentCodeIn 
					LEFT JOIN RollsMary.dbo.eCapitalTran ct ON ct.wGUID = da.FreezeUUID AND ct.wTranType = 'CS' AND ct.wStatus = 'O' 
					WHERE da.RowID = @sRowID
					FOR XML RAW('TransferModel')) + '</DataSet>'
			   )
			   --SELECT @sProssXML;
			   EXEC RollsMary.[spa].[SetTransferCentre] @pXML = @sProssXML,
														@pTryRun = 'N',
														@pNonceToken = '',
														@pRtnTable = @pReturnResultSet,
														@pGUID = @sGUID,
														@pErrCode = @pErrCode OUTPUT,
														@pErrMsg = @pErrMsg OUTPUT

			END

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
		    END

			DECLARE @sProcessJson NVARCHAR(MAX);	
            SELECT @sProcessJson =  (SELECT aph.RowID, aph.CrtTimestamp, aph.AgentCodeIn, aph.RequestRefNo, aph.HoldType, 
					aph.ExpiryType, aph.ExpiryDate, aph.CurrCode, aph.HoldChipAmt, 
					 CASE WHEN @sFreezeType = 'F' THEN @sGUID ELSE aph.FreezeUUID END AS FreezeUUID, 
					 CASE WHEN @sFreezeType = 'U' THEN @sGUID ELSE aph.UnFreezeUUID END AS UnFreezeUUID, 
					1000000000 AS ConfirmBy, 10 AS ConfirmCompNo, 
					HoldStatus = CASE WHEN @sFreezeType = 'F' THEN 'O' ELSE 'C' END, RecStatus = 'A', UpdDT = @sNow,RecordState = 'U'
			FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] aph 
			WHERE aph.RowID = @sRowID
			FOR JSON PATH);

			EXEC [spa].[SetProcessAgentProfileHoldChipTran] @pBaseJson,@sProcessJson, @pMainCompNo ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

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
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH

		IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentProfileHoldChipTranFreeze') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetProcessAgentProfileHoldChipTranFreeze;	
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileHoldChipTranFreeze') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileHoldChipTranFreeze;	 
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileHoldChipTranFreeze_CurrList;	   
END
GO
