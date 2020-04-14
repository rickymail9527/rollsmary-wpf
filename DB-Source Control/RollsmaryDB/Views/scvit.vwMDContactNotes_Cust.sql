SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvit].[vwMDContactNotes_Cust]
AS
(SELECT
A.RowID, A.wRollTranNo, C.wAgentCodeIn
, A.wOnSiteContactBy, A.wOnSiteContactDt, A.wOnSiteContactInputType, A.wOnSiteRemark
, A.wFollowBy, A.wFollowDt, A.wFollowInputType, A.wContactRemark
, B.wOption AS wFollowRD, A.wIsValidGPS, A.wUpdDt
FROM
eMDContactNotes A with (nolock)
inner join eMDContactNotesDtl B with (nolock)
on A.RowID = B.wMDContactNotesRid and B.wCategory = 'MD_TRANFOLLOW' and B.wValue = 'Y'
inner join eRollTran C with (nolock)
on A.wRollTranNo = C.wTranNo)
GO
