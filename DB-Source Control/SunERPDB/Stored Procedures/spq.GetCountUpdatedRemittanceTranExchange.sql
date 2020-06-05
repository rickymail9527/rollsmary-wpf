SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedRemittanceTranExchange] (
	/*
		Remark:用於顯示RollsMary MainPage 最下面的場面提示燈的數字
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
	
	SELECT 
		mc.wCompNo AS CompNo,
		rte.CageCodeIn,
		COUNT(CASE WHEN rte.RecStatus = 'A' THEN 1 ELSE 0 END) AS RecCount,
		MAX(rte.UpdDT) AS UpdDT,
		MAX(mu.wCName) AS UpdByName
	FROM dbo.RemittanceTranExchange rte	
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCageCodeIn = rte.CageCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON rte.UpdBy = mu.RowID
	WHERE 
		rte.UpdDT > @pLatestUpdateTime
	GROUP BY 
		mc.wCompNo,
		rte.CageCodeIn
	
END;


GO
