/*
DISABLE TRIGGER treBFTranLog on eBFTran
GO

Select 
	mi.wPointID, 
	case when wActionType = 'ADJ' then 'NORMAL' else
	case when mi.wPointID is null then 'NORMAL' else 'MTHINT_POINT' end end,
	bf.*
--update eBFTran
--set
--	wPointType = case when wActionType = 'ADJ' then 'NORMAL' else
--				 case when mi.wPointID is null then 'NORMAL' else 'MTHINT_POINT' end end,
--	wMonthlyInterestRID = mi.RowID
from eBFTran bf
left join eMonthlyInterest mi
	on mi.wPointID = bf.RowID
where 
	wItemGrp = 'DRINK'

GO
ENABLE TRIGGER treBFTranLog on eBFTran
GO
*/

--- For Point
declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info	

Select (case when mi.wPointID is null then 'NORMAL' else 'MTHINT_POINT' end),
	bf.*,
	mi.wPointID 
--update bf
--set
--	wPointType = (case when mi.wPointID is null then 'NORMAL' else 'MTHINT_POINT' end) ,
--	wMonthlyInterestRID = mi.RowID
from eBFTran bf
left join eMonthlyInterest mi
	on mi.wPointID = bf.RowID
where 
	wItemGrp = 'DRINK'
	And wActionType=''
	And wPointID=''
	
	
--- For Point Settle
declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info	

;With cteSettle as (
	Select s.wSettleRID, isnull(max(wPointType), 'NORMAL') as wPointType
	From eBFTranSettle s
		inner join eBFTran b on b.RowID=s.wBFRID
	Group by s.wSettleRID
)
Select isnull(s.wPointType,'NORMAL'), bf.*
--update bf set wPointType = isnull(s.wPointType,'NORMAL')
from eBFTran bf
	Left Join cteSettle s on s.wSettleRID=bf.RowID
where 
	wItemGrp = 'DRINK'
	And wActionType='ADJ'


select wPointType, * from ebftran Where wPointType=''
	