SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_SystemMaintenance_GetLatest]

AS
BEGIN
	SET NOCOUNT ON;

    CREATE TABLE #sResultTable
	(
		RowID bigint,
		LangCode varchar (10),
		MessageText nvarchar (500),
		IsMaintenance bit,
		TotalCount int
	)

	; WITH tMax AS (
		SELECT LangCode, MaxRid=MAX(RowID) FROM dbo.SupremeSystemMaintenance WHERE RecStatus = 'A'
		GROUP BY LangCode
	), tMaintStatus AS (
		SELECT ItemValue 
		FROM dbo.SysTable WHERE ItemCode = 'SUPREME_IN_MAINTENANCE'
	), tCount AS (
		SELECT TotalCount = COUNT(1) FROM tMax
	)
	INSERT INTO #sResultTable
	(
	    RowID,
	    LangCode,
	    MessageText,
	    IsMaintenance,
	    TotalCount
	)
	SELECT 
		ssm.RowID,
		ssm.LangCode,
		ssm.MessageText,
	    IsMaintenance = CASE WHEN tMaintStatus.ItemValue = 'Y' THEN 1 ELSE	 0 END	,
	    TotalCount
	FROM SUNERP.dbo.SupremeSystemMaintenance AS ssm
	INNER JOIN tMax ON tMax.LangCode = ssm.LangCode AND tMax.MaxRid = ssm.RowID
	, tMaintStatus, tCount 

	SELECT * FROM #sResultTable
	ORDER BY LangCode

	DROP TABLE IF EXISTS #sResultTable

END
GO
