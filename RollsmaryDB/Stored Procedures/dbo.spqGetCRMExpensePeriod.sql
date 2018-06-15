SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCRMExpensePeriod]
(
	/*		
		exec spqGetCRMExpensePeriod '1000010016','201401','201407'
		exec spqGetCRMExpensePeriod '1000015893','201301','201407'
		exec spqGetCRMExpensePeriod '1000029859','201301','201407'
		exec spqGetCRMExpensePeriod '1600010270','201301','201407'
		;
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6)

)
AS
BEGIN
	SET NOCOUNT ON
		--戶口積分消費比例
		;WITH cteExpense AS(
			SELECT 
				wAgentCodeIn,
				wCardAmountInt = SUM(CASE WHEN wExpType ='I' THEN e.wAmount ELSE 0 END) ,
				wCardAmountExt = SUM(CASE WHEN wExpType ='E' THEN e.wAmount ELSE 0 END)
		 
			FROM 
				eExpTran e
			INNER JOIN 
				mSettlePeriod s on e.wPeriodCodeIn = s.wPeriodCodeIn
			WHERE 
				wExpGroup ='UO'
			AND
				(s.wYear + wMonth >=  @pFYearMth  and s.wYear + wMonth <= @pTYearMth)
			AND
				(wAgentCodeIn = @pAgentCodeIn)
			GROUP BY wAgentCodeIn
		)
		
			SELECT 
				wCardAmountInt = SUM(wCardAmountInt),
				wCardAmountExt = SUM(wCardAmountExt) 
			FROM cteExpense 
			GROUP BY wAgentCodeIn
		
END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON





GO
