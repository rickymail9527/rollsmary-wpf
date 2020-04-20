SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvit].[vwMDContactNotes]
AS
(SELECT
A.RowID, A.wRollTranNo
, A.wOnSiteContactDt, A.wOnSiteContactInputType, A.wOnSiteRemark
, A.wFollowDt, A.wFollowInputType, A.wContactRemark AS wFollowRemark
, A.wOnSiteContactBy, A.wFollowBy, A.wIsValidGPS, A.wUpdDt
FROM
eMDContactNotes A with (nolock))
GO
