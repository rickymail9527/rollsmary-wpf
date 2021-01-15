SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedNotificationPush] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SELECT COUNT(*) AS RecCount,
           np.CompNo,
		   np.CageCodeIn,
           np.RefreshType,
           MAX(np.UpdDt) AS UpdDt
    FROM dbo.NotificationPush np WITH (NOLOCK)
    WHERE np.UpdDt > @pLatestUpdateTime
    GROUP BY np.CompNo,
		   np.CageCodeIn,
           np.RefreshType
END;





GO
