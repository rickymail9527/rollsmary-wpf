SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[MTB_ActionWalletFundIn]
/*
	版面: A Play / B Play 出碼
*/
(
	@pTelebetTranDtlRID					BIGINT,
	@pAmountCash						NUMERIC(18,4), --Point Amount
	@pAmountMarker						NUMERIC(18,4), --Point Amount
	@pUpdBy								BIGINT,
	@pTestMode							INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	--/*
	DECLARE 
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sAdmissionID			BIGINT,
		@sAgentCodeIn			VARCHAR(14),
		@sCustomerRID			BIGINT,
		@sRatio					NUMERIC(18,4) = 0,
		@sCalRatio				NUMERIC(18,4) = 0,
		@sCurrCode				VARCHAR(3),
		@sResponseStatus		CHAR(1),
		@sCompNo				INT,
		@sCageCodein			VARCHAR(14),
		@sCageDate				DATE,
		@sCageShift				VARCHAR(1)

	
	DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	);
		
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.RowID = @pTelebetTranDtlRID AND ttd.SysStatus = 'C') > 0
	BEGIN
		--己派點;
		RETURN;
	END

	SELECT 
		@sCompNo = ttd.CompNo,
		@sCageCodein = ttd.CageCodeIn,
		@sAdmissionID = ttd.AdmissionID, 
		@sAgentCodeIn = tt.AgentCodeIn,
		@sCustomerRID = tt.CustomerRID,
		@sCurrCode = tt.CurrCode,
		@sCageDate = ecs.wDate,
		@sCageShift = ecs.wShift,
		@sResponseStatus = ttd.ResponseStatus
	FROM dbo.TelebetTranDtl ttd WITH(ROWLOCK,UPDLOCK)
	INNER JOIN dbo.TelebetTran tt
		ON tt.AdmissionID = ttd.AdmissionID
	LEFT JOIN RollsMary.dbo.eCompShift ecs
		ON ecs.wCompNo = ttd.CompNo
		AND ecs.wCageCodeIn = ttd.CageCodeIn
		AND ecs.wComplete = 0
	WHERE ttd.RowID = @pTelebetTranDtlRID

	IF EXISTS(SELECT 1 
					FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
					WHERE ttpti.AdmissionID = @sAdmissionID AND 
						ttpti.PlayType = 'BPLAY') --存在B數單，要用B數單戶口的佔成
	BEGIN
		SELECT @sRatio = ISNULL(ebpta.wRatio,0) --因為有可能有偷食，需要用返戶口的Ratio
		FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
		LEFT JOIN RollsMary.dbo.eBPlayTran ebpt WITH(NOLOCK) ON ebpt.wRefNo = ttpti.RefNo
		LEFT JOIN RollsMary.dbo.eBPlayTranAgent ebpta WITH(NOLOCK) ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
		WHERE tt.AdmissionID = @sAdmissionID
	END
	ELSE
	BEGIN
		SELECT @sRatio = tt.Ratio
		FROM dbo.TelebetTran tt WITH(NOLOCK)
		WHERE tt.AdmissionID = @sAdmissionID
	END

	IF (SELECT COUNT(1) FROM dbo.TelebetTran tt WHERE tt.CustomerRID = @sCustomerRID AND tt.SysStatus = 'O' AND tt.SysStage = '303') > 0
	BEGIN
		DECLARE @sCurRatio NUMERIC = 0
		SELECT @sCurRatio = tt.Ratio FROM dbo.TelebetTran tt WHERE tt.CustomerRID = @sCustomerRID AND tt.SysStatus = 'O' AND tt.SysStage = '303' ORDER BY tt.CrtTimestamp
		
		IF (@sCurRatio != ISNULL(@sRatio, 0))
		BEGIN
			SET @pErrCode = 7013
			SET @pErrMsg = N'佔成比例不正確'
			RETURN;
		END
	END

	SET @sCalRatio = (1 - (@sRatio/ 100))

	--Start Checking 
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
		twb.AgentCodeIn = @sAgentCodeIn
		AND twb.CurrCode = @sCurrCode
		AND twb.Ratio = 0
	GROUP BY
		twb.AgentCodeIn,
		twb.CurrCode,
		twb.Ratio

	IF (SELECT COUNT(1) 
		FROM @vAgentWalletBal vawb
		WHERE vawb.AmountC  < @pAmountCash
			OR (vawb.AmountS + vawb.AmountI + vawb.AmountCI + vawb.AmountMI) < @pAmountMarker) > 0 
	   OR (SELECT COUNT(*) FROM @vAgentWalletBal sawb) = 0
	BEGIN
		SET @pErrCode = 7002
		SET @pErrMsg = 'ERR_CREDIT_NOT_ENOUGH'
		RETURN;
	END
	
	-------------------------------------------------------------------------------
	-- 修正最多可以提點金額
	DECLARE 
		@sRealAmountCash NUMERIC(18, 4) = 0,
		@sRealAmountMarker NUMERIC(18, 4) = 0

	--ChipTran Amount
	SET @sRealAmountCash = ROUND(@pAmountCash * @sCalRatio, 0)
	SET @sRealAmountMarker = ROUND(@pAmountMarker * @sCalRatio, 0)
	--Wallet Point Amount
	SET @pAmountCash = CEILING(@sRealAmountCash / @sCalRatio)
	SET @pAmountMarker = CEILING(@sRealAmountMarker / @sCalRatio)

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

	IF (@pAmountMarker > 0)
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
		
		SET @sRealAmountDiff  = @sRealAmountMarker - (@sRealAmountS + @sRealAmountI + @sRealAmountCI + @sRealAmountMI);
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

	IF (
		@sRealAmountC  < 0 OR
		@sRealAmountS  < 0 OR
		@sRealAmountI  < 0 OR
		@sRealAmountCI < 0 OR
		@sRealAmountMI < 0 OR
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
	
	--End Checking 
	-----------------------------------------------------------------------------------------------------------------
	BEGIN TRY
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
		(   @sRatio, -- Ratio - numeric(18, 4)
			@pAmountCash, -- PointAmtCash - numeric(18, 4)
			@pAmountMarker, -- PointAmtMarker - numeric(18, 4)
			@sPointAmountC, -- PointAmtC - numeric(18, 4)
			@sPointAmountS, -- PointAmtS - numeric(18, 4)
			@sPointAmountI, -- PointAmtI - numeric(18, 4)
			@sPointAmountCI, -- PointAmtCI - numeric(18, 4)
			@sPointAmountMI, -- PointAmtMI - numeric(18, 4)
			@sRealAmountC, -- RealAmtCash - numeric(18, 4)
			@sRealAmountMarker, -- RealAmtMarker - numeric(18, 4)
			@sRealAmountC, -- RealAmtC - numeric(18, 4)
			@sRealAmountS, -- RealAmtS - numeric(18, 4)
			@sRealAmountI, -- RealAmtI - numeric(18, 4)
			@sRealAmountCI, -- RealAmtCI - numeric(18, 4)
			@sRealAmountMI  -- RealAmtMI - numeric(18, 4)
			)

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
		
		DECLARE 
			@sXMLStr				XML,
			@sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(@sCompNo,'TFI')

		-- Insert record in WalletTran
		SELECT @sXMLStr = (
			SELECT 
				0 AS RowID,
				@sCompNo AS CompNo,
				@sCageCodeIn AS CageCodeIn,
				@sCageDate AS CageDate,
				@sCageShift AS CageShift,
				ps.PitDate,
				@sUpdDt AS CrtTimestamp,
				vawb.AgentCodeIn,
				'CR' AS TranType, 
				'TB_ASSIGN_POINT' AS ActionType,
				'CAPITAL' AS StoreType,
				'' AS CapitalType,
				@sCurrCode AS CurrCode,
				0 AS Ratio, -- 扣0佔點數
				@sRealAmountC+@sRealAmountS+@sRealAmountI+@sRealAmountCI+@sRealAmountMI AS Amount,
				@sRealAmountC AS AmountC,
				@sRealAmountS AS AmountS,
				@sRealAmountI AS AmountI,
				@sRealAmountCI AS AmountCI,
				@sRealAmountMI AS AmountMI,
				'C' AS SysStatus,
				'' AS Remark,
				@sUUID AS UUID,
				'' AS UUIDChipB,
				'' AS UUIDMarker,
				@pUpdBy AS UpdBy,
				0 AS AuthBy,
				'I' AS RecordState
			FROM @vAgentWalletBal vawb
			LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
					ON ps.CompNo = @sCompNo
					AND ps.CageCodeIn = @sCageCodeIn
					AND ps.EndDT = '2099-12-31 00:00:00'
		FOR XML RAW('Record'), ROOT('DataSet'))

		INSERT INTO @sRtnWalletTran ( RowID )		
		EXEC [spa].[SetTelebetWalletTran] @pXML = @sXMLStr,                 -- xml
		                                  @pMainCompNo = @sCompNo,             -- int
		                                  @pTestMode = 0,               -- int
		                                  @pNonceToken = '',            -- varchar(64)
		                                  @pReturnResultSet = 'Y',       -- char(1)
		                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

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

		EXEC [spa].[SetProcessWalletToAdmissionSourceDtl] @pAdmissionID = @sAdmissionID,            -- bigint
		                                                  @pAgentCodeIn = @sAgentCodeIn,           -- varchar(14)
		                                                  @pCurrCode = @sCurrCode,              -- varchar(3)
		                                                  @pUUID = @sUUID,                  -- varchar(30)
		                                                  @pXML = @sXMLStr,                 -- xml
		                                                  @pMainCompNo = @sCompNo,             -- int
		                                                  @pTestMode = 0,               -- int
		                                                  @pNonceToken = '',            -- varchar(64)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF(@pTelebetTranDtlRID > 0)
		BEGIN
			UPDATE ttd
			SET ttd.AmountC = @sPointAmountC, 
				ttd.AmountS = @sPointAmountS, 
				ttd.AmountI = @sPointAmountI, 
				ttd.AmountCI = @sPointAmountCI, 
				ttd.AmountMI = @sPointAmountMI,
				ttd.UUID = @sUUID,
				ttd.SysStatus = 'C',
				ttd.UpdBy = @pUpdBy,
				ttd.UpdDT = @sUpdDt
			FROM dbo.TelebetTranDtl ttd
			WHERE RowID = @pTelebetTranDtlRID

			;WITH TelebetTranDtlTotalAmount AS(
				SELECT SUM(ttd.Amount) AS TotAmount, 
					   SUM(ttd.AmountC) AS TotAmountC,
					   SUM(ttd.AmountS) AS TotAmountS,
					   SUM(ttd.AmountI) AS TotAmountI,
					   SUM(ttd.AmountCI) AS TotAmountCI,
					   SUM(ttd.AmountMI) AS TotAmountMI
				FROM dbo.TelebetTranDtl ttd WITH(ROWLOCK)
				WHERE ttd.AdmissionID = @sAdmissionID AND 
					  ttd.SysStatus = 'C'
			)
			UPDATE ttd
			SET ttd.TotAmount = ttdta.TotAmount,
				ttd.TotAmountC = ttdta.TotAmountC,
				ttd.TotAmountS = ttdta.TotAmountS,
				ttd.TotAmountI = ttdta.TotAmountI,
				ttd.TotAmountCI = ttdta.TotAmountCI,
				ttd.TotAmountMI = ttdta.TotAmountMI
			FROM dbo.TelebetTranDtl ttd
			INNER JOIN TelebetTranDtlTotalAmount ttdta ON 1 = 1
			WHERE ttd.RowID = @pTelebetTranDtlRID

			UPDATE tt
			SET tt.SysStage = IIF(@sResponseStatus = 'S','303','302'), --call api fundInComplete成功為303,否則為302
				tt.UpdBy = @pUpdBy,
				tt.UpdDT = @sUpdDt
			FROM dbo.TelebetTran tt
			WHERE tt.AdmissionID = @sAdmissionID

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--Sync BPlayRatio to Fung
			IF (@sRatio > 0)
			BEGIN
				EXEC [spa].[SetApi_FundInBPlayInfo] @pAdmissionID = @sAdmissionID,      -- bigint
										@pMainCompNo = 34,             -- int
										@pTestMode = 0,				  -- int
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END 
			--開場離場
			EXEC [mtb].[SetMTBTelbManageSMSQueProcs] @pRowID = @pTelebetTranDtlRid,                  -- bigint
			                                         @pTestMode = 0,               -- int
			                                         @pNonceToken = '',            -- varchar(64)
			                                         @pErrCode = @pErrCode OUTPUT, -- int
			                                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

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
