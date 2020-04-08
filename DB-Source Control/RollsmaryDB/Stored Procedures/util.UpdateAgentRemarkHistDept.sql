SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[UpdateAgentRemarkHistDept] (
	@pGoUpdate		VARCHAR(1) = 'N'
)
AS
BEGIN

SELECT
	arh.RowID,
    arh.wCrtDept,
	wToCrtDept = 
    CASE RTRIM(LTRIM(tarh.wToDept)) 
    WHEN N'會計部' THEN 'ACCOUNT'
    WHEN N'會計' THEN 'ACCOUNT'
    WHEN N'賬房' THEN 'CAGE'
    WHEN N'業務發展部' THEN 'DEVELOP'
    WHEN N'客戶服務部' THEN 'HOUSEKEEPER'
    WHEN N'客户服務部' THEN 'HOUSEKEEPER'
    WHEN N'房部' THEN 'HOUSEKEEPER'
    ELSE tarh.wToDept END,
	arh.wRemark,
    wUpdDt = '2013-10-07 11:39:00'
INTO
	#tmp
from 
	test.mAgentRemarkHis tarh
INNER JOIN
	dbo.mAgent a ON tarh.wAgentCode = a.wAgentCode_Display AND a.wStatus = 'A' and a.wType = 'AGENT'
INNER join
	dbo.mAgentRemarkHis arh ON a.wAgentCodeIn = arh.wAgentCodeIn AND arh.wRemark LIKE (tarh.wRemark + '%')
where
	ISNULL(arh.wCrtDept,'') = ''
AND
	ISNULL(tarh.wToDept,'') != ''
AND
	ISNULL(arh.wCrtDept, '') != 
    CASE RTRIM(LTRIM(tarh.wToDept)) 
    WHEN N'會計部' THEN 'ACCOUNT'
    WHEN N'會計' THEN 'ACCOUNT'
    WHEN N'賬房' THEN 'CAGE'
    WHEN N'業務發展部' THEN 'DEVELOP'
    WHEN N'客戶服務部' THEN 'HOUSEKEEPER'
    WHEN N'客户服務部' THEN 'HOUSEKEEPER'
    WHEN N'房部' THEN 'HOUSEKEEPER'
    ELSE tarh.wToDept END
ORDER BY
	arh.RowID
    
SELECT * FROM #tmp

IF @pGoUpdate = 'Y' BEGIN
	UPDATE
    	arh
    SET
    	wCrtDept = t.wToCrtDept
    FROM
    	mAgentRemarkHis arh
    INNER JOIN
    	#tmp t ON arh.RowID = t.RowID
    WHERE
    	arh.wCrtDept != t.wToCrtDept
END

END


GO
