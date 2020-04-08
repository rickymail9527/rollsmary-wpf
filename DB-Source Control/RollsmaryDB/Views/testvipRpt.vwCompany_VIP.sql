SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [testvipRpt].[vwCompany_VIP] AS 

SELECT 
wCompNo, 
wCName, 
wCurrCode, 
wLocation, 
wStatus 
FROM dbo.mCompany






GO
