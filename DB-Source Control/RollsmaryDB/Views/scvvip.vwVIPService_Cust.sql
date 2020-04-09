SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwVIPService_Cust]
AS
(SELECT
A.RowID, A.wCompNo, A.wLatitude, A.wLongitude, A.wPublicIP, A.wUsrRID, A.wInTouchType, A.wAgentCodeIn
, A.wRollTranNo, A.wServiceCategory, A.wServiceSubCategory, A.wIsCrossborder
, B.wStatus, B.wRemark, B.wAuditLog AS wActionType, A.wCurDateTime, A.wUpdDt, A.wUpdBy, A.wIsAPI
FROM
eVIPService A with (nolock)
left join eVIPServiceDtl B with (nolock)
on A.RowID = B.wVIPServiceRid)
GO
