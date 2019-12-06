CREATE PROCEDURE [spq].[GetAgentCardCashTran]
	@pCardCodeIn		VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		ac.RowID, 		
		ac.wCurDateTime,
		ac.wCashInAmt,
		ac.wBal,
		ac.wTxNo,
		ac.wUpdBy,
		u.wCName AS wUpdCName,
		ac.wUpdDt 
  FROM eAgentCardCashTran ac
  inner JOIN
		mUsr u WITH (NOLOCK) ON ac.wUpdBy = u.RowID
  WHERE	
	wCardCodeIn = @pCardCodeIn
  order by wCurDateTime desc
  
END