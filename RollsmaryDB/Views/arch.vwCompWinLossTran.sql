SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwCompWinLossTran]
AS
SELECT 
	arc.RowID ,
	arc.wCompNo ,
	arc.wCurDateTime ,
	arc.wDate ,
	arc.wUpdBy ,
	arc.wUpdDt ,
	arc.wCageCodeIn
FROM [RollsMary].[dbo].eCompWinLossTran AS arc
WHERE 1 = 0;
GO
