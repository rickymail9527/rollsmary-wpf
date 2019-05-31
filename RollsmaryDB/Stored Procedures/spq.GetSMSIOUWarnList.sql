SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIOUWarnList]
(
	/*
	[spq].[GetIOUWarnList]去掉了Gen sms部分，修改為SmsInfo Gen

	exec [dbo].[GetSMSIOUWarnList] '', 'O','Y','Y', '01/06/2014', '3', '', null, '', 'Y', 1000000001
	exec GetSMSIOUWarnList '1000031423', 'O','N','N', '09/19/2014', '0', '', 0, '', 'Y', 1000000000
	-- AgentLevel =0
		-- (5天後/當天)到期簽賬
		exec GetSMSIOUWarnList '', 'O','N','N', '02/01/2013', '0', '', -5, '', 'N', 1000000000
		exec GetSMSIOUWarnList '', 'O','N','N', '02/01/2013', '0', '', 0, '', 'N', 1000000000
		exec GetSMSIOUWarnList '', 'O','N','N', '04/13/2014', '0', 'ZU', 0, '', 'N', 1000000000
		-- 過期簽賬
		exec GetSMSIOUWarnList '', 'O','N','Y', '03/13/2013', '0', '', null, '', 'N', 1000000000		
	-- AgentLevel >0 
		-- 股東(當天)到期簽賬
		exec GetSMSIOUWarnList '', 'O','Y','N', '03/13/2013', '3', '', 0, '', 'N', 1000000000
		-- 股東過期簽賬
		exec GetSMSIOUWarnList '', 'O','Y','Y', '02/01/2013', '3', '', null, '', 'N', 1000000000
	*/
	@pAgentCodeIn	    as			varchar(14) = null,	
	@pTranType			AS			VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線
	@pShowOverDue	    AS			varchar(1),		 -- Y = 只顯示過期M / N= 只顯示未過期M	
	@pDate				AS			DATETIME = NULL,
	@pShowLevel			as varchar(2),					 -- 層 : 0 = 全部, 3 = 股東  (vwLevelSet)
	@pShowLineGrp		AS  nvarchar(10),				 -- 只顯示 one line Group (A-Z)	
	@pOverDueDays		AS int,							 -- (-5) 5 日後到期
	@pLineGrp NVARCHAR(10),
	--@pGenSMS varchar(1) = 'N',
	@pUpdBy bigint
)
AS
BEGIN
	SET NOCOUNT ON;

	 
    Declare @sIOUWarnList Table
    (		
		wReportType nvarchar(20),
		wRecType nvarchar(5),
		-- Share Info
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20) default '',
		wAgentName nvarchar(30) default '',
		wAgentTelSMS nvarchar(200) default '',
		wTotIOUAmt NUMERIC(18,4) default 0,
		wTotOutstandAmt NUMERIC(18,4) default 0,
		wTotOverDueAmt NUMERIC(18,4) default 0,
		wCutOffDate datetime,
		wDueDate datetime,
		wMaxOverdueDay int default 0,
		wFreezeAmt NUMERIC(18,4) default 0,
		wMasterCasinoCreditAmt NUMERIC(18,4) default 0,
		wMthInterestAmt NUMERIC(18,4) default 0,
		wBadDebtAmt NUMERIC(18,4) default 0,		
		wCurDatePenalty NUMERIC(18,4) default 0,
		wCurMthPenalty NUMERIC(18,4) default 0,
		wTotPenalty NUMERIC(18,4) default 0,		
		-- DownLine Info
		wDnAgentCodeIn varchar(18),
		wDnAgentCode nvarchar(20) default '',
		wDnAgentName nvarchar(30) default '',
		wDnAgentCodeInOrg varchar(18),				
		wDnIOUAmt NUMERIC(18,4) default 0,
		wDnOutstandAmt NUMERIC(18,4) default 0,	
		wDnOverDueAmt NUMERIC(18,4),	
		wDnPenalty NUMERIC(18,4) default 0,
		wDnMaxOverdueDay int default 0,
		-- IOU Info
		wCompNo int,
		wCompName nvarchar(30) default '',
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30) default '',
		wIOURid bigint,
		wRefNo nvarchar(15) default '',
		wIOUAmt NUMERIC(18,4) default 0,
		wOutstandAmt NUMERIC(18,4) default 0,
		wOverDueAmt NUMERIC(18,4),
		wOverdueDay NUMERIC(18,4) default 0,
		wPenalty NUMERIC(18,4) default 0,
		-- Sorting
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wDnSort1 nvarchar(20),
		wDnSort2 nvarchar(20),
		wDnSort3 nvarchar(20),
		wLineGrp NVARCHAR (10)   NULL				
    );
    Select * from @sIOUWarnList;
 
    ---------------------------------------------------------------------

--	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
--	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--    Create table #sAfterRtnList
--    (
--		wTranType varchar(5),
--		wRefNo varchar(15),		
--        wAgentCodeIn varchar(14),
--        wAfterSettleAmt NUMERIC(18,4) default 0
--    );	
--	Create table #sTmpLevelList (		
--		wAgentCodeIn varchar(14),
--		wLvlAgentCodeIn varchar(14),
--		wAgentLevel int,
--		wLvlAgentLevel int,
--		wLevelDiff int,
--		wAgentCodeInGrp varchar(14)		
--	);	
--	Create table #sTmpLevelList2 (		
--		wAgentCodeIn varchar(14),
--		wLvlAgentCodeIn varchar(14),
--		wLevel int,
--		wShareLevel int,
--		wIsShareGrp varchar(1)		
--	);
--	CREATE CLUSTERED INDEX IDX_TLV1 ON #sTmpLevelList2 (wAgentCodeIn, wLvlAgentCodeIn)
--	Create table #sIOUWarnList
--    (		
--		wReportType nvarchar(20),
--		wRecType varchar(5),
--		-- Share Info
--		wAgentCodeIn varchar(14),
--		wAgentCode nvarchar(20) default '',
--		wAgentName nvarchar(30) default '',
--		wAgentTelSMS nvarchar(200) default '',
--		wTotIOUAmt NUMERIC(18,4),
--		wTotOutstandAmt NUMERIC(18,4),
--		wTotOverDueAmt NUMERIC(18,4),
--		wCutOffDate datetime,
--		wDueDate datetime,
--		wMaxOverdueDay int,
--		wFreezeAmt NUMERIC(18,4),
--		wMasterCasinoCreditAmt NUMERIC(18,4),
--		wMthInterestAmt NUMERIC(18,4),
--		wBadDebtAmt NUMERIC(18,4),	
--		wCurDatePenalty NUMERIC(18,4),
--		wCurMthPenalty NUMERIC(18,4),
--		wTotPenalty NUMERIC(18,4),		
--		-- DownLine Info
--		wDnAgentCodeIn varchar(14),
--		wDnAgentCode nvarchar(20) default '',
--		wDnAgentName nvarchar(30) default '',
--		wDnAgentCodeInOrg varchar(14),				
--		wDnIOUAmt NUMERIC(18,4),
--		wDnOutstandAmt NUMERIC(18,4),	
--		wDnOverDueAmt NUMERIC(18,4),
--		wDnPenalty NUMERIC(18,4),
--		wDnMaxOverdueDay int,
--		-- IOU Info
--		wCompNo int,
--		wCompName nvarchar(30) default '',
--		wCageCodeIn varchar(14),
--		wCageCName nvarchar(30) default '',
--		wIOURid bigint,
--		wRefNo varchar(15) default '',
--		wIOUAmt NUMERIC(18,4),
--		wOutstandAmt NUMERIC(18,4),
--		wOverDueAmt NUMERIC(18,4),
--		wOverdueDay NUMERIC(18,4),
--		wPenalty NUMERIC(18,4),
--		-- Sorting
--		wSort1 nvarchar(20),
--		wSort2 nvarchar(20),
--		wSort3 nvarchar(20),
--		wDnSort1 nvarchar(20),
--		wDnSort2 nvarchar(20),
--		wDnSort3 nvarchar(20)				
--    );
--    Create table #sIOUPenalty
--    (		
--		-- Share Info
--		wAgentCodeIn varchar(14),
--		-- DownLine Info
--		wDnAgentCodeIn varchar(14),
--		wDnAgentCodeInOrg varchar(14),	
--		wIOURid bigint,
--		wRefNo varchar(15) default '',
--		wDnTotPenalty NUMERIC(18,4) default 0,
--		wDnMthPenalty NUMERIC(18,4) default 0
--    );
--	CREATE CLUSTERED INDEX IDX_IP1 ON #sIOUPenalty (wIOURid)
--    Create table #sIOUPenalty_CurDate
--    (		
--		-- Share Info
--		wAgentCodeIn varchar(14),
--		-- DownLine Info
--		--wDnAgentCodeIn varchar(18),
--		--wDnAgentCodeInOrg varchar(18),	
--		--wIOURid bigint,
--		wDnDayPenalty NUMERIC(18,4) default 0
--    );
--    DECLARE @sLineGrpLst TABLE
--    (
--        wLineGrp nvarchar(10)
--    );
--	Create table #sIOUWarnSMS
--    (			
--		wAgentCodeIn varchar(14),
--		wAgentCode nvarchar(20) default '',
--		wMessage nvarchar(4000),
--		wNeedNotSend varchar(1)  -- Need not Send
--    );

--    Declare @sAgentCount int, @sEndDateTime as datetime, @sInclude smallint
--    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6), @sCutOffDateStr varchar(10)
--    Declare @sYearMth_CutOff varchar(6), @sYear_CutOff varchar(4), @sMonth_CutOff varchar(2)
--    Declare @sDefaultMainCompNo int, @sBase int, @sReportType nvarchar(20), @sDefaultMainCageCodeIn varchar(14)
--	Declare @sCurDateTime datetime, @sMType varchar(10)
--	SET @sCurDateTime = getdate();
--	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
--	SET @sCutOffDate = @pDate;
--	SET @sCutOffDateStr = convert(varchar(10), @sCutOffDate,112);
--	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
--	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
--	SET @sBase = 10000;
--	SET @sMType = 'IOU';
--	-- Report Type (到期M/過期M/只有利息 + 單一/包括下線/直接授信(包括下線) + 所有/過期日數)
--	SET @sReportType = (CASE WHEN @pShowOverDue ='N' THEN 'NORM' ELSE CASE WHEN @pShowOverDue ='I' THEN 'INT' ELSE 'OVER' END END) + 
--						+ '_' + (CASE WHEN @pShowSubLevel ='Y' THEN 'SHARE' ELSE CASE WHEN @pShowSubLevel ='D' THEN 'DIRECT' ELSE 'AGENT' END END) + 
--						+ '_' + (CASE WHEN @pOverDueDays is null THEN 'ALL' ELSE CAST(@pOverDueDays as varchar(10)) END)
--	-------------------------------------------------------------------------------	
--	IF (@pLineGrp = '')
--	BEGIN
--		SET @sInclude = 0;
--		INSERT INTO @sLineGrpLst
--			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
--	END
--	ELSE
--	BEGIN
--		SET @sInclude = 1;
--		INSERT INTO @sLineGrpLst SELECT @pLineGrp
--	END
-- --select * from @sLineGrpLst	
--/********************/
--	-------------------------------------------------------------------------------
--    -- Get AgentLevel List
--	Select @sYearMth=wYear+wMonth From mSettlePeriod 
--		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate 	
--	Select @sYearMth_CutOff=wYear+wMonth, @sYear_CutOff=wYear, @sMonth_CutOff=wMonth From mSettlePeriod 
--		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn And @sCutOffDate between wStartDate And wEndDate 			
--	----
--	if @pShowLevel = 0 begin
--		if (@pAgentCodeIn = '') begin
--			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
--				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn From mAgentLevel vs
--				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
--						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
--						@pShowSubLevel In ('Y'))
--		end
--		else begin
--			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
--				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn From mAgentLevel vs
--				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
--						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
--						(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
--		end
--	end
--	else begin
--		if (@pAgentCodeIn = '') begin
--			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
--				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel
--				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
--				Where wLevel = @pShowLevel And
--						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
--						@pShowSubLevel In ('Y'))
--		end
--		else begin
--			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
--				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel 
--				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
--				Where wLevel = @pShowLevel And
--						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
--						(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
--		end			
--		-- Group all down line agent which is greater than level 4 to level 4 
--		-- (because the Share Level (3) only know Level 4 agent and don't know the agent under level 4)
--		Insert into #sTmpLevelList2
--			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, wAgentLevel, wShareLevel, wIsShareGrp From mAgentLevel vs
--			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))	
--		-- Find Level Diff
--		Update v1 Set wAgentLevel = v3.wLevel, wLvlAgentLevel = v2.wLevel, wLevelDiff = v3.wLevel - v2.wLevel,
--						  wAgentCodeInGrp = (CASE WHEN v3.wLevel = v2.wLevel THEN v1.wAgentCodeIn ELSE v4.wLvlAgentCodeIn END)
--			From #sTmpLevelList v1
--			inner join #sTmpLevelList2 v2 on v2.wAgentCodeIn = v1.wAgentCodeIn And v2.wLvlAgentCodeIn = v1.wLvlAgentCodeIn		-- Share Level (eg. 3)
--			inner join #sTmpLevelList2 v3 on v3.wAgentCodeIn = v3.wLvlAgentCodeIn And v3.wAgentCodeIn = v1.wAgentCodeIn			-- Agent Level (eg. 6) 
--			Left join #sTmpLevelList2 v4 on v4.wAgentCodeIn = v1.wAgentCodeIn and v4.wLevel = (v2.wLevel + 1)					-- Agent Level (Share level +1) (eg. 3+1)
--		--	
-- --Select * from #sTmpLevelList2 Where wAgentCodeIn='1000010942'
-- --Select * from #sTmpLevelList; return;
--	end
--	-------------------------------------------------------------------------------
--	-- Get Return IOU List after the cutoffDate
--    Insert into #sAfterRtnList
--		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From eIOUTran e
--			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
--		Where 
--			Convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) > @pDate
--			And e.wTranType IN ('SR','IR','CIR') 
--			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
--		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
----Select * from #sAfterRtnList order by wRefNo
----select * from #sTmpLevelList Where wAgentCodeIn <> wAgentCodeInGrp
--    ---------------------------------------------------------------------
--    if (@pShowOverDue ='Y') begin
--		-- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
--		;With TmpIOUSettleList as (
--			Select bs.wPenaltyRID, SUM(bs.wAmountHKD) as wTotSetAmt, 
--				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmountHKD ELSE 0 END)),0) as wMthSetAmt
--			From eIOUPenaltySettle bs 
--				inner join eIOUPenalty m on m.RowID = bs.wSettleRID 
--				inner join mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
--				inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn				
--			Where (wYear < @sYear_CutOff Or (wYear = @sYear_CutOff And wMonth <=@sMonth_CutOff))
--				AND m.wMType = @sMType
--			Group by bs.wPenaltyRID
--		)
--		, TmpIOUPenaltyList as (
--			Select ip.RowID as wPenaltyRID, e.wRefNo, 
--				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
--				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
--							(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
--				   ip.wCurPenaltyHKD as wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
--			From mSettlePeriod p
--				inner Join eIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn				
--				inner Join mAgent ag on ag.wAgentCodeIn = ip.wAgentCodeIn
--				inner join mSettlePeriod pg on pg.wCompNo=ip.wCompNo AND pg.wCageCodeIn = ip.wCageCodeIn
--					And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
--				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
--				Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
--				Left Join TmpIOUSettleList s on s.wPenaltyRID = ip.RowID
--				Left Join eIOUTran e on e.RowID = ip.wIOURid
--			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
--				And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
--				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
--				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
--				AND ip.wMType = @sMType
--			Group by ip.RowID, e.wRefNo, ip.wCurPenaltyHKD
--			Having (isnull(ip.wCurPenaltyHKD,0)- isnull(SUM(s.wTotSetAmt),0))<>0
--		)
--		, TmpIOUPenaltyDtl as (
--			Select i.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenaltyHKD) as wTotPenalty,
--				   Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenaltyHKD ELSE 0 END)) as wMthPenalty,
--				   Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle
--			From TmpIOUPenaltyList i
--				Left join eIOUPenaltyDtl sd on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
--				Left Join TmpIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
--			Where sd.wStatus = 'A'
--			Group by i.wPenaltyRID, sd.wIOURid
--		)
--		--Select * from TmpIOUSettleList Where wPenaltyRID In (select wpenaltyrid from TmpIOUPenaltyList) and wMthSetAmt <>0; return;
--		--Select * from TmpIOUPenaltyDtl Where wMthSettle <>0; return;
--		--Select i.wPenaltyRID, sd.wIOURid, (sd.wCurPenalty) as wTotPenalty,
--		--		   ((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)),(ss.wMthSetAmt) as wMthSet
--		--	From TmpIOUPenaltyList i
--		--		Left join eIOUPenaltyDtl sd on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
--		--		Left Join TmpIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
--		--	Where sd.wStatus = 'A' and ss.wMthSetAmt<>0; return
--		--Select s.RowID, i.wCurPenalty, i.wSettleAmt, i.wCurPenalty-i.wSettleAmt		
--		--	From TmpIOUPenaltyList i
--		--		inner Join eIOUPenalty s on s.RowID = i.wPenaltyRID
--		--		Left Join TmpIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
--		--		inner join #sTmpLevelList v on v.wAgentCodeIn= i.wAgentCodeIn_IOU
--		--	Where (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
--		--	Order by s.RowID
--		Insert into #sIOUPenalty
--			Select 				
--				(CASE WHEN @pShowSubLevel = 'Y' THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END) as wAgentCodeIn,
--				v.wAgentCodeInGrp as wDnAgentCodeIn, v.wAgentCodeIn as wDnAgentCodeInOrg,				
--				s.wIOURid, i.wRefNo, 
--				sum((CASE WHEN (@pShowSubLevel = 'Y' or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
--						ISNULL(i.wCurPenalty,0) - ISNULL(i.wSettleAmt,0) ELSE 0 END))/@sBase as wDnTotPenalty,
--				sum((CASE WHEN (@pShowSubLevel = 'Y' or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
--						ISNULL(sd.wMthPenalty,0)-ISNULL(sd.wMthSettle,0) ELSE 0 END))/@sBase as wDnMthPenalty
--			From TmpIOUPenaltyList i
--				inner Join eIOUPenalty s on s.RowID = i.wPenaltyRID
--				Left Join TmpIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
--				inner join #sTmpLevelList v on v.wAgentCodeIn= i.wAgentCodeIn_IOU
--			Where (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
--				And s.wMType = @sMType
--			Group by 
--				(CASE WHEN @pShowSubLevel = 'Y' THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END),
--				v.wAgentCodeInGrp, v.wAgentCodeIn, s.wIOURid, i.wRefNo	
----Select * from #sIOUPenalty Order by wIOURid, wRefNo; return; 

--		-- Find Daily Penalty if show downline
--		if (@pShowSubLevel = 'Y') begin
--			Declare @sPrvCutOffDate datetime
--			SET @sPrvCutOffDate = DATEADD(d, -1, @sCutOffDate);
--			;With TmpIOUPenaltyDaily as (
--				Select d.wIOURid, isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase as wPrvDayPenalty,
--					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase as wCurDayPenalty,
--					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase -
--					isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase as wDayPenalty
--				From eIOUPenaltyDtl d
--				inner join eIOUPenalty i on i.wIOURid = d.wIOURid
--				Where d.wDate In (@sCutOffDate, @sPrvCutOffDate) And d.wType='D' And d.wStatus ='A'
--					  And i.wDisable_Current != 1 And i.wDisable_Permanent != 1
--					  And i.wMType = @sMType
--				Group by d.wIOURid
--			)
--			Insert into #sIOUPenalty_CurDate			
--				Select v.wLvlAgentCodeIn as wAgentCodeIn, SUM(p.wDayPenalty)
--					   -- ag.wAgentCodeIn as wDnAgentCodeIn, i.wAgentCodeIn as wDnAgentCodeInOrg, p.wIOURid, wDayPenalty
--				From TmpIOUPenaltyDaily p
--					inner join eIOUTran i on i.RowID = p.wIOURid
--					inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn 
--					inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
--					Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
--				Where p.wDayPenalty > 0
--					  And (i.wTranType In ('IO','CIO') or  
--						  (i.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
--				Group by v.wLvlAgentCodeIn 	
----Select * from #sIOUPenalty_CurDate					  
--		end
--	end
--    ---------------------------------------------------------------------
--    if @pShowLevel = 0 begin	-- Show Agent		
--		-- (DD) Detail of iou
--		;With TmpTotPenalty as (
--			Select wIOURid, SUM(wDnMthPenalty) as wTotMthPenalty From #sIOUPenalty
--			Group by wIOURid
--		)
--		Insert into #sIOUWarnList
--			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
--			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
--			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty)
--		Select 
--			@sReportType, 'DD', 
--			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
--			(CASE WHEN @pShowOverDue ='Y' THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
--			DATEADD(DAY, wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
--			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
--			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName as wCageCName, iou.RowId as wIOURid, iou.wRefNo, 
--			(iou.wAmountHKD / @sBase) as wIOUAmt,
--			((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
--			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
--					((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
--			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0)
--		From
--			eIOUTran iou		
--			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
--			inner join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
--			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
--			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
--			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
--			left join mUsr usr on iou.wUpdBy = usr.RowID 
--			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
--			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
--			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
--			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
--			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
--		Where 
--			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
--			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
--			And (iou.wTranType In ('IO','CIO') or  
--				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
--			AND iou.wTranType IN ('SO','IO','CIO')
--			AND (@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
--			AND Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @pDate
--			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
--			--AND	((@pShowOverDue = 'Y' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0) Or
--			--	(@pShowOverDue = 'N' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) <= 0))
--			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)	

--		-----------------------------------------------------------------------------------------------------					
--		-- (H) Detail of agent (group all iou)
--		-- Need to Update Monthly and Total Penalty
--		;With TmpTotPenalty as (
--			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
--			Group by wAgentCodeIn
--		)
--		Insert into #sIOUWarnList
--			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
--			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wTotPenalty)
--		Select 
--			@sReportType, 'H', 
--			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
--			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,
--			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt),
--			(CASE WHEN @pShowOverDue ='Y' THEN null ELSE MAX(i.wOverDueDay) END) as wMaxOverdueDay, 
--			null as wCurMthPenalty,
--			--(CASE WHEN @pShowOverDue ='N' THEN null ELSE SUM(i.wPenalty) END) as wCurMthPenalty, 
--			(CASE WHEN @pShowOverDue ='N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty 
--		From #sIOUWarnList i
--			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn			
--		Where i.wRecType = 'DD'
--			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
--		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3
--	end		--- Show Share
--    else begin
--		-- (DD) Detail of iou
--		;With TmpTotPenalty as (
--			Select wIOURid, SUM(wDnMthPenalty) as wTotMthPenalty From #sIOUPenalty
--			Group by wIOURid
--		)
--		Insert into #sIOUWarnList
--			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
--			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
--			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty)
--		Select 
--			@sReportType, 'DD', 
--			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) as wAgentCodeIn,
--			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode,
--			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wCName ELSE ag.wCName END) as wAgentName,
--			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wTelSMS ELSE ag.wTelSMS END) as wAgentTelSMS,
--			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wSort1 ELSE ag.wSort1 END) as wSort1,
--			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wSort2 ELSE ag.wSort2 END) as wSort2,
--			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wSort3 ELSE ag.wSort3 END) as wSort3,
--			(CASE WHEN @pShowOverDue ='Y' THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
--			DATEADD(DAY, wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
--			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
--			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName as wCageCName, iou.RowId as wIOURid, iou.wRefNo, 
--			(iou.wAmountHKD / @sBase) as wIOUAmt,
--			((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
--			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
--					((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,	
--			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0) as wPenlty
--		FROM
--			eIOUTran iou		
--			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
--			inner join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
--			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
--			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
--			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
--			left join mUsr usr on iou.wUpdBy = usr.RowID 
--			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
--			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
--			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
--			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
--			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
--		WHERE 
--			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
--			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
--			And (iou.wTranType In ('IO','CIO') or  
--				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
--			AND iou.wTranType IN ('SO','IO','CIO')
--			AND (@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
--			AND Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @pDate
--			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
--			--AND	((@pShowOverDue = 'Y' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0) Or
--			--	(@pShowOverDue = 'N' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) <= 0))
--			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
----Select * from #sTmpLevelList Where wAgentCodeIn='9000028847';	

--		----------------------------------------------------------------------------------------------
--		-- (D) Detail of downline agent (group all iou)
--		;With TmpTotPenalty as (
--			Select wDnAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
--			Group by wDnAgentCodeIn
--		)
--		Insert into #sIOUWarnList
--			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, wMaxOverdueDay,
--			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3,
--			 wDnIOUAmt, wDnOutstandAmt, wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty)
--		Select 
--			@sReportType, 'D', 
--			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
--			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate, MAX(i.wOverdueDay),
--			i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3,
--			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt), 
--			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverDueDay) END) as wDnMaxOverdueDay,
--			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wDnPenalty
--		From #sIOUWarnList i
--			Left Join TmpTotPenalty p on p.wDnAgentCodeIn=i.wDnAgentCodeIn
--		Where i.wRecType = 'DD'
--			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
--		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3,
--				 i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3

--		-----------------------------------------------------------------------------------------------
--		-- (H) Detail of Share (group all downline agent)
--		-- Need to Update Daily, Monthly and Total Penalty
--		;With TmpTotPenalty as (
--			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
--			Group by wAgentCodeIn
--		)
--		, TmpCreditList as (
--			Select c.wAgentCodeIn, isnull(c.wMasterCasinoCreditAmt,0)/@sBase as wMasterCasinoCreditAmt
--				From eCreditTran c
--				Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate)					
--		)
--		, TmpMthInterestList as (
--			SELECT ct.wAgentCodeIn,	SUM(isnull(wAmount,0) * (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END))/@sBase as wMthInterestAmt
--				FROM eCapitalTran ct 
--				WHERE (wDate<=@sCutOffDate) And wType ='M'
--				Group by wAgentCodeIn
--		)
--		Insert into #sIOUWarnList
--			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
--			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wCurDatePenalty, wTotPenalty, wMasterCasinoCreditAmt, wMthInterestAmt)
--		Select 
--			@sReportType, 'H', 
--			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(wCutOffDate), 
--			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,			
--			SUM(wDnIOUAmt), SUM(wDnOutstandAmt), SUM(wDnOverDueAmt),  
--			MAX(wMaxOverdueDay) as wMaxOverdueDay, 
--			--(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(wDnMaxOverDueDay) END) as wMaxOverdueDay, 
--			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE sum(wDnPenalty) END) as wCurMthPenalty, 
--			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(pc.wDnDayPenalty),0) END) as wCurDatePenalty, 
--			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty, 
--			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(cr.wMasterCasinoCreditAmt),0) END) as wMasterCasinoCreditAmt, 
--			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(mi.wMthInterestAmt),0) END) as wMthInterestAmt
--		From #sIOUWarnList i
--			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn
--			Left Join TmpCreditList cr on cr.wAgentCodeIn=i.wAgentCodeIn
--			Left Join TmpMthInterestList mi on mi.wAgentCodeIn=i.wAgentCodeIn
--			Left Join #sIOUPenalty_CurDate pc on pc.wAgentCodeIn=i.wAgentCodeIn			
--		Where i.wRecType = 'D'
--		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3
--	End
----Select * from #sIOUWarnList where wRecType = 'D';

--	-------------------------------------------------------------------------------------------------------------
--	-- Generate SMS Message
--      -- Remove 
--	-------------------------------------------------------------------------------------------------------------

--	--if @pGenSMS = 'Y' begin
--	--	Select top 1 s.* from #sIOUWarnList s
--	--		Where wRecType In ('H')
--	--		Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
--	--end
--	--else begin
--	if (@pShowOverDue ='Y' And @pShowSubLevel ='N') begin
--		Select s.*, m.wLineGrp
--			from #sIOUWarnList s inner join
--				 mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
--			Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0) or (s.wRecType = 'DD' And s.wOverDueAmt <>0))
--			Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
--	end
--	else begin
--		if (@pShowOverDue ='Y') begin
--			Select s.*, m.wLineGrp
--				from #sIOUWarnList s inner join
--					 mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
--				Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0) or (s.wRecType = 'D' And s.wDnOverDueAmt <>0))
--				--Where wDnAgentCodeIn In ('9000028847', '1000011872')
--				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo 
--		end
--		else if (@pShowOverDue ='N') begin
--			Select s.*, m.wLineGrp
--				from #sIOUWarnList s inner join
--					 mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
--				Where wRecType In ('H','D')			
--				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo 
--		end
--	end
--	--end
--	--------------------------------------------------------------------------------------------------------------------------
--	-- Add Log when update
--	declare @sCageCodeIn varchar(14),
--			@sAgentCodeIn VARCHAR(14),
--			@sContentNew NVARCHAR(1000),
--			@sUpdDt DATETIME2(7),
--			@sLogRtnCode NVARCHAR(1000),
--			@sLogErrMsg NVARCHAR(1000)
--	SET @sAgentCodeIn = isnull(@pAgentCodeIn,'')
--	SET @sContentNew = 'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn) + ','  + 
--							  'pTranType:' + fns.ToString(@pTranType)  + ',' +
--							  'pShowSubLevel:' + fns.ToString(@pShowSubLevel)  + ',' +
--							  'pShowOverDue:' + fns.ToString(@pShowOverDue)  + ',' +
--							  'pDate:' + fns.ToString(@pDate) + ',' +
--							  'pShowLevel:' + fns.ToString(@pShowLevel)  + ',' +
--							  'pShowLineGrp:' + fns.ToString(@pShowLineGrp)  + ',' +
--							  'pOverDueDays:' + fns.ToString(@pOverDueDays) + ',' + 
--							  'pLineGrp:' + fns.ToString(@pLineGrp) + ',' + 
--							  'pGenSMS:' + fns.ToString('@pGenSMS') + ',' + 
--							  'pUpdBy:' + fns.ToString(@pUpdBy)
--	SET @sUpdDt = GETDATE()
--	--
--	exec spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, 'spqGetIOUWarnList', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
--								   @sLogRtnCode output, @sLogErrMsg output
--	--
--	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
--		DROP TABLE #sAfterRtnList
--	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
--		DROP TABLE #sTmpLevelList
--	IF OBJECT_ID('tempdb..#sTmpLevelList2') IS NOT NULL
--		DROP TABLE #sTmpLevelList2
--	IF OBJECT_ID('tempdb..#sIOUWarnList') IS NOT NULL
--		DROP TABLE #sIOUWarnList
--	IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
--		DROP TABLE #sIOUPenalty
--	IF OBJECT_ID('tempdb..#sIOUPenalty_CurDate') IS NOT NULL
--		DROP TABLE #sIOUPenalty_CurDate
--	IF OBJECT_ID('tempdb..#sIOUWarnSMS') IS NOT NULL
--		DROP TABLE #sIOUWarnSMS
END

GO
