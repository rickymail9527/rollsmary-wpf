SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetQueryNotification]
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mqn.wDBName,
		mqn.wTableName,
		mqn.wStatus,
		mqn.wType,
		mqn.wQueryName,
		mqn.wObserveCmd,
		mqn.wAnalyseCmd,
		wLastestUpdateTime,
		mqn.wLastRowID,
		mqn.wNoticeID,
		mqn.wExtraCondition
	FROM dbo.mQueryNotification mqn
	WHERE mqn.wStatus = 'A'
END


GO
