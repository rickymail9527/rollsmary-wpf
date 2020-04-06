SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [testmdRpt].[vwDepartment] AS 

SELECT 
       wCode ,
       wCName ,
	   wIsRealDept,
	   wUserLineGrp,
	   wActive,
       wDeptCode_CRM 
FROM mDepartment


GO
