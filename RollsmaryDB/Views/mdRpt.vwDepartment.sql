SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create VIEW [mdRpt].[vwDepartment] AS 

SELECT 
       wCode ,
       wCName ,
	   wIsRealDept,
	   wUserLineGrp,
	   wActive,
       wDeptCode_CRM 
FROM mDepartment

GO
