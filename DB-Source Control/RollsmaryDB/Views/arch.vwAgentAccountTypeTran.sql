SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwAgentAccountTypeTran]
AS
SELECT 
	arc.RowID ,
	arc.wBatchNo ,
	arc.wDate ,
	arc.wAgentCodeIn ,
	arc.wAccountTypeFm ,
	arc.wAccountTypeFmNum ,
	arc.wAccountTypeTo ,
	arc.wAccountTypeToNum ,
	arc.wStatus ,
	arc.wUpdBy ,
	arc.wUpdDt ,
	arc.wValidDate ,
	arc.wRolling ,
	arc.wCompNo
FROM [RollsMary].[dbo].eAgentAccountTypeTran AS arc
WHERE 1 = 0;
GO
