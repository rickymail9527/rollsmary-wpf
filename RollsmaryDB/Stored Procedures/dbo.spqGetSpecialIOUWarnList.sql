SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/* 借貸到期/過期表 */
CREATE PROCEDURE [dbo].[spqGetSpecialIOUWarnList]
(
	/*
	exec spqGetSpecialIOUWarnList '', 'O','N','N', '2015-01-01', '3', '', null, '', 'Y', 1000000000, 'F'
	exec spqGetSpecialIOUWarnList '1000010180', 'O','N','N', '2015-01-01', '3', '', null, '', 'Y', 1000000000, 'Y'
	--------------------------------------------------------------------------------
	-- AgentLevel =0
		-- (5天後/當天)到期簽賬		 
		exec spqGetSpecialIOUWarnList '1000010180', 'O','N','N', '2015-01-01', '0', '', null, '', 'N', 1000000000, 'F'
		-- 過期簽賬
		exec spqGetSpecialIOUWarnList '', 'O','N','Y', '2013-07-24', '0', '', null, '', 'N', 1000000000, 'F'
		exec spqGetSpecialIOUWarnList '', 'O','N','Y', '2014-07-24', '0', 'ZU', null, '', 'N', 1000000000, 'F'
	-- AgentLevel >0 
		-- 股東(當天)到期簽賬
		exec spqGetSpecialIOUWarnList '', 'O','Y','N', '2013-07-23', '3', '', 0, '', 'N', 1000000000, 'F'
		-- 股東過期簽賬
		exec spqGetSpecialIOUWarnList '', 'O','Y','Y', '2014-01-28', '3', '', null, '', 'N', 1000000000, 'Y'
	-- 暫存
		exec [dbo].[spqGetSpecialIOUWarnList] '1000010180', 'O','N','N', '06/28/2014', 0, '', null, '', 'N', 1000000001,'F'
	*/
	@pAgentCodeIn 		AS 			varchar(14) = null,	
	@pTranType 			AS 			varchar(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線
	@pShowOverDue	    AS			varchar(1),		 -- Y = 只顯示過期M / N= 只顯示未過期M	
	@pDate				AS			DATETIME = NULL,
	@pShowLevel			AS			varchar(2),		 -- 層 : 0 = 全部, 3 = 股東  (vwLevelSet)
	@pShowLineGrp 		AS 			nvarchar(10),		 -- 只顯示 one line Group (A-Z)	
	@pOverDueDays		AS			int,				 -- (-5) 5 日後	到期F
	@pLineGrp 			AS 			nvarchar(10),
	@pGenSMS			as			varchar(1) = 'N',
	@pUpdBy				as			bigint,
	@pMType				AS			VARCHAR(10)		 -- F = 海外, Y = 營運
)
AS
BEGIN
	SET NOCOUNT ON	
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0
    );	
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wAgentLevel int,
		wLvlAgentLevel int,
		wLevelDiff int,
		wAgentCodeInGrp varchar(14)		
	);	
	Create table #sTmpLevelList2 (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int,
		wShareLevel int,
		wIsShareGrp varchar(1)		
	);
	CREATE CLUSTERED INDEX IDX_TLV1 ON #sTmpLevelList2 (wAgentCodeIn, wLvlAgentCodeIn)
	Create table #sIOUWarnList
    (		
		wReportType varchar(20),
		wRecType varchar(5),
		-- Share Info
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20) default '',
		wAgentName nvarchar(30) default '',
		wAgentTelSMS nvarchar(200) default '',
		wTotIOUAmt NUMERIC(18,4),
		wTotOutstandAmt NUMERIC(18,4),
		wTotTSAmt NUMERIC(18,4),
		wTotCWAmt NUMERIC(18,4),
		wTotOverDueAmt NUMERIC(18,4),
		wCutOffDate datetime,
		wDueDate datetime,
		wMaxOverdueDay int,
		wFreezeAmt NUMERIC(18,4),
		wMasterCasinoCreditAmt NUMERIC(18,4),
		wMthInterestAmt NUMERIC(18,4),
		wBadDebtAmt NUMERIC(18,4),	
		wCurDatePenalty NUMERIC(18,4),
		wCurMthPenalty NUMERIC(18,4),
		wTotPenalty NUMERIC(18,4),
		--wTranType varchar(5),
		-- DownLine Info
		wDnAgentCodeIn varchar(14),
		wDnAgentCode nvarchar(20) default '',
		wDnAgentName nvarchar(30) default '',
		wDnAgentCodeInOrg varchar(14),				
		wDnIOUAmt NUMERIC(18,4),
		wDnOutstandAmt NUMERIC(18,4),	
		wDnOverDueAmt NUMERIC(18,4),
		wDnPenalty NUMERIC(18,4),
		wDnMaxOverdueDay int,
		-- IOU Info
		wCompNo int,
		wCompName nvarchar(30) default '',
		wIOURid bigint,
		wRefNo varchar(15) default '',
		wIOUAmt NUMERIC(18,4),
		wOutstandAmt NUMERIC(18,4),
		wTSAmt NUMERIC(18,4),
		wCWAmt NUMERIC(18,4),
		wOverDueAmt NUMERIC(18,4),
		wOverdueDay NUMERIC(18,4),
		wPenalty NUMERIC(18,4),
		-- Sorting
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wDnSort1 nvarchar(20),
		wDnSort2 nvarchar(20),
		wDnSort3 nvarchar(20)				
    );
    Create table #sIOUPenalty
    (		
		-- Share Info
		wAgentCodeIn varchar(14),
		-- DownLine Info
		wDnAgentCodeIn varchar(14),
		wDnAgentCodeInOrg varchar(14),	
		wIOURid bigint,
		wRefNo varchar(15) default '',
		wDnTotPenalty NUMERIC(18,4) default 0,
		wDnMthPenalty NUMERIC(18,4) default 0
    );
	CREATE CLUSTERED INDEX IDX_IP1 ON #sIOUPenalty (wIOURid)
    Create table #sIOUPenalty_CurDate
    (		
		-- Share Info
		wAgentCodeIn varchar(14),
		-- DownLine Info
		--wDnAgentCodeIn varchar(14),
		--wDnAgentCodeInOrg nvarchar(18),	
		--wIOURid bigint,
		wDnDayPenalty NUMERIC(18,4) default 0
    );
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	Create table #sIOUWarnSMS
    (			
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20) default '',
		wMessage nvarchar(4000),
		wNeedNotSend varchar(1)  -- Need not Send
    );
	Create table #sIOUSettleList (
		wPenaltyRID BIGINT, 
		wTotSetAmt NUMERIC(18,4), 
		wMthSetAmt NUMERIC(18,4)
	)
	Create table #sIOUPenaltyList (
		wPenaltyRID BIGINT, 
		wRefNo VARCHAR(15),
		wAgentCodeIn_IOU VARCHAR(14),
		wAgentCodeIn_ROLL VARCHAR(14),
		wCurPenalty NUMERIC(18,4), 
		wSettleAmt NUMERIC(18,4)
	)
	Create table #sIOUPenaltyDtl (
		wPenaltyRID BIGINT, 
		wIOURid BIGINT, 
		wTotPenalty NUMERIC(18,4), 
		wMthPenalty NUMERIC(18,4),
		wMthSettle NUMERIC(18,4)
	)
/*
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
		wDnAgentCodeIn varchar(14),
		wDnAgentCode nvarchar(20) default '',
		wDnAgentName nvarchar(30) default '',
		wDnAgentCodeInOrg nvarchar(18),				
		wDnIOUAmt NUMERIC(18,4) default 0,
		wDnOutstandAmt NUMERIC(18,4) default 0,	
		wDnOverDueAmt NUMERIC(18,4),	
		wDnPenalty NUMERIC(18,4) default 0,
		wDnMaxOverdueDay int default 0,
		-- IOU Info
		wCompNo int,
		wCompName nvarchar(30) default '',
		wIOURid bigint,
		wRefNo varchar(15) default '',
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
		wDnSort3 nvarchar(20)				
    );
    Select * from @sIOUWarnList;
*/
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime, @sInclude smallint
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6), @sCutOffDateStr varchar(10)
    Declare @sYearMth_CutOff varchar(6), @sYear_CutOff varchar(4), @sMonth_CutOff varchar(2)
    Declare @sDefaultMainCompNo int, @sBase int, @sReportType varchar(20)
	Declare @sCurDateTime datetime
	SET @sCurDateTime = getdate();
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sCutOffDateStr = convert(varchar(10), @sCutOffDate,112);
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	SET @sBase = 10000;
	-- Report Type (到期M/過期M + 單一/包括下線 + 所有/過期日數)
	SET @sReportType = (CASE WHEN @pShowOverDue ='N' THEN 'NORM' ELSE 'OVER' END) + 
						+ '_' + (CASE WHEN @pShowSubLevel ='Y' THEN 'SHARE' ELSE 'AGENT' END) + 
						+ '_' + (CASE WHEN @pOverDueDays is null THEN 'ALL' ELSE CAST(@pOverDueDays as varchar(10)) END)
	-------------------------------------------------------------------------------	
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
 --select * from @sLineGrpLst	
/********************/
	-------------------------------------------------------------------------------
    -- Get AgentLevel List
	
	-- Remarked by Lego
	--Select @sYearMth=wYear+wMonth From mSettlePeriod 
	--	Where wCompNo = @sDefaltMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate 	
	
	Select Top 1 @sYearMth=wYear+wMonth From mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo order by wYear+wMonth desc

	Select @sYearMth_CutOff=wYear+wMonth, @sYear_CutOff=wYear, @sMonth_CutOff=wMonth From mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo And @sCutOffDate between wStartDate And wEndDate 			
	----
	if @pShowLevel = 0 begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn From mAgentLevel vs
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		end
		else begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn From mAgentLevel vs
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		end
	end
	else begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel
				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
				Where wLevel = @pShowLevel And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		end
		else begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel 
				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
				Where wLevel = @pShowLevel And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		end
		-- Group all down line agent which is greater than level 4 to level 4 
		-- (because the Share Level (3) only know Level 4 agent and don't know the agent under level 4)
		Insert into #sTmpLevelList2
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, wAgentLevel, wShareLevel, wIsShareGrp From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))	
		-- Find Level Diff
		Update v1 Set wAgentLevel = v3.wLevel, wLvlAgentLevel = v2.wLevel, wLevelDiff = v3.wLevel - v2.wLevel,
						  wAgentCodeInGrp = (CASE WHEN v3.wLevel = v2.wLevel THEN v1.wAgentCodeIn ELSE v4.wLvlAgentCodeIn END)
			From #sTmpLevelList v1
			inner join #sTmpLevelList2 v2 on v2.wAgentCodeIn = v1.wAgentCodeIn And v2.wLvlAgentCodeIn = v1.wLvlAgentCodeIn		-- Share Level (eg. 3)
			inner join #sTmpLevelList2 v3 on v3.wAgentCodeIn = v3.wLvlAgentCodeIn And v3.wAgentCodeIn = v1.wAgentCodeIn			-- Agent Level (eg. 6) 
			Left join #sTmpLevelList2 v4 on v4.wAgentCodeIn = v1.wAgentCodeIn and v4.wLevel = (v2.wLevel + 1)					-- Agent Level (Share level +1) (eg. 3+1)
		--	
--Select * from #sTmpLevelList2 Where wAgentCodeIn='1000034042';
	end
--Select '#sTmpLevelList', * from #sTmpLevelList;
	-------------------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From eSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--Convert(date, e.wCurDateTime) > @pDate
			Convert(date, e.wCheckOutDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (e.wType = @pMType)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
--Select * from #sAfterRtnList order by wRefNo
--select * from #sTmpLevelList Where wAgentCodeIn <> wAgentCodeInGrp
    ---------------------------------------------------------------------
    if (@pShowOverDue ='Y') begin
		-- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
		INSERT INTO #sIOUSettleList
			Select bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt, 
				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmount ELSE 0 END)),0) as wMthSetAmt
			From eIOUPenaltySettle bs WITH (NOLOCK)
				inner join eIOUPenalty m WITH (NOLOCK) on m.RowID = bs.wSettleRID 
				inner join mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join mAgent ag WITH (NOLOCK) on m.wAgentCodeIn = ag.wAgentCodeIn
			Where (wYear < @sYear_CutOff Or (wYear = @sYear_CutOff And wMonth <=@sMonth_CutOff))
				AND m.wMType = @pMType
			Group by bs.wPenaltyRID
			INSERT INTO #sIOUPenaltyList
			Select ip.RowID as wPenaltyRID, e.wRefNo, 
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
							(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
				   ip.wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
			From mSettlePeriod p WITH (NOLOCK)
				inner Join eIOUPenalty ip WITH (NOLOCK) on ip.wPeriodCodeIn = p.wPeriodCodeIn				
				inner Join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join mSettlePeriod pg WITH (NOLOCK) on pg.wCompNo=ip.wCompNo And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				--Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
				LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
				Left Join #sIOUSettleList s on s.wPenaltyRID = ip.RowID
				Left Join eSpecialIOUTran e WITH (NOLOCK) on e.RowID = ip.wIOURid
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ip.wMType = @pMType
				AND e.wType = @pMType
			Group by ip.RowID, e.wRefNo, ip.wCurPenalty
			Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0
			INSERT INTO #sIOUPenaltyDtl
			Select i.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenalty) as wTotPenalty,
				   Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)) as wMthPenalty,
				   Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle
			From #sIOUPenaltyList i
				Left join eIOUPenaltyDtl sd WITH (NOLOCK) on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
				Left Join #sIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
			Where sd.wStatus = 'A'
			Group by i.wPenaltyRID, sd.wIOURid
		Insert into #sIOUPenalty
			Select 				
				(CASE WHEN @pShowSubLevel = 'Y' THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END) as wAgentCodeIn,
				v.wAgentCodeInGrp as wDnAgentCodeIn, v.wAgentCodeIn as wDnAgentCodeInOrg,				
				s.wIOURid, i.wRefNo, 
				sum((CASE WHEN (@pShowSubLevel = 'Y' or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(i.wCurPenalty,0) - ISNULL(i.wSettleAmt,0) ELSE 0 END))/@sBase as wDnTotPenalty,
				sum((CASE WHEN (@pShowSubLevel = 'Y' or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(sd.wMthPenalty,0)-ISNULL(sd.wMthSettle,0) ELSE 0 END))/@sBase as wDnMthPenalty
			From #sIOUPenaltyList i
				inner Join eIOUPenalty s WITH (NOLOCK) on s.RowID = i.wPenaltyRID
				Left Join #sIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
				inner join #sTmpLevelList v on v.wAgentCodeIn= i.wAgentCodeIn_IOU
			Where (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And s.wMType = @pMType
			Group by
				(CASE WHEN @pShowSubLevel = 'Y' THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END),
				v.wAgentCodeInGrp, v.wAgentCodeIn, s.wIOURid, i.wRefNo	
--Select * from #sIOUPenalty Order by wIOURid, wRefNo; return; 

		-- Find Daily Penalty if show downline
		if (@pShowSubLevel = 'Y') begin
			Declare @sPrvCutOffDate datetime
			SET @sPrvCutOffDate = DATEADD(d, -1, @sCutOffDate);
			;With TmpIOUPenaltyDaily as (
				Select d.wIOURid, isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wPrvDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wCurDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase -
					isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wDayPenalty
				From eIOUPenaltyDtl d
				inner join eIOUPenalty i on i.wIOURid = d.wIOURid
				Where d.wDate In (@sCutOffDate, @sPrvCutOffDate) And d.wType='D' And d.wStatus ='A'
					  And i.wDisable_Current != 1 And i.wDisable_Permanent != 1 
					  And i.wMType = @pMType
				Group by d.wIOURid
			)
			Insert into #sIOUPenalty_CurDate			
				Select v.wLvlAgentCodeIn as wAgentCodeIn, SUM(p.wDayPenalty)
					   -- ag.wAgentCodeIn as wDnAgentCodeIn, i.wAgentCodeIn as wDnAgentCodeInOrg, p.wIOURid, wDayPenalty
				From TmpIOUPenaltyDaily p
					inner join eSpecialIOUTran i on i.RowID = p.wIOURid
					inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn 
					inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
					Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Where p.wDayPenalty > 0
					  And (i.wTranType In ('IO','CIO','TSO','CWO') or  
						  (i.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
					  And (i.wType = @pMType)
				Group by v.wLvlAgentCodeIn 	
--Select * from #sIOUPenalty_CurDate					  
		end
	end
    ---------------------------------------------------------------------
    if @pShowLevel = 0 begin	-- Show Agent		
		-- (DD) Detail of iou
		;With TmpTotPenalty as (
			Select wIOURid, SUM(wDnMthPenalty) as wTotMthPenalty From #sIOUPenalty
			Group by wIOURid
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty)
		Select 
			@sReportType, 'DD', 
			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
			(CASE WHEN @pShowOverDue ='Y' THEN @sCutOffDate ELSE Convert(date, iou.wCheckOutDateTime) END) as wCutOffDate, 
			DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName, iou.RowId as wIOURid, iou.wRefNo, 
			(iou.wAmountHKD / @sBase) as wIOUAmt,
			(CASE WHEN iou.wTranType NOT IN ('TSO', 'CWO') THEN ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) AS wOutstandAmt,
			(CASE WHEN iou.wTranType = 'TSO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wTSAmt,
			(CASE WHEN iou.wTranType = 'CWO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wCWAmt,
			(CASE WHEN iou.wTranType IN ('TSO', 'CWO') THEN 0 WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
			((datediff(day, CONVERT(date, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay,
			isnull(p.wTotMthPenalty,0)
		From
			eSpecialIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			LEFT join mLookup lk on iou.wSite = lk.wCode And lk.wType='iousite'
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			--LEFT Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
			LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
		Where 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO','TSO','CWO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','TSO','CWO')
			AND (@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))
			AND Convert(date, iou.wCheckOutDateTime) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			And (iou.wType = @pMType)
			AND (@pMType != 'F' OR (isNull(iou.wSite, '') = '' OR lk.wType = 'IOUSITE'))
		-----------------------------------------------------------------------------------------------------					
		-- (H) Detail of agent (group all iou)
		-- Need to Update Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wAgentCodeIn
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotTSAmt, wTotCWAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wTotPenalty)
		Select 
			@sReportType, 'H', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,
			SUM(i.wIOUAmt), 
			SUM(CASE WHEN wOutstandAmt <> 0 THEN i.wOutstandAmt ELSE 0 END) AS wTotOutstandAmt, 
			SUM(CASE WHEN wTSAmt <> 0 THEN i.wTSAmt ELSE 0 END) AS wTotTSAmt, 
			SUM(CASE WHEN wCWAmt <> 0 THEN i.wCWAmt ELSE 0 END) AS wTotCWAmt, 
			SUM(i.wOverDueAmt),
			(CASE WHEN @pShowOverDue ='Y' THEN null ELSE MAX(i.wOverDueDay) END) as wMaxOverdueDay, 
			null as wCurMthPenalty,
			--(CASE WHEN @pShowOverDue ='N' THEN null ELSE SUM(i.wPenalty) END) as wCurMthPenalty, 
			(CASE WHEN @pShowOverDue ='N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn			
		Where i.wRecType = 'DD'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3
 --select '#sIOUWarnList', * from #sIOUWarnList; return;	
	end		--- Show Share
    else begin
		-- (DD) Detail of iou
		;With TmpTotPenalty as (
			Select wIOURid, SUM(wDnMthPenalty) as wTotMthPenalty From #sIOUPenalty
			Group by wIOURid
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty)
		Select 
			@sReportType, 'DD', 
			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) as wAgentCodeIn,
			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode,
			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wCName ELSE ag.wCName END) as wAgentName,
			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wTelSMS ELSE ag.wTelSMS END) as wAgentTelSMS,
			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wSort1 ELSE ag.wSort1 END) as wSort1,
			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wSort2 ELSE ag.wSort2 END) as wSort2,
			(CASE WHEN @pShowSubLevel = 'Y' THEN ag2.wSort3 ELSE ag.wSort3 END) as wSort3,
			(CASE WHEN @pShowOverDue ='Y' THEN @sCutOffDate ELSE Convert(date, iou.wCheckOutDateTime) END) as wCutOffDate,
			DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName, iou.RowId as wIOURid, iou.wRefNo, 
			(iou.wAmountHKD / @sBase) as wIOUAmt,
			(CASE WHEN iou.wTranType NOT IN ('TSO', 'CWO') THEN ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) AS wOutstandAmt,
			(CASE WHEN iou.wTranType = 'TSO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wTSAmt,
			(CASE WHEN iou.wTranType = 'CWO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wCWAmt,
			--((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN iou.wTranType IN ('TSO', 'CWO') THEN 0 WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,			
			--(CASE WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN   
			--		((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,	
			((datediff(day, CONVERT(date, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay,
			isnull(p.wTotMthPenalty,0) as wPenlty
		FROM
			eSpecialIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
			LEFT join mLookup lk on iou.wSite = lk.wCode And lk.wType='iousite'
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			--LEFT Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
			LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
		WHERE 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO','TSO','CWO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','TSO','CWO')
			AND (@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))
			AND Convert(date, iou.wCheckOutDateTime) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
--Select * from #sTmpLevelList Where wAgentCodeIn='9000028847';	
			AND iou.wType = @pMType
			AND (@pMType != 'F' OR (isNull(iou.wSite, '') = '' OR lk.wType = 'IOUSITE'))

		----------------------------------------------------------------------------------------------
		-- (D) Detail of downline agent (group all iou)
		;With TmpTotPenalty as (
			Select wDnAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wDnAgentCodeIn
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, wMaxOverdueDay,
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3,
			 wDnIOUAmt, wDnOutstandAmt, wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty, wCompName)
		Select 
			@sReportType, 'D', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate, MAX(i.wOverdueDay),
			i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt), 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverDueDay) END) as wDnMaxOverdueDay,
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wDnPenalty,
			i.wCompName
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wDnAgentCodeIn=i.wDnAgentCodeIn
		Where i.wRecType = 'DD'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3,
				 i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wCompName, i.wDnSort1, i.wDnSort2, i.wDnSort3

		-----------------------------------------------------------------------------------------------
		-- (H) Detail of Share (group all downline agent)
		-- Need to Update Daily, Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wAgentCodeIn
		)
		, TmpCreditList as (
			Select c.wAgentCodeIn, isnull(c.wMasterCasinoCreditAmt,0)/@sBase as wMasterCasinoCreditAmt
				From eCreditTran c
				Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate) AND c.wCurrCode = 'HKD'				
		)
		, TmpMthInterestList as (
			SELECT ct.wAgentCodeIn,	SUM(isnull(wAmount,0) * (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END))/@sBase as wMthInterestAmt
				FROM eCapitalTran ct 
				WHERE (wDate<=@sCutOffDate) And wType ='M'
				Group by wAgentCodeIn
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wCurDatePenalty, wTotPenalty, wMasterCasinoCreditAmt, wMthInterestAmt)
		Select 
			@sReportType, 'H', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,			
			SUM(wDnIOUAmt), SUM(i.wDnOutstandAmt), SUM(wDnOverDueAmt),  
			MAX(wMaxOverdueDay) as wMaxOverdueDay, 
			--(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(wDnMaxOverDueDay) END) as wMaxOverdueDay, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE sum(wDnPenalty) END) as wCurMthPenalty, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(pc.wDnDayPenalty),0) END) as wCurDatePenalty, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(cr.wMasterCasinoCreditAmt),0) END) as wMasterCasinoCreditAmt, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(mi.wMthInterestAmt),0) END) as wMthInterestAmt
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn
			Left Join TmpCreditList cr on cr.wAgentCodeIn=i.wAgentCodeIn
			Left Join TmpMthInterestList mi on mi.wAgentCodeIn=i.wAgentCodeIn
			Left Join #sIOUPenalty_CurDate pc on pc.wAgentCodeIn=i.wAgentCodeIn			
		Where i.wRecType = 'D'
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3
	End
--Select * from #sIOUWarnList where wRecType = 'D';
	
	-------------------------------------------------------------------------------------------------------------
	-- Generate SMS Message
	if @pGenSMS = 'Y' begin
		Declare @sTemplate_Hdr nvarchar(1000), @sTemplate_Dtl nvarchar(1000), @sSMS nvarchar(4000), @sSMS_Dtl nvarchar(4000), @sSMS_DtlTmp nvarchar(4000)
		Declare @sPrvDate datetime
		Declare @cReportType varchar(20), @cAgentCode nvarchar(20), @cAgentCodeIn varchar(14), @cIOUDateStr varchar(10), @cOverDueAmt NUMERIC(18,4), @cMaxOverDueDay int, 
				@cDueDateStr varchar(10), @cLineGrp nvarchar(10), @cCutOffDateStr varchar(10) , @cTotPenalty NUMERIC(18,4), @cShareGrp nvarchar(10),
				@cFreezeAmt NUMERIC(18,4), @cMasterCasinoCreditAmt NUMERIC(18,4), @cMthInterestAmt NUMERIC(18,4), @cBadDebtAmt NUMERIC(18,4), @cCurDatePenalty NUMERIC(18,4),
				@cCurMthPenalty NUMERIC(18,4)
		Declare @cDnAgentCode nvarchar(20), @cDnAgentCName nvarchar(30), @cDnIOUDateStr varchar(10), @cDnIOUAmt NUMERIC(18,4), @cDnOutstandAmt NUMERIC(18,4), @cDnOverDueAmt NUMERIC(18,4),
				@cMaxDnOverdueDay int, @cDnPenalty NUMERIC(18,4)
		Declare @cCompName nvarchar(30), @cRefNo varchar(15), @cOutStandAmt NUMERIC(18,4), @cTSAmt NUMERIC(18,4), @cCWAmt NUMERIC(18,4), @cOverDueDay int, @cPenalty NUMERIC(18,4)	
		Declare @sCompanyGrpName nvarchar(30), @sCompanyGrpId varchar(30), @sPenaltyDecPls int
		Declare @sAcctPhoneNo_LineA varchar(50), @sAcctPhoneNo_LineOther varchar(50), @sDeptmentName nvarchar(40)
		Select @sCompanyGrpName = wValue from mSysTable Where wItemCode ='COMPANY_GROUP'
		Select @sCompanyGrpId = wValue from mSysTable Where wItemCode ='COMPANY_GROUP_ID'
		SET @sPenaltyDecPls = 4;
		SET @sAcctPhoneNo_LineA = '';
		SET @sAcctPhoneNo_LineOther = '';
		if (@sCompanyGrpId = 'SUNCITY' And @pLineGrp = '') begin
			-- SET @sCompanyGrpName = @sCompanyGrpName;
			SET @sPenaltyDecPls = 1;
			IF (@pMType = 'Y') BEGIN	-- 營運
				SET @sAcctPhoneNo_LineA = '+85362359564';
				SET @sAcctPhoneNo_LineOther = '+85362359564';
				SET @sCompanyGrpName = '';
				SET @sDeptmentName = N'營運簽賬查詢熱線';
			END
			ELSE BEGIN
				SET @sAcctPhoneNo_LineA = '+85388911282';
				SET @sAcctPhoneNo_LineOther = '+85388911282';
				SET @sDeptmentName = N'中央信貸部';
			END
		end
		---
		SET @sPrvDate = DATEADD(day, -1, @pDate);
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 未到期簽賬 (戶口/股東) *********/
		if (@pShowOverDue = 'N') begin
			-- (?天後/當天)到期簽賬
			if @pShowSubLevel = 'N' begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>閣下' +
									 (CASE  WHEN @pOverDueDays is NULL THEN N'今天到期' WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'<wMType>簽賬提示: ' + char(13) + 
									 N'<wCompName>-<wAgentCode> 簽賬共 <wTotOutstandAmt> 萬' + char(13) + '<wTSDtl><wCWDtl>' +
									 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上10:00至晚上7:30'
			end
			else begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>' + N'您的下線' + 
									 (CASE  WHEN @pOverDueDays is NULL THEN N'今天到期'WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'<wMType>簽賬提示: ' + char(13) + 
								     N'<SMS_DETAIL>' +
									 (CASE WHEN @pOverDueDays is null THEN N'' WHEN @pOverDueDays = 0 THEN N'' ELSE N'於<wDueDate>到期' + char(13) END) +
									 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上10:00至晚上7:30'
				Set @sTemplate_Dtl = N'<wCompName>-<wDnAgentCode> <wDnAgentCName> 簽賬共 <wDnOutstandAmt> 萬,'
			end
			-- Generate
			DECLARE smscursor CURSOR FOR
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOutstandAmt, ABS(s.wTotTSAmt), ABS(s.wTotCWAmt),
					   isnull(s.wMaxOverdueDay,0) * (CASE WHEN s.wMaxOverdueDay <0 THEN -1 ELSE 1 END) as wMaxOverdueDay, 
					   convert(varchar(10), s.wDueDate,112) as wDueDateStr, m.wLineGrp, s.wCompName
				From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
					AND s.wTotOutstandAmt <> 0
				Order by s.wReportType, s.wCompName, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cTSAmt, @cCWAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cCompName
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCompName>', isnull(@cCompName,''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				Set @sSMS = REPLACE(@sSMS, '<wWarnDate>', isnull(substring(@sCutOffDateStr,5,2)+ N'月'+
				  											     substring(@sCutOffDateStr,7,2)+ N'日',''))
				--if (@pOverDueDays != null and @pOverDueDays != 0) begin
				if (@pOverDueDays is not null and @pOverDueDays != 0) begin
					Set @sSMS = REPLACE(@sSMS, '<wOverDueDays>', cast(abs(@pOverDueDays) as varchar))
				end
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				--Select @sSMS; return;
				Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(substring(@cIOUDateStr,5,2)+ N'月'+
																substring(@cIOUDateStr,7,2)+ N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
				IF (@cTSAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', N'暫存共 '+ dbo.FormatNumber(@cTSAmt, default, default) + N' 萬' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', '') END
				IF (@cCWAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'客人未取共 '+ dbo.FormatNumber(@cCWAmt, default, default) + N' 萬' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
				Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
				Set @sSMS = REPLACE(@sSMS, '<wDueDate>', isnull(substring(@cDueDateStr,5,2)+ N'月'+
																substring(@cDueDateStr,7,2)+ N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				------------------------------------------------------------------------------------------------------------
				if @pShowSubLevel = 'Y' begin	
					Set @sSMS_Dtl = '';				
					DECLARE smsdtlcursor CURSOR FOR				
						Select s.wCompName, s.wDnAgentCode, s.wDnAgentName, convert(varchar(10), s.wCutOffDate,112), s.wDnOutstandAmt 
						From #sIOUWarnList s
						Where wRecType = 'D' And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
					OPEN smsdtlcursor;
					FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt
					WHILE @@FETCH_STATUS = 0
					BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnIOUDate>', isnull(substring(@cDnIOUDateStr,5,2)+ N'月'+
																						substring(@cDnIOUDateStr,7,2)+ N'日',''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
						Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
						----
						FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt
					END;
					CLOSE smsdtlcursor;
					DEALLOCATE smsdtlcursor;
				end
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cTSAmt, @cCWAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cCompName
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (戶口) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel = 'N') begin
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期<wMType>簽賬共 <wTotOverDueAmt> 萬,費用共 <wTotPenalty> 萬' + char(13) + 
								 N'<SMS_DETAIL>' + N'<wTSDtl><wCWDtl>' + N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 早上10:00至晚上7:30'
			Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, <wOutStandAmt> 萬, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
			-- Generate
			DECLARE smscursor CURSOR FOR		
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'DD' And wOverDueAmt <> 0 and s.wPenalty > 0 AND s.wOutStandAmt <> 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOverDueAmt, ABS(s.wTotTSAmt), ABS(s.wTotCWAmt),
					   s.wTotPenalty, wd.wLineGrp
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTSAmt, @cCWAmt, @cTotPenalty, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(substring(@cCutOffDateStr,5,2)+ N'月'+
																			substring(@cCutOffDateStr,7,2)+ N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				IF (@cTSAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', N'暫存 '+ dbo.FormatNumber(@cTSAmt, default, default) + N' 萬,' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', '') END
				IF (@cCWAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'客人未取 '+ dbo.FormatNumber(@cCWAmt, default, default) + N' 萬,' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR				
					Select s.wCompName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty
					From #sIOUWarnList s
					Where wRecType = 'DD' And wOverDueAmt <> 0 And s.wPenalty > 0 AND s.wOutstandAmt <> 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverDueDay, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				WHILE @@FETCH_STATUS = 0
				BEGIN
					Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
					--IF (@cTSAmt <> 0) BEGIN	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wTSDtl>', N'暫存 '+ dbo.FormatNumber(@cTSAmt, default, default) +' 萬,')	END
					--ELSE BEGIN Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wTSDtl>', '') END
					--IF (@cCWAmt <> 0) BEGIN	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCWDtl>', N'客人未取 '+ dbo.FormatNumber(@cCWAmt, default, default) +' 萬,')	END
					--ELSE BEGIN Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCWDtl>', '') END
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				END;


				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTSAmt, @cCWAmt, @cTotPenalty, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (股東) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel = 'Y') begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 您的下線<wMType>簽賬提示:' + char(13) + N'<SMS_DETAIL>' + 
								 N'<wShareGrp> 線本日逾期費用明細如下:' + char(13) + 
								 N'總簽賬: <wTotOutstandAmt> 萬' + char(13) + 
								 --N'長期壞賬: <wBadDebtAmt> 萬' + char(13) +
								 --N'逾期簽賬: <wTotOverDueAmt> 萬' + char(13) + N'凍結數: <wFreezeAmt> 萬' + char(13) +
								 --N'CREDIT: <wMasterCasinoCreditAmt> 萬' + char(13) +								 
								 N'全線本日逾期費用 <wCurDatePenalty> 萬,' + char(13) +
								 N'本月應收費用共 <wCurMthPenalty> 萬,' + char(13) +
								 N'月息存款: <wMthInterestAmt> 萬' + char(13) +
								 -- N'累積費用合共: <wTotPenalty> 萬, ' + char(13) +
								 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName  + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 早上10:00至晚上7:30'
			Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 連下線簽賬共 <wDnOutstandAmt> 萬, 逾期 <wDnOverDueAmt> 萬(最長 <wMaxDnOverdueDay> 天), ' +
								 N'費用 <wDnPenalty> 萬'
			-- Generate
			DECLARE smscursor CURSOR FOR				
				With TmpShareGrpList as (
					Select vs.wAgentCodeIn, m.wAgentCode as wShareGrp
					From mAgentLevel vs 
						inner join (Select wAgentCodeIn	From #sIOUWarnList s Where wRecType = 'H') a on a.wAgentCodeIn = vs.wAgentCodeIn
						inner join mAgent m on m.wAgentCodeIn = vs.wLvlAgentCodeIn
					Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And vs.wAgentLevel = 2
				)
				,TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'D' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutStandAmt <> 0
				)
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112), g.wShareGrp, isnull(s.wTotOutstandAmt, 0), isnull(ABS(s.wTotTSAmt), 0), isnull(ABS(s.wTotCWAmt), 0), isnull(s.wFreezeAmt, 0), 
					   isnull(s.wMasterCasinoCreditAmt, 0), isnull(s.wMthInterestAmt, 0), isnull(s.wBadDebtAmt, 0), isnull(s.wTotOverDueAmt, 0), isnull(s.wCurDatePenalty,0 ), 
					   isnull(s.wCurMthPenalty, 0), isnull(s.wTotPenalty, 0), wd.wLineGrp
				From #sIOUWarnList s
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join TmpShareGrpList g on g.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cTSAmt, @cCWAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										   @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(substring(@cCutOffDateStr,5,2)+ N'月'+
																			substring(@cCutOffDateStr,7,2)+ N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wShareGrp>', isnull(@cShareGrp,''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wBadDebtAmt>', dbo.FormatNumber(@cBadDebtAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wFreezeAmt>', dbo.FormatNumber(@cFreezeAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMasterCasinoCreditAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wMthInterestAmt>', dbo.FormatNumber(@cMthInterestAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wCurDatePenalty>', dbo.FormatNumber(@cCurDatePenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wCurMthPenalty>', dbo.FormatNumber(@cCurMthPenalty, default, default))
				-- Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR
					Select s.wDnAgentCode, s.wDnAgentName, s.wDnOutstandAmt, s.wDnOverDueAmt, s.wMaxOverdueDay, s.wDnPenalty
					From #sIOUWarnList s
					Where wRecType = 'D' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutstandAmt <> 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnOutstandAmt, @cDnOverDueAmt, @cMaxDnOverdueDay, @cDnPenalty
				WHILE @@FETCH_STATUS = 0
				BEGIN
					Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOverDueAmt>', dbo.FormatNumber(@cDnOverDueAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', dbo.FormatNumber(@cMaxDnOverdueDay, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty, default, default))
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnOutstandAmt, @cDnOverDueAmt, @cMaxDnOverdueDay, @cDnPenalty
				END;
				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cTSAmt, @cCWAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										       @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
--Select '#sIOUWarnSMS', * from #sIOUWarnSMS;
 
		-----------------------------------------------------------------------------
		--- Update data
		BEGIN TRY
			BEGIN TRAN	
			--- Clear Old Data
			/*
			Delete from eIOUWarn
				From eIOUWarn w
					inner Join mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				Where wDate = @pDate and wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)
					AND (w.wMType = @pMType)
			*/
			Update w set wStatus = 'X'
				From eIOUWarn w
					inner Join mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
					--LEFT Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
					LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
				Where wDate = @pDate and wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)		
					And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
					AND (w.wMType = @pMType)
			--- Update Need Not Send to 'N'
			Update #sIOUWarnSMS Set wNeedNotSend = 'N'
			--- Find Last Status of Warn List of each agent (some agent need to set to Not Send)
			;With TmpWarnList as (
				Select wReportType, wAgentCodeIn, max(wDate) as wLastDate
					From eIOUWarn 
					Where wReportType = @sReportType And wMType = @pMType
					Group by wReportType, wAgentCodeIn, wMType
			)
			Update s Set wNeedNotSend = 'Y'
				From #sIOUWarnSMS s
					Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left join eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
							And iw.wNeedNotSend = 'Y' And iw.wMType = @pMType
				Where iw.RowID is not null
			--- Insert SMS Message (Status - S [Send], O [Have Not Send])
			Insert into eIOUWarn 
				(wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt, wMType)
			Select @pDate, @sReportType, 'H', s.wAgentCodeIn, @pShowOverDue, @pShowSubLevel, @pOverDueDays, s.wMessage, s.wNeedNotSend, null, 'O', @pUpdBy, @sCurDateTime, @pMType
				From #sIOUWarnSMS s
					Left join eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate 
							And iw.wStatus != 'X' And iw.wMType = @pMType
				Where iw.RowID is null
			-----------------------------------------------------------------------------
			COMMIT;			
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
		END CATCH	
	end
	-------------------------------------------------------------------------------------------------------------
	if @pGenSMS = 'Y' begin
		Select top 1 s.* from #sIOUWarnList s
			Where wRecType In ('H')
			Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
	end
	else begin
		if (@pShowOverDue ='Y' And @pShowSubLevel ='N') begin
			Select s.* from #sIOUWarnList s
			Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0) or (s.wRecType = 'DD' And s.wOverDueAmt <>0))
			Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
		end
		else begin
			if (@pShowOverDue ='Y') begin
				Select s.* from #sIOUWarnList s
				Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0) or (s.wRecType = 'D' And s.wDnOverDueAmt <>0))
				--Where wDnAgentCodeIn In ('9000028847', '1000011872')
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo 
			end
			else if (@pShowOverDue ='N') begin
				Select s.* from #sIOUWarnList s
					Where wRecType In ('H','D')			
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo 
			end
		end
	end
	--------------------------------------------------------------------------------------------------------------------------
	-- Add Log when update
	DECLARE @sCageCodeIn varchar(14),
			@sAgentCodeIn varchar(14),
			@sContentNew	NVARCHAR(1000),
			@sUpdDt			DATETIME2(7),
			@sLogRtnCode	NVARCHAR(1000),
			@sLogErrMsg		NVARCHAR(1000)
	SELECT @sCageCodeIn = wCageCodeIn FROM mCage WHERE wCompNo = @sDefaultMainCompNo
	SET @sAgentCodeIn = isnull(@pAgentCodeIn,'')
	SET @sContentNew = 'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn) + ','  + 
							  'pTranType:' + fns.ToString(@pTranType)  + ',' +
							  'pShowSubLevel:' + fns.ToString(@pShowSubLevel)  + ',' +
							  'pShowOverDue:' + fns.ToString(@pShowOverDue)  + ',' +
							  'pDate:' + fns.ToString(@pDate) + ',' +
							  'pShowLevel:' + fns.ToString(@pShowLevel)  + ',' +
							  'pShowLineGrp:' + fns.ToString(@pShowLineGrp)  + ',' +
							  'pOverDueDays:' + fns.ToString(@pOverDueDays) + ',' + 
							  'pLineGrp:' + fns.ToString(@pLineGrp) + ',' + 
							  'pGenSMS:' + fns.ToString(@pGenSMS) + ',' + 
							  'pUpdBy:' + fns.ToString(@pUpdBy) + ',' +
							  'pMType:' + fns.ToString(@pMType)
	SET @sUpdDt = GETDATE()
	--
	EXEC spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, N'spqGetSpecialIOUWarnList', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
								   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
	SELECT @sCageCodeIn = wCageCodeIn FROM mCage WHERE wCompNo = @sDefaultMainCompNo
	--
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpLevelList2') IS NOT NULL 
		DROP TABLE #sTmpLevelList2
	IF OBJECT_ID('tempdb..#sIOUWarnList') IS NOT NULL
		DROP TABLE #sIOUWarnList
	IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
		DROP TABLE #sIOUPenalty
	IF OBJECT_ID('tempdb..#sIOUPenalty_CurDate') IS NOT NULL
		DROP TABLE #sIOUPenalty_CurDate
	IF OBJECT_ID('tempdb..#sIOUWarnSMS') IS NOT NULL
		DROP TABLE #sIOUWarnSMS
	IF OBJECT_ID('tempdb..#sIOUSettleList') IS NOT NULL
		DROP TABLE #sIOUSettleList
	IF OBJECT_ID('tempdb..#sIOUPenaltyList') IS NOT NULL
		DROP TABLE #sIOUPenaltyList
	IF OBJECT_ID('tempdb..#sIOUPenaltyDtl') IS NOT NULL
		DROP TABLE #sIOUPenaltyDtl
END





GO
