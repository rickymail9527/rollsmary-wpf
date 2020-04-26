SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvmd].[vwMDContactNotesHist]
AS
(SELECT
RowID, wRollTranNo, wMDContactNotesRid, wSeqNo
, wOnSiteContactDt, wOnSiteContactInputType, wOnSiteRemark
, wFollowDt, wFollowInputType, wContactRemark AS wFollowRemark
, wOnSiteContactBy, wFollowBy, wIsValidGPS, wUpdDt
FROM
eMDContactNotesHist with (nolock))
GO
