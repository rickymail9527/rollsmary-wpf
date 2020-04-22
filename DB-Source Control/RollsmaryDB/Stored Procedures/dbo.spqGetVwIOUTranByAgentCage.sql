SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetVwIOUTranByAgentCage]
(
	@pAgentCodeIn varchar(14) = '',
	@pCageCodeIn varchar(14) = '',
	@pTranType varchar(5)='',
	@pYearMth varchar(6)
)
AS
BEGIN
/* string[] _agentCodeInUnder = ObjectContext.mAgentLevel.Where(q => q.wLvlAgentCodeIn == pAgentCodeIn).Select(q => q.wAgentCodeIn).ToArray<string>();
            return this.ObjectContext.vwIOUTran.Where(q => _agentCodeInUnder.Contains(q.wAgentCodeIn) && q.wCageCodeIn == pCageCodeIn && q.wStatus == "O" && q.wTranType.EndsWith(pTranType));
   */
	;WITH inUnder AS (
		SELECT wAgentCodeIn  FROM dbo.mAgentLevel al
		WHERE al.wExpireYearMth='' AND wLvlAgentCodeIn = @pAgentCodeIn
	)

	SELECT 
    	vw.* 
	FROM 
    	vwIOUTran vw
    INNER JOIN
    	inUnder fil ON vw.wAgentCodeIn = fil.wAgentCodeIn
	WHERE 
    	wCageCodeIn = @pCageCodeIn 
    AND 
    	wStatus = 'O' 
    AND 
    	wTranType LIKE '%'+@pTranType

END




GO
