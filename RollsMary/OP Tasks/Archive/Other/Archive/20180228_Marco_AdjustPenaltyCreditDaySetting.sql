-- OP#16764, 修改系統預設的天期及息率
-----------------------------------
-- Set Default Credit Day to 30
	Select * 
	-- Update c Set wCreditDay = 30
	from mCreditDaySet c 
	where wLocation='manila' And wCreditDay !=30

	Select * 
	-- Update c Set wCreditDay = 30
	from mCreditDaySet c 
	where wLocation='philippines' And wCreditDay !=30

	Select * 
	-- Update c Set wCreditDay = 30
	from mCreditDaySet c 
	where wLocation='korea' And wCreditDay !=30

	Select * 
	-- Update c Set wCreditDay = 30
	from mCreditDaySet c 
	where wLocation='australia' And wCreditDay !=30

	Select * 
	-- Update c Set wCreditDay = 30
	from mCreditDaySet c 
	where wLocation='korea' And wCreditDay !=30

	Select * 
	-- Update c Set wCreditDay = 30
	from mCreditDaySet c 
	where wLocation='vietnam' And wCreditDay !=30

	Select * 
	-- Update c Set wCreditDay = 30
	from mCreditDaySet c 
	where wLocation='cambodia' And wCreditDay !=30

-----------------------------------
-- Backup Old Data
	INSERT INTO test.zKeep_eIOUPenaltySet_Data_180228  WITH(TABLOCK)
		( RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn_Group, wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share,
									wAgentCodeIn, wCreditDay, wPenaltyRate, wType, wStatus, wRemark, wUpdBy, wUpdDt, wCurrCode, wRollSource )
	SELECT  RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn_Group, wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share,
									 wAgentCodeIn, wCreditDay, wPenaltyRate, wType, wStatus, wRemark, wUpdBy, wUpdDt, wCurrCode, wRollSource 
		FROM dbo.eIOUPenaltySet WITH (NOLOCK)

-----------------------------------
-- create tmp table which use to check data need to keep
/*
	---------------------------------
	select t.*, a.RowID, a.wAgentCode
	-- update t set wAgentCodeIn_Group = a.wAgentCodeIn
	from test.zKeep_eIOUPenaltySet_Adj_180228 t
	left join mAgent a on a.wAgentCode= t.wAgentCode_Group And a.wStatus!='T' And a.wType='AGENT'
	where a.RowID is not null And isnull(t.wAgentCodeIn_Group,'')!=''

	---------------------------------
	select t.*, a.RowID, a.wAgentCode
	-- update t set wAgentCodeIn_Share = a.wAgentCodeIn
	from test.zKeep_eIOUPenaltySet_Adj_180228 t
	left join mAgent a on a.wAgentCode= t.wAgentCode_Share And a.wStatus!='T' And a.wType='AGENT'
	where a.RowID is not null And isnull(t.wAgentCode_Share,'')!=''

	---------------------------------
	select t.*, a.RowID, a.wAgentCode_Display
	-- update t set wAgentCodeIn = a.wAgentCodeIn
	from test.zKeep_eIOUPenaltySet_Adj_180228 t
	left join mAgent a on a.wAgentCode_Display= t.wAgentCode And a.wStatus!='T' And a.wType='AGENT'
	where a.RowID is not null And isnull(t.wAgentCode,'')!=''

	----------------------------------
	select * 
	from test.zKeep_eIOUPenaltySet_Adj_180228 t
	where 
		(isnull(t.wAgentCode_Group,'') !='' and isnull(t.wAgentCodeIn_Group,'') = '')
		and (isnull(t.wAgentCode_Share,'') !='' and isnull(t.wAgentCodeIn_Share,'') = '')
		and (isnull(t.wAgentCode,'') !='' and isnull(t.wAgentCodeIn,'') = '')

	---------------------------------
	select t.*
	/*
		Update t set 
			wAgentCodeIn_Group= isnull(wAgentCodeIn_Group,''), 
			wAgentCodeIn_Share= isnull(wAgentCodeIn_Share,''), 
			wAgentCodeIn= isnull(wAgentCodeIn,''),
			wType = (CASE WHEN isnull(wAgentCodeIn,'') !='' THEN 'I' ELSE 'D' END)
	*/
	from test.zKeep_eIOUPenaltySet_Adj_180228 t

	---------------------------------
	-- check 有無map 錯code
	;with cteKeepList as (
		select *
		from test.zKeep_eIOUPenaltySet_Adj_180228
		--group by wagentcodein_group, wagentcodein_share, wagentcodein, wlocationgrp
	)
	, ctePenaltyset as (
		Select s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, s.wAgentCodeIn, c.wLocationGrp, s.wStatus
		from eIOUPenaltySet s
		inner join mCompany c on c.wCompNo=s.wCompNo
		where s.wStatus='O'
		group by s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, s.wAgentCodeIn, c.wLocationGrp, s.wStatus
	)
	select k.*
	from cteKeepList k
	left join ctePenaltyset s on s.wStatus='O' and s.wAgentCodeIn_Group=k.wAgentCodeIn_Group 
			and s.wAgentCodeIn_Share=k.wAgentCodeIn_Share and s.wAgentCodeIn=k.wAgentCodeIn and s.wLocationGrp=k.wLocationGrp
	where s.wLocationGrp is null 
	Order by wAgentCode_Group
*/

-----------------------------------
-- delete unuse record
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info	

	;With cteKeepList as (
		Select s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, s.wAgentCodeIn, c.wLocationGrp 
		from eIOUPenaltySet s
		inner join mCompany c on c.wCompNo=s.wCompNo
		where s.wUpdDt >= '2018/02/23 13:00'
			and c.wLocationGrp != 'mac01'
		group by s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, s.wAgentCodeIn, c.wLocationGrp

		UNION 

		select s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, s.wAgentCodeIn, s.wLocationGrp  
		from test.zKeep_eIOUPenaltySet_Adj_180228 s
	)
	select c.wlocationGrp, s.*
	-- delete s
	from eIOUPenaltySet s
	inner join mCompany c on c.wCompNo = s.wCompNo
	Left Join cteKeepList t 
		on s.wAgentCodeIn_Group=t.wAgentCodeIn_Group and s.wAgentCodeIn_Share=t.wAgentCodeIn_Share and s.wAgentCodeIn=t.wAgentCodeIn and c.wLocationGrp=t.wLocationGrp
	Where s.wStatus='O'
		And not (t.wLocationGrp is not null Or c.wLocationGrp='mac01')
