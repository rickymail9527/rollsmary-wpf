CREATE PROCEDURE [spq].[GetCreditControlAssessV2]
(
	@pAgentCodeIn			VARCHAR(14), -- necessary
	@pDept					VARCHAR(15) = '',
	@pIsAll					CHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;

    ;WITH cteAssess AS (
	    
		SELECT 
			 ROW_NUMBER() OVER (ORDER BY cca.wCurDateTime DESC) AS wRowID,
			cca.*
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
    	cteAssess c
    WHERE 
		@pIsAll = 'Y' OR wRowID <= 10
	ORDER BY
    	c.wCurDateTime DESC	

    
    
END