SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [arch].[vwMDContactNotes]
AS
SELECT
   mdcn.RowID,
   mdcn.wRollTranNo,
   mdcn.wAgentType,
   mdcn.wFieldIdentity,
   mdcn.wAuthIdentity,
   mdcn.wContactRemark,
   mdcn.wOnSiteContactBy,
   mdcn.wOnSiteRemark,
   mdcn.wIsValid,
   mdcn.wFollowBy,
   mdcn.wFollowDt,
   mdcn.wUpdBy,
   mdcn.wUpdDt
FROM [RollsMary].[dbo].eMDContactNotes AS mdcn
WHERE 1 = 0;



GO
