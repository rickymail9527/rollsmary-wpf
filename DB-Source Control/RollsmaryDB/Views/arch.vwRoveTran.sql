SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRoveTran]
AS
SELECT
	  rt.RowID,
      rt.wCompNo,
      rt.wAgentCodeIn,
      rt.wTranNo,
      rt.wCurDateTime,
      rt.wUpdBy,
      rt.wUpdDt,
      rt.wAuthBy,
      rt.wStatus,
      rt.wIsVoid,
      rt.wDate,
      rt.wRovePlayerRowId,
      rt.wRoveAgentRowId,
      rt.wSourceOfFund,
      rt.wOtherSourceOfFund,
      rt.wRemark,
      rt.wStaffNo,
      rt.wReviewedBy,
      rt.wReviewedByStaffNo,
      rt.wReviewedByStaffTitle,
      rt.wReviewDate,
      rt.wReportNo,
      rt.wHasThirdParty,
      rt.wTranTime
FROM [RollsMary].[dbo].[eRoveTran] AS rt
WHERE 1 = 0;









GO
