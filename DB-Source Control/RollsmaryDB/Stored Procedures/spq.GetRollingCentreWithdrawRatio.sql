SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreWithdrawRatio]
(
	@pBatchGuid VARCHAR(30)
		,@pTranNo VARCHAR(14) 
)
AS


BEGIN


	DECLARE @sBatchGuid VARCHAR(30) = @pBatchGuid
		,@sTranNo VARCHAR(14) = @pTranNo
		,@sSCC_Capital_ttl NUMERIC(18,4) = 0
		,@sSCC_Capital_before NUMERIC(18,4) = 0
		,@sSCC_Capital_after NUMERIC(18,4) = 0
		,@sSCC_Capital_cash NUMERIC(18,4) = 0


	IF ISNULL(@sBatchGuid,'') = ''
	BEGIN
		SELECT TOP 1 @sBatchGuid = wBatchGuid FROM dbo.eRollingCentreDtl ercd WHERE wType = 'ROLLING' AND wStatus IN ('O','C') AND ercd.wRefNo = @sTranNo 
	END

	--;WITH cteRollingCentreDtl AS (
	--	SELECT ercd.wGuid FROM dbo.eRollingCentreDtl ercd 
	--	WHERE ercd.wBatchGuid = @sBatchGuid
	--	AND ercd.wType = 'ECHIP_B' 
	--	AND wTranType = 'CR'
	--	AND ercd.wStatus IN ('O','C','S')
	--), cteAgentBalDtlTran AS (
	--	SELECT 
	--	SUM(mabdt.wSCC_Capital_before + mabdt.wSCC_Capital_after) AS wSCC_Capital_Ttl, 
	--	SUM(mabdt.wSCC_Capital_before) AS wSCC_Capital_before, 
	--	SUM(mabdt.wSCC_Capital_after) AS wSCC_Capital_after
	--	FROM cteRollingCentreDtl dtl
	--	INNER JOIN Rollsmary_Archive.dbo.mAgentBalDtlTran mabdt
	--	ON mabdt.wGuid = dtl.wGuid
	--)

	;WITH cteAgentBalDtlTran AS (
		SELECT SUM(wAmount) AS wSCC_Capital_Ttl
		,SUM(wAmount * CASE WHEN wSourceType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') THEN 1 ELSE 0 END) AS wSCC_Capital_before
		,SUM(wAmount * CASE WHEN wSourceType IN ('STORE_C_N','STORE_CC_N','STORE_CH_N','WIN_R_N','WIN_C_N','WIN_N') THEN 1 ELSE 0 END) AS wSCC_Capital_after 
		FROM dbo.eRollingCentreDtl ercd
		WHERE ercd.wBatchGuid = @sBatchGuid
		AND ercd.wType = 'ECHIP_B' 
		AND wTranType = 'CR'
		AND ercd.wStatus IN ('O','C','S')
	)

	SELECT 
		@sSCC_Capital_ttl = ISNULL(ABS(abd.wSCC_Capital_Ttl),0)
		,@sSCC_Capital_before = ISNULL(ABS(abd.wSCC_Capital_before),0)
		,@sSCC_Capital_after = ISNULL(ABS(abd.wSCC_Capital_after),0)
		FROM cteAgentBalDtlTran abd

	--Check RollingCentre Cash In
	SELECT @sSCC_Capital_cash = ercd.wAmount FROM dbo.eRollingCentreDtl ercd WHERE ercd.wBatchGuid = @sBatchGuid AND ercd.wType = 'CASH'

	SET @sSCC_Capital_after = @sSCC_Capital_after + ISNULL(@sSCC_Capital_cash,0)
	SET @sSCC_Capital_ttl = @sSCC_Capital_ttl + ISNULL(@sSCC_Capital_cash,0)


	SELECT @sBatchGuid AS wBatchGuid,
		   CASE WHEN @sSCC_Capital_ttl = 0 THEN 0 ELSE ABS(@sSCC_Capital_before) / ABS(@sSCC_Capital_ttl) * 100 END AS wSCC_Capital_before,
		    CASE WHEN @sSCC_Capital_ttl = 0 THEN 0 ELSE 100 - (ABS(@sSCC_Capital_before) / ABS(@sSCC_Capital_ttl) * 100) END AS wSCC_Capital_after

END


GO
