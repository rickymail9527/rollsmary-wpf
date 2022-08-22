SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBPlaySet]
/*
    版面：B數->B數佣金設定
	2020-01-03 OP#35022,加wYearMth字段，按週期設定

	EXEC [spq].[GetBPlaySet] 10,'202001'
*/
	@pCompNo INT,
	@pYearMth VARCHAR(6)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT bps.RowID
		,bps.wCompNo
		,bps.wYearMth
		,bps.wPlayType
		,bps.wCapitalType
		,bps.wCustType
		,bps.wAgentRatio
		,bps.wShareRatio
		,bps.wCommRate
		,bps.wEffectDate
		,ISNULL(bps.wExpireDate, DATEADD(hour, 9, getutcdate())) AS wExpireDate
		,bps.wUpdBy
		,bps.wUpdDt
		,mc.wCName As wCompCName
		,mu.wCName AS wUpdByCName
		,bps.wForeignType
		,bps.wForeignCommRate
		,ISNULL(bps.wChipCode, '') AS wChipCode
		,ISNULL(bps.wCurrCode, '') AS wCurrCode
		,ISNULL(bps.wConsumeRate, 0) AS wConsumeRate
		,ISNULL(bps.wIsDiffRate,'N') AS wIsDiffRate
	FROM dbo.mBPlaySet AS bps
	LEFT OUTER JOIN dbo.mCompany AS mc
		ON bps.wCompNo = mc.wCompNo
	LEFT OUTER JOIN dbo.mUsr AS mu
		ON bps.wUpdBy = mu.RowID
	where bps.wExpireDate IS NULL 
	and bps.wCompNo = @pCompNo
	AND bps.wYearMth = @pYearMth


END



GO
