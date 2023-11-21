SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitNotificationPushCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

	DECLARE @sLatestUpdateTime DATETIME2(7) = @pLatestUpdateTime
    SELECT 
		pn.CompNo, 
		pn.CageCodeIn, 
		pn.FollowBy, 
		COUNT(pn.RowID) AS RecCount,
		MAX(pn.UpdDT) AS UpdDT
	FROM dbo.PitNotification pn
	WHERE 
		pn.UpdDT > @sLatestUpdateTime 
		AND pn.FollowBy <> 0
		AND LEFT(pn.RecType, 4) = 'CAGE'
	GROUP BY 
		pn.CompNo,
        pn.CageCodeIn,
        pn.FollowBy

END;






GO
