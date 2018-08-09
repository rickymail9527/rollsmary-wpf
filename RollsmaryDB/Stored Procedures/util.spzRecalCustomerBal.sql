SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzRecalCustomerBal] (
	/*
		exec [util].[spzRecalCustomerBal] 'Y'
	*/
	@pUpdate VARCHAR = 'N'
	)
AS
BEGIN
	SET NOCOUNT ON;

	----------------------------------------------------------------------------------------
	-- Skip all trigger
	DECLARE @sContext_info VARBINARY(128)

	SET @sContext_info = cast('skipTableLog' AS VARBINARY(128))
	SET Context_info @sContext_info
		--DECLARE @sRtn TABLE
		-- (
		--	wAgentCodeIn varchar(14),
		--	wCompNo int,
		--	wStoreCashChip numeric(18,6),
		--	wMthInterestAmt numeric(18,6), 
		--	wCapitalAmt numeric(18,6),
		--	wFreezeAmt numeric(18,6),
		--	wYellowAmt numeric(18,6),	
		--	wOperateAmt numeric(18,4),
		--	wHoldChipAmt numeric(18,4),
		--	wCurrCode varchar(3),
		--	wSep nvarchar(5),	
		--	wAgentCodeIn_Cal nvarchar(18),
		--	wCompNo_Cal int,
		--	wCurrCode_Cal nvarchar(5),
		--	wBal_Cal numeric(18,6),
		--	wMthInterestAmt_Cal numeric(18,6), 
		--	wFreezeAmt_Cal numeric(18,6),
		--	wYellowAmt_Cal numeric(18,6),
		--	wCapitalAmt_Cal numeric(18,6),
		--	wHoldChipAmt_Cal numeric(18,4)
		--);
		--SELECT * FROM @sRtn
		----------------------------------------------------------------------------------------
		;

	WITH cteAllCustomerChipTran AS (
	   SELECT wCustomerRid, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wTranType, wCashChip, wType, wStoreType FROM dbo.eCustomerChipTran AS ecct WITH (NOLOCK)
	   UNION ALL
	   SELECT wCustomerRid, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wTranType, wCashChip, wType, wStoreType FROM arch.vwCustomerChipTran AS vcct WITH (NOLOCK)
	),
	cteChipB
	AS (
		SELECT ct.wCustomerRid,
			ct.wAgentCodeIn,
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCurrCode,
			SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) AS wBal,
			SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip * (CASE WHEN ct.wStoreType != 'WIN' THEN 1 ELSE 0 END)) AS wStoreBal,
			SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip * (CASE WHEN ct.wStoreType = 'WIN' THEN 1 ELSE 0 END)) AS wWinBal
		FROM cteAllCustomerChipTran ct
		WHERE ct.wType = 'TB'
		GROUP BY ct.wCustomerRid,
			ct.wAgentCodeIn,
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCurrCode
		)
	SELECT wAgentCodeIn = ct.wAgentCodeIn,
		wCustomerRid = ct.wCustomerRid,
		wCompNo = ct.wCompNo,
		wCageCodeIn = ct.wCageCodeIn,
		wCurrCode = ct.wCurrCode,
		wBal = ROUND(ISNULL(ct.wBal, 0), 4),
		wStoreBal = ROUND(ISNULL(ct.wStoreBal, 0), 4),
		wWinBal = ROUND(ISNULL(ct.wWinBal, 0), 4)
	INTO #sCalCustomerBal
	FROM cteChipB ct

	SELECT ab.*,
		wSep = '||',
		cab.wAgentCodeIn AS wAgentCodeIn_Cal,
		cab.wCustomerRid AS wCustomerRid_Cal,
		cab.wCompNo AS wCompNo_Cal,
		cab.wCageCodeIn AS wCageCodeIn_Cal,
		cab.wCurrCode AS wCurrCode_Cal,
		cab.wBal AS wBal_Cal,
		cab.wStoreBal AS wStoreBal_Cal,
		cab.wWinBal AS wWinBal_Cal
	FROM dbo.mCustomerBal ab WITH (NOLOCK)
	FULL OUTER JOIN #sCalCustomerBal cab
		ON ab.wAgentCodeIn = cab.wAgentCodeIn
			AND ab.wCompNo = cab.wCompNo
			AND ab.wCageCodeIn = cab.wCageCodeIn
			AND ab.wCurrCode = cab.wCurrCode
			AND ab.wCustomerRID = cab.wCustomerRid
	WHERE ISNULL(ab.wTelBChip, 0) != cab.wBal
		OR ISNULL(ab.wChip_Store, 0) != cab.wStoreBal
		OR ISNULL(ab.wChip_Win, 0) != cab.wWinBal
		OR ab.wCustomerRID IS NULL
	ORDER BY ab.wCustomerRID,
		ab.wCompNo,
		ab.wCurrCode

	IF (@pUpdate = 'Y')
	BEGIN
		BEGIN TRY
			BEGIN TRAN

			SET NOCOUNT OFF;

			TRUNCATE TABLE dbo.mCustomerBal;

			INSERT INTO dbo.mCustomerBal (
				wAgentCodeIn,
				wCustomerRID,
				wCompNo,
				wCageCodeIn,
				wCurrCode,
				wTelBChip,
				wChip_Store,
				wChip_Win
				)
			SELECT wAgentCodeIn,
				wCustomerRid,
				wCompNo,
				wCageCodeIn,
				wCurrCode,
				wBal,
				wStoreBal,
				wWinBal
			FROM #sCalCustomerBal;

			COMMIT
		END TRY

		BEGIN CATCH
			ROLLBACK
		END CATCH
	END
END
GO
