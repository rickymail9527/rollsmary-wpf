CREATE PROCEDURE [spq].[GetCreditControlTmpCredit_ByAgentCodeIn]
(
	@pAgentCodeIn			VARCHAR(14),
	@pIsAll					CHAR(1) = 'N'


)
AS
BEGIN
	SET NOCOUNT ON;
	
	;WITH cteTmpCredit AS (
	SELECT 
		ROW_NUMBER() OVER (ORDER BY cca.wCurDateTime DESC) AS wRowID,
		cca.*
		,ag.wCName
		,wUpdByCName = usr.wCName
		
	FROM 
		dbo.eCreditControlTmpCredit cca
	INNER JOIN 
		dbo.mAgent ag 
		ON cca.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN
		dbo.mUsr usr
		ON cca.wUpdBy = usr.RowID      
	WHERE cca.wAgentCodeIn = @pAgentCodeIn
	)
	 SELECT
   	*
    FROM
    	cteTmpCredit c
    WHERE 
		@pIsAll = 'Y' OR wRowID <= 10
	ORDER BY
    	c.wCurDateTime DESC	
    
END