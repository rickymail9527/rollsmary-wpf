SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[SUN_GetAgentInHouseSummaryRemark]
	
	-- exec [apiGet].[SUN_GetAgentInHouseSummaryRemark] 2100188848
	--	select * from eCustWinLossRemark where wCustWinLossTranRID =1000137088 order by wUpdDt desc
	@pRowID BIGINT,
	@pDate	DATE=null		
AS
BEGIN
	SET NOCOUNT ON
	CREATE TABLE #sRemarkLst
		(
			wDateTime				DATETIME2(7),
			wActionType				VARCHAR(3),	
			wRemark					NVARCHAR(50)
		)
	-- dbml
	
	--declare  @sRtnLst as TABLE
	--(
	--		wDateTime				DATETIME2(7),
	--		wActionType				VARCHAR(3),	
	--		wRemark					NVARCHAR(50)
	--)
	--select * from @sRtnLst 
	--return
	
	
	;with cteTranNoLst as (
		select 
			wRollTranNo	 
		from 
			eCustWinLossTran with (index(PI_eCustWinLossTran03) nolock) where RowID=@pRowID
		group by 
			wRollTranNo 
	 ), 
	 cteWinLoss as (
		Select RowID 
		from eCustWinLossTran with (nolock)
		where wRollTranNo  in (Select wRollTranNo from cteTranNoLst)
			and wDate <=@pDate
	 ), 
	cteRemarkHist as (
		select e.wUpdDt, 
			 e.wAmtType,
			 e.wAmt, e.wAction,
			 e.wRemarkType
		from eCustWinLossRemark e with (nolock)
		where wCustWinLossTranRID in (select RowID from cteWinLoss)
			and wDate is null
	
	),cteTran as
	(select e.wUpdDt as wDateTime, 
		 e.wAmtType,
		 e.wAmt ,
		 cap.wTitle  as wAmtDesc		
	from cteRemarkHist e
	left join mLookup cap with (nolock) on cap.wCode=e.wAmtType and cap.wType='STAGE_CAP_TYPE'
	where e.wRemarkType='CAPITAL' -- and e.wCustWinLossTranRID =@pRowID 
	)
	, cteTranLeave as
	(select e.wUpdDt as wDateTime, 
		 e.wAmtType,
		 e.wAmt ,
		 cap.wTitle  as wAmtDesc,
		 e.wAction		
	from cteRemarkHist e
	left join mLookup cap with (nolock) on cap.wCode=e.wAction and cap.wType='STAGE_ACT_TYPE'
	where e.wRemarkType='LEAVE'  -- and e.wCustWinLossTranRID =@pRowID 
	),
	cteActionType as
	 (Select 'SM' as wAmtType, cast('OUT' as varchar(5)) as wActionType
		--union all Select 'MM', 'OUT'
		--union all Select 'CMM', 'OUT'
		--union all Select 'M', 'OUT'
		--union all Select 'C', 'OUT'
		--union all Select 'WC', 'OUT'
		--union all Select 'CC', 'OUT'
		--union all Select 'CA', 'OUT'
		--union all Select 'CH', 'OUT'
		--union all Select 'WKM', 'OUT'
		--union all Select 'CCRD', 'OUT'
		--union all Select 'WKC', 'OUT'	
	),
	cteActionLeave as
	 (Select 'R' as wAction, cast('IN' as varchar(5)) as wActionType
		--union all Select 'D', 'IN'
		--union all Select 'TIP', 'IN'		
		--union all Select 'M', 'OUT'
		--union all Select 'C', 'OUT'
		--union all Select 'WC', 'OUT'
		--union all Select 'CC', 'OUT'
		--union all Select 'CA', 'OUT'
		--union all Select 'CH', 'OUT'
		--union all Select 'WKM', 'OUT'
		--union all Select 'CCRD', 'OUT'
		--union all Select 'WKC', 'OUT'	
	)
	insert into #sRemarkLst (wDateTime, wActionType , wRemark)
	select wDateTime, isnull(a.wActionType,'OUT') , FORMAT(wAmt,'###,###.####')+isnull(wAmtDesc,'') as wRemark from cteTran e
	left join cteActionType a on a.wAmtType =e.wAmtType 
	union all	
	select wDateTime, isnull(a.wActionType,'IN') , isnull(wAmtDesc,'')+FORMAT(wAmt,'###,###.####') as wRemark from cteTranLeave e
	left join cteActionLeave  a on a.wAction =e.wAction  
	
	Select * from #sRemarkLst order by wDateTime desc

	IF OBJECT_ID('tempdb..#sRemarkLst') IS NOT NULL
			DROP TABLE #sRemarkLst

END
GO
