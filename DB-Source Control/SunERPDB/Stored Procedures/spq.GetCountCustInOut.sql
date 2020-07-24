SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCountCustInOut] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT COUNT(*),
		m.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM RollsMary.[dbo].[eCustWinLossTran] m
	LEFT JOIN RollsMary.dbo.mUsr u
		ON m.wUpdBy = u.RowID
	WHERE m.wStatus = 'O'
		AND ISNULL(m.wTableCodeIn, '') <> ''
	GROUP BY m.wCompNo
END
GO
