SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [arch].[vwTeamMembers]
AS
SELECT        RowID, wTeamRID, wUsrRID, wCreateDt, wStatus, wYearMth, wOrgRID, wRole
FROM            dbo.eTeamMembers AS tm
WHERE        (1 = 0)
GO
