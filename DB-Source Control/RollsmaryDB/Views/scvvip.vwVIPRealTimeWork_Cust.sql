SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwVIPRealTimeWork_Cust]
AS
(SELECT
A.RowID, B.wCompNo, A.wLatitude, A.wLongitude, A.wPublicIP, A.wUsrRID, B.wType, B.wAgentCodeIn, B.wWorkType, B.wRemark
, B.wLocationType, B.wLocationCompNo, B.wLocationName, B.wToLocationType, B.wToLocationCompNo, B.wToLocationName
, A.wCurDateTime, A.wUpdDt, A.wUpdBy, A.wIsAPI
FROM
eVIPRealTimeWork A with (nolock)
left join eVIPRealTimeWorkDtl B with (nolock)
on A.RowID = B.wVIPRealTimeWorkRid)
GO
