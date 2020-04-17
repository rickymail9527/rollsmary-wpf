SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvmd].[vwMDContactNotes]
AS
(SELECT
RowID, wRollTranNo
, wOnSiteContactDt, wOnSiteContactInputType, wOnSiteRemark
, wFollowDt, wFollowInputType, wContactRemark AS wFollowRemark
, wOnSiteContactBy, wFollowBy, wIsValidGPS, wUpdDt
FROM
eMDContactNotes with (nolock))
GO
