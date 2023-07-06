SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/* 借貸到期/過期表 */
CREATE PROCEDURE [spq].[GetIOUWarnListRollex]
(
/*借貸提示*/
	/*
	exec[spq].[GetIOUWarnListRollex]'2100031804', 'O','N','N', '2014-6-5', '0', '', 4, '', 'Y', 1000000001

	exec [dbo].[spqGetIOUWarnList] '', 'O','Y','Y', '01/06/2014', '3', '', null, '', 'Y', 1000000001
	exec spqGetIOUWarnList '1000031423', 'O','N','N', '09/19/2014', '0', '', 0, '', 'Y', 1000000000
	-- AgentLevel =0
		-- (5天後/當天)到期簽賬
		exec spqGetIOUWarnList '', 'O','N','N', '02/01/2013', '0', '', -5, '', 'N', 1000000000
		exec spqGetIOUWarnList '', 'O','N','N', '02/01/2013', '0', '', 0, '', 'N', 1000000000
		exec spqGetIOUWarnList '', 'O','N','N', '04/13/2014', '0', 'ZU', 0, '', 'N', 1000000000
		-- 過期簽賬
		exec spqGetIOUWarnList '', 'O','N','Y', '03/13/2013', '0', '', null, '', 'N', 1000000000		
	-- AgentLevel >0 
		-- 股東(當天)到期簽賬
		exec spqGetIOUWarnList '', 'O','Y','N', '03/13/2013', '3', '', 0, '', 'N', 1000000000
		-- 股東過期簽賬
		exec spqGetIOUWarnList '', 'O','Y','Y', '02/01/2013', '3', '', null, '', 'N', 1000000000
	*/
	@pAgentCodeIn	    as			varchar(14) = null,	
	@pTranType			AS			VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線 / D = 直接授信(包括下線) / '' = All
	@pShowOverDue	    AS			varchar(1),			 -- Y = 只顯示過期M / N= 只顯示未過期M / I = 只有利息
	@pDate				AS			DATE = NULL,
	@pShowLevel			as 			varchar(2),			 -- 層 : 0 = 全部, 3 = 股東  (vwLevelSet)
	@pShowLineGrp		AS  		varchar(10),		 -- 只顯示 one line Group (A-Z)	
	@pOverDueDays		AS int,							 -- (-5) 5 日後到期
	@pLineGrp NVARCHAR(10),
	@pGenSMS varchar(1) = 'N',
	@pUpdBy bigint
)
AS
BEGIN
	SET NOCOUNT ON	
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	--SET FMTONLY OFF;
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
		wReportType nvarchar(20),
		wRecType nvarchar(5),
		-- Share Info
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20) default '',
		wAgentName nvarchar(50) default '',
		wAgentTelSMS nvarchar(200) default '',
		wTotIOUAmt NUMERIC(18,4),
		wTotOutstandAmt NUMERIC(18,4),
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
		-- DownLine Info
		wDnAgentCodeIn varchar(14),
		wDnAgentCode nvarchar(20) default '',
		wDnAgentName nvarchar(50) default '',
		wDnAgentCodeInOrg varchar(14),				
		wDnIOUAmt NUMERIC(18,4),
		wDnOutstandAmt NUMERIC(18,4),	
		wDnOverDueAmt NUMERIC(18,4),
		wDnPenalty NUMERIC(18,4),
		wDnMaxOverdueDay int,
		-- IOU Info
		wCompNo int,
		wCompName nvarchar(30) default '',
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30) default '',
		wIOURid bigint,
		wRefNo varchar(15) default '',
		wIOUAmt NUMERIC(18,4),
		wOutstandAmt NUMERIC(18,4),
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
		--wDnAgentCodeInOrg varchar(18),	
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
		wMessage nvarchar(MAX),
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
		wAgentName nvarchar(50) default '',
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
		wDnAgentName nvarchar(50) default '',
		wDnAgentCodeInOrg varchar(18),				
		wDnIOUAmt NUMERIC(18,4) default 0,
		wDnOutstandAmt NUMERIC(18,4) default 0,	
		wDnOverDueAmt NUMERIC(18,4),	
		wDnPenalty NUMERIC(18,4) default 0,
		wDnMaxOverdueDay int default 0,
		-- IOU Info
		wCompNo int,
		wCompName nvarchar(30) default '',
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
		wDnSort3 nvarchar(20)				
    );
    Select * from @sIOUWarnList;
	RETURN
    */
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime, @sInclude smallint
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6), @sCutOffDateStr nvarchar(10)
    Declare @sYearMth_CutOff varchar(6), @sYear_CutOff varchar(4), @sMonth_CutOff varchar(2)
    Declare @sDefaultMainCompNo int, @sBase int, @sReportType varchar(20), @sDefaultMainCageCodeIn varchar(14)
	Declare @sCurDateTime datetime, @sMType varchar(10)
	SET @sCurDateTime = getdate();
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sCutOffDateStr = convert(nvarchar(10), @sCutOffDate,112);
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo And wCageCode ='001'
	SET @sBase = 10000;
	SET @sMType = 'IOU';
	-- Report Type (到期M/過期M/只有利息 + 單一/包括下線/直接授信(包括下線) + 所有/過期日數)
	SET @sReportType = (CASE WHEN @pShowOverDue ='N' THEN 'NORM' ELSE CASE WHEN @pShowOverDue ='I' THEN 'INT' ELSE 'OVER' END END) + 
						+ '_' + (CASE WHEN @pShowSubLevel ='Y' THEN 'SHARE' ELSE CASE WHEN @pShowSubLevel ='D' THEN 'DIRECT' ELSE 'AGENT' END END) + 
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
	Select @sYearMth=wYear+wMonth From mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			And convert(date, GETDATE()) between wStartDate And wEndDate 	
	Select @sYearMth_CutOff=wYear+wMonth, @sYear_CutOff=wYear, @sMonth_CutOff=wMonth From mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			And @sCutOffDate between wStartDate And wEndDate 			
	----
	IF @pShowSubLevel = 'D' BEGIN
		INSERT #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
		select wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeIn 
		FROM dbo.fnGetDirectCreditAccAgentList(@pAgentCodeIn, 'Y') 
    END
    ELSE IF @pShowLevel = 0 begin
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
 --Select * from #sTmpLevelList2 Where wAgentCodeIn='1000010942'
 --Select * from #sTmpLevelList; return;
	end
	-------------------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = @pDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

    ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCheckOutDateTime, wCurDateTime FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCheckOutDateTime, wCurDateTime FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
    )
    Insert into #sAfterRtnList
    Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From cteAllIOUTran e
    	inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
    Where 
    	Convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) > @pDate
    	And e.wTranType IN ('SR','IR','CIR','PR') 
    	And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
    Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
--Select * from #sAfterRtnList order by wRefNo
--select * from #sTmpLevelList Where wAgentCodeIn <> wAgentCodeInGrp
    ---------------------------------------------------------------------
    if (@pShowOverDue IN ('Y', 'I')) begin
		-- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
		;WITH cteAllIOUPenalty AS 
		     (
			 SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		     ),
			cteAllIOUPenaltySettle AS (
				SELECT wPenaltyRID, wAmountHKD, wSettleRID FROM dbo.eIOUPenaltySettle AS eips WITH (NOLOCK)
				UNION ALL
				SELECT wPenaltyRID, wAmountHKD, wSettleRID FROM arch.vwIOUPenaltySettle AS vips WITH (NOLOCK)
			)
		INSERT INTO #sIOUSettleList
			Select bs.wPenaltyRID, SUM(bs.wAmountHKD) as wTotSetAmt, 
				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmountHKD ELSE 0 END)),0) as wMthSetAmt
			From cteAllIOUPenaltySettle bs
				inner join cteAllIOUPenalty m on m.RowID = bs.wSettleRID 
				inner join mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join mAgent ag WITH (NOLOCK) on m.wAgentCodeIn = ag.wAgentCodeIn				
			Where (wYear < @sYear_CutOff Or (wYear = @sYear_CutOff And wMonth <=@sMonth_CutOff))
				AND m.wMType = @sMType
			Group by bs.wPenaltyRID
		
		;WITH cteAllIOUPenalty AS 
		(
			 SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wPeriodCodeIn, wCompNo, wCageCodeIn, wActionType,
			 wIOURid, wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate, wMType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wPeriodCodeIn, wCompNo, wCageCodeIn, wActionType,
			 wIOURid, wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate, wMType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		),
		cteAllIOUTran AS (
			 SELECT wRefNo, wAgentCodeIn, wAgentCodeInRoll, RowID FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			 UNION ALL
			 SELECT wRefNo, wAgentCodeIn, wAgentCodeInRoll, RowID FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		)
		INSERT INTO #sIOUPenaltyList
			Select ip.RowID as wPenaltyRID, e.wRefNo, 
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
							(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
				   ip.wCurPenaltyHKD as wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
			From mSettlePeriod p WITH (NOLOCK)
				inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn				
				inner Join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join mSettlePeriod pg WITH (NOLOCK) on pg.wCompNo=ip.wCompNo And pg.wCageCodeIn = ip.wCageCodeIn
					And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				--Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
				LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
				Left Join #sIOUSettleList s on s.wPenaltyRID = ip.RowID
				Left Join cteAllIOUTran e on e.RowID = ip.wIOURid
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ip.wMType = @sMType
			Group by ip.RowID, e.wRefNo, ip.wCurPenaltyHKD
			Having (isnull(ip.wCurPenaltyHKD,0)- isnull(SUM(s.wTotSetAmt),0))<>0;
		
		WITH cteAllIOUPenaltyDtl AS (
			SELECT wIOURid, wCurPenaltyHKD, wYearMth, wPenaltyRID, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd WITH (NOLOCK)
			UNION ALL
			SELECT wIOURid, wCurPenaltyHKD, wYearMth, wPenaltyRID, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd WITH (NOLOCK)
		)
		INSERT INTO #sIOUPenaltyDtl
			Select i.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenaltyHKD) as wTotPenalty,
				   Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenaltyHKD ELSE 0 END)) as wMthPenalty,
				   Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle
			From #sIOUPenaltyList i
				Left join cteAllIOUPenaltyDtl sd WITH (NOLOCK) on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
				Left Join #sIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
			Where sd.wStatus = 'A'
			Group by i.wPenaltyRID, sd.wIOURid
		
		--Select * from TmpIOUSettleList Where wPenaltyRID In (select wpenaltyrid from TmpIOUPenaltyList) and wMthSetAmt <>0; return;
		--Select * from TmpIOUPenaltyDtl Where wMthSettle <>0; return;
		--Select i.wPenaltyRID, sd.wIOURid, (sd.wCurPenalty) as wTotPenalty,
		--		   ((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)),(ss.wMthSetAmt) as wMthSet
		--	From TmpIOUPenaltyList i
		--		Left join eIOUPenaltyDtl sd on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
		--		Left Join TmpIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
		--	Where sd.wStatus = 'A' and ss.wMthSetAmt<>0; return
		--Select s.RowID, i.wCurPenalty, i.wSettleAmt, i.wCurPenalty-i.wSettleAmt		
		--	From TmpIOUPenaltyList i
		--		inner Join eIOUPenalty s on s.RowID = i.wPenaltyRID
		--		Left Join TmpIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
		--		inner join #sTmpLevelList v on v.wAgentCodeIn= i.wAgentCodeIn_IOU
		--	Where (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		--	Order by s.RowID
		;WITH cteAllIOUPenalty AS 
		     (
			 SELECT wIOURid, RowID, wMType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			 UNION ALL
			 SELECT wIOURid, RowID, wMType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		     )
		Insert into #sIOUPenalty
			Select 				
				(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END) as wAgentCodeIn,
				v.wAgentCodeInGrp as wDnAgentCodeIn, v.wAgentCodeIn as wDnAgentCodeInOrg,				
				s.wIOURid, i.wRefNo, 
				sum((CASE WHEN (@pShowSubLevel IN ('Y', 'D') or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(i.wCurPenalty,0) - ISNULL(i.wSettleAmt,0) ELSE 0 END))/@sBase as wDnTotPenalty,
				sum((CASE WHEN (@pShowSubLevel IN ('Y', 'D') or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(sd.wMthPenalty,0)-ISNULL(sd.wMthSettle,0) ELSE 0 END))/@sBase as wDnMthPenalty
			From #sIOUPenaltyList i
				inner Join cteAllIOUPenalty s on s.RowID = i.wPenaltyRID
				Left Join #sIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
				inner join #sTmpLevelList v on v.wAgentCodeIn= i.wAgentCodeIn_IOU
			Where (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And s.wMType = @sMType
			Group by 
				(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END),
				v.wAgentCodeInGrp, v.wAgentCodeIn, s.wIOURid, i.wRefNo
--Select * from #sIOUPenalty Order by wIOURid, wRefNo; return; 

		-- Find Daily Penalty if show downline
		if (@pShowSubLevel IN ('Y', 'D')) begin
			Declare @sPrvCutOffDate datetime
			SET @sPrvCutOffDate = DATEADD(d, -1, @sCutOffDate);
			;WITH cteAllIOUPenalty AS 
		     (
			 SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM dbo.eIOUPenalty AS eip
			 UNION ALL
			 SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM arch.vwIOUPenalty AS vip
		     ),
			cteAllIOUPenaltyDtl AS (
			    SELECT wDate, wCurPenaltyHKD, wIOURid, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd
			    UNION ALL
			    SELECT wDate, wCurPenaltyHKD, wIOURid, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd
			),
			TmpIOUPenaltyDaily as (
				Select d.wIOURid, isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase as wPrvDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase as wCurDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase -
					isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenaltyHKD ELSE 0 END)),0)/@sBase as wDayPenalty
				From cteAllIOUPenaltyDtl d
				inner join cteAllIOUPenalty i on i.wIOURid = d.wIOURid
				Where d.wDate In (@sCutOffDate, @sPrvCutOffDate) And d.wType='D' And d.wStatus ='A'
					  And i.wDisable_Current != 1 And i.wDisable_Permanent != 1
					  And i.wMType = @sMType
				Group by d.wIOURid
			),
			cteAllIOUTran AS (
				SELECT RowID, wAgentCodeIn, wTranType FROM dbo.eIOUTran AS eit
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType FROM arch.vwIOUTran AS vit
		     )
			Insert into #sIOUPenalty_CurDate			
				Select v.wLvlAgentCodeIn as wAgentCodeIn, SUM(p.wDayPenalty)
					   -- ag.wAgentCodeIn as wDnAgentCodeIn, i.wAgentCodeIn as wDnAgentCodeInOrg, p.wIOURid, wDayPenalty
				From TmpIOUPenaltyDaily p
					inner join cteAllIOUTran i on i.RowID = p.wIOURid
					inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn 
					inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
					Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Where p.wDayPenalty > 0
					  And (i.wTranType In ('IO','CIO') or  
						  (i.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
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
		),
		cteAllIOUTran AS (
			 SELECT wCheckOutDateTime, wCurDateTime, wCreditDay, wCompNo, wCageCodeIn, RowId, wRefNo, wAmountHKD, wTotSetAmtHKD,
			 wAgentCodeIn, wUpdBy, wTranType, wStatus, wLastSettleDate, wAgentCodeInRoll FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT wCheckOutDateTime, wCurDateTime, wCreditDay, wCompNo, wCageCodeIn, RowId, wRefNo, wAmountHKD, wTotSetAmtHKD,
			 wAgentCodeIn, wUpdBy, wTranType, wStatus, wLastSettleDate, wAgentCodeInRoll FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName,  wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty)
		Select 
			@sReportType, 'DD', 
			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
			DATEADD(DAY, wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName, iou.RowId as wIOURid, iou.wRefNo, 
			(iou.wAmountHKD / @sBase) as wIOUAmt,
			((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0)
		From
			cteAllIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			--LEFT Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
		Where
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','PO')
			AND (@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--AND	((@pShowOverDue = 'Y' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0) Or
			--	(@pShowOverDue = 'N' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) <= 0))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)	
		
		-----------------------------------------------------------------------------------------------------					
		-- (H) Detail of agent (group all iou)
		-- Need to Update Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wAgentCodeIn
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wTotPenalty)
		Select 
			@sReportType, 'H', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt),
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN null ELSE MAX(i.wOverDueDay) END) as wMaxOverdueDay, 
			null as wCurMthPenalty,
			--(CASE WHEN @pShowOverDue ='N' THEN null ELSE SUM(i.wPenalty) END) as wCurMthPenalty, 
			(CASE WHEN @pShowOverDue ='N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty 
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn			
		Where i.wRecType = 'DD'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3
	end		--- Show Share
    else begin
		-- (DD) Detail of iou
		;With TmpTotPenalty as (
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty From #sIOUPenalty
			Group by wIOURid
		),
		cteAllIOUTran AS (
			 SELECT wCreditDay, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wCageCodeIn, wCompNo, RowId, wRefNo, 
			 wAmountHKD, wTotSetAmtHKD, wStatus, wUpdBy, wTranType, wAgentCodeInRoll, wLastSettleDate FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT wCreditDay, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wCageCodeIn, wCompNo, RowId, wRefNo, 
			 wAmountHKD, wTotSetAmtHKD, wStatus, wUpdBy, wTranType, wAgentCodeInRoll, wLastSettleDate FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty)
		Select 
			@sReportType, 'DD', 
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) as wAgentCodeIn,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wCName ELSE ag.wCName END) as wAgentName,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wTelSMS ELSE ag.wTelSMS END) as wAgentTelSMS,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort1 ELSE ag.wSort1 END) as wSort1,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort2 ELSE ag.wSort2 END) as wSort2,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort3 ELSE ag.wSort3 END) as wSort3,
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
			DATEADD(DAY, wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName,  iou.RowId as wIOURid, iou.wRefNo, 
			(CASE WHEN @pTranType = 'O' AND @pShowOverDue = 'I' AND iou.wStatus <> 'O' THEN 0 else iou.wAmountHKD END / @sBase) as wIOUAmt,
			((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,	
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0) as wPenlty
		FROM
			cteAllIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			--LEFT Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
		WHERE 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','PO')
			AND (@pTranType = 'C' or @pShowOverDue = 'I' or (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--AND	((@pShowOverDue = 'Y' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0) Or
			--	(@pShowOverDue = 'N' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) <= 0))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
--Select * from #sTmpLevelList Where wAgentCodeIn='9000028847';	

		----------------------------------------------------------------------------------------------
		-- (D) Detail of downline agent (group all iou)
		;With TmpTotPenalty as (
			Select wDnAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wDnAgentCodeIn
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, wMaxOverdueDay,
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3,
			 wDnIOUAmt, wDnOutstandAmt, wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty)
		Select 
			@sReportType, 'D', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate, MAX(i.wOverdueDay),
			i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt), 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverDueDay) END) as wDnMaxOverdueDay,
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wDnPenalty
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wDnAgentCodeIn=i.wDnAgentCodeIn
		Where i.wRecType = 'DD'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3,
				 i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3

		-----------------------------------------------------------------------------------------------
		-- (H) Detail of Share (group all downline agent)
		-- Need to Update Daily, Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wAgentCodeIn
		), 
		cteAllCreditTran AS (
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		),
		TmpCreditList as (
			Select c.wAgentCodeIn, isnull(c.wMasterCasinoCreditAmt,0)/@sBase as wMasterCasinoCreditAmt
			From cteAllCreditTran c
			Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate) AND (c.wCurrCode = 'HKD')				
		),
		cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wAmount, wTranType, wDate, wType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wAmount, wTranType, wDate, wType FROM arch.vwCapitalTran AS vct WITH (nolock)
		), TmpMthInterestList as (
			SELECT ct.wAgentCodeIn,	SUM(isnull(wAmount,0) * (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END))/@sBase as wMthInterestAmt
				FROM cteAllCapitalTran ct 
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
			SUM(wDnIOUAmt), SUM(wDnOutstandAmt), SUM(wDnOverDueAmt),  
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
--SELECT '#sIOUWarnList', * from #sIOUWarnList; RETURN -- where wRecType = 'D';
	
	-------------------------------------------------------------------------------------------------------------
	-- Generate SMS Message
	if @pGenSMS = 'Y' begin
		Declare @sTemplate_Hdr nvarchar(1000), @sTemplate_Dtl nvarchar(1000), @sSMS nvarchar(MAX)= '', @sSMS_Dtl nvarchar(4000) = '', @sSMS_DtlTmp nvarchar(4000) = ''
		Declare @sPrvDate datetime
		Declare @cReportType nvarchar(20), @cAgentCode nvarchar(20), @cAgentCodeIn varchar(14), @cIOUDateStr varchar(10), @cOverDueAmt NUMERIC(18,4), @cMaxOverDueDay int, 
				@cDueDateStr varchar(10), @cLineGrp nvarchar(10), @cCutOffDateStr varchar(10) , @cTotPenalty NUMERIC(18,4), @cShareGrp nvarchar(10),
				@cFreezeAmt NUMERIC(18,4), @cMasterCasinoCreditAmt NUMERIC(18,4), @cMthInterestAmt NUMERIC(18,4), @cBadDebtAmt NUMERIC(18,4), @cCurDatePenalty NUMERIC(18,4),
				@cCurMthPenalty NUMERIC(18,4), @cTotIOUAmt NUMERIC(18,4), @cIOUAmt NUMERIC(18,4)
		Declare @cDnAgentCode nvarchar(20), @cDnAgentCName nvarchar(30), @cDnIOUDateStr varchar(10), @cDnIOUAmt NUMERIC(18,4), @cDnOutstandAmt NUMERIC(18,4), @cDnOverDueAmt NUMERIC(18,4),
				@cMaxDnOverdueDay int, @cDnPenalty NUMERIC(18,4)
		Declare @cCompName nvarchar(30), @cRefNo varchar(15), @cOutStandAmt NUMERIC(18,4), @cOverDueDay int, @cPenalty NUMERIC(18,4)	
		Declare @cCageCName nvarchar(30), @cPreCageName nvarchar(30)
		Declare @sCompanyGrpName nvarchar(30), @sCompanyGrpId varchar(30), @sPenaltyDecPls int
		Declare @sAcctPhoneNo_LineA varchar(50), @sAcctPhoneNo_LineOther varchar(50), @sDeptmentName nvarchar(40)
		Select @sCompanyGrpName = wValue from mSysTable Where wItemCode ='COMPANY_GROUP'
		Select @sCompanyGrpId = wValue from mSysTable Where wItemCode ='COMPANY_GROUP_ID'
		SET @sPenaltyDecPls = 4;
		SET @sAcctPhoneNo_LineA = '';
		SET @sAcctPhoneNo_LineOther = '';
		SET @sDeptmentName = N'中央信貸部';
		if (@sCompanyGrpId = 'SUNCITY' And @pLineGrp = '') begin
			-- SET @sCompanyGrpName = @sCompanyGrpName;
			SET @sPenaltyDecPls = 1;
			SET @sAcctPhoneNo_LineA = '+85388911282';
			SET @sAcctPhoneNo_LineOther = '+85388911282';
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
									 (CASE WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'簽賬提示: ' + char(13) + 
									 N'<wAgentCode> 簽賬共 <wTotOutstandAmt> 萬' + char(13) +
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 11:00至19:00'
			end
			else begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>' + N'您的下線' + 
									 (CASE WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'簽賬提示: ' + char(13) + 
								     N'<SMS_DETAIL>' +
									 (CASE WHEN @pOverDueDays = 0 THEN N'' ELSE N'於<wDueDate>到期' + char(13) END) +
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 11:00至19:00'
				Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 簽賬共 <wDnOutstandAmt> 萬,'
			end
			-- Generate
			DECLARE smscursor CURSOR FOR
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOutstandAmt, 
					   isnull(s.wMaxOverdueDay,0) * (CASE WHEN s.wMaxOverdueDay <0 THEN -1 ELSE 1 END) as wMaxOverdueDay, 
					   convert(varchar(10), s.wDueDate,112) as wDueDateStr, m.wLineGrp
				From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wWarnDate>', isnull(--cast(cast(substring(@sCutOffDateStr,1,4) as int) as varchar)+'年'+
																 cast(cast(substring(@sCutOffDateStr,5,2) as int) as varchar)+ N'月'+
				  											     cast(cast(substring(@sCutOffDateStr,7,2) as int) as varchar)+ N'日',''))
				IF (ISNULL(@pOverDueDays, 0) != 0) BEGIN
					SET @sSMS = REPLACE(@sSMS, '<wOverDueDays>', cast(abs(@pOverDueDays) as varchar))
				END
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))				

				IF @pShowSubLevel = 'N' BEGIN
					Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
					SET @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
				END
				
				IF @pShowSubLevel in ('Y', 'D') BEGIN
					SET @sSMS = REPLACE(@sSMS, '<wDueDate>', isnull(cast(cast(substring(@cDueDateStr,5,2) as int) as varchar)+ N'月'+
																cast(cast(substring(@cDueDateStr,7,2) as int) as varchar)+ N'日',''))
				END
				--Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(cast(cast(substring(@cIOUDateStr,5,2) as int) as varchar)+ N'月'+
				--												cast(cast(substring(@cIOUDateStr,7,2) as int) as varchar)+ N'日',''))
				--SET @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))				
				------------------------------------------------------------------------------------------------------------
				if @pShowSubLevel IN ('Y', 'D') begin	
					Set @sSMS_Dtl = '';				
					DECLARE smsdtlcursor CURSOR FOR				
						Select s.wDnAgentCode, s.wDnAgentName, convert(varchar(10), s.wCutOffDate,112), s.wDnOutstandAmt 
						From #sIOUWarnList s
						Where wRecType = 'D' And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
					OPEN smsdtlcursor;
					FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt
					WHILE @@FETCH_STATUS = 0
					BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnIOUDate>', isnull(cast(cast(substring(@cDnIOUDateStr,5,2) as int) as varchar)+'月'+
																						cast(cast(substring(@cDnIOUDateStr,7,2) as int) as varchar)+'日',''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
						Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
						----
						FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt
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
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (戶口) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel = 'N') begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期簽賬共 <wTotOverDueAmt> 萬,費用共 <wTotPenalty> 萬' + char(13) + 
								 N'<SMS_DETAIL>' + N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 11:00至19:00'
			--Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, <wOutStandAmt> 萬, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
			Set @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>, <wOutStandAmt> 萬, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'DD' And wOverDueAmt >= 0 and s.wPenalty > 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOverDueAmt, 
					   s.wTotPenalty, wd.wLineGrp
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTotPenalty, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(cast(cast(substring(@cCutOffDateStr,5,2) as int) as varchar)+ N'月'+
																			cast(cast(substring(@cCutOffDateStr,7,2) as int) as varchar)+ N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				SET @cPreCageName = NULL;
				DECLARE smsdtlcursor CURSOR FOR				
					--Select s.wCompName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty
					Select s.wCageCName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty
					From #sIOUWarnList s
					Where wRecType = 'DD' And wOverDueAmt >= 0 And s.wPenalty > 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverDueDay, wRecType, wRefNo
				OPEN smsdtlcursor;
				--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				WHILE @@FETCH_STATUS = 0
				BEGIN
					--Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
					IF @cPreCageName IS NULL OR @cPreCageName <> @cCageCName
					BEGIN
						SET @cPreCageName = ISNULL(@cCageCName, '')
						SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', CONCAT(@cPreCageName, '-'))
					END
					ELSE
					BEGIN
						SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', '')
					END
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				END;
				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTotPenalty, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (股東) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel IN ('Y', 'D')) begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 您的下線' + char(13) + N'<SMS_DETAIL>' + 
								 N'<wShareGrp> 線本日逾期費用明細如下:' + char(13) + 
								 N'總簽賬: <wTotOutstandAmt> 萬' + char(13) + 
								 N'逾期簽賬: <wTotOverDueAmt> 萬' + char(13) + N'凍結數: <wFreezeAmt> 萬' + char(13) +
								 N'全線本日逾期費用 <wCurDatePenalty> 萬,' + char(13) +
								 N'本月應收費用共 <wCurMthPenalty> 萬,' + char(13) +
								 N'月息存款: <wMthInterestAmt> 萬' + char(13) +
								 -- N'累積費用合共: <wTotPenalty> 萬, ' + char(13) +
								 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 11:00至19:00'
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
					Where wRecType = 'D' And wDnOverDueAmt >= 0 And s.wDnPenalty > 0
				)
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(nvarchar(10), s.wCutOffDate,112), g.wShareGrp, isnull(s.wTotOutstandAmt, 0), isnull(s.wFreezeAmt, 0), 
					   isnull(s.wMasterCasinoCreditAmt, 0), isnull(s.wMthInterestAmt, 0), isnull(s.wBadDebtAmt, 0), isnull(s.wTotOverDueAmt, 0), isnull(s.wCurDatePenalty,0 ), 
					   isnull(s.wCurMthPenalty, 0), isnull(s.wTotPenalty, 0), wd.wLineGrp
				From #sIOUWarnList s
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join TmpShareGrpList g on g.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										   @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(cast(cast(substring(@cCutOffDateStr,5,2) as int) as varchar)+N'月'+
																			cast(cast(substring(@cCutOffDateStr,7,2) as int) as varchar)+N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wShareGrp>', isnull(@cShareGrp,''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wFreezeAmt>', dbo.FormatNumber(@cFreezeAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wMthInterestAmt>', dbo.FormatNumber(@cMthInterestAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wCurDatePenalty>', dbo.FormatNumber(@cCurDatePenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wCurMthPenalty>', dbo.FormatNumber(@cCurMthPenalty, default, default))
				-- Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR
					Select s.wDnAgentCode, s.wDnAgentName, s.wDnOutstandAmt, s.wDnOverDueAmt, s.wMaxOverdueDay, s.wDnPenalty
					From #sIOUWarnList s
					Where wRecType = 'D' And wDnOverDueAmt >= 0 And s.wDnPenalty > 0  And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
					--Order by  s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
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
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										       @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		END
        -----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 只有利息 *********/
		else if (@pShowOverDue = 'I') begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode> 逾期費用共 <wTotPenalty> 萬' + char(13) + 
								 N'<SMS_DETAIL>' + N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 11:00至19:00'
			--Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
			Set @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'DD' And wOverDueAmt = 0 and s.wPenalty > 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotPenalty, wd.wLineGrp
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cTotPenalty, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(cast(cast(substring(@cCutOffDateStr,5,2) as int) as varchar)+ N'月'+
																			cast(cast(substring(@cCutOffDateStr,7,2) as int) as varchar)+ N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				SET @cPreCageName = NULL;
				DECLARE smsdtlcursor CURSOR FOR				
					--Select s.wCompName, s.wRefNo, s.wPenalty, s.wOverdueDay
					Select s.wCageCName, s.wRefNo, s.wPenalty, s.wOverdueDay
					From #sIOUWarnList s
					Where wRecType = 'DD' And wOverDueAmt = 0 And s.wPenalty > 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverDueDay, wRecType, wRefNo
				OPEN smsdtlcursor;
				--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
				FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cIOUAmt, @cOverDueDay
				WHILE @@FETCH_STATUS = 0
				BEGIN
					--Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
					IF @cPreCageName IS NULL OR @cPreCageName <> @cCageCName
					BEGIN
						SET @cPreCageName = ISNULL(@cCageCName, '')
						SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', CONCAT(@cPreCageName, '-'))
					END
					ELSE
					BEGIN
						SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', '')
					END
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cIOUAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cIOUAmt, @cOverDueDay
				END;
				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cTotPenalty, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end


--Select * from #sIOUWarnSMS;
 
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
			*/
			Update w set wStatus = 'X'
				From eIOUWarn w
					inner Join mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
					--LEFT Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
					LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
				Where wDate = @pDate and wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)		
					And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
					AND (w.wMType = @sMType)
			--- Update Need Not Send to 'N'
			Update #sIOUWarnSMS Set wNeedNotSend = 'N'
			--- Find Last Status of Warn List of each agent (some agent need to set to Not Send)
			;With TmpWarnList as (
				Select wReportType, wAgentCodeIn, max(wDate) as wLastDate 
					From eIOUWarn Where wReportType = @sReportType And wMType = @sMType 
					Group by wReportType, wAgentCodeIn
			)
			Update s Set wNeedNotSend = 'Y'
				From #sIOUWarnSMS s
					Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left join eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
						And iw.wNeedNotSend = 'Y' And iw.wMType = @sMType
				Where iw.RowID is not null
			--- Insert SMS Message (Status - S [Send], O [Have Not Send])
			Insert into eIOUWarn 
				(wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt, wMType)
			Select @pDate, @sReportType, 'H', s.wAgentCodeIn, @pShowOverDue, @pShowSubLevel, @pOverDueDays, s.wMessage, s.wNeedNotSend, null, 'O', @pUpdBy, @sCurDateTime, @sMType 
				From #sIOUWarnSMS s
					Left join eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate 
							And iw.wStatus != 'X' And iw.wMType = @sMType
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
	declare @sCageCodeIn varchar(14),
			@sAgentCodeIn VARCHAR(14),
			@sContentNew NVARCHAR(1000),
			@sUpdDt DATETIME2(7),
			@sLogRtnCode NVARCHAR(1000),
			@sLogErrMsg NVARCHAR(1000)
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
							  'pUpdBy:' + fns.ToString(@pUpdBy)
	SET @sUpdDt = GETDATE()
	--
	--exec spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, N'spqGetIOUWarnList', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
	exec spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, N'spqGetIOUWarnList', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
								   @sLogRtnCode output, @sLogErrMsg output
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
