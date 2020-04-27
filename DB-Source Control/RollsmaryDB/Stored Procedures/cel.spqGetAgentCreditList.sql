SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [cel].[spqGetAgentCreditList]
	/*
		exec cel.spqGetAgentCreditList '2013/01/30 08:00:00'
		exec cel.spqGetAgentCreditList '2013/05/30 08:00:00'
	*/
	@pCutOffDateTime	as datetime		-- 2013/01/30 08:00:00
AS
BEGIN
	SET NOCOUNT ON

	Select m.wAgentCode as N'戶口', isnull(c.wCreditAmt,0) as N'可簽額', 
	   isnull(c.wCreditCapitalAmt,0) as N'U可簽額', (CASE WHEN isnull(c.wURemark, '') = 'CIOU' THEN N'公U' 
										WHEN isnull(c.wURemark, '') like '%PAUSE%' THEN N'停M' ELSE '' END) as N'U可簽額備註',
	   isnull(c.wCapitalAmt,0) as N'股本', isnull(c.wMthInterestAmt,0) as N'月息', 
	   isnull(c.wMasterCasinoCreditAmt,0) as N'Credit 額', 
	   isnull(c.wRemark, '') as N'備註'
	from eCreditTran c
	inner join
		(Select c.wAgentCodeIn, MAX(c.wCurDateTime) as wInputDateTime 
			From eCreditTran c 
			Where c.wCurDateTime <= @pCutOffDateTime							
			Group by c.wAgentCodeIn) as ec
		on c.wAgentCodeIn=ec.wAgentCodeIn And c.wCurDateTime=ec.wInputDateTime	
	inner join mAgent m on m.wAgentCodeIn=c.wAgentCodeIn
	Where (isnull(c.wCreditAmt,0)<>0 or isnull(c.wCreditCapitalAmt,0)<>0 or isnull(c.wCapitalAmt,0)<>0 or 
			isnull(c.wMthInterestAmt,0)<>0 or isnull(c.wMasterCasinoCreditAmt,0)<>0)
			--And c.wStatus = 'O'
	order by m.wSort1, m.wSort2, m.wSort3		
END



GO
GRANT EXECUTE ON  [cel].[spqGetAgentCreditList] TO [ITUserSU]
GO
