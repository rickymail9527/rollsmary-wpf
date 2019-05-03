SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountCustInOut] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT count(*),
		m.wCompNo,
		MAX(u.wCName) AS wUpdByName
	FROM [dbo].[eCustWinLossTran] m
	LEFT JOIN mUsr u
		ON m.wUpdBy = u.RowID
	WHERE m.wStatus = 'O'
		AND ISNULL(m.wTableCodeIn, '') <> ''
	GROUP BY m.wCompNo
END
GO
