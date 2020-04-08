SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
		Update Duplicate Customer Status to 'T'
*/
CREATE PROCEDURE [dbo].[spqCheckAllCustomer]

	@wAgentCodeIn varchar(14),
	@wCustName nvarchar(30)


AS

BEGIN


with  AllCustomer as (
							select 
								wAgentCodeIn,
								wDepositor as wCustName 
							from	
								eChipTran 
							where 
								wDepositor=@wCustName and wAgentCodeIn=@wAgentCodeIn 
							group by 
								wAgentCodeIn,
							wDepositor
								union  
							select 
								wAgentCodeIn,
								wBorrower as wCustName 
							from 
								eIOUTran  
							where 
								wBorrower=@wCustName and wAgentCodeIn=@wAgentCodeIn  
							group by 
								wAgentCodeIn,
								wBorrower
								union  
							select 
								eRT.wAgentCodeIn,
								eWLT.wCustName 
							from 
								eCustWinLossTran as eWLT 
								inner join  
								eRollTran as eRT 
								on 
									eWLT.wRollTranNo=eRT.wTranNo 
									where 
										ewlt.wCustName=@wCustName and eRT.wAgentCodeIn=@wAgentCodeIn
							group by 
								eRT.wAgentCodeIn,
								wCustName
		)

	select 
		wAgentCodeIn,
		wCustName 
	from 
		AllCustomer
	group by
		wAgentCodeIn,
		wCustName

END




GO
