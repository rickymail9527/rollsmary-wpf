SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReferrerTransferCentre]
(

	/*
		版面:推薦人提存卡
	*/

	@pBaseJson NVARCHAR(MAX),
	@pJson NVARCHAR(MAX),
	@pTryRun		CHAR(1),
	@pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1) = 'Y',
	@pGUID			VARCHAR(30) OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT

)
AS
--DECLARE
--	@pBaseJson NVARCHAR(MAX) = '{"TestMode":0,"NonceToken":""}',
--	@pJson NVARCHAR(MAX) = '{
--					"TransferModel":{
--						"MainCompNo":95,
--						"MainCageCodeIn":"9500000001",
--						"MainCounter":"1",
--						"CompNo":95,
--						"CageCodeIn":"9500000001",
--						"Counter":"1",
--						"UpdBy":1000000124,
--						"AuthBy":0,
--						"Depositor":"abc",
--						"CustomerRid":-1,
--						"IDNo":"AB1234",
--						"FuncCd":"SetReferrerTransferCentre",
--						"ReferrerProfileRID":"10000000010000",
--						"Remark":"",
--						"SMSRemark":"",
--						"SubType":"DEPOSIT",		
--						"RecordSource":"MARY"	
--					},
--					"TransferModelDtl":[{
--						"TranID":1,
--						"DtlID":1,
--						"TranSeq":1,
--						"TransferTranType":"FROM",
--						"TransferType":"CHIP",
--						"RowID":0,
--						"ReferrerProfileRID":10000000010000,
--						"AgentCodeIn":"",
--						"CompNo":95,
--						"CageCodeIn":"9500000001",
--						"Counter":"1",
--						"Amount":100,
--						"CurrCode":"HKD",
--						"FxRate":1,
--						"FxRateToHKD":1,
--						"Remark":"",
--						"SysRemark":""
--					},{
--						"TranID":1,
--						"DtlID":2,
--						"TranSeq":2,
--						"TransferTranType":"TO",
--						"TransferType":"CHIP",
--						"RowID":0,
--						"ReferrerProfileRID":null,
--						"AgentCodeIn":"1000010180",
--						"CompNo":95,
--						"CageCodeIn":"9500000001",
--						"Counter":"1",
--						"Amount":100,
--						"CurrCode":"HKD",
--						"FxRate":1,
--						"FxRateToHKD":1,
--						"Remark":"",
--						"SysRemark":""
--					}]
--				}',
--	@pTryRun		CHAR(1) = 'Y',
--	@pNonceToken	VARCHAR(64) = '', 
--	@pRtnTable		CHAR(1) = 'Y',
--	@pGUID			VARCHAR(30) ,
--	@pErrCode		INT = 0 ,
--	@pErrMsg		NVARCHAR(200) 



BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0,
        @sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
        @sTestMode INT = 0,                               -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
        @sNonceToken VARCHAR(64);

	DECLARE		
		@pMainCompNo				INT	= 0,
		@pCompNo					INT	= 0,
		@pCageCodeIn				VARCHAR(14),
		@sAgentCodeIn_Referrer		VARCHAR(14) = '',
		@sIsTransfer				CHAR(1) = 'N',
		@sUpdBy						BIGINT,
		@sAuthBy					BIGINT,
		@sSubType					VARCHAR(10),
		@sRecordSource				VARCHAR(10),
		@sXMLStr					NVARCHAR(MAX)	= ''
	
	SELECT @pErrCode = 0, @pErrMsg = '';
	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN RollsMary.dbo.fnGetGuid(@pMainCompNo,'REC') ELSE @pGUID END
	SELECT @sAgentCodeIn_Referrer = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = 'ZZ29984'
	
	DECLARE @BaseJsonDataTable TABLE
    (
        TestMode INT,
        NonceToken VARCHAR(64)
    );

    DECLARE @vReferrerTransferModel TABLE
    (
		MainCompNo				INT
		,MainCageCodeIn			VARCHAR(14)
		,MainCounter			VARCHAR(2)
		,CompNo					INT
		,CageCodeIn				VARCHAR(14)
		,Counter				VARCHAR(2)
		,UpdBy					BIGINT
		,AuthBy					BIGINT
		,Depositor				NVARCHAR(50)
		,CustomerRid			BIGINT
		,IDNo					VARCHAR(30)
		,FuncCd					VARCHAR(100)
		,ReferrerProfileRID			VARCHAR (14)
		,Remark					NVARCHAR(500)
		,SMSRemark				NVARCHAR(1500)
		,SubType				VARCHAR(10)
		,RecordSource			VARCHAR(10)
    );

	DECLARE @vReferrerTransferModelDtl TABLE
    (
		-- Tran Header
		TranID INT, DtlID INT, TranSeq INT,
		/*******************
		wTransferTranType
		FROM | TO | UPDATE | VOID 
		********************/
		TransferTranType VARCHAR(6), 
		/*******************
		wTransferType
		CASH | CHIP | IOU | SPIOU | CAPITAL 
		********************/
		TransferType VARCHAR(20),
		
		-- Tran Data
		RowID					BIGINT
		,ReferrerProfileRID			BIGINT
		,AgentCodeIn			VARCHAR(14)
		,CompNo				INT
		,CageCodeIn			VARCHAR(14)
		,Counter				VARCHAR(2)
		,Amount				NUMERIC(18, 4)
		,CurrCode				VARCHAR(3)
		,FxRate				NUMERIC(38,32)
		,FxRateToHKD			NUMERIC(12, 6)
		,Remark				NVARCHAR(1500)
		,SysRemark				NVARCHAR(1500)
    );

	DECLARE @TCResult AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action
	)

	--BaseJson
	BEGIN 
		-- insert baseJson and Json into temp tables 
		INSERT INTO @BaseJsonDataTable
		(
			TestMode,
			NonceToken
		)
		SELECT TestMode,
			   NonceToken
		FROM
			OPENJSON(@pBaseJson)
			WITH
			(
				TestMode INT '$.TestMode',
				NonceToken VARCHAR(64) '$.NonceToken'
			);

		IF EXISTS (SELECT 1 FROM @BaseJsonDataTable b)
		BEGIN
			SELECT TOP 1
				   @sTestMode = ISNULL(b.TestMode, 0),
				   @sNonceToken = ISNULL(b.NonceToken, '')
			FROM @BaseJsonDataTable b;
		END;
	END;
	
	INSERT INTO @vReferrerTransferModel
    (
        MainCompNo,
        MainCageCodeIn,
        MainCounter,
        CompNo,
        CageCodeIn,
        Counter,
        UpdBy,
        AuthBy,
        Depositor,
        CustomerRid,
        IDNo,
        FuncCd,
        ReferrerProfileRID,
        Remark,
        SMSRemark,
		SubType,
		RecordSource
    )
	SELECT MainCompNo,
		   MainCageCodeIn,
		   MainCounter,
		   CompNo,
		   CageCodeIn,
		   Counter,
		   UpdBy,
		   AuthBy,
		   Depositor,
		   CustomerRid,
		   IDNo,
		   FuncCd,
		   ReferrerProfileRID,
		   Remark,
		   SMSRemark,
		   SubType,
		   RecordSource
	FROM
		OPENJSON(@pJson, '$.TransferModel')
		WITH
		(
			MainCompNo INT '$.MainCompNo',
			MainCageCodeIn VARCHAR(14) '$.MainCageCodeIn',
			MainCounter VARCHAR(2) '$.MainCounter',
			CompNo INT '$.CompNo',
			CageCodeIn VARCHAR(14) '$.CageCodeIn',
			Counter VARCHAR(2) '$.Counter',
			UpdBy BIGINT '$.UpdBy',
			AuthBy BIGINT '$.AuthBy',
			Depositor NVARCHAR(50) '$.Depositor',
			CustomerRid BIGINT '$.CustomerRid',
			IDNo VARCHAR(30) '$.IDNo',
			FuncCd VARCHAR(100) '$.FuncCd',
			ReferrerProfileRID VARCHAR(14) '$.ReferrerProfileRID',
			Remark NVARCHAR(500) '$.Remark',
			SMSRemark NVARCHAR(1500) '$.SMSRemark',
			SubType VARCHAR(10) '$.SubType',
			RecordSource VARCHAR(10) '$.RecordSource'
		);

	INSERT INTO @vReferrerTransferModelDtl
    (
        TranID,
        DtlID,
        TranSeq,
        TransferTranType,
        TransferType,
        RowID,
        ReferrerProfileRID,
		AgentCodeIn,
        CompNo,
        CageCodeIn,
        Counter,
        Amount,
        CurrCode,
        FxRate,
        FxRateToHKD,
        Remark,
        SysRemark
    )
	SELECT TranID,
		   DtlID,
		   TranSeq,
		   TransferTranType,
		   TransferType,
		   RowID,
		   ISNULL(ReferrerProfileRID,0) AS RefferrerRID,
		   AgentCodeIn,
		   CompNo,
		   CageCodeIn,
		   Counter,
		   Amount,
		   CurrCode,
		   FxRate,
		   FxRateToHKD,
		   Remark,
		   SysRemark
	FROM
		OPENJSON(@pJson, '$.TransferModelDtl')
		WITH
		(
			TranID INT '$.TranID',
			DtlID INT '$.DtlID',
			TranSeq INT '$.TranSeq',
			TransferTranType VARCHAR(6) '$.TransferTranType',
			TransferType VARCHAR(20) '$.TransferType',
			RowID BIGINT '$.RowID',
			ReferrerProfileRID BIGINT '$.ReferrerProfileRID',
			AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
			CompNo INT '$.CompNo',
			CageCodeIn VARCHAR(14) '$.CageCodeIn',
			Counter VARCHAR(2) '$.Counter',
			Amount NUMERIC(18, 4) '$.Amount',
			CurrCode VARCHAR(3) '$.CurrCode',
			FxRate NUMERIC(38, 32) '$.FxRate',
			FxRateToHKD NUMERIC(12, 6) '$.FxRateToHKD',
			Remark NVARCHAR(1500) '$.Remark',
			SysRemark NVARCHAR(1500) '$.SysRemark'
		);

	--Update Referrer AgentCodeIn
	UPDATE vrtmd SET vrtmd.AgentCodeIn = @sAgentCodeIn_Referrer
	FROM @vReferrerTransferModelDtl vrtmd WHERE vrtmd.ReferrerProfileRID != 0 AND ISNULL(vrtmd.AgentCodeIn,'') = ''

	--Get Base Value
	SELECT @pMainCompNo = MainCompNo, @pCompNo = CompNo, @pCageCodeIn = CageCodeIn, @sUpdBy = UpdBy, @sAuthBy = AuthBy, @sSubType = SubType, @sRecordSource = RecordSource 
	FROM @vReferrerTransferModel

	IF (SELECT COUNT(1) FROM @vReferrerTransferModelDtl vrtmd) > 1
	BEGIN
		SET @sIsTransfer = 'Y'
	END

	--Checking
	--1. Check Type
	--2. Check ReferrerProfileRID
	--3. Check Referrer Balance
	IF (SELECT COUNT(1) FROM @vReferrerTransferModelDtl) = 0
	BEGIN
		SET @pErrCode = 10000010
		SET @pErrMsg = 'Incorrect json'
	END

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000014 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'Incorrect wTransferType or TransferTranType' ELSE '' END 
		FROM @vReferrerTransferModelDtl WHERE TransferTranType NOT IN ('FROM','TO') OR TransferType NOT IN ('CHIP','CASH')
	END

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000018 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤 - 沒有戶口號碼' ELSE '' END
		FROM @vReferrerTransferModelDtl WHERE AgentCodeIn = '' AND ReferrerProfileRID <= 0
	END	

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 10000018 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN N'資料錯誤 - 推薦人不存在' ELSE '' END
		FROM @vReferrerTransferModelDtl dtl
		INNER JOIN dbo.ReferrerProfile rp
		ON dtl.ReferrerProfileRID = rp.RowID
	END	

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000018 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'資料錯誤' ELSE '' END
		FROM @vReferrerTransferModelDtl dtl
		WHERE dtl.ReferrerProfileRID > 0 AND dtl.AgentCodeIn != @sAgentCodeIn_Referrer
	END	

	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) > 0 THEN 10000026 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) > 0 THEN N'結存不足' ELSE '' END 
		FROM @vReferrerTransferModelDtl dtl
		LEFT JOIN dbo.ReferrerBal bal
		ON dtl.ReferrerProfileRID = bal.ReferrerProfileRID
		AND dtl.CurrCode = bal.CurrCode
		WHERE TransferTranType = 'FROM'
		AND TransferType = 'CHIP'
		AND dtl.Amount > ISNULL(bal.ChipAmt,0)
		AND dtl.ReferrerProfileRID > 0
	END

	IF @pErrCode = 0 
	BEGIN TRY
	
		--SELECT * FROM @vReferrerTransferModel;
		--SELECT * FROM @vReferrerTransferModelDtl;

		--Create TransferCentre Model XML
		SET @sXMLStr = '';

		SET @sXMLStr = (SELECT
		(SELECT tm.MainCompNo AS wMainCompNo,
                tm.MainCageCodeIn AS wMainCageCodeIn,
                tm.MainCounter AS wMainCounter,
                tm.CompNo AS wCompNo,
                tm.CageCodeIn AS wCageCodeIn,
                tm.Counter AS wCounter,
                tm.UpdBy AS wUpdBy,
                tm.AuthBy AS wAuthBy,
                tm.Depositor AS wDepositor,
                tm.CustomerRid AS wCustomerRid,
                tm.IDNo AS wIDNo,
                tm.FuncCd AS wFuncCd,
                @sAgentCodeIn_Referrer AS wAgentCodeIn,
                tm.Remark AS wRemark,
                tm.SMSRemark AS wSMSRemark,
                'Y' AS wCheckGuid,
				'Y' AS wCanVoid
		FROM @vReferrerTransferModel tm
		FOR XML RAW('TransferModel'), TYPE) ,
				
		(SELECT 'Y' AS RunData,
                td.TranID,
                td.DtlID,
                td.TranSeq AS wTranSeq,
                td.TransferTranType AS wTransferTranType,
                td.TransferType AS wTransferType,
                td.RowID AS wRowID,
                td.AgentCodeIn AS wAgentCodeIn,
                'B' AS wType,
                td.CompNo AS wCompNo,
                td.CageCodeIn AS wCageCodeIn,
                td.Counter AS wCounter,
                td.Amount AS wAmount,
                0 AS wPenalty,
                td.CurrCode AS wCurrCode,
                td.FxRate AS wFxRate,
                td.FxRateToHKD AS wFxRateToHKD,
                td.Remark AS wRemark,
                td.SysRemark AS wSysRemark
		FROM @vReferrerTransferModelDtl td
		FOR XML RAW('TransferModelDtl'), TYPE), 

		(SELECT 
		rct.DtlID
		,wStoreType = 'WIN_C'
		FROM @vReferrerTransferModelDtl rct 
		FOR XML RAW('ChipTranDtl'), TYPE) 

		FOR XML PATH('DataSet'));

		IF (@pTryRun = 'N' AND @pErrCode = 0)
		BEGIN
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			--RunTransferCentre
			INSERT INTO @TCResult
			exec [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT;
			
			IF @pErrCode > 0 BEGIN		
				RAISERROR (@pErrMsg, 16, 1);
			END; 	
						
			--SetReferrerChipTran
			DECLARE @vJson      NVARCHAR(MAX) = ''

			SET @vJson = (
				SELECT  RowID = 0,
						CrtTimestamp = @sUpdDt,
						ReferrerProfileRID = tm.ReferrerProfileRID,
						CompNo = @pCompNo,
						CageCodeIn,
						TranType = CASE WHEN tm.TransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END,
						SubType = @sSubType,
						CurrCode = tm.CurrCode,
						FxRate = tm.FxRate,
						Amt = tm.Amount,
						ToSetAmt = 0,
						UUID = @pGUID,
						IsTransfer = @sIsTransfer,
						CustomerRid = rs.wCustomerRID,
						SysRemark = tm.SysRemark,
						Remark = tm.Remark,
						UpdBy = @sUpdBy,
						UpdDT = @sUpdDt,
						AuthBy = @sAuthBy,
						RecordSource = @sRecordSource
				FROM @vReferrerTransferModelDtl tm
				LEFT JOIN @TCResult rs
				ON rs.TranID = tm.TranID 
				AND rs.DtlID = tm.DtlID
				AND rs.wTranAgentCodeIn = tm.AgentCodeIn
				WHERE tm.ReferrerProfileRID > 0
				AND tm.TransferType = 'CHIP'
				FOR JSON PATH
			);

			EXEC spa.SetReferrerChipTran @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                             @pJson = @vJson,                 -- nvarchar(max)
			                             @pActionType = 'I',            -- char(1)
			                             @pMainCompNo = @pMainCompNo,             -- int
			                             @pIsReturnRID = 'N',           -- char(1)
			                             @pErrCode = @pErrCode OUTPUT, -- int
			                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN		
				RAISERROR (@pErrMsg, 16, 1);
			END; 	

			IF @sBeginTranCount = 0
			   AND @@trancount > 0
			BEGIN
				IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;
		END;
		ELSE
		BEGIN
			--Preview Transfer Centre
			INSERT INTO @TCResult
			EXEC [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT;
		END;

		IF @pRtnTable = 'Y'
		BEGIN
			SELECT rs.TranID AS TranID,
				   rs.DtlID AS DtlID,
				   rs.wTranSeq AS TranSeq,
				   rs.wTranSubSeq AS TranSubSeq,
				   rs.wTransferTranType AS TransferTranType,
				   rs.wTranType AS TranType,
				   rs.wTransferType AS TransferType,
				   rs.wType AS Type,
				   rs.wStoreType AS StoreType,
				   rs.wRefNo AS RefNo,
				   rs.RowID AS RowID,
				   tm.ReferrerProfileRID,
				   ISNULL(rp.ReferrerName,'') AS ReferrerName,
				   rs.wTranAgentCodeIn AS TranAgentCodeIn,
				   rs.wTranAgentCode AS TranAgentCode,
				   rs.wTranAgentCode_Display AS TranAgentCode_Display,
				   rs.wRelateAgentCodeIn AS RelateAgentCodeIn,
				   rs.wRelateAgentCode AS RelateAgentCode,
				   rs.wCompNo AS CompNo,
				   rs.wCompCName AS CompCName,
				   rs.wLocationGrp AS LocationGrp,
				   rs.wCageCodeIn AS CageCodeIn,
				   rs.wCageCName AS CageCName,
				   rs.wCounter AS Counter,
				   rs.wCurrCode AS CurrCode,
				   rs.wCurDateTime AS CurDateTime,
				   rs.wRemark AS Remark,
				   rs.wSysRemark AS SysRemark,
				   rs.wIsInternalTran AS IsInternalTran,
				   rs.wAmount AS Amount,
				   rs.wAmountHKD AS AmountHKD,
				   rs.wFxRate AS FxRate,
				   rs.wFxRateToHKD AS FxRateToHKD,
				   rs.wPenalty AS Penalty,
				   rs.wPenaltyHKD AS PenaltyHKD,
				   rs.wAction AS Action,
				   rs.wCustomerRID AS CustomerRID,
				   rs.wCustomer AS Customer,
				   rs.wPrtPage AS PrtPage
			FROM @TCResult rs
			LEFT JOIN @vReferrerTransferModelDtl tm
			ON rs.TranID = tm.TranID 
			AND rs.DtlID = tm.DtlID
			AND rs.wTranAgentCodeIn = tm.AgentCodeIn
			LEFT JOIN dbo.ReferrerProfile rp
			ON tm.ReferrerProfileRID = rp.RowID
		END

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
		
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
			SET @pErrCode = 999;
		END;
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END;
		
		--IF	@sKeepLockLog = 'Y'
		--BEGIN
		--	INSERT INTO eTransferCentre_Lock_log
		--	SELECT wReferrerProfileRID = @pLockReferrerProfileRID
		--	,wGuid = @pGUID
		--	,wBlockByGuid = tcl.wGuid
		--	,wStartDt = @pStartTime
		--	,wEndDt = @pEndTime
		--	FROM eTransferCentre_lock tcl 
		--	WHERE tcl.wReferrerProfileRID = @pLockReferrerProfileRID
		--	AND ISNULL(@pLockReferrerProfileRID,'') != ''
		--END
        
		-- Write Log
  		EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH;

END
GO
