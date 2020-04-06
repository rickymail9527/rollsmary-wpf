SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [testvipRpt].[vwAgentRemark_VIP] AS 

SELECT RowID, wCompNo, wAgentCodeIn, wRemark, wImportance, wExpireDatetime, 
wUpdDt, wCrtBy
FROM rollsmary.dbo.mAgentRemarkHis;





GO
