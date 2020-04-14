SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SC_GetCreditLimitInfo]
(
	/*
		-- 1.1 直接授信信用額
		exec apiGet.SC_GetCreditLimitInfo
	*/
	@pGrpType varchar(15)=''
)
AS
BEGIN
	SET NOCOUNT ON;	
    --dbml
	/*
	declare @sRtnLst as TABLE
	( 
		wTranType		varchar(10),
		wAgentCodeIn	varchar(14),
		wGrpType		varchar(15),	    
		wGrpName		nvarchar(30),        
		wGivenCredit	numeric(18,4) default(0),
        wUsedCredit		numeric(18,4) default(0),
        wOverDueCredit	numeric(18,4) default(0)		
	 );
	select * from  @sRtnLst
	return
	*/

	create table #sTranLst
	(
		wTranType		varchar(10),
		wAgentCodeIn	varchar(14),
		wGrpType		varchar(15),	    
		wGrpName		nvarchar(30),        
		wGivenCredit	numeric(18,4) default(0),
        wUsedCredit		numeric(18,4) default(0),
        wOverDueCredit	numeric(18,4) default(0)		
	)
	
	;with cteShare  as ( 
		select 
			'Share' as wType,
			m.wAgentCodeIn	
		from 
			mAgent m 
		inner join 
			eCreditTran cr on cr.wAgentCodeIn = m.wAgentCodeIn 
		where 
			m.wAgentLevel=3 
			and m.wStatus='A' 
			and m.wType='AGENT'
			and cr.wStatus='O'
			and (cr.wCapitalAmt > 0 or cr.wForeignCapitalAmt > 0)			
		group by 
			m.wAgentCodeIn
	),
	 cteDirectCreditAcc  as ( 
		select 
			'DirectCrAcc' as wType,
			m.wAgentCodeIn	
		from 
			mAgent m 		
		where 
			m.wAgentLevel=3 
			and m.wStatus='A' 
			and m.wType='AGENT'			
			and isnull(wIsDirectCreditAcc,'')='Y'			
			and not exists (Select wAgentCodeIn from cteShare where wAgentCodeIn =m.wAgentCodeIn)			
		group by 
			m.wAgentCodeIn
	),	
	cteIOUContract as (
		select 
			'IOUContact' as wType,
			m.wAgentCodeIn
		from 
			mAgent m 
		where 			
			 m.wStatus='A' 
			and m.wType='AGENT'
			and ISNULL(m.wIOUContractNo, '') <> ''
			and not exists (Select wAgentCodeIn from cteShare where wAgentCodeIn =m.wAgentCodeIn)
			and not exists (Select wAgentCodeIn from cteDirectCreditAcc where wAgentCodeIn =m.wAgentCodeIn)			
	)
	insert into #sTranLst (wTranType, wGrpType, wAgentCodeIn)
		Select 	
			'D', wType, wAgentCodeIn from cteShare
		union all
		Select 	
			'D', wType, wAgentCodeIn from cteDirectCreditAcc
		union all
		Select 	
			'D', wType, wAgentCodeIn from cteIOUContract
		group by 
			wType, wAgentCodeIn	
	
	update e set
		wGrpName=(case when e.wGrpType='Share' then 
							N'股東' 
					   when e.wGrpType='DirectCrAcc' then 
							m.wShareGrp
					   else 
							N'直接授信'	--m.wAgentCode_Old
				  end)						
	from #sTranLst e
	inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn

	insert into #sTranLst 
		(wTranType, wGrpType, wGrpName, wAgentCodeIn, wGivenCredit, wUsedCredit, wOverDueCredit)
		Select 
			'SubTotal', '', wGrpName, '', sum(wGivenCredit), sum(wUsedCredit), sum(wOverDueCredit)
		from 
			#sTranLst 
		group by 
			wGrpName 

	update e set wGrpType=(case when wGrpName =N'直接授信' then 'DirectCrAcc'
								when wGrpName=N'股東' then 'Share'
								else 'DirectLineGrp' end) 
	from #sTranLst e
	where wTranType='SubTotal'

	
	insert into #sTranLst 
		(wTranType, wGrpType, wGrpName, wAgentCodeIn, wGivenCredit, wUsedCredit, wOverDueCredit)
		Select 
			'Total', '', '', '', sum(wGivenCredit), sum(wUsedCredit), sum(wOverDueCredit)
		from 
			#sTranLst 
		where 
			wTranType ='SubTotal'
			and (wGrpType=@pGrpType or @pGrpType ='')
	

	Select * 
	from 
		#sTranLst 
	where 
		wTranType !='D'
		and (wGrpType=@pGrpType or @pGrpType ='')
	order by 
		wTranType, wGrpType , wGrpName 

	IF OBJECT_ID('tempdb..#sTranLst') IS NOT NULL
		DROP TABLE #sTranLst
END
GO
GRANT EXECUTE ON  [apiGet].[SC_GetCreditLimitInfo] TO [ITUserSU]
GO
