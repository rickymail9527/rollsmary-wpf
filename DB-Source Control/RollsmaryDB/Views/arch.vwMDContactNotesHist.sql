SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [arch].[vwMDContactNotesHist]
AS
SELECT        RowID,wSeqNo,wCompNo, wRollTranNo, wAgentType, wFieldIdentity, wAuthIdentity, wContactRemark, wOnSiteContactBy, wOnSiteRemark, wIsValid, wFollowBy, wFollowDt, wUpdBy, 
                         wUpdDt, wMDAgentType, mdcn.wOnSiteContactDt, mdcn.wOnSiteContactInputType, mdcn.wFollowInputType,mdcn.wIsValidGPS 
FROM            dbo.eMDContactNotesHist AS mdcn
WHERE        (1 = 0)



GO
