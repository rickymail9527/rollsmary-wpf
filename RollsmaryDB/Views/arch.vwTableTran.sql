SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTableTran]
AS
SELECT
	  tt.RowID,
      tt.wCompNo,
      tt.wTableCodeIn,
      tt.wCurDateTime,
      tt.wAgentCodeIn,
      tt.wCustName,
      tt.wBookDateTime,
      tt.wBookDateTimeTo,
      tt.wInDateTime,
      tt.wOutDateTime,
      tt.wCapital,
      tt.wRemark,
      tt.wStatus,
      tt.wUpdBy,
      tt.wUpdDt,
      tt.wCurrCode,
      tt.wFxRate
FROM [RollsMary].[dbo].[eTableTran] AS tt
WHERE 1 = 0;









GO
