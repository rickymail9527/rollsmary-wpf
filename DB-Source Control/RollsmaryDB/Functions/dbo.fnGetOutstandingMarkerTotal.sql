SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetOutstandingMarkerTotal] 
(
	@pAgentCodeIn			AS VARCHAR(14)
)
RETURNS FLOAT
AS
BEGIN
	DECLARE
    	@rtn			AS FLOAT

	DECLARE	@temp Table 
	    (
    		wAgentCodeIn  VARCHAR(14)
	    );
    
    INSERT INTO @temp SELECT wAgentCodeIn FROM mAgent WHERE wAllLevelAgentCodeIn LIKE '%|' + @pAgentCodeIn + '|%';
        
	SELECT 
      	@rtn = SUM(CASE WHEN wAgentCodeIn=@pAgentCodeIn OR wTranType LIKE '%IO' THEN wAmount - wTotSetAmt ELSE 0 END)
    FROM 
       	eIOUTran 
    WHERE
       	wTranType LIKE '%O'
	AND
       	wAgentCodeIn IN (Select wAgentCodeIn FROM @temp);
            
	return @rtn;
END

GO
