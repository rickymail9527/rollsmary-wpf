SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[MTB_ActionWalletAssignPoint]
/*
	版面: API
*/
(
    @pAdmissionID						BIGINT,
	@pAgentCodeIn						VARCHAR(14),
	@pCustomerRID						BIGINT,
	@pCurrCode							VARCHAR(3),
	@pRatio								NUMERIC(18,4),
	@pAmountCash						NUMERIC(18,4),
	@pAmountMarker						NUMERIC(18,4),
	@pRefRID							BIGINT,
	@pTestMode							INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT,
	@pTelebetTranDtlRID					BIGINT OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
    SELECT @pErrCode = 0, @pErrMsg = '';
	--/*
	--Start Checking 
	--如果已經存入成功, 返回成功MODEL
	IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.RefRID = @pRefRID AND ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN') AND ttd.SysStatus = 'C' AND ttd.ResponseStatus = 'S') > 0
	BEGIN
		SET @pErrCode = 0
		SET @pErrMsg = N''
		SELECT TOP 1 @pTelebetTranDtlRID = ttd.RowID FROM dbo.TelebetTranDtl ttd WHERE ttd.RefRID = @pRefRID AND ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN') AND ttd.SysStatus = 'C' AND ttd.ResponseStatus = 'S'
		RETURN;
	END

	-- 不能有小數點
	IF (SELECT patindex('%.%',reverse(replace(rtrim(replace(convert(varchar(100),@pAmountCash),'0',' ')),' ','0')))-1) > 0
	OR 
	   (SELECT patindex('%.%',reverse(replace(rtrim(replace(convert(varchar(100),@pAmountMarker),'0',' ')),' ','0')))-1) > 0
	BEGIN
		SET @pErrCode = 7006
		SET @pErrMsg = 'ERR_AMOUNT_HAVE_DECIMAL_POINT'
		RETURN;
	END

	-- 不能有重覆存入要求RowID
	IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.RefRID = @pRefRID AND ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')) > 0
	BEGIN
		SET @pErrCode = 7007
		SET @pErrMsg = N'ERR_REFRID_IS_EXIST'
		RETURN;
	END

	IF ((FLOOR(@pAmountCash/100) * 100) != @pAmountCash) OR ((FLOOR(@pAmountMarker/100) * 100) != @pAmountMarker)
	BEGIN
		SET @pErrCode = 002
		SET @pErrMsg = N'最少派點單位為百位'
		RETURN;

	END

	IF (SELECT COUNT(1) FROM dbo.TelebetTran tt WHERE tt.CustomerRID = @pCustomerRID AND tt.SysStatus = 'O' AND tt.SysStage = '303') > 0
	BEGIN
		DECLARE @sCurRatio NUMERIC = 0
		SELECT @sCurRatio = tt.Ratio FROM dbo.TelebetTran tt WHERE tt.CustomerRID = @pCustomerRID AND tt.SysStatus = 'O' AND tt.SysStage = '303' ORDER BY tt.CrtTimestamp
		
		IF (@sCurRatio != @pRatio)
		BEGIN
			SET @pErrCode = 7013
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH'
			RETURN;
		END
	END

	----
	DECLARE @sCalRatio NUMERIC(18,4) = 0,
			@sRealAmountCash NUMERIC(18,4) = 0,
		    @sRealAmountMarker NUMERIC(18,4) = 0

	SET @sCalRatio = (1 - (@pRatio/ 100))
	SET @sRealAmountCash = @pAmountCash * @sCalRatio
	SET @sRealAmountMarker = @pAmountMarker * @sCalRatio

	-- 代理錢包餘點是否足夠
	DECLARE @vAgentWalletBal TABLE (
		AgentCodeIn			VARCHAR(14),
		CurrCode			VARCHAR(3),
		Ratio				NUMERIC(12,4),
		AmountBal			NUMERIC(18,4),
		AmountMarkerBal		NUMERIC(18,4),
		AmountC				NUMERIC(18,4),
		AmountS				NUMERIC(18,4),
		AmountI				NUMERIC(18,4),
		AmountCI			NUMERIC(18,4),
		AmountMI			NUMERIC(18,4)
	)

	INSERT INTO @vAgentWalletBal
	(
	    AgentCodeIn,
	    CurrCode,
	    Ratio,
	    AmountBal,
		AmountMarkerBal,
	    AmountC,
	    AmountS,
	    AmountI,
	    AmountCI,
	    AmountMI
	)
	SELECT 
		twb.AgentCodeIn,
		twb.CurrCode,
		twb.Ratio,
		SUM(twb.Amount) AS AmountBal,
		SUM(twb.Amount - AmountC) AS AmountFundInBal,
		SUM(twb.AmountC) AS AmountC,
		SUM(twb.AmountS) AS AmountS,
		SUM(twb.AmountI) AS AmountI,
		SUM(twb.AmountCI) AS AmountCI,
		SUM(twb.AmountMI) AS AmountMI
	FROM dbo.TelebetWalletBal twb
	WHERE 
		twb.AgentCodeIn = @pAgentCodeIn
		AND twb.CurrCode = @pCurrCode
		AND twb.Ratio = 0
	GROUP BY
		twb.AgentCodeIn,
		twb.CurrCode,
		twb.Ratio

	IF (SELECT COUNT(1) 
		FROM @vAgentWalletBal vawb
		WHERE vawb.AmountC  < @sRealAmountCash
			OR (vawb.AmountS + vawb.AmountI + vawb.AmountCI + vawb.AmountMI) < @sRealAmountMarker) > 0 
	   OR (SELECT COUNT(*) FROM @vAgentWalletBal sawb) = 0
	BEGIN
		SET @pErrCode = 7002
		SET @pErrMsg = 'ERR_CREDIT_NOT_ENOUGH'
		RETURN;
	END
	
	-- 計算錢包本金比例是否正常
	-- Marker跟比例FLOW 
	DECLARE @sWalletAndAdmissionData TABLE (
		Ratio			NUMERIC(18,4),

		PointAmtCash	NUMERIC(18,4),
		PointAmtMarker	NUMERIC(18,4),
		PointAmtC		NUMERIC(18,4),
		PointAmtS		NUMERIC(18,4),
		PointAmtI		NUMERIC(18,4),
		PointAmtCI		NUMERIC(18,4),
		PointAmtMI		NUMERIC(18,4),

		RealAmtCash		NUMERIC(18,4),
		RealAmtMarker	NUMERIC(18,4),
		RealAmtC		NUMERIC(18,4),
		RealAmtS		NUMERIC(18,4),
		RealAmtI		NUMERIC(18,4),
		RealAmtCI		NUMERIC(18,4),
		RealAmtMI		NUMERIC(18,4)
	)

	DECLARE
		@sRealAmountC			NUMERIC(18,4) = 0,
		@sRealAmountS			NUMERIC(18,4) = 0,
		@sRealAmountI			NUMERIC(18,4) = 0,
		@sRealAmountCI			NUMERIC(18,4) = 0,
		@sRealAmountMI			NUMERIC(18,4) = 0,
		@sRealAmountDiff		NUMERIC(18,4) = 0,

		@sPointAmountC			NUMERIC(18,4) = 0,
		@sPointAmountS			NUMERIC(18,4) = 0,
		@sPointAmountI			NUMERIC(18,4) = 0,
		@sPointAmountCI			NUMERIC(18,4) = 0,
		@sPointAmountMI			NUMERIC(18,4) = 0,
		@sPointAmountDiff		NUMERIC(18,4) = 0

	IF (@sRealAmountMarker > 0)
	BEGIN
		SELECT
			@sRealAmountS  = ROUND(@sRealAmountMarker * sawb.AmountS / sawb.AmountMarkerBal, 0),
			@sRealAmountI  = ROUND(@sRealAmountMarker * sawb.AmountI / sawb.AmountMarkerBal, 0),
			@sRealAmountCI = ROUND(@sRealAmountMarker * sawb.AmountCI / sawb.AmountMarkerBal, 0),
			@sRealAmountMI = ROUND(@sRealAmountMarker * sawb.AmountMI / sawb.AmountMarkerBal, 0),

			@sPointAmountS  = ROUND(@pAmountMarker * sawb.AmountS / sawb.AmountMarkerBal, 0),
			@sPointAmountI  = ROUND(@pAmountMarker * sawb.AmountI / sawb.AmountMarkerBal, 0),
			@sPointAmountCI = ROUND(@pAmountMarker * sawb.AmountCI / sawb.AmountMarkerBal, 0),
			@sPointAmountMI = ROUND(@pAmountMarker * sawb.AmountMI / sawb.AmountMarkerBal, 0)
		FROM @vAgentWalletBal sawb
		

		SET @sRealAmountDiff = @sRealAmountMarker - (@sRealAmountS + @sRealAmountI + @sRealAmountCI + @sRealAmountMI);
		SET @sPointAmountDiff = @pAmountMarker - (@sPointAmountS + @sPointAmountI + @sPointAmountCI + @sPointAmountMI);
	END

	SET @sRealAmountC = @sRealAmountCash
	SET @sPointAmountC = @pAmountCash
	--處理小數點
	IF (@sRealAmountDiff <> 0)
	BEGIN
		IF (@sRealAmountS > 0) SET @sRealAmountS = @sRealAmountS + @sRealAmountDiff;
		ELSE IF (@sRealAmountMI > 0) SET @sRealAmountMI = @sRealAmountMI + @sRealAmountDiff;
		ELSE IF (@sRealAmountI > 0) SET @sRealAmountI = @sRealAmountI + @sRealAmountDiff;
		ELSE IF (@sRealAmountCI > 0) SET @sRealAmountCI = @sRealAmountCI + @sRealAmountDiff;
	END
	IF (@sPointAmountDiff <> 0)
	BEGIN
		IF (@sPointAmountS > 0) SET @sPointAmountS = @sPointAmountS + @sPointAmountDiff;
		ELSE IF (@sPointAmountMI > 0) SET @sPointAmountMI = @sPointAmountMI + @sPointAmountDiff;
		ELSE IF (@sPointAmountI > 0) SET @sPointAmountI = @sPointAmountI + @sPointAmountDiff;
		ELSE IF (@sPointAmountCI > 0) SET @sPointAmountCI = @sPointAmountCI + @sPointAmountDiff;
	END

	IF (@sRealAmountC < 0 OR
		@sRealAmountS < 0 OR
		@sRealAmountI < 0 OR
		@sRealAmountCI< 0 OR
		@sRealAmountMI< 0 OR
		@sPointAmountC < 0 OR
		@sPointAmountS < 0 OR
		@sPointAmountI < 0 OR
		@sPointAmountCI< 0 OR
		@sPointAmountMI< 0 
	)
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'System Error'
		RETURN;
	END
	
	-- 計算後比例金額與MARKER提點不相等
	--SELECT @pAmountMarker, @sAmountS+@sAmountI+@sAmountCI+@sAmountMI
	IF (@sRealAmountMarker != (@sRealAmountS+@sRealAmountI+@sRealAmountCI+@sRealAmountMI))
	OR
	   (@pAmountMarker != (@sPointAmountS+@sPointAmountI+@sPointAmountCI+@sPointAmountMI))
	BEGIN
		SET @pErrCode = 7008
		SET @pErrMsg = N'ERR_AMOUNT_RATIO_NOT_MATCH'
		RETURN;
	END

	INSERT INTO @sWalletAndAdmissionData
	(
	    Ratio,
	    PointAmtCash,
	    PointAmtMarker,
	    PointAmtC,
	    PointAmtS,
	    PointAmtI,
	    PointAmtCI,
	    PointAmtMI,
	    RealAmtCash,
	    RealAmtMarker,
	    RealAmtC,
	    RealAmtS,
	    RealAmtI,
	    RealAmtCI,
	    RealAmtMI
	)
	VALUES
	(   @pRatio, -- Ratio - numeric(18, 4)
	    @pAmountCash, -- PointAmtCash - numeric(18, 4)
	    @pAmountMarker, -- PointAmtMarker - numeric(18, 4)
	    @sPointAmountC, -- PointAmtC - numeric(18, 4)
	    @sPointAmountS, -- PointAmtS - numeric(18, 4)
	    @sPointAmountI, -- PointAmtI - numeric(18, 4)
	    @sPointAmountCI, -- PointAmtCI - numeric(18, 4)
	    @sPointAmountMI, -- PointAmtMI - numeric(18, 4)
	    @sRealAmountCash, -- RealAmtCash - numeric(18, 4)
	    @sRealAmountMarker, -- RealAmtMarker - numeric(18, 4)
	    @sRealAmountC, -- RealAmtC - numeric(18, 4)
	    @sRealAmountS, -- RealAmtS - numeric(18, 4)
	    @sRealAmountI, -- RealAmtI - numeric(18, 4)
	    @sRealAmountCI, -- RealAmtCI - numeric(18, 4)
	    @sRealAmountMI  -- RealAmtMI - numeric(18, 4)
	    )
	
	--End Checking 
	-----------------------------------------------------------------------------------------------------------------
	--R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點) 寫入Queue
	DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	);

	DECLARE
		@sCurDateTime			DATETIME2(7)= dbo.fnUTC8Now(),
		@sXMLStr				XML,
		@sDefaultMTBCompNo		INT = 34, 
		@sDefaultMTBCageCodeIn	VARCHAR(14) = '3400000001',
		@sDefaultMTBZoneCD		VARCHAR(5) = 'SOL11',
		@sCageDate				DATE,
		@sCageShift				CHAR(1),
		@sBeginTranCount		INT = 0,
		--@sUUID					VARCHAR(30) = RollsMary.dbo.fnGetGuid(34,'TBW'),
		@sUUID					VARCHAR(30) = RollsMary.dbo.fnGetGuid(34,'TBW'), 
		@sSysUsrRID				BIGINT = 1000000000;
		
	SELECT @sDefaultMTBCompNo = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_COMP';
	SELECT @sDefaultMTBCageCodeIn = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_CAGE';
	SELECT @sDefaultMTBZoneCD = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_ZONECD';

	SELECT 
		@sCageDate = ecs.wDate,
		@sCageShift = ecs.wShift
	FROM RollsMary.dbo.eCompShift ecs
	WHERE ecs.wCompNo = @sDefaultMTBCompNo
		AND ecs.wCageCodeIn = @sDefaultMTBCageCodeIn
		AND ecs.wComplete = 0

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
		-- Insert record in WalletTran
		SELECT @sXMLStr = (
			SELECT 
				0 AS RowID,
				@sDefaultMTBCompNo AS CompNo,
				@sDefaultMTBCageCodeIn AS CageCodeIn,
				@sCageDate AS CageDate,
				@sCageShift AS CageShift,
				ps.PitDate,
				@sCurDateTime AS CrtTimestamp,
				vawb.AgentCodeIn,
				'CR' AS TranType, 
				'ASSIGN_POINT' AS ActionType,
				'CAPITAL' AS StoreType,
				'' AS CapitalType,
				@pCurrCode AS CurrCode,
				0 AS Ratio,
				@sRealAmountCash + @sRealAmountMarker AS Amount,
				@sRealAmountC  AS AmountC,
				@sRealAmountS  AS AmountS,
				@sRealAmountI  AS AmountI,
				@sRealAmountCI AS AmountCI,
				@sRealAmountMI AS AmountMI,
				'C' AS SysStatus,
				'' AS Remark,
				@sUUID AS UUID,
				'' AS UUIDChipB,
				'' AS UUIDMarker,
				@sSysUsrRID AS UpdBy,
				@sSysUsrRID AS AuthBy,
				'I' AS RecordState
			FROM @vAgentWalletBal vawb
			LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
					ON ps.CompNo = @sDefaultMTBCompNo
					AND ps.CageCodeIn = @sDefaultMTBCageCodeIn
					AND ps.EndDT = '2099-12-31 00:00:00'
		FOR XML RAW('Record'), ROOT('DataSet'))

		INSERT INTO @sRtnWalletTran ( RowID )		
		EXEC [spa].[SetTelebetWalletTran] @pXML = @sXMLStr,                 -- xml
		                                  @pMainCompNo = 10,             -- int
		                                  @pTestMode = 0,               -- int
		                                  @pNonceToken = '',            -- varchar(64)
		                                  @pReturnResultSet = 'Y',       -- char(1)
		                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Insert record in TelebetTran
		SELECT @sXMLStr = (
			SELECT 
				@pAdmissionID AS AdmissionID,
				@sDefaultMTBZoneCD AS ZoneCD,
				2 AS TelbTranVer,
				vawb.AgentCodeIn,
				@pCustomerRID AS CustomerRID,
				vawb.CurrCode,
				@pRatio AS Ratio,
				@pAmountCash + @pAmountMarker AS Amount,
				@sPointAmountC  AS AmountC,
				@sPointAmountS  AS AmountS,
				@sPointAmountI  AS AmountI,
				@sPointAmountCI AS AmountCI,
				@sPointAmountMI AS AmountMI,
				@sUUID AS UUID,
				@pRefRID AS RefRID,
				'I' AS RecordState
			FROM @vAgentWalletBal vawb
		FOR XML RAW('Record'), ROOT('DataSet'))

		EXEC [spa].[SetProcessTelebetTran] @pMainCompNo = @sDefaultMTBCompNo,                                 -- int
		                                   @pActionType = 'FUND_IN',                                -- varchar(30)
		                                   @pXML = @sXMLStr,                                     -- xml
		                                   @pUpdBy = @sSysUsrRID,                                      -- bigint
		                                   @pTestMode = 0,                                   -- int
		                                   @pNonceToken = '',                                -- varchar(64)
		                                   @pErrCode = @pErrCode OUTPUT,                    -- int
		                                   @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
		                                   @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Process Wallet To Admission SourceDtl
		SELECT @sXMLStr = (
			SELECT 
				vawb.Ratio,
                vawb.PointAmtCash,
                vawb.PointAmtMarker,
                vawb.PointAmtC,
                vawb.PointAmtS,
                vawb.PointAmtI,
                vawb.PointAmtCI,
                vawb.PointAmtMI,
                vawb.RealAmtCash,
                vawb.RealAmtMarker,
                vawb.RealAmtC,
                vawb.RealAmtS,
                vawb.RealAmtI,
                vawb.RealAmtCI,
                vawb.RealAmtMI
			FROM @sWalletAndAdmissionData vawb
		FOR XML RAW('Record'), ROOT('DataSet'))

		EXEC [spa].[SetProcessWalletToAdmissionSourceDtl] @pAdmissionID = @pAdmissionID,            -- bigint
		                                                  @pAgentCodeIn = @pAgentCodeIn,           -- varchar(14)
		                                                  @pCurrCode = @pCurrCode,              -- varchar(3)
		                                                  @pUUID = @sUUID,                  -- varchar(30)
		                                                  @pXML = @sXMLStr,                 -- xml
		                                                  @pMainCompNo = @sDefaultMTBCompNo,             -- int
		                                                  @pTestMode = 0,               -- int
		                                                  @pNonceToken = '',            -- varchar(64)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		--SMS
			DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
				@sXML_SMSQue XML;

			DECLARE @sRowID BIGINT, @sAgentCodeIn VARCHAR(14), @sCompNo int, @sCageCodeIn VARCHAR(14),  @sVarUpdBy VARCHAR(14) = CAST(@sSysUsrRID AS VARCHAR(14))

			SELECT @sRowID = RowID 
					FROM @sRtnWalletTran

			SELECT @sAgentCodeIn = vawb.AgentCodeIn, @sCompNo = @sDefaultMTBCompNo, @sCageCodeIn = @sDefaultMTBCageCodeIn
			FROM @vAgentWalletBal vawb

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
					@sSysUsrRID							AS CrtBy,
					GETDATE()						AS UpdDT,
					@sSysUsrRID							AS UpdBy,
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
					ISNULL(@sUUID,'')				AS UUID,
					@sJsonSMSQueRequest				AS JsonRequest,
					''								AS JsonContent,
					'O'								AS RecStatus,
					GETDATE()						AS CrtDT,
					@sSysUsrRID							AS CrtBy,
					GETDATE()						AS UpdDT,
					@sSysUsrRID							AS UpdBy,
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
		

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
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
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	--*/
END














GO
