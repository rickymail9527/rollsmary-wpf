SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAssess]
(
	@pAgentCodeIn			VARCHAR(14), -- necessary
	@pDept					VARCHAR(15) = '',
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

    ;WITH cteAllCreditControlAccess AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wDept, wAgentCodeIn, wRefNo, wRemark, wUpdBy, wUpdDt, wStatus, wAssessors, wLocation 
		FROM dbo.eCreditControlAssess AS ecca WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wDept, wAgentCodeIn, wRefNo, wRemark, wUpdBy, wUpdDt, wStatus, wAssessors, wLocation 
		FROM arch.vwCreditControlAssess AS vcca WITH (nolock)
	), cteAssess AS (
	    
		SELECT cca.*
			,ag.wCName
			,wUpdByCName = usr.wCName
			,ext.wStopM
		FROM 
			cteAllCreditControlAccess cca
		INNER JOIN 
			dbo.mAgent ag 
			ON cca.wAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN 
			dbo.mAgentExt ext
			ON cca.wAgentCodeIn = ext.wAgentCodeIn
		INNER JOIN
			dbo.mUsr usr
			ON cca.wUpdBy = usr.RowID    
		WHERE cca.wAgentCodeIn = @pAgentCodeIn  
		AND (cca.wDept = @pDept OR ISNULL(@pDept,'') = '')
		AND cca.wStatus = 'A'


	), cteCnt AS (
		SELECT wCnt = COUNT(*) FROM cteAssess
	)
    
    SELECT
    	*
    FROM
    	cteAssess c, cteCnt cnt
    ORDER BY
    	c.wDate DESC
    OFFSET 
    	@pPageSize * (@pPageNum - 1) ROWS 
	FETCH NEXT 
    	@pPageSize ROWS ONLY
    
END

GO
