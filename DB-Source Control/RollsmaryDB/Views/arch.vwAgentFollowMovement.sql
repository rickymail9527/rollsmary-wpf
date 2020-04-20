SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwAgentFollowMovement]
AS
SELECT        RowID, wCreateDate, wCreateBy, wStatus, wApproveStatus, wExportPDFVersion, wExportPDFDate, wExportPDFBy, wUpdDt, wUpdBy
FROM            [RollsMary].[dbo].eAgentFollowMovement AS efm
WHERE        (1 = 0)



GO
