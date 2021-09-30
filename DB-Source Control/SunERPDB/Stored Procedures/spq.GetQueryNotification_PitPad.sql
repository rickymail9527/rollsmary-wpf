SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetQueryNotification_PitPad]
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
		LastestUpdateTime,
		qn.LastRowID,
		qn.NoticeID,
		qn.ExtraCondition
	FROM dbo.QueryNotification qn
	WHERE 
		qn.RecStatus = 'A'
		AND qn.GroupType = 'PITPAD'
END


GO
