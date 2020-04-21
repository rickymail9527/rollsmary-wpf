SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentContactMethodLstByAgent] (
	  @pAgentCodeIn VARCHAR(14), -- compulsory 
	  @pLangCd VARCHAR(30),
	  @pPageSize INT = 999,
	  @pPageNum INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	WITH tResult AS (
		SELECT
			-- PRINT [dbo].[fnGetAllFieldNameInTable]('mAgentContactMethod', 'acm', 'N', '', '', '')
			acm.RowID, acm.wAgentCodeIn, acm.wPriority, acm.wType, acm.wValue, acm.wRemark, acm.wStatus, acm.wCrtDt, acm.wUpdDt,
			
			a.wCName, a.wAgentCode_Display
			,CASE WHEN @pLangCd = 'en-GB' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
			,CASE WHEN @pLangCd = 'en-GB' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
        FROM
			dbo.mAgentContactMethod acm
		LEFT JOIN 
			[RollsMary].[dbo].[mAgent] a ON a.wAgentCodeIn = acm.wAgentCodeIn
		LEFT JOIN 
			[RollsMary].[dbo].[mUsr] usr ON usr.RowID=acm.wUpdBy 
		LEFT JOIN
			[RollsMary].[dbo].[mUsr] crusr ON crusr.RowID=acm.wCrtBy
		WHERE
			(acm.wAgentCodeIn = @pAgentCodeIn)

		 ),tCount AS (
			SELECT wRecordCount = COUNT(*) FROM tResult
	)

	SELECT 
		tResult.*, wRecordCount
	FROM 
		tResult, tCount
	ORDER BY 
		tResult.RowID
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
	--OPTION (RECOMPILE);
		
END
GO
