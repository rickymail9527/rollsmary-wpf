SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCheckMthEndSettleItemSet]
(
	/*		
		-- Preview
		exec util.spzCheckMthEndSettleItemSet '201602'
					
	*/
	@pYearMth AS VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
SELECT  wCompNo,wChipCode,wCurrCode,ISNULL(wPlayType,''),wAgentCodeIn,COUNT(*) FROM dbo.eSettleItemSet v
Where (v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
AND wType = 'I'
GROUP BY wCompNo,wChipCode,wCurrCode,ISNULL(wPlayType,''),wAgentCodeIn
HAVING COUNT(*)!=4


END




GO
