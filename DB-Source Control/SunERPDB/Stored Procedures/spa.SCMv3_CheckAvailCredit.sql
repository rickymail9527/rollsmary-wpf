SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SCMv3_CheckAvailCredit]
(
	/*
		版面: UE出碼確認
		Remark:OP#33464,[UE] 確認出碼時再對一次如果不夠可用上限,不能確認

		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200),
				@pTelebetTranDtlRID BIGINT;
		EXEC apiSet.SCMv3_CheckAvailCredit  @pTelebetTranDtlRID = 1000010000,                -- bigint                                
											@pErrCode = @pErrCode OUTPUT,                    -- int
											@pErrMsg = @pErrMsg OUTPUT                      -- nvarchar(200)

		SELECT @pErrCode, @pErrMsg
	*/
	@pTelebetTranDtlRID					BIGINT,
    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCustomerRID BIGINT,
			@sAmount NUMERIC(18, 4),
			@sAvailCredit NUMERIC(18, 4)

    SELECT @pErrCode = 0, @pErrMsg = '';

	IF NOT EXISTS(SELECT 1 FROM dbo.TelebetTranDtl ttd WHERE ttd.RowID = @pTelebetTranDtlRID)
	BEGIN
		SET @pErrCode = 1010
		SET @pErrMsg = N'ERR_INVALID_TelebetTranDtlRID'
		RETURN;
	END

	SELECT @sCustomerRID = tt.CustomerRID, @sAmount = ttd.Amount
	FROM dbo.TelebetTranDtl ttd
	INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID
	WHERE ttd.RowID = @pTelebetTranDtlRID

	-- 参考sp:[apiSet].[SCM_ActionTelebetFundInRequest]
	-- 客人可用額度是否足夠要求出碼
	;WITH ctePoint AS (
		SELECT mc.wAgentCodeIn AS AgentCodeIn,
			mc.RowID AS CustomerRID,
			SUM(CASE WHEN etcb.CreditType IN ('LIVE_WIN_LOSS') THEN 0 ELSE etcb.Amount * cl.wFxRate END) AS TotAmount
		FROM RollsMary.dbo.mCustomer mc
		LEFT JOIN dbo.TelebetCreditBal etcb
			ON mc.RowID = etcb.CustomerRID
		LEFT JOIN (
			SELECT *
			FROM RollsMary.dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.CurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		WHERE mc.RowID = @sCustomerRID
		GROUP BY mc.wAgentCodeIn,
			mc.RowID
	), cteCurTelebetFundInList AS (
		SELECT tt.CustomerRID, SUM(ttd.Amount) AS TotUsedCredit
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.CustomerRID = @sCustomerRID
			AND tt.SysStatus = 'O'
			AND ttd.ActionType = 'FUND_IN_REQUEST'
			AND ttd.SysStatus IN ('C')
		GROUP BY tt.CustomerRID
	)
	SELECT @sAvailCredit = (ISNULL(cp.TotAmount, 0) - ISNULL(cctfil.TotUsedCredit, 0))
	FROM ctePoint cp
	LEFT JOIN cteCurTelebetFundInList cctfil
		ON cctfil.CustomerRID = cp.CustomerRID

	IF (@sAvailCredit < @sAmount)
	BEGIN
		SET @pErrCode = 1011
		SET @pErrMsg = N'已超出可用上限'
	END
END

GO
