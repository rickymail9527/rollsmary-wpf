SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentRemittanceTranPeriod]

 	@pAgentCodeIn AS VARCHAR(14),
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6)
	
AS
BEGIN

	Select wDate,
		   a.wAgentCode as wAgentCode,
		   ert.wTranType as [wType],
		   ert.wFromCurrCode as wFmCurrency,
		   ert.wToCurrCode as wToCurrency,
		   ert.wTrasferredAmt as wTransferredAmt
	   
    from eRemittanceTran as ert 
    inner join
		 mAgent as a on ert.wAgentCodeIn = a.wAgentCodeIn
    inner join 
		 mSettlePeriod ms on ert.wPeriodCodeIn = ms.wPeriodCodeIn 
    
	where (@pAgentCodeIn = '' or ert.wAgentCodeIn = @pAgentCodeIn)
	and
		  ((wYear + wMonth >= @pFYearMth and 
		   wYear + wMonth <= @pTYearMth)
		   or (@pFYearMth = ''  and @pTYearMth = ''))
		    
END




GO
