SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwQuestionnaireResult]
AS
SELECT
	  qr.RowID,
      qr.wAgentCodeIn,
      qr.wCompNo,
      qr.wVersion,
      qr.wQuestion,
      qr.wValue,
      qr.wOtherValue,
      qr.wHandledBy,
      qr.wApprovedBy,
      qr.wUpdBy,
      qr.wUpdDt
FROM [RollsMary].[dbo].[eQuestionnaireResult] AS qr
WHERE 1 = 0;









GO
