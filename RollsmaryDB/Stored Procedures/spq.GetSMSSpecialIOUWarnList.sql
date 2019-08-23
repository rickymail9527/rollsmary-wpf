SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSSpecialIOUWarnList]
(
	/*
		[spq].[GetSpecialIOUWarnList]去掉了Gen sms部分，修改為SmsInfo Gen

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
		exec [spq].[GetSpecialIOUWarnList] '1000010180', 'O','N','N', '06/28/2014', 0, '', null, '', 'N', 1000000001,'F'
	*/
	@pAgentCodeIn varchar(14) = null,	
	@pTranType varchar(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線
	@pShowOverDue	    AS			varchar(1),		 -- Y = 只顯示過期M / N= 只顯示未過期M	
	@pDate				AS			DATETIME = NULL,
	@pShowLevel			AS			varchar(2),		 -- 層 : 0 = 全部, 3 = 股東  (vwLevelSet)
	@pShowLineGrp nvarchar(10),		 -- 只顯示 one line Group (A-Z)	
	@pOverDueDays		AS			int,				 -- (-5) 5 日後	到期F
	@pLineGrp nvarchar(10),
	--@pGenSMS			as			varchar(1) = 'N',
	@pUpdBy				as			bigint,
	@pMType				AS			VARCHAR(10)		 -- F = 海外, Y = 營運
)
AS
BEGIN
	SET NOCOUNT ON	
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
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
		wDnSort3 nvarchar(20),
		wLineGrp NVARCHAR (10)   NULL				
    );
    Select * from @sIOUWarnList;

	*/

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
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30) default '',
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
		wMessage nvarchar(4000),
		wNeedNotSend varchar(1)  -- Need not Send
    );

    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime, @sInclude smallint
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6), @sCutOffDateStr varchar(10)
    Declare @sYearMth_CutOff varchar(6), @sYear_CutOff varchar(4), @sMonth_CutOff varchar(2)
    Declare @sDefaultMainCompNo int, @sBase int, @sReportType nvarchar(20), @sDefaultMainCageCodeIn varchar(14)
	Declare @sCurDateTime datetime
	SET @sCurDateTime = getdate();
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sCutOffDateStr = convert(varchar(10), @sCutOffDate,112);
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn From dbo.mCage where wCageCode ='001' And wCompNo = @sDefaultMainCompNo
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

	Select Top 1 @sYearMth=wYear+wMonth From dbo.mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn order by wYear+wMonth desc

	Select @sYearMth_CutOff=wYear+wMonth, @sYear_CutOff=wYear, @sMonth_CutOff=wMonth From dbo.mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			 And @sCutOffDate between wStartDate And wEndDate 			
	----
	if @pShowLevel = 0 begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn From dbo.mAgentLevel vs
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		end
		else begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn From dbo.mAgentLevel vs
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn And vs.wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y') And vs.wLvlAgentCodeIn = @pAgentCodeIn))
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
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentLevel, vs.wShareLevel, vs.wIsShareGrp From dbo.mAgentLevel vs
			Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth))	
		-- Find Level Diff
		Update v1 Set v1.wAgentLevel = v3.wLevel, v1.wLvlAgentLevel = v2.wLevel, v1.wLevelDiff = v3.wLevel - v2.wLevel,
						  v1.wAgentCodeInGrp = (CASE WHEN v3.wLevel = v2.wLevel THEN v1.wAgentCodeIn ELSE v4.wLvlAgentCodeIn END)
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pDate, '1900-01-01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSpecialIOUTran VARCHAR(1);

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = ISNULL(@pDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCheckOutDateTime, wType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCheckOutDateTime, wType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock) WHERE @sUseArchSpecialIOUTran = 'Y'
	)
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From cteAllSpecialIOUTran e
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
		;With cteAllIOUPenalty AS 
		  (
			   SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType, wCurPenalty, wCompNo, wCageCodeIn, wIOURid,
			   wActionType, wStatus, wDisable_Current, wDisable_Permanent, wLastSettleDate
			   FROM dbo.eIOUPenalty AS eip WITH (nolock)
			   UNION ALL
			   SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType, wCurPenalty, wCompNo, wCageCodeIn, wIOURid,
			   wActionType, wStatus, wDisable_Current, wDisable_Permanent, wLastSettleDate 
			   FROM arch.vwIOUPenalty AS vip WITH (nolock)
		  ),
		  cteAllIOUPenaltySettle AS (
			SELECT RowID, wPenaltyRID, wAmount, wSettleRID FROM dbo.eIOUPenaltySettle AS eips WITH (nolock)
			UNION ALL
			SELECT RowID, wPenaltyRID, wAmount, wSettleRID FROM arch.vwIOUPenaltySettle AS vips WITH (nolock)
		  ),
		  cteAllSpecialIOUTran AS (
				SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
				UNION ALL
				SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		  ),
		TmpIOUSettleList as (
			Select bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt, 
				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmount ELSE 0 END)),0) as wMthSetAmt
			From cteAllIOUPenaltySettle bs 
				inner join cteAllIOUPenalty m on m.RowID = bs.wSettleRID 
				inner join dbo.mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join dbo.mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
			Where (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <=@sMonth_CutOff))
				AND m.wMType = @pMType
			Group by bs.wPenaltyRID
		)
		, TmpIOUPenaltyList as (
			Select ip.RowID as wPenaltyRID, e.wRefNo, 
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
							(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
				   ip.wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
			From dbo.mSettlePeriod p
				inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn				
				inner Join dbo.mAgent ag on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join dbo.mSettlePeriod pg on pg.wCompNo=ip.wCompNo And pg.wCageCodeIn = ip.wCageCodeIn
					And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
				Left Join TmpIOUSettleList s on s.wPenaltyRID = ip.RowID
				Left Join cteAllSpecialIOUTran e on e.RowID = ip.wIOURid
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ip.wMType = @pMType
				AND e.wType = @pMType
			Group by ip.RowID, e.wRefNo, ip.wCurPenalty
			Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0
		)
		, cteAllIOUPenaltyDtl AS (
			SELECT wIOURid, wCurPenalty, wYearMth, wPenaltyRID, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd
			UNION ALL
			SELECT wIOURid, wCurPenalty, wYearMth, wPenaltyRID, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd
		)
		, TmpIOUPenaltyDtl as (
			Select i.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenalty) as wTotPenalty,
				   Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)) as wMthPenalty,
				   Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle
			From TmpIOUPenaltyList i
				Left join cteAllIOUPenaltyDtl sd on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
				Left Join TmpIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
			Where sd.wStatus = 'A'
			Group by i.wPenaltyRID, sd.wIOURid
		)
		Insert into #sIOUPenalty
			Select 				
				(CASE WHEN @pShowSubLevel = 'Y' THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END) as wAgentCodeIn,
				v.wAgentCodeInGrp as wDnAgentCodeIn, v.wAgentCodeIn as wDnAgentCodeInOrg,				
				s.wIOURid, i.wRefNo, 
				sum((CASE WHEN (@pShowSubLevel = 'Y' or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(i.wCurPenalty,0) - ISNULL(i.wSettleAmt,0) ELSE 0 END))/@sBase as wDnTotPenalty,
				sum((CASE WHEN (@pShowSubLevel = 'Y' or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(sd.wMthPenalty,0)-ISNULL(sd.wMthSettle,0) ELSE 0 END))/@sBase as wDnMthPenalty
			From TmpIOUPenaltyList i
				inner Join cteAllIOUPenalty s on s.RowID = i.wPenaltyRID
				Left Join TmpIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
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
			;With cteAllIOUPenalty AS 
			 (
				  SELECT RowID, wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM dbo.eIOUPenalty AS eip WITH (nolock)
				  UNION ALL
				  SELECT RowID, wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM arch.vwIOUPenalty AS vip WITH (nolock)
			 ),
			 cteAllIOUPenaltyDtl AS (
			    SELECT RowID, wIOURid, wDate, wCurPenalty, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd WITH (nolock)
			    UNION ALL
			    SELECT RowID, wIOURid, wDate, wCurPenalty, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd WITH (nolock)
			 ),
			 cteAllSpecialIOUTran AS (
				SELECT RowID, wAgentCodeIn, wTranType, wType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType, wType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
			),
			TmpIOUPenaltyDaily as (
				Select d.wIOURid, isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wPrvDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wCurDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase -
					isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wDayPenalty
				From cteAllIOUPenaltyDtl d
				inner join cteAllIOUPenalty i on i.wIOURid = d.wIOURid
				Where d.wDate In (@sCutOffDate, @sPrvCutOffDate) And d.wType='D' And d.wStatus ='A'
					  And i.wDisable_Current != 1 And i.wDisable_Permanent != 1 
					  And i.wMType = @pMType
				Group by d.wIOURid
			)
			Insert into #sIOUPenalty_CurDate			
				Select v.wLvlAgentCodeIn as wAgentCodeIn, SUM(p.wDayPenalty)
					   -- ag.wAgentCodeIn as wDnAgentCodeIn, i.wAgentCodeIn as wDnAgentCodeInOrg, p.wIOURid, wDayPenalty
				From TmpIOUPenaltyDaily p
					inner join cteAllSpecialIOUTran i on i.RowID = p.wIOURid
					inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn 
					inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
					Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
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
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wCreditDay, wCheckOutDateTime, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wTotSetAmt,
			wSite, wAgentCodeInRoll, wUpdBy, wStatus, wLastSettleDate, wType, wAgentCodeIn
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wCreditDay, wCheckOutDateTime, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wTotSetAmt,
			wSite, wAgentCodeInRoll, wUpdBy, wStatus, wLastSettleDate, wType, wAgentCodeIn 
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock) WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty)
		Select 
			@sReportType, 'DD', 
			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
			(CASE WHEN @pShowOverDue ='Y' THEN @sCutOffDate ELSE Convert(date, iou.wCheckOutDateTime) END) as wCutOffDate, 
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName, 
			iou.wCageCodeIn, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE cg.wCName END) as wCageCName, 
			iou.RowID as wIOURid, iou.wRefNo, (iou.wAmountHKD / @sBase) as wIOUAmt,
			(CASE WHEN iou.wTranType NOT IN ('TSO', 'CWO') THEN ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) AS wOutstandAmt,
			(CASE WHEN iou.wTranType = 'TSO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wTSAmt,
			(CASE WHEN iou.wTranType = 'CWO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wCWAmt,
			(CASE WHEN iou.wTranType IN ('TSO', 'CWO') THEN 0 WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
			((datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)) + 1-iou.wCreditDay) as wOverdueDay,
			isnull(p.wTotMthPenalty,0)
		From
			cteAllSpecialIOUTran iou		
			inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join dbo.mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			LEFT join dbo.mLookUp lk on iou.wSite = lk.wCode And lk.wType IN ('IOUSITE','F_GAMESITE')
			left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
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
			AND (@pMType != 'F' OR (isNull(iou.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE')))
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
			SUM(CASE WHEN i.wOutstandAmt <> 0 THEN i.wOutstandAmt ELSE 0 END) AS wTotOutstandAmt, 
			SUM(CASE WHEN i.wTSAmt <> 0 THEN i.wTSAmt ELSE 0 END) AS wTotTSAmt, 
			SUM(CASE WHEN i.wCWAmt <> 0 THEN i.wCWAmt ELSE 0 END) AS wTotCWAmt, 
			SUM(i.wOverDueAmt),
			(CASE WHEN @pShowOverDue ='Y' THEN null ELSE MAX(i.wOverdueDay) END) as wMaxOverdueDay, 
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
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wCreditDay, wCheckOutDateTime, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wTotSetAmt,
			wSite, wAgentCodeInRoll, wUpdBy, wStatus, wLastSettleDate, wType, wAgentCodeIn 
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wCreditDay, wCheckOutDateTime, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wTotSetAmt,
			wSite, wAgentCodeInRoll, wUpdBy, wStatus, wLastSettleDate, wType, wAgentCodeIn 
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock) WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty)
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
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName, 
			iou.wCageCodeIn, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE cg.wCName END) as wCageCName, 
			iou.RowID as wIOURid, iou.wRefNo, 
			(iou.wAmountHKD / @sBase) as wIOUAmt,
			(CASE WHEN iou.wTranType NOT IN ('TSO', 'CWO') THEN ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) AS wOutstandAmt,
			(CASE WHEN iou.wTranType = 'TSO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wTSAmt,
			(CASE WHEN iou.wTranType = 'CWO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wCWAmt,
			--((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN iou.wTranType IN ('TSO', 'CWO') THEN 0 WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,			
			--(CASE WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN   
			--		((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,	
			((datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)) + 1-iou.wCreditDay) as wOverdueDay,
			isnull(p.wTotMthPenalty,0) as wPenlty
		FROM
			cteAllSpecialIOUTran iou		
			inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join dbo.mCage cg on iou.wCageCodeIn = cg.wCageCodeIn 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
			LEFT join dbo.mLookUp lk on iou.wSite = lk.wCode And lk.wType IN ('IOUSITE','F_GAMESITE')
			Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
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
			AND (@pMType != 'F' OR (isNull(iou.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE')))

		----------------------------------------------------------------------------------------------
		-- (D) Detail of downline agent (group all iou)
		;With TmpTotPenalty as (
			Select wDnAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wDnAgentCodeIn
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, wMaxOverdueDay,
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3,
			 wDnIOUAmt, wDnOutstandAmt, wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty, wCompName, wCageCName)
		Select 
			@sReportType, 'D', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate, MAX(i.wOverdueDay),
			i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt), 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverdueDay) END) as wDnMaxOverdueDay,
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wDnPenalty,
			i.wCompName, i.wCageCName
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wDnAgentCodeIn=i.wDnAgentCodeIn
		Where i.wRecType = 'DD'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3,
				 i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wCompName, i.wCageCName, i.wDnSort1, i.wDnSort2, i.wDnSort3

		-----------------------------------------------------------------------------------------------
		-- (H) Detail of Share (group all downline agent)
		-- Need to Update Daily, Monthly and Total Penalty
		;With cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wAgentCodeIn, ect.wAmount, ect.wTranType, ect.wDate, ect.wType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wAgentCodeIn, vct.wAmount, vct.wTranType, vct.wDate, vct.wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
		)
		, cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wMasterCasinoCreditAmt, wStatus, wCreateDate, wUpdDt FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wMasterCasinoCreditAmt, wStatus, wCreateDate, wUpdDt FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		, TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wAgentCodeIn
		)
		, TmpCreditList as (
			Select c.wAgentCodeIn, isnull(c.wMasterCasinoCreditAmt,0)/@sBase as wMasterCasinoCreditAmt
				From cteAllCreditTran c
				Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate)					
		)
		, TmpMthInterestList as (
			SELECT ct.wAgentCodeIn,	SUM(isnull(ct.wAmount,0) * (CASE WHEN ct.wTranType='CS' THEN 1 ELSE -1 END))/@sBase as wMthInterestAmt
				FROM cteAllCapitalTran ct 
				WHERE (ct.wDate<=@sCutOffDate) And ct.wType ='M'
				Group by ct.wAgentCodeIn
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wCurDatePenalty, wTotPenalty, wMasterCasinoCreditAmt, wMthInterestAmt)
		Select 
			@sReportType, 'H', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,			
			SUM(i.wDnIOUAmt), SUM(i.wDnOutstandAmt), SUM(i.wDnOverDueAmt),  
			MAX(i.wMaxOverdueDay) as wMaxOverdueDay, 
			--(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(wDnMaxOverDueDay) END) as wMaxOverdueDay, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE sum(i.wDnPenalty) END) as wCurMthPenalty, 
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
      -- Remove 
	-------------------------------------------------------------------------------------------------------------
	--if @pGenSMS = 'Y' begin
	--	Select top 1 s.* from #sIOUWarnList s
	--		Where wRecType In ('H')
	--		Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
	--end
	--else begin
	if (@pShowOverDue ='Y' And @pShowSubLevel ='N') begin
		Select s.*, m.wLineGrp
			from #sIOUWarnList s inner join
				 dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
			Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0) or (s.wRecType = 'DD' And s.wOverDueAmt <>0))
			Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo
	end
	else begin
		if (@pShowOverDue ='Y') begin
			Select s.*, m.wLineGrp
				from #sIOUWarnList s inner join
					 dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
				Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0) or (s.wRecType = 'D' And s.wDnOverDueAmt <>0))
				--Where wDnAgentCodeIn In ('9000028847', '1000011872')
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo 
		end
		else if (@pShowOverDue ='N') begin
			Select s.*, m.wLineGrp
				from #sIOUWarnList s inner join
				 dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
				Where s.wRecType In ('H','D')			
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo 
		end
	end
	--end
	--------------------------------------------------------------------------------------------------------------------------
	-- Add Log when update
	DECLARE @sCageCodeIn varchar(14),
			@sAgentCodeIn varchar(14),
			@sContentNew	NVARCHAR(1000),
			@sUpdDt			DATETIME2(7),
			@sLogRtnCode	NVARCHAR(1000),
			@sLogErrMsg		NVARCHAR(1000)
	SELECT @sCageCodeIn = wCageCodeIn FROM dbo.mCage WHERE wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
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
							  'pGenSMS:' + fns.ToString('') + ',' + 
							  'pUpdBy:' + fns.ToString(@pUpdBy) + ',' +
							  'pMType:' + fns.ToString(@pMType)
	SET @sUpdDt = GETDATE()
	--
	EXEC spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, 'spqGetSpecialIOUWarnList', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
								   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
	SELECT @sCageCodeIn = wCageCodeIn FROM dbo.mCage WHERE wCompNo = @sDefaultMainCompNo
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

END



GO
