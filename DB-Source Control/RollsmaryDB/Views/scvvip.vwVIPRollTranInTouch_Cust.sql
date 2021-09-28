SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwVIPRollTranInTouch_Cust]
AS
(SELECT
A.RowID, A.wCompNo, A.wLatitude, A.wLongitude, A.wPublicIP, A.wRollTranNo, A.wCurDateTime, A.wRemark, A.wStatus, A.wUpdDt, A.wUpdBy, A.wRecordDatetime, A.wIsAPI
, B.wAuthIdentity, C.RowID AS wVSSRowID, C.wUsrRID
FROM eVIPRollTranInTouch A with (nolock)
left join eVIPInTouchAgentIdentity B with (nolock)
on B.wTableName = 'eVIPRollTranInTouch' and A.RowID = B.wTableRid
left join eVIPServiceStaff C with (nolock)
on C.wTableName = 'eVIPRollTranInTouch' and A.RowID = C.wTableRid)
GO
