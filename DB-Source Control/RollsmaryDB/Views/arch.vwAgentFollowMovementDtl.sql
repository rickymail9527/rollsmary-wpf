SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [arch].[vwAgentFollowMovementDtl]
AS
SELECT        RowID, wAgentFollowDtlRid, wAgentCodeIn, wTeamRid, wUsrRid, wIsMainInCharge, wTeamRid_org, wUsrRid_org, wIsMainInCharge_org, wIsCommOrg, 
                         wIsCommNew, wAction, wUpdDt, wUpdBy, wAgentFollowMovementRid, afm.wActionCode, afm.wActionDesc, afm.wActionRemark, afm.wType
FROM            dbo.eAgentFollowMovementDtl AS afm
WHERE        (1 = 0)

GO
