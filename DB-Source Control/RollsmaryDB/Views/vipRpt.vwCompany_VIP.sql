SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




create VIEW [vipRpt].[vwCompany_VIP] AS 

SELECT 
wCompNo, 
wCName, 
wEName, 
wCurrCode, 
wLocation, 
wStatus 
FROM dbo.mCompany





GO
