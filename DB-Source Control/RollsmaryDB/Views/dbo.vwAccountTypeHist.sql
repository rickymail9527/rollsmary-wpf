SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwAccountTypeHist]
AS
SELECT 
a.RowID,a.wCurDateTime AS rDateTime,CONVERT(DATETIME,CONVERT(NVARCHAR,wCurDateTime,111))  AS rDate,a.wAgentCodeIn AS rAgentCodeIn,b.wAgentCode AS rAgentCode,(b.wCName + ' ' + b.wEName) AS rName,
ISNULL(wLogDesc,'') AS rLogDesc,wDataCode AS rType FROM eTranLog a LEFT JOIN mAgent b ON a.wAgentCodeIn = b.wAgentCodeIn 
WHERE wDataCode = 'AccountTypeUp' OR wDataCode = 'AccountTypeDn'



GO
