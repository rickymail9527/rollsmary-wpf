
CREATE PROCEDURE [spq].[GetCountUpdatedQNData] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	SELECT Count(*) AS wCount,
		eq.wCompNo,
		MAX(eq.wUpdDt) AS wUpdDt
	FROM dbo.eQNData eq
	WHERE eq.wUpdDt > @pLatestUpdateTime
	GROUP BY eq.wCompNo
END