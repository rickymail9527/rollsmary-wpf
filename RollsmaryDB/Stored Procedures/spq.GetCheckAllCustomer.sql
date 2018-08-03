SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCheckAllCustomer]
    @wAgentCodeIn varchar(14),
	@wCustName    nvarchar(30)
AS
BEGIN
	;with cteAllRollTran AS
	(
		Select RowID,wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID,wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
	),
	cteAllChipTran AS (
		SELECT RowID, wAgentCodeIn, wDepositor FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wDepositor FROM arch.vwChipTran AS vct WITH (nolock) 
	),
	cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wBorrower FROM dbo.eIOUTran AS eit WITH (nolock) 
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wBorrower FROM arch.vwIOUTran AS vit WITH (nolock) 
	),
	cteAllCustWinLossTran AS (
		SELECT RowID, wCustName, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCustName, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	),
	AllCustomer as (
						select 
							wAgentCodeIn,
							wDepositor as wCustName 
						from	
							cteAllChipTran 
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
							cteAllIOUTran  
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
							cteAllCustWinLossTran as eWLT 
							inner join  
							cteAllRollTran as eRT 
							on 
								eWLT.wRollTranNo=eRT.wTranNo 
								where 
									ewlt.wCustName=@wCustName and wAgentCodeIn=@wAgentCodeIn
						group by 
							wAgentCodeIn,
							wCustName
		)

	select COUNT(*) AS RecordCount
	from 
		AllCustomer
END


GO
