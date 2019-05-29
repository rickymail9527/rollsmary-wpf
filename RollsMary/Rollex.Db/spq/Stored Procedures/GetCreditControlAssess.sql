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

    ;WITH cteAssess AS (
	    
		SELECT cca.*
			,ag.wCName
			,wUpdByCName = usr.wCName
			,ext.wStopM
		FROM 
			dbo.eCreditControlAssess cca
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