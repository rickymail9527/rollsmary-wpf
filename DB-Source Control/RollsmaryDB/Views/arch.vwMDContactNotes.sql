SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [arch].[vwMDContactNotes]
AS
SELECT        RowID,wCompNo, wRollTranNo, wAgentType, wFieldIdentity, wAuthIdentity, wContactRemark, wOnSiteContactBy, wOnSiteRemark, wIsValid, wFollowBy, wFollowDt, wUpdBy, 
                         wUpdDt, wMDAgentType, mdcn.wOnSiteContactDt,mdcn.wRefRID,mdcn.wRefTable
FROM            dbo.eMDContactNotes AS mdcn
WHERE        (1 = 0)


GO
