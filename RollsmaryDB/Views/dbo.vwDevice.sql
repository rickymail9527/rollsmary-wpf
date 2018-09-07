SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwDevice]
AS
SELECT d.RowID, d.wDeviceID, d.wCompNo, c.wCName AS wCompName, d.wUsageType, l.wTitle AS wUsageCName, d.wDeviceType, d.wRemarks
FROM mDevice d
LEFT JOIN mCompany c ON d.wCompNo = c.wCompNo
LEFT JOIN mLookUp l ON d.wUsageType = l.wCode



GO
