SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUOAgentTranferTo]
(
	@pAgentCodeIn varchar(14),
    @pLatestMonth		AS INT = 3
)
AS
BEGIN
	SET NOCOUNT ON
    DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END


    ;WITH cteGuids AS (
		SELECT 
        	wGuid 
        FROM 
        	eChipTran WITH (NOLOCK) 
        WHERE 
        	wAgentCodeIn=@pAgentCodeIn 
        AND 
        	ISNULL(wGUID,'') != '' 
        AND 
        	wCurDateTime <= DATEADD(MONTH, -1 * @pLatestMonth, GETDATE())
        GROUP BY
        	wGuid  
    )
    
    SELECT
    	a.wAgentCode, a.wCName AS wAgentCName
    FROM 
    	eChipTran ct WITH (NOLOCK)
    INNER JOIN
    	cteGuids guid ON ct.wGuid = guid.wGuid
    INNER JOIN
    	mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
    WHERE
    	ct.wAgentCodeIn != @pAgentCOdeIn
    AND
    	a.wType = 'AGENT' AND a.wStatus = 'A'
    GROUP BY
    	a.wAgentCode, a.wCName
    ORDER BY
    	MAX(ct.wCurDateTime) DESC
    
    
END




GO
