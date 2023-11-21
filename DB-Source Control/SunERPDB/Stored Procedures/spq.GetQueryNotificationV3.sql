SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetQueryNotificationV3]
AS
BEGIN
	SET NOCOUNT ON;

	SELECT qn.DBName,
		qn.TableName,
		qn.RecStatus,
		qn.RecType,
		qn.QueryName,
		qn.ObserveCmd,
		qn.AnalyseCmd,
		qn.LatestDatetime2 AS LastestUpdateTime,
		qn.LatestBigint AS LastRowID,
		qn.NoticeID,
		qn.ExtraCondition
	FROM dbo.QueryNotificationV3 qn
	WHERE qn.RecStatus = 'A'
END
GO
