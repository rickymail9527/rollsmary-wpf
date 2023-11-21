SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetCommSet]
/*
    版面：電投->E城佣金設定

	EXEC [spq].[GetTelebetCommSet] 10,'202001'
*/
	@pCompNo INT,
	@pYearMth VARCHAR(6)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT tcs.RowID
		,tcs.CompNo
		,tcs.YearMth
		,tcs.CapitalType   --本金種類
		,tcs.AgentRatio	--佔成
		,tcs.ShareRatio
		,tcs.CommRate	   --佣金率
		,tcs.EffectDt
		,ISNULL(tcs.ExpireDt, DATEADD(hour, 9, getutcdate())) AS ExpireDt
		,tcs.UpdBy
		,tcs.UpdDt
		,mc.wCName As CompCName
		,mu.wCName AS UpdByCName
		,ISNULL(tcs.CurrCode, '') AS CurrCode
		,ISNULL(tcs.ConsumeRate, 0) AS ConsumeRate --積分率
		,mc.wLocation  Location
	FROM dbo.TelebetCommSet AS tcs
	LEFT OUTER JOIN RollsMary.dbo.mCompany AS mc
		ON tcs.CompNo = mc.wCompNo
	LEFT OUTER JOIN RollsMary.dbo.mUsr AS mu
		ON tcs.UpdBy = mu.RowID
	where tcs.ExpireDt IS NULL 	
	and tcs.CompNo = @pCompNo
	AND tcs.YearMth = @pYearMth


END


GO
