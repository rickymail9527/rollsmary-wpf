SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetLevelList]
(
	/*
		Select * from fnGetLevelList(getdate(), '', 'N','Y')  
		Select * from fnGetLevelList(getdate(), '', 'N','N')  
			inner join mAgent m on m.wAgentCodeIn = f.wAgentCodeIn
			Order by f.wLevel, m.wSort1, m.wSort2, m.wSort3 
		--- @pShowBaseLevel ='N' (Show the Last Level and skip the upper level, seem NO sp and view to use 'Y')
			select * From dbo.fnGetLevelList(null, '201307', 'Y', 'N') where wAgentCodeIn='1000032236' order by wagentcodeIn
		--- @@pBaseOnShareLevel ='Y' 
			('Y'- if the base level is belong to share level 2, then it skip the upper share level record [sharelevel<2])
			('N'- show all sharelevel record)
			select * From dbo.fnGetLevelList(null, '201307', 'N', 'N') where wLvlAgentCodeIn='1000010600' order by wagentcodeIn	-- ZX1
			select * From dbo.fnGetLevelList(null, '201307', 'N', 'N') where wAgentCodeIn='1000032236' order by wagentcodeIn	-- APP668
			select * From dbo.fnGetLevelList(null, '201307', 'N', 'Y') where wAgentCodeIn='1000032236' order by wagentcodeIn
	*/ 
	@pShareDate datetime,
	@pYearMth varchar(6),
	@pShowBaseLevel varchar(1)='N',  		-- Y/N (Y - show the base level wAgentLEvel=wLvlAgentLevel of mAgentLevel)
	@pBaseOnShareLevel varchar(1)='N'		-- 'Y' - use Share Level (eg. use for Rolling), 'N' - Show full Level (eg. use for marker)
)
RETURNS
@sLevelList Table
    (
		wAgentCodeIn varchar(14),			-- Agent
		wLvlAgentCodeIn varchar(14),		-- upper agent
		wLevel int,							-- Level (1,2,3,7 [great than 4 set to 7])
		wIsShare int,						-- wAgentCodeIn is share or not
		wShareLevel int,					-- Share level of wAgentCodeIn
		wShareLevel_Grp int,				-- use to filter ShareGrp (1st,2nd) when @pBaseOnShareLevel is 'Y' (base on wAgentCodeIn + Upper_Share_level to search)
		wLvlShareLevel int					-- upper share Level of wAgentCodeIn
    )
AS
BEGIN
	--------------------------------------------------------------------------------------
	Declare @sDefaultMainCompNo int,@sShareStartDate datetime, @sShareEndDate datetime, @sYearMth varchar(6)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	SET @sYearMth = @pYearMth
	IF (@pYearMth != '') begin
		Select @sShareEndDate= wEndDate From mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And wYear + wMonth = @sYearMth
	end
	else begin
		Select @sYearMth= wYear+wMonth, @sShareStartDate=wStartDate, @sShareEndDate=wEndDate From mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And Convert(Date, @pShareDate) between wStartDate And wEndDate
	end

	;with TmpAgentLevel as (
		-- Filter the Level of request Period
		Select v.wAgentCodeIn, v.wLvlAgentCodeIn, v.wAgentLevel, v.wIsShareGrp, v.wShareLevel From mAgentLevel v 
			Where v.wEffectYearMth <= @sYearMth And (v.wExpireYearMth ='' Or v.wExpireYearMth >= @sYearMth)
				--And (@pShowBaseLevel = 'N' Or wAgentCodeIn=wLvlAgentCodeIn)
	)
	,TmpShareList as (
		-- Find the Max Setting Date and wCapitalAmt >0
		Select distinct e.wAgentCodeIn From eCreditTran e 
			inner join
				(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
					Where convert(date, wCurDateTime) <= @sShareEndDate
				 Group by wAgentCodeIn, wCurrCode) as c
				 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
			Where (e.wCapitalAmt > 0 OR e.wForeignCapitalAmt > 0)
				AND Convert(date,e.wCurDateTime) <= @sShareEndDate
	)
	--- Get All Level 2, 4 link with agent (amend)
	,TmpAgentLevel_GetLevel_Share as (
		-- Need to group because some old setting have two different AgentLevel with same agent
		-- eg get min wagentlevel if same agent have 2 ShareGrp with same sharelevel (早期問題) (eg. AAQ111 [1000031210],  201208)
		Select v.wAgentCodeIn, min(v.wAgentLevel) as wAgentLevel, max(v.wShareLevel) as wShareLevel, 
				(CASE WHEN s.wAgentCodeIn is null THEN 0 ELSE 1 END) as wIsShare
			From TmpAgentLevel v 
				-- Find Current ShareLevel of wAgentCodeIn (use Max), 
				-- eg. ZXB227 [4000029663] normal, AAQ111 [1000031210][201208] problem
				Inner join 					
					(Select wAgentCodeIn, MAX(wShareLevel) as wMaxLevel from TmpAgentLevel Group by wAgentCodeIn) v2
				 on v2.wAgentCodeIn=v.wAgentCodeIn And v2.wMaxLevel=v.wShareLevel
				Left Join TmpShareList s on v.wAgentCodeIn = s.wAgentCodeIn
			Where v.wIsShareGrp ='Y'  Group by v.wAgentCodeIn, s.wAgentCodeIn)
	----
	---- Remark (if @pBaseOnShareLevel='Y' then show v.wShareLevel is null [level 1] or same share level with share List)
	Insert into @sLevelList
	-- 公司 (0)
		Select wAgentCodeIn, wAgentCodeIn, 0 as wLevel, 0 as wIsShare, wShareLevel as wShareLevel, 0 as wShareLevel_Grp, 0 as wLvlShareLevel 
			From mAgent
		    WHERE --wAgentLevel = 0
				wType In ('SYS')
	-- 大股東 (1), 股東組 (2), 股東 (3), 代理 (7)
		-- v.wAgentLevel - g.wAgentLevel (to find 2nd Share Group)
		-- eg. Agent level 5, the Related Share Group's Agent Level is 4 (not sharelevel), the 5-4+2=3 is Share Level
		union all
		Select v.wAgentCodeIn, v.wLvlAgentCodeIn, 
				(CASE WHEN (v.wAgentLevel - isnull(glv.wAgentLevel,2)+2) >3 
					THEN 7 ELSE (v.wAgentLevel - isnull(glv.wAgentLevel,2)+2) END), 
				isnull(g.wIsShare,0), isnull(g.wShareLevel,0), glv.wShareLevel as wShareLevel_Grp, isnull(v.wShareLevel,0) as wLvlShareLevel
			From TmpAgentLevel v 									
			Left join TmpAgentLevel_GetLevel_Share g on g.wAgentCodeIn=v.wAgentCodeIn
				-- user to find 2nd Share's Agent at mAgentLevel (eg.1000031530), use for @pBaseOnShareLevel='Y'
			Left join TmpAgentLevel_GetLevel_Share glv on glv.wAgentCodeIn=v.wAgentCodeIn And glv.wShareLevel=v.wShareLevel	
			Where (@pShowBaseLevel ='N' Or (@pShowBaseLevel ='Y' And v.wAgentCodeIn=v.wLvlAgentCodeIn))
	---
	Delete From @sLevelList Where wLevel=7 And wAgentCodeIn!=wLvlAgentCodeIn
	IF (@pShowBaseLevel='N' And @pBaseOnShareLevel = 'Y' ) BEGIN
		Delete From @sLevelList Where wLevel>0 And wShareLevel_Grp is null And wLvlShareLevel>0
	END
	--------------------------------------------------------------------------------------
	RETURN
END


GO
