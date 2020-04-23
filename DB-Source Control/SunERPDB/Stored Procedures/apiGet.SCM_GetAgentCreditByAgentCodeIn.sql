SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetAgentCreditByAgentCodeIn]
/*
	版面: API
*/
(
    @pAgentCodeIn VARCHAR(14),
    @pAgentCreditAmt NUMERIC(18, 4) = 0 OUTPUT
	/*
	DECLARE @pAgentCreditAmt NUMERIC(18, 4);
	EXEC [apiGet].[GetTelbAgentCreditByAgentCodeIn] @pAgentCodeIn = '1000010180',                        -- varchar(14)
	                                                @pAgentCreditAmt = @pAgentCreditAmt OUTPUT -- numeric(18, 4)

	select @pAgentCreditAmt
	*/
)
AS
BEGIN
	SET NOCOUNT ON
	
	--股本 + 月息存款 + 娛樂場額 + 批額 + U 可簽額 + 凍結 - 全線貸款 - 全線U可貸款 - 個人貸款 - 全線營運貸款 - 全線海外貸款 (Agent summary)
	--股本 + 月息存款 + 娛樂場額 + 批額 + U 可簽額 + 凍結 - 全線IOU貸款 - 全線營運貸款 - 全線海外貸款 (Current)
	--------------------------------------------------------------------------------------
	DECLARE @sCapitalAmt NUMERIC(18, 4)  = 0
	DECLARE @sMthInterestAmt NUMERIC(18, 4) = 0
	DECLARE @sMasterCasinoCreditAmt NUMERIC(18, 4) = 0
	DECLARE @sNonGroupCreditAmt NUMERIC(18, 4) = 0
	DECLARE @sCreditCapitalAmt NUMERIC(18, 4) = 0
	DECLARE @sFreezeLineAmt NUMERIC(18, 4) = 0
	DECLARE @sAllLineIOUOutAmt NUMERIC(18, 4) = 0
	DECLARE @sAllLineSpecialIOUOutAmt NUMERIC(18, 4) = 0
	
	--------------------------------------------------------------------------------------
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wStatus, wTranType FROM RollsMary.dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wStatus, wTranType FROM RollsMary.arch.vwIOUTran AS vit WITH (nolock)
	),
	cteAgentLevel
	AS (
		SELECT *
		FROM RollsMary.dbo.mAgentLevel mal
		WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn
			AND mal.wExpireYearMth = ''
		)
	SELECT @sAllLineIOUOutAmt = isnull(SUM(ei.wAmountHKD - ei.wTotSetAmtHKD), 0)  -- 全線IOU貸款
	FROM cteAllIOUTran ei
	INNER JOIN cteAgentLevel cal
		ON ei.wAgentCodeIn = cal.wAgentCodeIn
	WHERE ei.wStatus = 'O'
		AND RIGHT(ei.wTranType, 1) = 'O';
	
	--------------------------------------------------------------------------------------
	;WITH cteAgentLevel
	AS (
		SELECT *
		FROM RollsMary.dbo.mAgentLevel mal
		WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn
			AND mal.wExpireYearMth = ''
		),  
	cteAllSpecialIOUTran AS (
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wStatus, wTranType FROM RollsMary.dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wStatus, wTranType FROM RollsMary.arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT @sAllLineSpecialIOUOutAmt = isnull(SUM(esi.wAmountHKD - esi.wTotSetAmtHKD), 0)  -- 全線營運貸款, 全線海外貸款
	FROM cteAllSpecialIOUTran esi
	INNER JOIN cteAgentLevel cal
		ON esi.wAgentCodeIn = cal.wAgentCodeIn
	WHERE esi.wStatus = 'O'
		AND RIGHT(esi.wTranType, 1) = 'O'
	
	--------------------------------------------------------------------------------------
	SELECT @sMthInterestAmt = ISNULL(SUM(wMthInterestAmt * mcp.wFxRate), 0) -- 月息存款
	FROM RollsMary.dbo.mAgentBal ma
	LEFT JOIN (
			SELECT *
			FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', NULL)
		) mcp
		ON ma.wCurrCode = mcp.wCurr
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	GROUP BY ma.wAgentCodeIn

	--------------------------------------------------------------------------------------
	;WITH cteAllCreditTran AS (
		SELECT RowID, wCapitalAmt, wForeignCapitalAmt, wMasterCasinoCreditAmt, wCreditAmt, wCreditCapitalAmt, wCurrCode, 
		wStatus, wAgentCodeIn
		FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock)
	)
	SELECT @sCapitalAmt = isnull(sum(ect.wCapitalAmt * cl.wFxRate), 0) + isnull(SUM(ect.wForeignCapitalAmt * cl.wFxRate), 0), -- 股本
		@sMasterCasinoCreditAmt = isnull(sum(ect.wMasterCasinoCreditAmt * cl.wFxRate), 0),									  -- 娛樂場額
		@sNonGroupCreditAmt = isnull(sum(ect.wCreditAmt * cl.wFxRate), 0),													  -- 批額
		@sCreditCapitalAmt = isnull(sum(ect.wCreditCapitalAmt * cl.wFxRate), 0)												  -- U 可簽額
	FROM cteAllCreditTran ect
	LEFT JOIN (
		SELECT *
		FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', NULL)
		) cl
		ON ect.wCurrCode = cl.wCurr
	WHERE ect.wStatus = 'O'
		AND ect.wAgentCodeIn = @pAgentCodeIn
	GROUP BY ect.wAgentCodeIn

	
	--------------------------------------------------------------------------------------
	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wFreezeAmtHKD, wSettleAmtHKD, wEndDate, wIOUType, wAgentCodeIn FROM RollsMary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wFreezeAmtHKD, wSettleAmtHKD, wEndDate, wIOUType, wAgentCodeIn FROM RollsMary.arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	)
	SELECT @sFreezeLineAmt = isnull(sum(ecf.wFreezeAmtHKD - ecf.wSettleAmtHKD), 0)	-- 凍結
	FROM cteAllCapitalTranFreezeDtl ecf
	WHERE ecf.wEndDate IS NULL
		AND (ecf.wFreezeAmtHKD - ecf.wSettleAmtHKD) != 0
		AND ecf.wIOUType = 'IOU'
		AND ecf.wAgentCodeIn = @pAgentCodeIn
	--------------------------------------------------------------------------------------
	--Set output value.
	--股本 + 月息存款 + 娛樂場額 + 批額 + U 可簽額 + 凍結 - 全線IOU貸款 - 全線營運貸款 - 全線海外貸款 (Current)
	--SELECT @sCapitalAmt , @sMthInterestAmt , @sMasterCasinoCreditAmt , @sNonGroupCreditAmt , @sCreditCapitalAmt , @sFreezeLineAmt , @sAllLineIOUOutAmt, @sAllLineSpecialIOUOutAmt 
	Set @pAgentCreditAmt = @sCapitalAmt + @sMthInterestAmt + @sMasterCasinoCreditAmt + @sNonGroupCreditAmt + @sCreditCapitalAmt + @sFreezeLineAmt - @sAllLineIOUOutAmt - @sAllLineSpecialIOUOutAmt
	--------------------------------------------------------------------------------------
END

GO
