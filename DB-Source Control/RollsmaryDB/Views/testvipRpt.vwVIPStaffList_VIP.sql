SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE VIEW [testvipRpt].[vwVIPStaffList_VIP] AS 

SELECT Rowid, wUsrId, wCName, wName, wEmail, wStatus, 
wUpdDt, wADAccount, wPrivateTelCountryCode, wPrivateTel
FROM rollsmary.dbo.mUsr
WHERE wDept = 'HOUSEKEEPER';








GO
