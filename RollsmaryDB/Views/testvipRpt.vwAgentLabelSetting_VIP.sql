SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [testvipRpt].[vwAgentLabelSetting_VIP] AS 

SELECT a.RowID, a.wAgentCodeIn, b.wDeptCode_CRM, a.wType, a.wValue, a.wUpdDt
FROM rollsmary.dbo.mAgentIdentity a inner join Rollsmary.dbo.mDepartment b 
ON a.wDeptRid = b.RowID and b.wUserLineGrp = '';


GO
