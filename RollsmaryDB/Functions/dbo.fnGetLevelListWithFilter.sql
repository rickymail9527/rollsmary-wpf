SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetLevelListWithFilter]
(
	/*
		Select f.*, m.wAgentCode from fnGetLevelListWithFilter(getdate(), '', 'N','Y','','','N') f 
			inner join mAgent m on m.wAgentCodeIn = f.wAgentCodeIn
			Order by f.wLevel, m.wSort1, m.wSort2, m.wSort3
		--- @pShowBaseLevel ='N' (Show the Last Level and skip the upper level, seem NO sp and view to use 'Y')
			select * From dbo.fnGetLevelListWithFilter(null, '201307', 'Y', 'N','','','N') where wAgentCodeIn='1000032236' order by wagentcodeIn
		--- @@pBaseOnShareLevel ='Y' 
			('Y'- if the base level is belong to share level 2, then it skip the upper share level record [sharelevel<2])
			('N'- show all sharelevel record)
			select * From dbo.fnGetLevelListWithFilter(null, '201307', 'N', 'N','','','0','N') where wAgentCodeIn='1000032236' order by wagentcodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201307', 'N', 'Y','','','0','N') where wAgentCodeIn='1000032236' order by wagentcodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201307', 'N', 'N','','1000010016','0','Y') order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201307', 'N', 'N','','','2','Y') Where wLvlAgentCodeIn='1000010016' order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201307', 'N', 'N','','1000010180','0','Y') order by wLvlAgentcodeIn, wagentCodeIn
			----
			select * From dbo.fnGetLevelListWithFilter('05/15/2014', '', 'N', 'N','','','0','Y') order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201401', 'N', 'N','','','0','Y') order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201405', 'Y', 'N','','','0','Y') order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201405', 'N', 'Y','','','0','Y') order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201405', 'Y', 'Y','','1000010016','1','Y') order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201405', 'Y', 'Y','1000010029','1000010016','0','Y') order by wLvlAgentcodeIn, wagentCodeIn
			select * From dbo.fnGetLevelListWithFilter(null, '201405', 'Y', 'Y','','','7','Y') order by wLvlAgentcodeIn, wagentCodeIn
	*/
	@pShareDate date,
	@pYearMth varchar(6),
	@pShowBaseLevel varchar(1)='N',		-- Y/N (Y - show the base level wAgentLEvel=wLvlAgentLevel of mAgentLevel)
	@pBaseOnShareLevel varchar(1)='N',		-- 'Y' - use Share Level (eg. use for Rolling), 'N' - Show full Level (eg. use for marker)
    @pFilterAgentCodeIn		VARCHAR(14) = '',
    @pFilterLvlAgentCodeIn	VARCHAR(14) = '',
	@pRequestLevel			int,  -- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理
    @pIsSHRMode				VARCHAR(1) = 'N'  -- 彈弓手
)
RETURNS
@sLevelList TABLE
    (
		wAgentCodeIn varchar(14),			-- Agent
		wLvlAgentCodeIn varchar(14),		-- upper agent
		wLevel int,							-- Level (1,2,3,7 [great than 4 set to 7])
		wIsShare int,						-- wAgentCodeIn is share or not
		wShareLevel int,					-- Share level of wAgentCodeIn
		wShareLevel_Grp int,				-- use to filter ShareGrp (1st,2nd) when @pBaseOnShareLevel is 'Y' (base on wAgentCodeIn + Upper_Share_level to search)
		wLvlShareLevel int,					-- upper share Level of wAgentCodeIn
        wGroupHasCapital BIT				-- does this shareGrp has capital
    )
AS
BEGIN
	--------------------------------------------------------------------------------------
	Declare @sDefaultMainCompNo int,@sShareStartDate date, @sShareEndDate date, @sYearMth varchar(6)
	SET @pBaseOnShareLevel = 'N'  -- 2017/08/03 改, 2017/06/05 Luis 已 confirm 帳房及市場部 , Rolling 顯示不用分1,2線股東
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
    
	-- SHR_MODE ----------------------------------------------------------------
    DECLARE
    	@sSHRMode		VARCHAR(1) = 'N',
	    --@sAgentLevel	VARCHAR(5) = '0',
		@sAgentLevel	INT = 0,
		@sAgentType VARCHAR(10) = '',
		@sSHRInterfaceOn VARCHAR(1) = 'N'
        
	DECLARE @sAgentCodeInLst TABLE	 (
    	wAgentCodeIn_Grp VARCHAR(14),
		wAgentCodeIn VARCHAR(14)
        ,PRIMARY KEY (wAgentCodeIn_Grp, wAgentCodeIn)
    )
    
    SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'
    SELECT @sAgentLevel = wAgentLevel, @sAgentType = wType FROM mAgent WHERE wAgentCodeIn = @pFilterLvlAgentCodeIn
    INSERT INTO @sAgentCodeInLst SELECT @pFilterLvlAgentCodeIn, @pFilterLvlAgentCodeIn Where @pFilterLvlAgentCodeIn != ''

    
	--- Need SHR Mode, SHRMode is on
    IF @pIsSHRMode = 'Y' AND @sSHRMode = 'Y' BEGIN
		--- AgentLevel: 0 - no parameter, 1 - level 1
		DELETE FROM @sAgentCodeInLst Where @sAgentLevel In (0,1)
		-- The Parameter agent is level 1 (A-Z)
		IF @sAgentLevel = 1 And @sAgentType = 'AGENT' BEGIN
    		SET @sSHRInterfaceOn = 'Y';
			INSERT INTO @sAgentCodeInLst
			SELECT DISTINCT wAgentCodeIn_Grp, wAgentCodeIn FROM mAgentGroup WHERE wAgentCodeIn_Grp = @pFilterLvlAgentCodeIn;
			-- Remove the Grp if it is included to another group
			IF (SELECT COUNT(*) FROM mAgentGroup WHERE wAgentCodeIn = @pFilterLvlAgentCodeIn AND wAgentCodeIn != wAgentCodeIn_Grp) > 0 BEGIN
				DELETE @sAgentCodeInLst WHERE wAgentCodeIn = @pFilterLvlAgentCodeIn;
			END			
		END
		-- Get All Level 1 大股東
		ELSE IF @pRequestLevel = 1 BEGIN
			SET @sSHRInterfaceOn = 'Y';
			SET @pFilterLvlAgentCodeIn = '-1';
			INSERT INTO @sAgentCodeInLst
			SELECT DISTINCT wAgentCodeIn_Grp, wAgentCodeIn FROM mAgentGroup;
		END
    END	
--Insert into @sLevelList Select wAgentCodeIn, '', 0, 0, '', 0 from @sAgentCodeInLst; RETURN
    ----------------------------------------------------------------------------
	Declare @wAgentCodeIn_A as VARCHAR(14)
	Set @wAgentCodeIn_A = (Select wAgentCodeIn From mAgent Where wAgentCode='A' And wStatus='A' And wAgentLevel=1)
	---
	;with TmpAgentLevel as (
		-- Filter the Level of request Period
		Select v.wAgentCodeIn, v.wLvlAgentCodeIn, v.wAgentLevel, v.wIsShareGrp, v.wShareLevel, v.wGroupHasCapital From mAgentLevel v 
			Where v.wEffectYearMth <= @sYearMth And (v.wExpireYearMth ='' Or v.wExpireYearMth >= @sYearMth)
	)
/*	,TmpShareList as (
		-- Find the Max Setting Date and wCapitalAmt >0
		Select distinct e.wAgentCodeIn From eCreditTran e 
			inner join
				(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
					Where convert(date, wCurDateTime) <= @sShareEndDate
				 Group by wAgentCodeIn) as c
				 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
			Where e.wCapitalAmt > 0 And Convert(date,e.wCurDateTime) <= @sShareEndDate
	)
*/
	--- Get All Level 2, 4 link with agent (amend)
	,TmpAgentLevel_GetLevel_Share as (
		-- Need to group because some old setting have two different AgentLevel with same agent
		-- eg get min wagentlevel if same agent have 2 ShareGrp with same sharelevel (早期問題) (eg. AAQ111 [1000031210],  201208)
		Select v.wAgentCodeIn, min(v.wAgentLevel) as wAgentLevel, max(v.wShareLevel) as wShareLevel 
				--,(CASE WHEN s.wAgentCodeIn is null THEN 0 ELSE 1 END) as wIsShare
			From TmpAgentLevel v 
				-- Find Current ShareLevel of wAgentCodeIn (use Max), 
				-- eg. ZXB227 [4000029663] normal, AAQ111 [1000031210][201208] problem
				Inner join 					
					(Select wAgentCodeIn, MAX(wShareLevel) as wMaxLevel from TmpAgentLevel Group by wAgentCodeIn) v2
				 on v2.wAgentCodeIn=v.wAgentCodeIn And v2.wMaxLevel=v.wShareLevel
				--Left Join TmpShareList s on v.wAgentCodeIn = s.wAgentCodeIn
			Where v.wIsShareGrp ='Y'  Group by v.wAgentCodeIn)--, s.wAgentCodeIn)
	--- 其他卡 (公司 & 月結獎金暫存卡 & 過數卡)
	, TmpOtherAccount as (
		Select wAgentCodeIn, (CASE WHEN @sSHRInterfaceOn='Y' And wType In ('SYS') THEN @wAgentCodeIn_A ELSE wAgentCodeIn END) as wLvlAgentCodeIn
			From mAgent 
			Where -- @pRequestLevel != 0 And wAgentLevel = 0
				wType In ('STOREC','STORE','SYS')
				And (@sSHRInterfaceOn = 'N' Or (@sSHRInterfaceOn = 'Y' And @pFilterLvlAgentCodeIn='') Or
					(@sSHRInterfaceOn = 'Y' And @pFilterLvlAgentCodeIn!='' And @pFilterLvlAgentCodeIn = @wAgentCodeIn_A))
    )
	--------------------
	---- Remark (if @pBaseOnShareLevel='Y' then show v.wShareLevel is null [level 1] or same share level with share List)    	
    
	Insert into @sLevelList
    	(wAgentCodeIn, wLvlAgentCodeIn, wLevel, wIsShare, wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital)
	--- 其他卡 (公司 & 月結獎金暫存卡 & 過數卡)
		Select wAgentCodeIn, wLvlAgentCodeIn, 0, 0, 0, 0, 0, 0
			From TmpOtherAccount v
			Where 
				(@pFilterAgentCodeIn = '' OR v.wAgentCodeIn = @pFilterAgentCodeIn)
            AND
            	(
                	@pFilterLvlAgentCodeIn = '' OR 
                    v.wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM @sAgentCodeInLst)
                )
	-- 大股東 (1), 股東組 (2), 股東 (3), 代理 (7)
		-- v.wAgentLevel - g.wAgentLevel (to find 2nd Share Group)
		-- eg. Agent level 5, the Related Share Group's Agent Level is 4 (not sharelevel), the 5-4+2=3 is Share Level
		union all
		Select v.wAgentCodeIn, 
				(CASE WHEN @sSHRInterfaceOn = 'Y' And ag.wAgentCodeIn_Grp is not null THEN ag.wAgentCodeIn_Grp ELSE v.wLvlAgentCodeIn END),
				-- if Level >3, set to Level 7
				(CASE WHEN (v.wAgentLevel - isnull(glv.wAgentLevel,2)+2) >3 
						THEN 7 ELSE (v.wAgentLevel - isnull(glv.wAgentLevel,2)+2) END) as wRequestLevel, 				
				0, --isnull(g.wIsShare,0), 
                isnull(g.wShareLevel,0), glv.wShareLevel as wShareLevel_Grp, isnull(v.wShareLevel,0) as wLvlShareLevel,
                v.wGroupHasCapital
			From TmpAgentLevel v 
			Left join TmpAgentLevel_GetLevel_Share g on g.wAgentCodeIn=v.wAgentCodeIn
				-- user to find 2nd Share's Agent at mAgentLevel (eg.1000031530), use for @pBaseOnShareLevel='Y'
			Left join TmpAgentLevel_GetLevel_Share glv on glv.wAgentCodeIn=v.wAgentCodeIn And glv.wShareLevel=v.wShareLevel	
			Left Join @sAgentCodeInLst ag on ag.wAgentCodeIn = v.wLvlAgentCodeIn 
			Where (@pShowBaseLevel ='N' Or (@pShowBaseLevel ='Y' And v.wAgentCodeIn=v.wLvlAgentCodeIn))
            AND
            	(@pFilterAgentCodeIn = '' OR v.wAgentCodeIn = @pFilterAgentCodeIn)
            AND
            	(
                	@pFilterLvlAgentCodeIn = '' OR 
                    v.wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM @sAgentCodeInLst)
                )
                
    -- 2014-08-23 Mr. Ma suggest, update wIsShare At the Last
    ;WITH TmpShareList as (
		-- Find the Max Setting Date and wCapitalAmt >0
		Select distinct e.wAgentCodeIn From eCreditTran e 
			inner join
				(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
					Where convert(date, wCurDateTime) <= @sShareEndDate
				 Group by wAgentCodeIn) as c
				 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
			Where (e.wCapitalAmt > 0 OR e.wForeignCapitalAmt > 0)
				AND Convert(date,e.wCurDateTime) <= @sShareEndDate
	)
    
    UPDATE
    	rtn
    SET
    	wIsShare = 1
    FROM
    	@sLevelList rtn
    INNER JOIN
    	TmpShareList s ON rtn.wAgentCodeIn = s.wAgentCodeIn
	---
	--Delete From @sLevelList Where wLevel=7 And wAgentCodeIn!=wLvlAgentCodeIn   --- don't remember why to add this statement
	IF (@pRequestLevel !=0) BEGIN -- 0 means return all
		Delete From @sLevelList Where wLevel != @pRequestLevel
	END
	IF (@pShowBaseLevel='N' And @pBaseOnShareLevel = 'Y') BEGIN
		Delete From @sLevelList Where wLevel>0 And wShareLevel_Grp is null And wLvlShareLevel>0
	END
	--------------------------------------------------------------------------------------
	RETURN
END


GO
