SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[MTB_ActionEasybetFundInRequest]
/*
	版面: API 
*/
(
	@pZoneCD							VARCHAR(5),
	@pAdmissionID						BIGINT,
	@pAgentCodeIn						VARCHAR(14),
	@pCustomerRID						BIGINT,
	@pCurrCode							VARCHAR(3),
	@pAmount							NUMERIC(18,4),
	@pRefRID							BIGINT,
	@pTestMode							INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT,
	@pTelebetTranDtlRID					BIGINT OUTPUT

	/*
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200),
			@pTelebetTranDtlRID BIGINT;
	EXEC apiSet.SCM_ActionTelebetFundInRequest @pAdmissionID = 1000010000,                               -- bigint
											   @pAgentCodeIn = '1000010180',                              -- varchar(14)
											   @pCustomerRID = 3300020184,                               -- bigint
											   @pCurrCode = 'CNY',                                 -- varchar(3)
											   @pAmount = 100000,                                 -- numeric(18, 4)
											   @pRefRID = 1000010000,                                    -- bigint
											   @pTestMode = 0,                                  -- int
											   @pErrCode = @pErrCode OUTPUT,                    -- int
											   @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
											   @pTelebetTranDtlRID = @pTelebetTranDtlRID OUTPUT -- bigint

	SELECT @pErrCode, @pErrMsg, @pTelebetTranDtlRID
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
--/*
    SELECT @pErrCode = 0, @pErrMsg = '';
	----------------------------------------------------------------------------------------------------------------------
	DECLARE
		@sCompNo				INT,
		@sCageCodeIn			VARCHAR(14),
		@sAvailCredit			NUMERIC(18, 4),
		
		@sDefaultMTBCompNo		INT = 34, 
		@sDefaultMTBCageCodeIn	VARCHAR(14) = '3400000001',
		@sDefaultMTBZoneCD		VARCHAR(5) = 'SOL11'

		
	SELECT @sDefaultMTBCompNo = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_COMP';
	SELECT @sDefaultMTBCageCodeIn = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_CAGE';
	SELECT @sDefaultMTBZoneCD = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_ZONECD';
	----------------------------------------------------------------------------------------------------------------------

	--Start Checking 
	IF (SELECT COUNT(1) FROM dbo.TelebetCompSet tcs WHERE tcs.ZoneCD = @pZoneCD) = 0
	BEGIN
		SET @pErrCode = 1004
		SET @pErrMsg = N'ERR_INVALID_ZONE_CODE'
		RETURN;
	END
	ELSE 
	BEGIN 
		--改回中央帳房確認
		IF EXISTS(SELECT 1 FROM dbo.TelebetCompSet WHERE CompNo = @sDefaultMTBCompNo AND CageCodeIn = @sDefaultMTBCageCodeIn) --R#56462,OP#25964,如果揀左由電投信貸額轉左買好e投點都一樣由中央去做
		BEGIN
			SELECT @pZoneCD = tcs.ZoneCD, @sCompNo = tcs.CompNo, @sCageCodeIn = tcs.CageCodeIn
			FROM dbo.TelebetCompSet tcs
			WHERE CompNo = @sDefaultMTBCompNo  
			      AND CageCodeIn = @sDefaultMTBCageCodeIn
		END
		ELSE 
		BEGIN
			SELECT @sCompNo = tcs.CompNo, @sCageCodeIn = tcs.CageCodeIn FROM dbo.TelebetCompSet tcs WHERE tcs.ZoneCD = @pZoneCD 
		END
	END

	-- 不能有小數點
	IF (SELECT patindex('%.%',reverse(replace(rtrim(replace(convert(varchar(100),@pAmount),'0',' ')),' ','0')))-1) > 0
	BEGIN
		SET @pErrCode = 7006
		SET @pErrMsg = N'ERR_AMOUNT_HAVE_DECIMAL_POINT'
		RETURN;
	END

	-- 不能有重覆存入要求RowID
	IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.RefRID = @pRefRID AND ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST', 'TRANSFER_FUND_IN')) > 0
	BEGIN
		SET @pErrCode = 7007
		SET @pErrMsg = N'ERR_REFRID_IS_EXIST'
		RETURN;
	END

	IF ((FLOOR(@pAmount/100) * 100) != @pAmount) 
	BEGIN
		SET @pErrCode = 002
		SET @pErrMsg = N'最少派點單位為百位'
		RETURN;

	END

	--IF @pCurrCode = 'PHP' --PHP不可以做EasyBet的FundInRequest
	--BEGIN
	--	SET @pErrCode = 7013
	--	SET @pErrMsg = N'ERR_RECORD_NOT_MATCH'
	--	RETURN;
	--END

	-- 客人可用額度是否足夠要求出碼
	--;WITH ctePoint AS (
	--	SELECT mc.wAgentCodeIn AS AgentCodeIn,
	--		mc.RowID AS CustomerRID,
	--		SUM(CASE WHEN etcb.CreditType IN ('LIVE_WIN_LOSS') THEN 0 ELSE etcb.Amount * cl.wFxRate END) AS TotAmount
	--	FROM RollsMary.dbo.mCustomer mc
	--	LEFT JOIN dbo.TelebetCreditBal etcb
	--		ON mc.RowID = etcb.CustomerRID
	--	LEFT JOIN (
	--		SELECT *
	--		FROM RollsMary.dbo.fnGetCurrListByDate('', '', NULL)
	--		) cl
	--		ON etcb.CurrCode = cl.wCurr
	--			AND mc.wTelbCurrCode = cl.wToCurr
	--	WHERE mc.RowID = @pCustomerRID
	--	GROUP BY mc.wAgentCodeIn,
	--		mc.RowID
	--), cteCurTelebetFundInList AS (
	--	SELECT tt.CustomerRID, SUM(ttd.Amount) AS TotUsedCredit
	--	FROM dbo.TelebetTran tt
	--	INNER JOIN dbo.TelebetTranDtl ttd
	--		ON ttd.AdmissionID = tt.AdmissionID
	--	WHERE tt.CustomerRID = @pCustomerRID
	--		AND tt.SysStatus = 'O'
	--		AND ttd.ActionType = 'FUND_IN_REQUEST'
	--		AND ttd.SysStatus IN ('C')
	--	GROUP BY tt.CustomerRID
	--)
	--SELECT @sAvailCredit = (ISNULL(cp.TotAmount, 0) - ISNULL(cctfil.TotUsedCredit, 0))
	--FROM ctePoint cp
	--LEFT JOIN cteCurTelebetFundInList cctfil
	--	ON cctfil.CustomerRID = cp.CustomerRID

	--IF (@sAvailCredit < @pAmount)
	--BEGIN
	--	SET @pErrCode = 7002
	--	SET @pErrMsg = 'ERR_CREDIT_NOT_ENOUGH'
	--	RETURN;
	--END

	--End Checking 
	-----------------------------------------------------------------------------------------------------------------
	DECLARE
		@sXMLStr				XML,
		@sBeginTranCount		INT = 0,
		@sUUID					VARCHAR(30) = RollsMary.dbo.fnGetGuid(@sDefaultMTBCompNo,'TBW'),
		@sSysUsrRID				BIGINT = 1000000000;
		
	/* 分流
	;WITH cteTelebetTranV1 AS (
		SELECT tt.CompNo, tt.CageCodeIn, COUNT(1) AS RecCount
		FROM dbo.TelebetTran tt
		WHERE tt.SysStatus = 'O'
			AND tt.TelbTranVer = 1
		GROUP BY tt.CompNo, tt.CageCodeIn
	)
	SELECT TOP 1 
		@sCompNo = tcs.CompNo,
		@sCageCodeIn = tcs.CageCodeIn
	FROM dbo.TelebetCompSet tcs
	LEFT JOIN cteTelebetTranV1 tt
		ON tt.CompNo = tcs.CompNo
			AND tt.CageCodeIn = tcs.CageCodeIn
	ORDER BY ISNULL(tt.RecCount, 0),
		tcs.CompNo
	*/
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

		-- Insert record in TelebetTran
		
		SELECT @sXMLStr = (
			SELECT 
				@pAdmissionID AS AdmissionID,
				@pZoneCD AS ZoneCD,
				2 AS TelbTranVer,
				@pAgentCodeIn AS AgentCodeIn,
				@pCustomerRID AS CustomerRID,
				@pCurrCode AS CurrCode,
				0 AS Ratio,
				@pAmount AS Amount,
				0 AS AmountC,
				0 AS AmountS,
				0 AS AmountI,
				0 AS AmountCI,
				0 AS AmountMI,
				@sUUID AS UUID,
				@pRefRID AS RefRID,
				'I' AS RecordState
		FOR XML RAW('Record'), ROOT('DataSet'))
		
		EXEC [spa].[SetProcessTelebetTran] @pMainCompNo = @sCompNo,                                 -- int
		                                   @pActionType = 'FUND_IN_REQUEST',                                -- varchar(30)
		                                   @pXML = @sXMLStr,                                     -- xml
		                                   @pUpdBy = @sSysUsrRID,                                      -- bigint
		                                   @pTestMode = 0,                                   -- int
		                                   @pNonceToken = '',                                -- varchar(64)
		                                   @pErrCode = @pErrCode OUTPUT,                    -- int
		                                   @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
		                                   @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint
		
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
