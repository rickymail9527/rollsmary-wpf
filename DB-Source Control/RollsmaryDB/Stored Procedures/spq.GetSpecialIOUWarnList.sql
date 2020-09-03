SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSpecialIOUWarnList]
(
	/*
	exec [spq].[GetSpecialIOUWarnList] '', 'O','N','N', '2015-01-01', '3', '', null, '', 'Y', 1000000000, 'F'
	exec spq.GetSpecialIOUWarnList '1000010180', 'O','N','N', '2015-01-01', '3', '', null, '', 'Y', 1000000000, 'Y'
	--------------------------------------------------------------------------------
	-- AgentLevel =0
		-- (5天後/當天)到期簽賬		 
		exec [spq].[GetSpecialIOUWarnList] '1000010180', 'O','N','N', '2015-01-01', '0', '', null, '', 'N', 1000000000, 'F'
		-- 過期簽賬
		exec [spq].[GetSpecialIOUWarnList] '', 'O','N','Y', '2013-07-24', '0', '', null, '', 'N', 1000000000, 'F'
		exec [spq].[GetSpecialIOUWarnList] '', 'O','N','Y', '2014-07-24', '0', 'ZU', null, '', 'N', 1000000000, 'F'
	-- AgentLevel >0 
		-- 股東(當天)到期簽賬
		exec [spq].[GetSpecialIOUWarnList] '', 'O','Y','N', '2013-07-23', '3', '', 0, '', 'N', 1000000000, 'F'
		-- 股東過期簽賬
		exec [spq].[GetSpecialIOUWarnList] '', 'O','Y','Y', '2014-01-28', '3', '', null, '', 'N', 1000000000, 'Y'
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

  --Multi Currency
	Create table #sAfterRtnList_MC
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0,
		wCurrCode	   VARCHAR(3)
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
		wAgentName nvarchar(50) default '',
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
		wTSAmt NUMERIC(18,4),
		wCWAmt NUMERIC(18,4),
		wOverDueAmt NUMERIC(18,4),
		wOverdueDay NUMERIC(18,4),
		wPenalty NUMERIC(18,4),
		wCurrCode  VARCHAR(3),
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

		--Multi Currency
	Create table #sIOUPenalty_MC
    (		
		-- Share Info
		wAgentCodeIn varchar(14),
		-- DownLine Info
		wDnAgentCodeIn varchar(14),
		wDnAgentCodeInOrg varchar(14),	
		wIOURid bigint,
		wRefNo varchar(15) default '',
		wDnTotPenalty NUMERIC(18,4) default 0,
		wDnMthPenalty NUMERIC(18,4) default 0,
		wCurrCode	   VARCHAR(3)
    );
	CREATE CLUSTERED INDEX IDX_IP2 ON #sIOUPenalty_MC (wIOURid)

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

		--Multi Currency
	 Create table #sIOUPenalty_CurDate_MC
    (		
		-- Share Info
		wAgentCodeIn varchar(14),
		-- DownLine Info
		--wDnAgentCodeIn varchar(18),
		--wDnAgentCodeInOrg varchar(18),	
		--wIOURid bigint,
		wDnDayPenalty NUMERIC(18,4) default 0,
		wCurrCode	   VARCHAR(3)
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
		wTotTSAmt NUMERIC(18,4),
		wTotCWAmt NUMERIC(18,4),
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
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30) default '',
		wIOURid bigint,
		wRefNo varchar(15) default '',
		wIOUAmt NUMERIC(18,4) default 0,
		wOutstandAmt NUMERIC(18,4) default 0,
		wTSAmt NUMERIC(18,4),
		wCWAmt NUMERIC(18,4),
		wOverDueAmt NUMERIC(18,4),
		wOverdueDay NUMERIC(18,4) default 0,
		wPenalty NUMERIC(18,4) default 0,
		wCurrCode  VARCHAR(3),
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
    Declare @sDefaultMainCompNo int, @sBase int, @sReportType nvarchar(20), @sDefaultMainCageCodeIn varchar(14)
	Declare @sCurDateTime datetime
	SET @sCurDateTime = getdate();
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sCutOffDateStr = convert(varchar(10), @sCutOffDate,112);
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo And wCageCode ='001'
	SET @sBase = 10000;
	-- Report Type (到期M/過期M + 單一/包括下線 + 所有/過期日數)
	SET @sReportType = (CASE WHEN @pShowOverDue ='N' THEN 'NORM' ELSE 'OVER' END) + 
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

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wDate, wType, wAgentCodeIn, wCurrCode, wAmount, wTranType FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wDate, wType, wAgentCodeIn, wCurrCode, wAmount, wTranType FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT * INTO #sAllCapitalTran
	FROM cteAllCapitalTran WITH (nolock)
	WHERE (wDate <=@sCutOffDate) And wType ='M'
 --select * from @sLineGrpLst	
/********************/
	-------------------------------------------------------------------------------
    -- Get AgentLevel List
	
	-- Remarked by Lego
	--Select @sYearMth=wYear+wMonth From mSettlePeriod 
	--	Where wCompNo = @sDefaltMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate 	
	
	Select Top 1 @sYearMth=wYear+wMonth From mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo and wCageCodeIn = @sDefaultMainCageCodeIn order by wYear+wMonth desc

	Select @sYearMth_CutOff=wYear+wMonth, @sYear_CutOff=wYear, @sMonth_CutOff=wMonth From mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn And @sCutOffDate between wStartDate And wEndDate 			
	----
	IF @pShowSubLevel = 'D' BEGIN
		INSERT #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
		select wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeIn 
		FROM dbo.fnGetDirectCreditAccAgentList(@pAgentCodeIn, 'Y') 
    END
	if @pShowLevel = 0 begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn 
				FROM mAgentLevel vs WITH (NOLOCK)
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		end
		else begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentCodeIn 
				FROM mAgentLevel vs WITH (NOLOCK)
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		end
	end
	else BEGIN

		Select sh.wLvlAgentCodeIn
		INTO #sShareList_IOUWarn
			From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') AS sh
		Where (sh.wLevel = @pShowLevel AND sh.wIsShare = 1 AND sh.wLvlAgentCodeIn = sh.wAgentCodeIn) 
		    
		if (@pAgentCodeIn = '') BEGIN
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel) 
				Select ag.wAgentCodeIn, ag.wLvlAgentCodeIn, ag.wAgentLevel
				From #sShareList_IOUWarn sh
				INNER JOIN mAgentLevel ag WITH (NOLOCK) ON ag.wLvlAgentCodeIn = sh.wLvlAgentCodeIn --2018-2-27 R#44694,OP#13401 Bug 借貸提示訊息問題,參考借貸提示順便改了借貸提示(海外/營運)
				Where (ag.wEffectYearMth <= @sYearMth And (ag.wExpireYearMth='' Or ag.wExpireYearMth >= @sYearMth))
					AND ((@pShowSubLevel = 'N' And ag.wAgentCodeIn = ag.wLvlAgentCodeIn) Or @pShowSubLevel In ('Y'))
		end
		else BEGIN
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
				SELECT ag.wAgentCodeIn, ag.wLvlAgentCodeIn, ag.wAgentLevel 
				From #sShareList_IOUWarn sh
				INNER JOIN mAgentLevel ag WITH (NOLOCK) ON ag.wLvlAgentCodeIn = sh.wLvlAgentCodeIn --2018-2-27 R#44694,OP#13401 Bug 借貸提示訊息問題,參考借貸提示順便改了借貸提示(海外/營運)
				Where (ag.wEffectYearMth <= @sYearMth And (ag.wExpireYearMth='' Or ag.wExpireYearMth >= @sYearMth))
					AND ((@pShowSubLevel = 'N' And ag.wAgentCodeIn = ag.wLvlAgentCodeIn And ag.wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y') And ag.wLvlAgentCodeIn = @pAgentCodeIn))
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
		/****************HKD start****************************************/
	------------正常數據(HKD)-------------------------------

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
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) 
		FROM cteAllSpecialIOUTran e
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
    if (@pShowOverDue IN ('Y', 'I')) begin
		-- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
		;WITH cteAllIOUPenalty AS 
  	     (
		    SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		    UNION ALL
		    SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     ),
		cteAllIOUPenaltySettle AS (
			SELECT wPenaltyRID, wAmount, wSettleRID FROM dbo.eIOUPenaltySettle AS eips
			UNION ALL
			SELECT wPenaltyRID, wAmount, wSettleRID FROM arch.vwIOUPenaltySettle AS vips
		)
		INSERT INTO #sIOUSettleList
			Select bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt, 
				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmount ELSE 0 END)),0) as wMthSetAmt
			From cteAllIOUPenaltySettle bs WITH (NOLOCK)
				inner join cteAllIOUPenalty m on m.RowID = bs.wSettleRID 
				inner join mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join mAgent ag WITH (NOLOCK) on m.wAgentCodeIn = ag.wAgentCodeIn
			Where (wYear < @sYear_CutOff Or (wYear = @sYear_CutOff And wMonth <=@sMonth_CutOff))
				AND m.wMType = @pMType
			Group by bs.wPenaltyRID;

		;WITH cteAllIOUPenalty AS 
  		    (
			SELECT wAgentCodeIn, RowID, wCurPenalty, wPeriodCodeIn, wCompNo, wIOURid, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate, wMType 
			FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			UNION ALL
			SELECT wAgentCodeIn, RowID, wCurPenalty, wPeriodCodeIn, wCompNo, wIOURid, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate, wMType 
			FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		    ),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)			
		INSERT INTO #sIOUPenaltyList
		Select ip.RowID as wPenaltyRID, e.wRefNo, 
				max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
				max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
						(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
				ip.wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
		From mSettlePeriod p WITH (NOLOCK)
			inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn				
			inner Join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn = ip.wAgentCodeIn
			inner join mSettlePeriod pg WITH (NOLOCK) on pg.wCompNo=ip.wCompNo --And pg.wCageCodeIn = ip.wCageCodeIn
			And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			--Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
			LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
			Left Join #sIOUSettleList s on s.wPenaltyRID = ip.RowID
			Left Join cteAllSpecialIOUTran e WITH (NOLOCK) on e.RowID = ip.wIOURid
		Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
			And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
			And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND ip.wMType = @pMType
			AND e.wType = @pMType
		Group by ip.RowID, e.wRefNo, ip.wCurPenalty
		Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0;

		;WITH cteAllIOUPenaltyDtl AS (
			SELECT i.wPenaltyRID, eipd.wIOURid, eipd.wCurPenalty, eipd.wYearMth
				FROM #sIOUPenaltyList i
				INNER JOIN dbo.eIOUPenaltyDtl AS eipd WITH (NOLOCK) ON i.wPenaltyRID = eipd.wPenaltyRID
				WHERE eipd.wType = 'D' AND eipd.wStatus = 'A'
			UNION ALL
			SELECT i.wPenaltyRID, vipd.wIOURid, vipd.wCurPenalty, vipd.wYearMth
					FROM #sIOUPenaltyList i
					INNER JOIN arch.vwIOUPenaltyDtl AS vipd WITH (NOLOCK) ON i.wPenaltyRID = vipd.wPenaltyRID
				WHERE vipd.wType = 'D' AND vipd.wStatus = 'A'
		)
		INSERT INTO #sIOUPenaltyDtl
		Select sd.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenalty) as wTotPenalty,
				Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)) as wMthPenalty,
				Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle
		From cteAllIOUPenaltyDtl sd
			Left Join #sIOUSettleList ss on ss.wPenaltyRID = sd.wPenaltyRID
		Group by sd.wPenaltyRID, sd.wIOURid;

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
			And s.wMType = @pMType
		Group by
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END),
			v.wAgentCodeInGrp, v.wAgentCodeIn, s.wIOURid, i.wRefNo		
--Select * from #sIOUPenalty Order by wIOURid, wRefNo; return; 

		-- Find Daily Penalty if show downline
		if (@pShowSubLevel IN ('Y', 'D')) begin
			Declare @sPrvCutOffDate datetime
			SET @sPrvCutOffDate = DATEADD(d, -1, @sCutOffDate);
			;With cteAllIOUPenalty AS 
  		     (
			   SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM dbo.eIOUPenalty AS eip
			   UNION ALL
			   SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM arch.vwIOUPenalty AS vip
		     ),
			cteAllIOUPenaltyDtl AS (
				 SELECT wIOURid, wDate, wCurPenalty, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd
				 UNION ALL
				 SELECT wIOURid, wDate, wCurPenalty, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd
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
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty From #sIOUPenalty
			Group by wIOURid
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wTotSetAmt,
			wAgentCodeIn, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType, wCurDateTime
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wTotSetAmt,
			wAgentCodeIn, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType, wCurDateTime
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty)
		Select 
			@sReportType, 'DD', 
			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
			DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName, 
			iou.wCageCodeIn, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE cg.wCName END) as wCageCName, 
			iou.RowId as wIOURid, iou.wRefNo, 
			(iou.wAmountHKD / @sBase) as wIOUAmt,
			(CASE WHEN iou.wTranType NOT IN ('TSO', 'CWO') THEN ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) AS wOutstandAmt,
			(CASE WHEN iou.wTranType = 'TSO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wTSAmt,
			(CASE WHEN iou.wTranType = 'CWO' THEN (iou.wAmountHKD/@sBase) ELSE 0 END) AS wCWAmt,
			(CASE WHEN iou.wTranType IN ('TSO', 'CWO') THEN 0 WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
			((datediff(day, CONVERT(date, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay,
			isnull(p.wTotMthPenalty,0)
		From
			cteAllSpecialIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join mCage cg on iou.wCageCodeIn =cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			LEFT join mLookup lk on iou.wSite = lk.wCode And lk.wType IN ('IOUSITE','F_GAMESITE')
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
		Where 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO','TSO','CWO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','TSO','CWO')
			AND (@pTranType = 'C' or @pShowOverDue = 'I' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))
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
			SUM(CASE WHEN wOutstandAmt <> 0 THEN i.wOutstandAmt ELSE 0 END) AS wTotOutstandAmt, 
			SUM(CASE WHEN wTSAmt <> 0 THEN i.wTSAmt ELSE 0 END) AS wTotTSAmt, 
			SUM(CASE WHEN wCWAmt <> 0 THEN i.wCWAmt ELSE 0 END) AS wTotCWAmt, 
			SUM(i.wOverDueAmt),
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN null ELSE MAX(i.wOverDueDay) END) as wMaxOverdueDay, 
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
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty From #sIOUPenalty
			Group by wIOURid
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wAgentCodeIn,
			wTotSetAmt, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wAmountHKD, wTranType, wAgentCodeIn,
			wTotSetAmt, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType 
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty)
		Select 
			@sReportType, 'DD', 
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) as wAgentCodeIn,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wCName ELSE ag.wCName END) as wAgentName,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wTelSMS ELSE ag.wTelSMS END) as wAgentTelSMS,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort1 ELSE ag.wSort1 END) as wSort1,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort2 ELSE ag.wSort2 END) as wSort2,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort3 ELSE ag.wSort3 END) as wSort3,
			(CASE WHEN @pShowOverDue ='Y' THEN @sCutOffDate ELSE Convert(date, iou.wCheckOutDateTime) END) as wCutOffDate,
			DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName, 
			iou.wCageCodeIn, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE cg.wCName END) as wCageName, 
			iou.RowId as wIOURid, iou.wRefNo, 
			(CASE WHEN @pTranType = 'O' AND @pShowOverDue = 'I' AND iou.wStatus <> 'O' THEN 0 else iou.wAmountHKD END / @sBase) as wIOUAmt,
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
			cteAllSpecialIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
			LEFT join mLookup lk on iou.wSite = lk.wCode And lk.wType IN ('IOUSITE','F_GAMESITE')
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
		WHERE 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO','TSO','CWO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','TSO','CWO')
			AND (@pTranType = 'C' or @pShowOverDue = 'I' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))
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
			 wDnIOUAmt, wDnOutstandAmt, wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty, wCompName, wCageCName,wCageCodeIn)
		Select 
			@sReportType, 'D', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate, MAX(i.wOverdueDay),
			i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt), 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverDueDay) END) as wDnMaxOverdueDay,
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wDnPenalty,
			i.wCompName, i.wCageCName, i.wCageCodeIn
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wDnAgentCodeIn=i.wDnAgentCodeIn
		Where i.wRecType = 'DD'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3,
				 i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wCompName, i.wCageCodeIn,i.wCageCName, i.wDnSort1, i.wDnSort2, i.wDnSort3

		-----------------------------------------------------------------------------------------------
		-- (H) Detail of Share (group all downline agent)
		-- Need to Update Daily, Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty
			Group by wAgentCodeIn
		)
		, cteAllCreditTran AS (
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		, TmpCreditList as (
			Select c.wAgentCodeIn, isnull(c.wMasterCasinoCreditAmt,0)/@sBase as wMasterCasinoCreditAmt
				From cteAllCreditTran c
				Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate) AND (c.wCurrCode = 'HKD') --2018-02-27 這裡的wCurrCode要用港幣，參考GetIOUWarnListRollex						
		)
		, TmpMthInterestList as (
			SELECT ct.wAgentCodeIn,	SUM(isnull(wAmount,0) * (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END))/@sBase as wMthInterestAmt
				FROM #sAllCapitalTran ct 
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
	
		
 -------------End 正常數據(HKD)-------------------------
/****************End HKD ****************************************/


/**********多貨幣數據 Start***********************/
-- Get Return IOU List after the cutoffDate
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCurrCode, wCheckOutDateTime, wType 
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCurrCode, wCheckOutDateTime, wType  
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock) WHERE @sUseArchSpecialIOUTran = 'Y'
	)
    Insert into #sAfterRtnList_MC(wTranType,wRefNo,wAgentCodeIn,wAfterSettleAmt,wCurrCode)
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD),wCurrCode From cteAllSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--Convert(date, e.wCurDateTime) > @pDate
			Convert(date, e.wCheckOutDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (e.wType = @pMType)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn,e.wCurrCode
--Select * from #sAfterRtnList order by wRefNo
--select * from #sTmpLevelList Where wAgentCodeIn <> wAgentCodeInGrp
    ---------------------------------------------------------------------
    if (@pShowOverDue IN ('Y','I')) begin
		-- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
	 ;With cteAllIOUPenalty AS 
      (
		SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType, wCurPenalty, wCurrCode, wCompNo, wIOURid, wActionType, 
		wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType, wCurPenalty, wCurrCode, wCompNo, wIOURid, wActionType, 
		wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
      ),
	 cteAllIOUPenaltyDtl AS (
		   SELECT wIOURid, wCurPenalty, wYearMth, wPenaltyRID, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd WITH (NOLOCK)
		   UNION ALL
		   SELECT wIOURid, wCurPenalty, wYearMth, wPenaltyRID, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd WITH (NOLOCK)
	 ),
	 cteAllIOUPenaltySettle AS (
		   SELECT wPenaltyRID, wAmount, wCurrCode, wSettleRID FROM dbo.eIOUPenaltySettle AS eips WITH (NOLOCK)
		   UNION ALL
		   SELECT wPenaltyRID, wAmount, wCurrCode, wSettleRID FROM arch.vwIOUPenaltySettle AS vips WITH (NOLOCK)
	 ),
	 cteAllSpecialIOUTran AS (
				SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
				UNION ALL
				SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	 ),
	 TmpIOUSettleList as (
			Select bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt, 
				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmount ELSE 0 END)),0) as wMthSetAmt,bs.wCurrCode
			From cteAllIOUPenaltySettle bs
				inner join cteAllIOUPenalty m on m.RowID = bs.wSettleRID 
				inner join mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join mAgent ag WITH (NOLOCK) on m.wAgentCodeIn = ag.wAgentCodeIn
			Where (wYear < @sYear_CutOff Or (wYear = @sYear_CutOff And wMonth <=@sMonth_CutOff))
				AND m.wMType = @pMType
			Group by bs.wPenaltyRID,bs.wCurrCode
			)
			, TmpIOUPenaltyList as (
			Select ip.RowID as wPenaltyRID, e.wRefNo, 
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
							(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
				   ip.wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt, ip.wCurrCode
			From mSettlePeriod p WITH (NOLOCK)
				inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn				
				inner Join mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join mSettlePeriod pg WITH (NOLOCK) on pg.wCompNo=ip.wCompNo --AND pg.wCageCodeIn = ip.wCageCodeIn
				And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				--Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
				LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
				Left Join #sIOUSettleList s on s.wPenaltyRID = ip.RowID
				Left Join cteAllSpecialIOUTran e WITH (NOLOCK) on e.RowID = ip.wIOURid
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ip.wMType = @pMType
				AND e.wType = @pMType
			Group by ip.RowID, e.wRefNo, ip.wCurPenalty, ip.wCurrCode
			Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0
			)
			, TmpIOUPenaltyDtl as (
			Select i.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenalty) as wTotPenalty,
				   Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)) as wMthPenalty,
				   Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle
				   ,i.wCurrCode
			From TmpIOUPenaltyList i
				Left join cteAllIOUPenaltyDtl sd on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
				Left Join #sIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
			Where sd.wStatus = 'A'
			Group by i.wPenaltyRID, sd.wIOURid,i.wCurrCode
			)
	     Insert into #sIOUPenalty_MC
			Select 				
				(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END) as wAgentCodeIn,
				v.wAgentCodeInGrp as wDnAgentCodeIn, v.wAgentCodeIn as wDnAgentCodeInOrg,				
				s.wIOURid, i.wRefNo, 
				sum((CASE WHEN (@pShowSubLevel IN ('Y', 'D') or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(i.wCurPenalty,0) - ISNULL(i.wSettleAmt,0) ELSE 0 END))/@sBase as wDnTotPenalty,
				sum((CASE WHEN (@pShowSubLevel IN ('Y', 'D') or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(sd.wMthPenalty,0)-ISNULL(sd.wMthSettle,0) ELSE 0 END))/@sBase as wDnMthPenalty
				,i.wCurrCode
			From TmpIOUPenaltyList i
				inner Join cteAllIOUPenalty s on s.RowID = i.wPenaltyRID
				Left Join #sIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
				inner join #sTmpLevelList v on v.wAgentCodeIn= i.wAgentCodeIn_IOU
			Where (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And s.wMType = @pMType
			Group by
				(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END),
				v.wAgentCodeInGrp, v.wAgentCodeIn, s.wIOURid, i.wRefNo, i.wCurrCode	
--Select * from #sIOUPenalty Order by wIOURid, wRefNo; return; 

		-- Find Daily Penalty if show downline
		if (@pShowSubLevel IN ('Y', 'D')) begin
			--Declare @sPrvCutOffDate datetime
			SET @sPrvCutOffDate = DATEADD(d, -1, @sCutOffDate);
			;With cteAllIOUPenalty AS 
		     (
			   SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM dbo.eIOUPenalty AS eip
			   UNION ALL
			   SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM arch.vwIOUPenalty AS vip
		     ),
			cteAllIOUPenaltyDtl AS (
				 SELECT wIOURid, wDate, wCurPenalty, wCurrCode, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd
				 UNION ALL
				 SELECT wIOURid, wDate, wCurPenalty, wCurrCode, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd WITH (NOLOCK)
			),
			cteAllSpecialIOUTran AS (
				SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType, wTranType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
				UNION ALL
				SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll, wType, wTranType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
			),
			TmpIOUPenaltyDaily as (
				Select d.wIOURid, isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wPrvDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wCurDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase -
					isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wDayPenalty
					,d.wCurrCode
				From cteAllIOUPenaltyDtl d
				inner join cteAllIOUPenalty i on i.wIOURid = d.wIOURid
				Where d.wDate In (@sCutOffDate, @sPrvCutOffDate) And d.wType='D' And d.wStatus ='A'
					  And i.wDisable_Current != 1 And i.wDisable_Permanent != 1 
					  And i.wMType = @pMType
				Group by d.wIOURid,d.wCurrCode
			)
			Insert into #sIOUPenalty_CurDate_MC			
				Select v.wLvlAgentCodeIn as wAgentCodeIn, SUM(p.wDayPenalty), p.wCurrCode
					   -- ag.wAgentCodeIn as wDnAgentCodeIn, i.wAgentCodeIn as wDnAgentCodeInOrg, p.wIOURid, wDayPenalty
				From TmpIOUPenaltyDaily p
					inner join cteAllSpecialIOUTran i on i.RowID = p.wIOURid
					inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn 
					inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
					Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Where p.wDayPenalty > 0
					  And (i.wTranType In ('IO','CIO','TSO','CWO') or  
						  (i.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
					  And (i.wType = @pMType)
				Group by v.wLvlAgentCodeIn, p.wCurrCode	
--Select * from #sIOUPenalty_CurDate					  
		end
	end
    ---------------------------------------------------------------------
    if @pShowLevel = 0 begin	-- Show Agent		
	--***********(DD_C) Detail of iou wCurrCode 多貨幣************************
		;With TmpTotPenalty as (
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty, wCurrCode From #sIOUPenalty_MC
			Group by wIOURid, wCurrCode
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wTranType, wAgentCodeIn,
			wTotSetAmt, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType, wAmount, wCurrCode
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wTranType, wAgentCodeIn,
			wTotSetAmt, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType, wAmount, wCurrCode
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty
			 ,wCurrCode)
		Select 
			@sReportType, 'DD_MC', 
			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, iou.wCheckOutDateTime) END) as wCutOffDate, 
			DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName,  
			iou.wCageCodeIn, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE cg.wCName END) as wCageCName,iou.RowId as wIOURid, iou.wRefNo, 
			(iou.wAmount / @sBase) as wIOUAmt,
			(CASE WHEN iou.wTranType NOT IN ('TSO', 'CWO') THEN ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) AS wOutstandAmt,
			(CASE WHEN iou.wTranType = 'TSO' THEN (iou.wAmount/@sBase) ELSE 0 END) AS wTSAmt,
			(CASE WHEN iou.wTranType = 'CWO' THEN (iou.wAmount/@sBase) ELSE 0 END) AS wCWAmt,
			(CASE WHEN iou.wTranType IN ('TSO', 'CWO') THEN 0 WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN
					((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
			((datediff(day, CONVERT(date, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay,
			isnull(p.wTotMthPenalty,0),iou.wCurrCode
		From
			cteAllSpecialIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			LEFT join mLookup lk on iou.wSite = lk.wCode And lk.wType IN ('IOUSITE','F_GAMESITE')
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID AND p.wCurrCode = iou.wCurrCode
		Where 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO','TSO','CWO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','TSO','CWO')
			AND (@pTranType = 'C' or @pShowOverDue = 'I' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))
			AND Convert(date, iou.wCheckOutDateTime) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			And (iou.wType = @pMType)
			AND (@pMType != 'F' OR (isNull(iou.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE')))
		/*****************end (DD_C) Detail of iou  wCurrCode多貨幣***********************************/
		-----------------------------------------------------------------------------------------------------					
		/**********start H wCurrCode********************************/
		-- (H_C) Detail of agent (group all iou,wCurrCode)
		-- Need to Update Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty, wCurrCode From #sIOUPenalty_MC
			Group by wAgentCodeIn, wCurrCode
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotTSAmt, wTotCWAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wTotPenalty
			 ,wCurrCode)
		Select 
			@sReportType, 'H_MC', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,
			SUM(i.wIOUAmt), 
			SUM(CASE WHEN wOutstandAmt <> 0 THEN i.wOutstandAmt ELSE 0 END) AS wTotOutstandAmt, 
			SUM(CASE WHEN wTSAmt <> 0 THEN i.wTSAmt ELSE 0 END) AS wTotTSAmt, 
			SUM(CASE WHEN wCWAmt <> 0 THEN i.wCWAmt ELSE 0 END) AS wTotCWAmt, 
			SUM(i.wOverDueAmt),
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN null ELSE MAX(i.wOverDueDay) END) as wMaxOverdueDay, 
			null as wCurMthPenalty,
			--(CASE WHEN @pShowOverDue ='N' THEN null ELSE SUM(i.wPenalty) END) as wCurMthPenalty, 
			(CASE WHEN @pShowOverDue ='N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty,
			i.wCurrCode
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn	 AND p.wCurrCode = i.wCurrCode		
		Where i.wRecType = 'DD_MC'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, i.wCurrCode
 --select '#sIOUWarnList', * from #sIOUWarnList; return;	
 	/*****************end H wCurrCode***********************************/
	end		--- Show Share
    else begin
		-- (DD_MC) Detail of iou
		;With TmpTotPenalty as (
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty,wCurrCode From #sIOUPenalty_MC
			Group by wIOURid,wCurrCode
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wTranType, wAgentCodeIn,
			wTotSetAmt, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType, wAmount, wCurrCode, wAmountHKD
			FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wCheckOutDateTime, wCreditDay, wCompNo, wCageCodeIn, wRefNo, wTranType, wAgentCodeIn,
			wTotSetAmt, wSite, wUpdBy, wAgentCodeInRoll, wStatus, wLastSettleDate, wType, wAmount, wCurrCode, wAmountHKD
			FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wTSAmt, wCWAmt, wOverDueAmt, wOverdueDay, wPenalty,
			 wCurrCode)
		Select 
			@sReportType, 'DD_MC', 
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) as wAgentCodeIn,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wCName ELSE ag.wCName END) as wAgentName,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wTelSMS ELSE ag.wTelSMS END) as wAgentTelSMS,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort1 ELSE ag.wSort1 END) as wSort1,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort2 ELSE ag.wSort2 END) as wSort2,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort3 ELSE ag.wSort3 END) as wSort3,
			(CASE WHEN @pShowOverDue in ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, iou.wCheckOutDateTime) END) as wCutOffDate,
			DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE comp.wCName END) as wCompName, 
			iou.wCageCodeIn, (CASE WHEN @pMType='F' THEN lk.wTitle ELSE cg.wCName END) as wCageCName, 
			iou.RowId as wIOURid, iou.wRefNo, (CASE WHEN @pTranType = 'O' AND @pShowOverDue = 'I' AND iou.wStatus <> 'O' THEN 0 else iou.wAmountHKD END / @sBase) as wIOUAmt,
			(CASE WHEN iou.wTranType NOT IN ('TSO', 'CWO') THEN ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) AS wOutstandAmt,
			(CASE WHEN iou.wTranType = 'TSO' THEN (iou.wAmount/@sBase) ELSE 0 END) AS wTSAmt,
			(CASE WHEN iou.wTranType = 'CWO' THEN (iou.wAmount/@sBase) ELSE 0 END) AS wCWAmt,
			--((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN iou.wTranType IN ('TSO', 'CWO') THEN 0 WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN
					((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,			
			--(CASE WHEN (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN   
			--		((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,	
			((datediff(day, CONVERT(date, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay) as wOverdueDay,
			isnull(p.wTotMthPenalty,0) as wPenlty,
			iou.wCurrCode
		FROM
			cteAllSpecialIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
			LEFT join mLookup lk on iou.wSite = lk.wCode And lk.wType IN ('IOUSITE','F_GAMESITE')
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID AND p.wCurrCode = iou.wCurrCode
		WHERE 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO','TSO','CWO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','TSO','CWO')
			AND (@pTranType = 'C' or @pShowOverDue = 'I' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))
			AND Convert(date, iou.wCheckOutDateTime) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
--Select * from #sTmpLevelList Where wAgentCodeIn='9000028847';	
			AND iou.wType = @pMType
			AND (@pMType != 'F' OR (isNull(iou.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE')))

		----------------------------------------------------------------------------------------------
		/*********D wCurrCode**************************************************************/
		-- (D_MC) Detail of downline agent (group all iou)
		;With TmpTotPenalty as (
			Select wDnAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty,wCurrCode From #sIOUPenalty_MC
			Group by wDnAgentCodeIn, wCurrCode
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, wMaxOverdueDay,
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3,
			 wDnIOUAmt, wDnOutstandAmt, wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty, --wCompName, wCageCName,2017-04-10,不分公司
			 wCurrCode)
		Select 
			@sReportType, 'D_MC', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate, MAX(i.wOverdueDay),
			i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt), 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverDueDay) END) as wDnMaxOverdueDay,
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wDnPenalty,
			--i.wCompName, i.wCageCName, 2017-04-10,不分公司
			i.wCurrCode
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wDnAgentCodeIn=i.wDnAgentCodeIn AND p.wCurrCode = i.wCurrCode
		Where i.wRecType = 'DD_MC'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3,
				 i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3, i.wCurrCode
	/**************End D wCurrCode*************************************************************/

		-----------------------------------------------------------------------------------------------
		-- (H wCurrCode) Detail of Share (group all downline agent)
		-- Need to Update Daily, Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty,wCurrCode From #sIOUPenalty_MC
			Group by wAgentCodeIn,wCurrCode
		)
		, cteAllCreditTran AS (
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		, TmpCreditList as (
			Select c.wAgentCodeIn, MAX(isnull(c.wMasterCasinoCreditAmt,0)/@sBase) as wMasterCasinoCreditAmt, c.wCurrCode
				From cteAllCreditTran c
				Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate)
				GROUP BY c.wAgentCodeIn,c.wCurrCode	--2018-2-27 R#44694,OP#13401 Bug 借貸提示訊息問題,參考借貸提示順便改了借貸提示(海外/營運)				
		)
		, TmpMthInterestList as (
			SELECT ct.wAgentCodeIn,	SUM(isnull(wAmount,0) * (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END))/@sBase as wMthInterestAmt,
					wCurrCode
				FROM #sAllCapitalTran ct 
				WHERE (wDate<=@sCutOffDate) And wType ='M'
				Group by wAgentCodeIn,wCurrCode
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wCurDatePenalty, wTotPenalty, wMasterCasinoCreditAmt, wMthInterestAmt,
			 wCurrCode)
		Select 
			@sReportType, 'H_MC', 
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
			,i.wCurrCode
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn AND p.wCurrCode = i.wCurrCode
			Left Join TmpCreditList cr on cr.wAgentCodeIn=i.wAgentCodeIn AND cr.wCurrCode = i.wCurrCode
			Left Join TmpMthInterestList mi on mi.wAgentCodeIn=i.wAgentCodeIn AND mi.wCurrCode = i.wCurrCode
			Left Join #sIOUPenalty_CurDate_MC pc on pc.wAgentCodeIn=i.wAgentCodeIn	AND pc.wCurrCode = i.wCurrCode		
		Where i.wRecType = 'D_MC'
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, i.wCurrCode
		/**********End H wCurrCode************************************************/
	
	End
--Select * from #sIOUWarnList where wRecType = 'D';

/***********End 多貨幣數據***********************************/

--Select * from #sIOUWarnList where wRecType = 'D';

	-------------------------------------------------------------------------------------------------------------
	-- Generate SMS Message
	if @pGenSMS = 'Y' begin
		Declare @sTemplate_Hdr nvarchar(1000), @sTemplate_Dtl nvarchar(1000),@sTemplate_Hdr_Eng nvarchar(1000), @sTemplate_Dtl_Eng nvarchar(1000), @sSMS nvarchar(MAX), @sSMS_Dtl nvarchar(4000), @sSMS_DtlTmp nvarchar(4000)
		Declare @sTemplate_MultiCurrAmt nvarchar(1000),@sTemplate_MultiCurrAmt_Eng nvarchar(1000),@sSMS_MultiCurrAmt nvarchar(4000),@sSMS_MultiCurrAmtTmp nvarchar(4000),
				@sTemplate_Dtl_MultiCurrAmt nvarchar(1000),@sTemplate_Dtl_MultiCurrAmt_Eng nvarchar(1000),@sSMS_Dtl_MultiCurrAmt nvarchar(4000),@sSMS_Dtl_MultiCurrAmtTmp nvarchar(4000),
				@sTemplate_MultiCurrAmt_Other nvarchar(1000), @sTemplate_MultiCurrAmt_Other_Eng nvarchar(1000),@sSMS_MultiCurrAmt_Other nvarchar(4000),@sSMS_MultiCurrAmtTmp_Other nvarchar(4000);
		Declare @sTemplate_MC_OsAmt nvarchar(1000),@sTemplate_MC_OsAmt_Eng nvarchar(1000), @sSMS_MC_OsAmt nvarchar(4000),@sSMS_MC_OsAmtTmp nvarchar(4000),
				@sTemplate_MC_DebtAmt nvarchar(1000),@sTemplate_MC_DebtAmt_Eng nvarchar(1000), @sSMS_MC_DebtAmt nvarchar(4000),@sSMS_MC_DebtAmtTmp nvarchar(4000),
				@sTemplate_MC_DueAmt nvarchar(1000),@sTemplate_MC_DueAmt_Eng nvarchar(1000),@sSMS_MC_DueAmt nvarchar(4000),@sSMS_MC_DueAmtTmp nvarchar(4000),
				@sTemplate_MC_FreezeAmt nvarchar(1000), @sTemplate_MC_FreezeAmt_Eng nvarchar(1000),@sSMS_MC_FreezeAmt nvarchar(4000),@sSMS_MC_FreezeAmtTmp nvarchar(4000),
				@sTemplate_MC_CreditAmt nvarchar(1000),@sTemplate_MC_CreditAmt_Eng nvarchar(1000),@sSMS_MC_CreditAmt nvarchar(4000),@sSMS_MC_CreditAmtTmp nvarchar(4000),
				@sTemplate_MC_DatePenalty nvarchar(1000),@sTemplate_MC_DatePenalty_Eng nvarchar(1000),@sSMS_MC_DatePenalty nvarchar(4000),@sSMS_MC_DatePenaltyTmp nvarchar(4000),
				@sTemplate_MC_MthPenalty nvarchar(1000),@sTemplate_MC_MthPenalty_Eng nvarchar(1000),@sSMS_MC_MthPenalty nvarchar(4000),@sSMS_MC_MthPenaltyTmp nvarchar(4000),
				@sTemplate_MC_InterestAmt nvarchar(1000),@sTemplate_MC_InterestAmt_Eng nvarchar(1000),@sSMS_MC_InterestAmt nvarchar(4000),@sSMS_MC_InterestAmtTmp nvarchar(4000),
				@sTemplate_Dtl_MC_OsAmt nvarchar(1000),@sTemplate_Dtl_MC_OsAmt_Eng nvarchar(1000),@sSMS_Dtl_MC_OsAmt nvarchar(4000),@sSMS_Dtl_MC_OsAmtTmp nvarchar(4000),
				@sTemplate_Dtl_MC_DueAmt nvarchar(1000),@sTemplate_Dtl_MC_DueAmt_Eng nvarchar(1000),@sSMS_Dtl_MC_DueAmt nvarchar(4000),@sSMS_Dtl_MC_DueAmtTmp nvarchar(4000),
				@sTemplate_Dtl_MC_Penalty nvarchar(1000),@sTemplate_Dtl_MC_Penalty_Eng nvarchar(1000),@sSMS_Dtl_MC_Penalty nvarchar(4000),@sSMS_Dtl_MC_PenaltyTmp nvarchar(4000);
		Declare @sPrvDate datetime
		Declare @cReportType nvarchar(20), @cAgentCode nvarchar(20), @cAgentCodeIn varchar(14), @cAgentCode_Display nvarchar(30), @cIOUDateStr varchar(10), @cOverDueAmt NUMERIC(18,4), @cMaxOverDueDay int, 
				@cDueDateStr varchar(10), @cLineGrp nvarchar(10), @cWrittenLang varchar(50), @cCutOffDateStr varchar(10) , @cTotPenalty NUMERIC(18,4), @cShareGrp nvarchar(10),
				@cFreezeAmt NUMERIC(18,4), @cMasterCasinoCreditAmt NUMERIC(18,4), @cMthInterestAmt NUMERIC(18,4), @cBadDebtAmt NUMERIC(18,4), @cCurDatePenalty NUMERIC(18,4),
				@cCurMthPenalty NUMERIC(18,4)
		Declare @cMultiCurr_OutstandAmt NUMERIC(18,4), @cMultiCurr_CurrCodeName nvarchar(20),@cMultiCurr_CurrCodeName_Eng nvarchar(20),
				@cMultiCurr_Amt NUMERIC(18,4), @cMultiCurr_Penalty NUMERIC(18,4), @cMultiCurr_Day int;
		DECLARE @cMultiCurr_OsAmt NUMERIC(18,4), @cMultiCurr_DebtAmt NUMERIC(18,4),@cMultiCurr_DueAmt NUMERIC(18,4),
				@cMultiCurr_FreezeAmt NUMERIC(18,4), @cMultiCurr_CreditAmt NUMERIC(18,4),@cMultiCurr_DatePenalty NUMERIC(18,4),
				@cMultiCurr_MthPenalty NUMERIC(18,4), @cMultiCurr_InterestAmt NUMERIC(18,4);
		Declare @cDnAgentCode nvarchar(20), @cDnAgentCode_Display nvarchar(30), @cDnAgentCName nvarchar(30),@cDnAgentEName nvarchar(40), @cDnIOUDateStr varchar(10), @cDnIOUAmt NUMERIC(18,4), @cDnOutstandAmt NUMERIC(18,4), @cDnOverDueAmt NUMERIC(18,4),
				@cMaxDnOverdueDay int, @cDnPenalty NUMERIC(18,4),@cIOUAmt NUMERIC (18,4)
		Declare @cCompName nvarchar(30), @cRefNo varchar(15), @cOutStandAmt NUMERIC(18,4), @cTSAmt NUMERIC(18,4), @cCWAmt NUMERIC(18,4), @cOverDueDay int, @cPenalty NUMERIC(18,4)	
		Declare @cCageCName nvarchar(30), @cCageEName nvarchar(30)
		Declare @sCompanyGrpName nvarchar(30), @sCompanyGrpId varchar(30), @sPenaltyDecPls int, @sCompanyGrpName_ENG nvarchar(30)
		Declare @sAcctPhoneNo_LineA varchar(50), @sAcctPhoneNo_LineOther varchar(50), @sDeptmentName nvarchar(40),@sDeptmentName_Eng nvarchar(40)
		Select @sCompanyGrpName = wValue from mSysTable Where wItemCode ='COMPANY_GROUP'
		Select @sCompanyGrpId = wValue from mSysTable Where wItemCode ='COMPANY_GROUP_ID'
		Select @sCompanyGrpName_ENG = wValue from mSysTable Where wItemCode ='COMPANY_GROUP_ENG'
		SET @sPenaltyDecPls = 4;
		SET @sAcctPhoneNo_LineA = '';
		SET @sAcctPhoneNo_LineOther = '';
		if (@sCompanyGrpId = 'SUNCITY' And @pLineGrp = '') begin
			-- SET @sCompanyGrpName = @sCompanyGrpName;
			SET @sPenaltyDecPls = 1;
			IF (@pMType = 'Y') BEGIN	-- 營運
				SET @sAcctPhoneNo_LineA = '+85362390111';
				SET @sAcctPhoneNo_LineOther = '+85362390111';
				SET @sCompanyGrpName = '';
				SET @sCompanyGrpName_ENG = '';
				SET @sDeptmentName = N'營運簽賬查詢熱線';
				SET @sDeptmentName_Eng = 'Hotline'
			END
			ELSE BEGIN
				SET @sAcctPhoneNo_LineA = '+85388911282';
				SET @sAcctPhoneNo_LineOther = '+85388911282';
				SET @sDeptmentName = N'中央信貸部';
				SET @sDeptmentName_Eng = 'Central Credit Hotline: ';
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
									 N'<wCageCName>-<wAgentCode> 簽賬共 <MULTI_CURR_AMT>' + char(13) + '<wTSDtl><wCWDtl>' +
									 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上10:00至晚上7:30';
				--<wTotOutstandAmt> 萬
				Set @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOutstandAmt> 萬'; 

				-- ENG Version
				Set @sTemplate_Hdr_Eng = N'This is to inform you that ' +
									 (CASE WHEN @pOverDueDays is NULL THEN N'today you have overdue <wMType> ' WHEN @pOverDueDays = 0 THEN N'today you have overdue <wMType> ' 
									 ELSE N'you will have <wMType> overdue <wOverDueDays> days later ' END) + N'(by <wWarnDate>): ' + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
									 N'The balance of <wCageCName>-<wAgentCode> is <MULTI_CURR_AMT>' + char(13) + '<wCWDtl>' +
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 ';

									 --  <wTotOutstandAmt> 萬
				Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOutstandAmt> million(s).,';
			end
			else begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>' + N'您的下線' + 
									 (CASE  WHEN @pOverDueDays is NULL THEN N'今天到期'WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'<wMType>簽賬提示: ' + char(13) + 
								     N'<SMS_DETAIL>' +
									 (CASE WHEN @pOverDueDays is null THEN N'' WHEN @pOverDueDays = 0 THEN N'' ELSE N'於<wDueDate>到期' + char(13) END) +
									 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上10:00至晚上7:30'
				Set @sTemplate_Dtl = N'<wCageCName>-<wDnAgentCode> <wDnAgentCName> 簽賬共 <DTL_MULTI_CURR_AMT>,'
				--<wDnOutstandAmt> 萬
				Set @sTemplate_Dtl_MultiCurrAmt = N'<wCurrCodeName> <wDnOutstandAmt> 萬';

				-- ENG Version
				Set @sTemplate_Hdr_Eng = N'This is to inform you that your sub-agent ' + 
									 (CASE WHEN @pOverDueDays is NULL THEN N'today have <wMType> ' WHEN @pOverDueDays = 0 THEN N'today have <wMType> ' ELSE N'will have <wMType> <wOverDueDays> days later ' END) + N'(by <wWarnDate>): ' + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
								     N'<SMS_DETAIL>' +
									 (CASE WHEN @pOverDueDays is null THEN N'expire on <wDueDate>' WHEN @pOverDueDays = 0 THEN N'expire on <wDueDate>' ELSE N'and will be expired on <wDueDate>' END) + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 '
				Set @sTemplate_Dtl_Eng = N'<wCageCName>-<wDnAgentCode> <wDnAgentCName> have <DTL_MULTI_CURR_AMT>'
				 --<wDnOutstandAmt> 萬
				Set @sTemplate_Dtl_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wDnOutstandAmt> marker(s),';
			end
			-- Generate
			DECLARE smscursor CURSOR FOR
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOutstandAmt, ABS(s.wTotTSAmt), ABS(s.wTotCWAmt),
					   isnull(s.wMaxOverdueDay,0) * (CASE WHEN s.wMaxOverdueDay <0 THEN -1 ELSE 1 END) as wMaxOverdueDay, 
					   convert(varchar(10), s.wDueDate,112) as wDueDateStr, m.wLineGrp, s.wCageCName , m.wWrittenLang, m.wAgentCode_Display, ISNULL(ca.wEName,'')
				From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn left join mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wCageCName, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cTSAmt, @cCWAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cCageCName, @cWrittenLang, @cAgentCode_Display, @cCageEName
			WHILE @@FETCH_STATUS = 0
			BEGIN

				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCageCName>', isnull(@cCageCName,''))
					Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
					Set @sSMS = REPLACE(@sSMS, '<wWarnDate>', isnull(substring(@sCutOffDateStr,5,2)+N'月'+
				  													 substring(@sCutOffDateStr,7,2)+N'日',''))
					--if (@pOverDueDays != null and @pOverDueDays != 0) begin
					if (@pOverDueDays is not null and @pOverDueDays != 0) begin
						Set @sSMS = REPLACE(@sSMS, '<wOverDueDays>', cast(abs(@pOverDueDays) as varchar))
					end
					Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
					--Select @sSMS; return;
					Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(substring(@cIOUDateStr,5,2)+N'月'+
																	substring(@cIOUDateStr,7,2)+N'日',''))
					--轉為多貨幣顯示 @ Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
					IF (@cTSAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', N'暫存共 '+ dbo.FormatNumber(@cTSAmt, default, default) +N' 萬' + char(13))	END
						ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', '') END
					IF (@cCWAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'客人未取共 '+ dbo.FormatNumber(@cCWAmt, default, default) +N' 萬' + char(13))	END
						ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
					Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
					Set @sSMS = REPLACE(@sSMS, '<wDueDate>', isnull(substring(@cDueDateStr,5,2)+N'月'+
																	substring(@cDueDateStr,7,2)+N'日',''))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				end
				else begin
					Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wCageCName>', isnull(@cCageEName,''))
					Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode_Display,''))
					Set @sSMS = REPLACE(@sSMS, '<wWarnDate>', isnull(CONVERT(VARCHAR(10),cast(@sCutOffDateStr AS DATE), 103),'')) 
					--if (@pOverDueDays != null and @pOverDueDays != 0) begin
					if (@pOverDueDays is not null and @pOverDueDays != 0) begin
						Set @sSMS = REPLACE(@sSMS, '<wOverDueDays>', cast(abs(@pOverDueDays) as varchar))
					end
					Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'markes(s) signed oversea' WHEN @pMType = 'Y' THEN N'YS marker(s)' ELSE '' END))	
					--Select @sSMS; return;
					Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(CONVERT(VARCHAR(10),cast(@cIOUDateStr AS DATE), 103),'')) 
					--轉為多貨幣顯示 @ Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
					SET @sSMS = REPLACE(@sSMS, '<wTSDtl>', '')
					IF (@cTSAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'available funds '+ dbo.FormatNumber(@cCWAmt / 100, default, default) +N' million(s)' + char(13))	END
						ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
					Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
					Set @sSMS = REPLACE(@sSMS, '<wDueDate>', isnull(CONVERT(VARCHAR(10),cast(@cDueDateStr AS DATE), 103),'')) 
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				end
				 --轉為多貨幣顯示
				if @pShowSubLevel = 'N' begin
					SET @sSMS_MultiCurrAmt = '';
					DECLARE sms_osamt_cursor CURSOR FOR
						SELECT s.wTotOutstandAmt, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
							From #sIOUWarnList s LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
							WHERE wRecType = 'H_MC' AND s.wAgentCodeIn = @cAgentCodeIn;
					OPEN sms_osamt_cursor
					FETCH NEXT FROM sms_osamt_cursor INTO  @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
					WHILE @@FETCH_STATUS = 0
					BEGIN
						if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') begin -- Checking agent main lang for sms format
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sTemplate_MultiCurrAmt,'<wTotOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OutstandAmt, default, default));
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
						end
						else begin
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sTemplate_MultiCurrAmt_Eng,'<wTotOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OutstandAmt / 100, default , default));
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);
						end
						SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + ' ' + @sSMS_MultiCurrAmtTmp;

						FETCH NEXT FROM sms_osamt_cursor INTO  @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
					END

					CLOSE sms_osamt_cursor;
					DEALLOCATE sms_osamt_cursor;
					SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT>',@sSMS_MultiCurrAmt);
				end
					-----end多貨幣顯示-----------------------------------
				------------------------------------------------------------------------------------------------------------
				else if @pShowSubLevel IN ('Y', 'D') begin	
					Set @sSMS_Dtl = '';				
					DECLARE smsdtlcursor CURSOR FOR				
						Select s.wCageCName, s.wDnAgentCode, s.wDnAgentName, convert(varchar(10), s.wCutOffDate,112), s.wDnOutstandAmt, ca.wEName , m.wEName , m.wAgentCode_Display
						From #sIOUWarnList s inner join dbo.mAgent m ON m.wAgentCodeIn = s.wDnAgentCodeIn inner join dbo.mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
						Where wRecType = 'D' And wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
					OPEN smsdtlcursor;
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt ,@cCageEName, @cDnAgentEName, @cDnAgentCode_Display
					WHILE @@FETCH_STATUS = 0
					BEGIN
						if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') begin
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', isnull(@cCageCName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')					
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnIOUDate>', isnull(substring(@cDnIOUDateStr,5,2)+N'月'+
																						substring(@cDnIOUDateStr,7,2)+N'日',''))
						end
						else begin
							Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wCageCName>', isnull(@cCageEName, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCode>', isnull(@cDnAgentCode_Display, ''))

							--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
							--	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')
							
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnIOUDate>', isnull(CONVERT(VARCHAR(10),cast(@cDnIOUDateStr AS DATE), 103),''))
						end
						--轉為多語言  @ Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
										--轉為多貨幣顯示
						SET @sSMS_Dtl_MultiCurrAmt = '';
						DECLARE sms_dtl_osamt_cursor CURSOR FOR
							SELECT s.wDnOutstandAmt, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
								From #sIOUWarnList s LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
								WHERE wRecType = 'D_MC' AND s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn AND s.wDnAgentCode = @cDnAgentCode;
						OPEN sms_dtl_osamt_cursor
						FETCH NEXT FROM sms_dtl_osamt_cursor INTO  @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
						WHILE @@FETCH_STATUS = 0
						BEGIN
							if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') begin
							SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sTemplate_Dtl_MultiCurrAmt,'<wDnOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OutstandAmt, default, default));
							SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName );
							end
							else begin
							SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sTemplate_Dtl_MultiCurrAmt_Eng,'<wDnOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OutstandAmt / 100, default, default));
							SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng );
							end
							SET @sSMS_Dtl_MultiCurrAmt = @sSMS_Dtl_MultiCurrAmt + ' ' + @sSMS_Dtl_MultiCurrAmtTmp;
							FETCH NEXT FROM sms_dtl_osamt_cursor INTO  @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
						END

						CLOSE sms_dtl_osamt_cursor;
						DEALLOCATE sms_dtl_osamt_cursor;
					
						SET @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<DTL_MULTI_CURR_AMT>',@sSMS_Dtl_MultiCurrAmt);
					-----end多貨幣顯示-----------------------------------
					
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
						----
						FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt,@cCageEName, @cDnAgentEName, @cDnAgentCode_Display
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
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cTSAmt, @cCWAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cCageCName, @cWrittenLang, @cAgentCode_Display, @cCageEName
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (戶口) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel = 'N') begin
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期<wMType>簽賬共 <MULTI_CURR_AMT>費用共 <MULTI_CURR_AMT_OTHER>' + char(13) + 
								 N'<SMS_DETAIL>' + N'<wTSDtl><wCWDtl>' + N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 早上10:00至晚上7:30';
			 --轉為多貨幣<MULTI_CURR_AMT>:   <wTotOverDueAmt> 萬,費用共 <wTotPenalty> 萬
			--Set @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOverDueAmt> 萬,費用共 <wCurrCodeName> <wTotPenalty> 萬';
			Set @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOverDueAmt> 萬,'; --2017-04-10 參考GetIOUWarnList
			SET @sTemplate_MultiCurrAmt_Other=N'<wCurrCodeName> <wTotPenalty> 萬,' --2017-04-10 參考GetIOUWarnList
			--Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, <DTL_MULTI_CURR_AMT> ,'
			Set @sTemplate_Dtl = N'<wCageCName>-單號 <wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, 逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
			--轉為多貨幣<DTL_MULTI_CURR_AMT> ： <wOutStandAmt> 萬, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬
			--Set @sTemplate_Dtl_MultiCurrAmt = N'<wCurrCodeName> <wOutStandAmt> 萬, 逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬';
			Set @sTemplate_Hdr_Eng = N'This is to inform you that <wAgentCode> have <wMType> <MULTI_CURR_AMT>' + char(13) +  'and charge is <MULTI_CURR_AMT_OTHER> (by <wCutOffDate>):' + char(13) + 
									N'<SMS_DETAIL>' + N'<wTSDtl><wCWDtl>' + N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									N'Office hour: 10:00-19:30';
			Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOverDueAmt> million(s) ';
			SET @sTemplate_MultiCurrAmt_Other_Eng =N'(<wCurrCodeName>) <wTotPenalty> million(s) '
			Set @sTemplate_Dtl_Eng = N'<wCageCName> – marker number <wRefNo>,<wOutStandAmt> million(s),<wOverDueDay> days overdue,charge <wCurrCodeName> <wPenalty> millions(s),'
			-- Generate
			DECLARE smscursor CURSOR FOR		
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wAgentCode_Display, m.wWrittenLang, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'DD' And wOverDueAmt <> 0 and s.wPenalty > 0 AND s.wOutStandAmt <> 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOverDueAmt, ABS(s.wTotTSAmt), ABS(s.wTotCWAmt),
					   s.wTotPenalty, wd.wLineGrp, wd.wAgentCode_Display, wd.wWrittenLang
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTSAmt, @cCWAmt, @cTotPenalty, @cLineGrp, @cAgentCode_Display, @cWrittenLang
			WHILE @@FETCH_STATUS = 0
			BEGIN
				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(substring(@cCutOffDateStr,5,2)+N'月'+
																			substring(@cCutOffDateStr,7,2)+N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				--轉為多貨幣： Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				--轉為多貨幣： Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				IF (@cTSAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', N'暫存 '+ dbo.FormatNumber(@cTSAmt, default, default) +N' 萬,' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', '') END
				IF (@cCWAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'客人未取 '+ dbo.FormatNumber(@cCWAmt, default, default) +N' 萬,' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				END
				ELSE BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wCutOffDate>', isnull(CONVERT(VARCHAR(10),cast(@cCutOffDateStr AS DATE), 103),''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode_Display,''))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', '')
				IF (@cCWAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'available funds '+ dbo.FormatNumber(@cCWAmt / 100, default, default) +N'million(s),' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'markes(s) signed oversea' WHEN @pMType = 'Y' THEN N'YS marker(s)' ELSE '' END))	
				END
				------------------------------------------------------------------------------------------------------------
						 -------轉為多貨幣顯示
				SET @sSMS_MultiCurrAmt = '';
				SET @sSMS_MultiCurrAmt_Other = ''
				DECLARE sms_amt_cursor CURSOR FOR
					With TmpWarnDtl as (
						Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
						From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
						Where wRecType = 'DD_MC' And wOverDueAmt <> 0 and s.wPenalty > 0 AND s.wOutStandAmt <> 0 --wOutStandAmt <> 0 是因為DD裡面有 2017-04-10
					)		
					Select  s.wTotOverDueAmt, s.wTotPenalty, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
					From #sIOUWarnList s inner join 
						TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn LEFT OUTER JOIN
						dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
					Where wRecType = 'H_MC' AND s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3;

				OPEN sms_amt_cursor
				FETCH NEXT FROM sms_amt_cursor INTO  @cMultiCurr_Amt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
				WHILE @@FETCH_STATUS = 0
				BEGIN
					--SET @sSMS_MultiCurrAmtTmp = REPLACE(@sTemplate_MultiCurrAmt,'<wTotOverDueAmt>', dbo.FormatNumber(@cMultiCurr_Amt, default, default));
					--SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wTotPenalty>', dbo.FormatNumber(@cMultiCurr_Penalty, default, default));		
					--SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
					--SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + '  ' + @sSMS_MultiCurrAmtTmp;

					--2017-04-10 參考GetIOUWarnList
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sTemplate_MultiCurrAmt,'<wTotOverDueAmt>', dbo.FormatNumber(@cMultiCurr_Amt, default, default));		
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
					
						SET @sSMS_MultiCurrAmtTmp_Other = REPLACE(@sTemplate_MultiCurrAmt_Other,'<wTotPenalty>', dbo.FormatNumber(@cMultiCurr_Penalty, default, default));
						SET @sSMS_MultiCurrAmtTmp_Other = REPLACE(@sSMS_MultiCurrAmtTmp_Other,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
					END
					ELSE BEGIN
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sTemplate_MultiCurrAmt_Eng,'<wTotOverDueAmt>', dbo.FormatNumber(@cMultiCurr_Amt / 100, default, default));		
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);
					
						SET @sSMS_MultiCurrAmtTmp_Other = REPLACE(@sTemplate_MultiCurrAmt_Other_Eng,'<wTotPenalty>', dbo.FormatNumber(@cMultiCurr_Penalty / 100, default, default));
						SET @sSMS_MultiCurrAmtTmp_Other = REPLACE(@sSMS_MultiCurrAmtTmp_Other,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);
					END

					SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + ' ' + @sSMS_MultiCurrAmtTmp;
					SET @sSMS_MultiCurrAmt_Other = @sSMS_MultiCurrAmt_Other + ' ' + @sSMS_MultiCurrAmtTmp_Other;

					FETCH NEXT FROM sms_amt_cursor INTO  @cMultiCurr_Amt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
				END

				CLOSE sms_amt_cursor;
				DEALLOCATE sms_amt_cursor;

				--SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT>',@sSMS_MultiCurrAmt);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT>',@sSMS_MultiCurrAmt);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT_OTHER>',@sSMS_MultiCurrAmt_Other);
				-----end多貨幣顯示-----------------------------------

				
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR				
					Select s.wCageCName, ca.wEName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty, ISNULL(c.wCName,s.wCurrCode),s.wCurrCode
					From #sIOUWarnList s
					INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
					LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
					Where wRecType = 'DD_MC' And wOverDueAmt <> 0 And s.wPenalty > 0 AND s.wOutstandAmt <> 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverDueDay, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cCageCName,@cCageEName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty, @cMultiCurr_CurrCodeName,@cMultiCurr_CurrCodeName_Eng
				WHILE @@FETCH_STATUS = 0
				BEGIN
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
					BEGIN
					--Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
					Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', isnull(@cCageCName, ''))
					--轉為多貨幣
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName)
					END
					ELSE BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wCageCName>', isnull(@cCageEName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt / 100, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty / 100, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng)
					END --Set Common value
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
					--Dtl 轉為多貨幣顯示
					
					--SET @sSMS_Dtl_MultiCurrAmt = '';
					--DECLARE sms_dtl_amt_cursor CURSOR FOR
					--	SELECT s.wOutstandAmt,s.wOverdueDay, s.wPenalty, c.wCName
					--		From #sIOUWarnList s LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
					--			Where wRecType = 'DD_MC' And wOverDueAmt <> 0 And s.wPenalty > 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn AND
					--					s.wRefNo = @cRefNo
					--			Order by c.wCName;
					--OPEN sms_dtl_amt_cursor
					--FETCH NEXT FROM sms_dtl_amt_cursor INTO  @cMultiCurr_Amt, @cMultiCurr_Day, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName
					--WHILE @@FETCH_STATUS = 0
					--BEGIN
					--	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sTemplate_Dtl_MultiCurrAmt,'<wOutStandAmt>', dbo.FormatNumber(@cMultiCurr_Amt, default, default));
					--	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wOverDueDay>',  ISNULL(CONVERT(varchar(5), @cOverDueDay),''));
					--	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wPenalty>',dbo.FormatNumber(@cMultiCurr_Penalty, default, default));
					--	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName );
					--	SET @sSMS_Dtl_MultiCurrAmt = @sSMS_Dtl_MultiCurrAmt + ' ' + @sSMS_Dtl_MultiCurrAmtTmp;

					--	FETCH NEXT FROM sms_dtl_amt_cursor INTO  @cMultiCurr_Amt, @cMultiCurr_Day, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName
					--END

					--CLOSE sms_dtl_amt_cursor;
					--DEALLOCATE sms_dtl_amt_cursor;
					
					--SET @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<DTL_MULTI_CURR_AMT>',@sSMS_Dtl_MultiCurrAmt);
					-----end dtl多貨幣顯示-----------------------------------

					--IF (@cTSAmt <> 0) BEGIN	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wTSDtl>', N'暫存 '+ dbo.FormatNumber(@cTSAmt, default, default) +' 萬,')	END
					--ELSE BEGIN Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wTSDtl>', '') END
					--IF (@cCWAmt <> 0) BEGIN	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCWDtl>', N'客人未取 '+ dbo.FormatNumber(@cCWAmt, default, default) +' 萬,')	END
					--ELSE BEGIN Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCWDtl>', '') END
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName,@cCageEName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty, @cMultiCurr_CurrCodeName,@cMultiCurr_CurrCodeName_Eng
				END;


				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTSAmt, @cCWAmt, @cTotPenalty, @cLineGrp, @cAgentCode_Display, @cWrittenLang
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (股東) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel IN ('Y', 'D')) begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 您的下線<wMType>簽賬提示:' + char(13) + N'<SMS_DETAIL>' + 
								 N'<wShareGrp> 線本日逾期費用明細如下:' + char(13) + 
								 N'總簽賬:<MULTI_CURR_OSAMT> ' + char(13) + 
								 --N'長期壞賬: <wBadDebtAmt> 萬' + char(13) +
								 --N'逾期簽賬: <wTotOverDueAmt> 萬' + char(13) + N'凍結數: <wFreezeAmt> 萬' + char(13) +
								 --N'CREDIT: <wMasterCasinoCreditAmt> 萬' + char(13) +								 
								 N'全線本日逾期費用 <MULTI_CURR_DATEPENALTY>' + char(13) +
								 N'本月應收費用共 <MULTI_CURR_MTHPENALTY>' + char(13) +
								 N'月息存款: <MULTI_CURR_INTERESTAMT>' + char(13) +
								 -- N'累積費用合共: <wTotPenalty> 萬, ' + char(13) +
								 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName  + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 早上10:00至晚上7:30'
			Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 連下線簽賬共 <DTL_MULTI_CURR_OSAMT> 逾期  <DTL_MULTI_CURR_DUEAMT>(最長 <wMaxDnOverdueDay> 天), ' +
								 N'費用 <DTL_MULTI_CURR_PENALTY>';

			Set @sTemplate_Hdr_Eng = N'This is to inform you that your Sub-Agent <wMType> (by <wCutOffDate>):' + char(13) + N'<SMS_DETAIL>' + 
									 N'Outstanding balance: <MULTI_CURR_OSAMT>' + char(13) +
									 N'Overdue charge(s): <MULTI_CURR_DATEPENALTY>' + char(13) + 
									 N'Total charge for current month: <MULTI_CURR_MTHPENALTY>' + char(13) + 
									 N'Monthly fix deposit: <MULTI_CURR_INTERESTAMT>' + char(13) +  
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30';
			Set @sTemplate_Dtl_Eng = N'The balance of <wDnAgentCode> <wDnAgentCName> (including sub-agent) is <DTL_MULTI_CURR_OSAMT> overdue amount is <DTL_MULTI_CURR_DUEAMT> ' +
									 N'(the longest is <wMaxDnOverdueDay> days overdue), charge <DTL_MULTI_CURR_PENALTY> .'

			--轉為多貨幣 <MULTI_CURR_OSAMT>: <wTotOutstandAmt> 萬
			Set @sTemplate_MC_OsAmt = N'<wCurrCodeName> <wTotOutstandAmt> 萬,';
			--轉為多貨幣 <MULTI_CURR_DATEPENALTY>:<wCurDatePenalty> 萬
			Set @sTemplate_MC_DatePenalty = N'<wCurrCodeName> <wCurDatePenalty> 萬,';
			--轉為多貨幣 <MULTI_CURR_MTHPENALTY>:  <wCurMthPenalty> 萬 
			Set @sTemplate_MC_MthPenalty = N'<wCurrCodeName> <wCurMthPenalty> 萬,';
			--轉為多貨幣 <MULTI_CURR_INTERESTAMT>: <wMthInterestAmt> 萬 
			Set @sTemplate_MC_InterestAmt = N'<wCurrCodeName> <wMthInterestAmt> 萬,';

			--Dtl
			Set @sTemplate_Dtl_MC_OsAmt = N'<wCurrCodeName> <wDnOutstandAmt> 萬,';
			Set @sTemplate_Dtl_MC_DueAmt = N'<wCurrCodeName> <wDnOverDueAmt> 萬,';
			Set @sTemplate_Dtl_MC_Penalty = N'<wCurrCodeName> <wDnPenalty> 萬,';

			Set @sTemplate_MC_OsAmt_Eng = N'(<wCurrCodeName>) <wTotOutstandAmt> million(s),';
			Set @sTemplate_MC_DatePenalty_Eng = N'(<wCurrCodeName>) <wCurDatePenalty>  million(s),';
			Set @sTemplate_MC_MthPenalty_Eng = N'(<wCurrCodeName>) <wCurMthPenalty>  million(s),';
			Set @sTemplate_MC_InterestAmt_Eng = N'(<wCurrCodeName>) <wMthInterestAmt>  million(s),';

			Set @sTemplate_Dtl_MC_OsAmt_Eng = N'(<wCurrCodeName>) <wDnOutstandAmt>  million(s),';
			Set @sTemplate_Dtl_MC_DueAmt_Eng = N'(<wCurrCodeName>) <wDnOverDueAmt>  million(s),';
			Set @sTemplate_Dtl_MC_Penalty_Eng = N'(<wCurrCodeName>) <wDnPenalty>  million(s),';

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
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp, m.wWrittenLang, m.wAgentCode_Display
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'D' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutStandAmt <> 0
				)
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112), g.wShareGrp, isnull(s.wTotOutstandAmt, 0), isnull(ABS(s.wTotTSAmt), 0), isnull(ABS(s.wTotCWAmt), 0), isnull(s.wFreezeAmt, 0), 
					   isnull(s.wMasterCasinoCreditAmt, 0), isnull(s.wMthInterestAmt, 0), isnull(s.wBadDebtAmt, 0), isnull(s.wTotOverDueAmt, 0), isnull(s.wCurDatePenalty,0 ), 
					   isnull(s.wCurMthPenalty, 0), isnull(s.wTotPenalty, 0), wd.wLineGrp, wd.wWrittenLang , wd.wAgentCode_Display
				From #sIOUWarnList s
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join TmpShareGrpList g on g.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cTSAmt, @cCWAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										   @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			WHILE @@FETCH_STATUS = 0
			BEGIN
				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
				BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(substring(@cCutOffDateStr,5,2)+N'月'+
																				substring(@cCutOffDateStr,7,2)+N'日',''))
					Set @sSMS = REPLACE(@sSMS, '<wShareGrp>', isnull(@cShareGrp,''))
					--1 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
					-- Set @sSMS = REPLACE(@sSMS, '<wBadDebtAmt>', dbo.FormatNumber(@cBadDebtAmt, default, default))
					-- Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
					--Set @sSMS = REPLACE(@sSMS, '<wFreezeAmt>', dbo.FormatNumber(@cFreezeAmt, default, default))
					--Set @sSMS = REPLACE(@sSMS, '<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMasterCasinoCreditAmt, default, default))
					--2 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wMthInterestAmt>', dbo.FormatNumber(@cMthInterestAmt, default, default))
					--3 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wCurDatePenalty>', dbo.FormatNumber(@cCurDatePenalty, default, default))
					--4 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wCurMthPenalty>', dbo.FormatNumber(@cCurMthPenalty, default, default))
					-- Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
					Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))
				END	
				ELSE BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wCutOffDate>', isnull(CONVERT(VARCHAR(10),cast(@cCutOffDateStr AS DATE), 103),''))
					Set @sSMS = REPLACE(@sSMS, '<wShareGrp>', isnull(@cShareGrp,''))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
					Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'markes(s) signed oversea' WHEN @pMType = 'Y' THEN N'YS marker(s)' ELSE '' END))
				END
				/******************1~4轉為多貨幣*****************/
				SET @sSMS_MC_OsAmt = '';				
				SET @sSMS_MC_DatePenalty = '';
				SET @sSMS_MC_MthPenalty = '';
				SET @sSMS_MC_InterestAmt = '';
				DECLARE sms_amt_cursor CURSOR FOR				
					With TmpShareGrpList as (
						Select vs.wAgentCodeIn, m.wAgentCode as wShareGrp
						From mAgentLevel vs 
							inner join (Select wAgentCodeIn	From #sIOUWarnList s Where wRecType = 'H_MC') a on a.wAgentCodeIn = vs.wAgentCodeIn
							inner join mAgent m on m.wAgentCodeIn = vs.wLvlAgentCodeIn
						Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And vs.wAgentLevel = 2
					)
					,TmpWarnDtl as (
						Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
						From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
						Where wRecType = 'D_MC' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutStandAmt <> 0 --wDnOutStandAmt要判斷，DD裡面有 -2017-04-10
					)
					Select  isnull(s.wTotOutstandAmt, 0),isnull(s.wMthInterestAmt, 0), 
						isnull(s.wCurDatePenalty,0 ), isnull(s.wCurMthPenalty, 0), ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
					From #sIOUWarnList s
						inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
						inner join TmpShareGrpList g on g.wAgentCodeIn = s.wAgentCodeIn 
						LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
					Where wRecType = 'H_MC' AND s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3;
				OPEN sms_amt_cursor;
				FETCH NEXT FROM sms_amt_cursor INTO @cMultiCurr_OsAmt,@cMultiCurr_InterestAmt,
													@cMultiCurr_DatePenalty, @cMultiCurr_MthPenalty,@cMultiCurr_CurrCodeName,@cMultiCurr_CurrCodeName_Eng;							
				WHILE @@FETCH_STATUS = 0
				BEGIN
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
					BEGIN
					--1 wTotOutstandAmt
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sTemplate_MC_OsAmt,'<wTotOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OsAmt, default, default));
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sSMS_MC_OsAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--2 wCurDatePenalty
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sTemplate_MC_DatePenalty,'<wCurDatePenalty>', dbo.FormatNumber(@cMultiCurr_DatePenalty, default, default));
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sSMS_MC_DatePenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--2 wCurMthPenalty
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sTemplate_MC_MthPenalty,'<wCurMthPenalty>', dbo.FormatNumber(@cMultiCurr_MthPenalty, default, default));
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sSMS_MC_MthPenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--4 wMthInterestAmt
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sTemplate_MC_InterestAmt,'<wMthInterestAmt>', dbo.FormatNumber(@cMultiCurr_InterestAmt, default, default));
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sSMS_MC_InterestAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
					END
					ELSE BEGIN
					--1 wTotOutstandAmt
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sTemplate_MC_OsAmt_Eng,'<wTotOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OsAmt / 100, default, default));
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sSMS_MC_OsAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--2 wCurDatePenalty
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sTemplate_MC_DatePenalty_Eng,'<wCurDatePenalty>', dbo.FormatNumber(@cMultiCurr_DatePenalty / 100, default, default));
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sSMS_MC_DatePenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--3 wCurMthPenalty
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sTemplate_MC_MthPenalty_Eng,'<wCurMthPenalty>', dbo.FormatNumber(@cMultiCurr_MthPenalty / 100, default, default));
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sSMS_MC_MthPenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--4 wMthInterestAmt
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sTemplate_MC_InterestAmt_Eng,'<wMthInterestAmt>', dbo.FormatNumber(@cMultiCurr_InterestAmt / 100, default, default));
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sSMS_MC_InterestAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

					END

					SET @sSMS_MC_OsAmt = @sSMS_MC_OsAmt + @sSMS_MC_OsAmtTmp;					
					SET @sSMS_MC_DatePenalty = @sSMS_MC_DatePenalty + @sSMS_MC_DatePenaltyTmp;
					SET @sSMS_MC_MthPenalty  = @sSMS_MC_MthPenalty  + @sSMS_MC_MthPenaltyTmp;
					SET @sSMS_MC_InterestAmt = @sSMS_MC_InterestAmt + @sSMS_MC_InterestAmtTmp;
					
					FETCH NEXT FROM sms_amt_cursor INTO @cMultiCurr_OsAmt,@cMultiCurr_InterestAmt,
													@cMultiCurr_DatePenalty, @cMultiCurr_MthPenalty,@cMultiCurr_CurrCodeName,@cMultiCurr_CurrCodeName_Eng ;	 

				END

				CLOSE sms_amt_cursor;
				DEALLOCATE sms_amt_cursor;	

				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_OSAMT>',@sSMS_MC_OsAmt);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_DATEPENALTY>',@sSMS_MC_DatePenalty);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_MTHPENALTY>',@sSMS_MC_MthPenalty);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_INTERESTAMT>',@sSMS_MC_InterestAmt);
				/******************End 1~4轉為多貨幣*****************/
				------------------------------------------------------------------------------------------------------------
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR
					Select s.wDnAgentCode, s.wDnAgentName, s.wDnOutstandAmt, s.wDnOverDueAmt, s.wMaxOverdueDay, s.wDnPenalty, m.wEName, m.wAgentCode_Display
					From #sIOUWarnList s
					INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wDnAgentCodeIn
					Where wRecType = 'D' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutstandAmt <> 0 And wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnOutstandAmt, @cDnOverDueAmt, @cMaxDnOverdueDay, @cDnPenalty , @cDnAgentEName, @cDnAgentCode_Display
				WHILE @@FETCH_STATUS = 0
				BEGIN
				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
				BEGIN
					Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
					--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
					--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')
					
					--1 dtl 設為多貨幣  Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
					--2 dtl 設為多貨幣 Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOverDueAmt>', dbo.FormatNumber(@cDnOverDueAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', dbo.FormatNumber(@cMaxDnOverdueDay, default, default))
				END
					ELSE BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wDnAgentCode>', isnull(@cDnAgentCode_Display, ''))
						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')
						
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', dbo.FormatNumber(@cMaxDnOverdueDay, default, default))
					END
					--3 dtl 設為多貨幣 Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty, default, default))
					/*******dtl 多貨幣*************/
					SET @sSMS_Dtl_MC_OsAmt  = '';
					SET @sSMS_Dtl_MC_DueAmt  = '';
					SET @sSMS_Dtl_MC_Penalty = '';
					DECLARE smsdtl_amt_cursor CURSOR FOR
						Select  s.wDnOutstandAmt, s.wDnOverDueAmt, s.wDnPenalty, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
						From #sIOUWarnList s LEFT OUTER JOIN 
							dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
						Where wRecType = 'D_MC' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutstandAmt <> 0 And wReportType = @cReportType And 
							wAgentCodeIn = @cAgentCodeIn AND wDnAgentCode = @cDnAgentCode
						Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
						--Order by  s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
					OPEN smsdtl_amt_cursor;
					FETCH NEXT FROM smsdtl_amt_cursor  INTO @cMultiCurr_Amt , @cMultiCurr_DueAmt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName ,@cMultiCurr_CurrCodeName_Eng
					WHILE @@FETCH_STATUS = 0
					BEGIN
						if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
						BEGIN
							--1 wDnOutstandAmt
							SET @sSMS_Dtl_MC_OsAmtTmp = REPLACE(@sTemplate_Dtl_MC_OsAmt,'<wDnOutstandAmt>', dbo.FormatNumber(@cMultiCurr_Amt, default, default));
							SET @sSMS_Dtl_MC_OsAmtTmp = REPLACE(@sSMS_Dtl_MC_OsAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

							--2 wDnOverDueAmt
							SET @sSMS_Dtl_MC_DueAmtTmp = REPLACE(@sTemplate_Dtl_MC_DueAmt,'<wDnOverDueAmt>', dbo.FormatNumber(@cMultiCurr_DueAmt, default, default));
							SET @sSMS_Dtl_MC_DueAmtTmp = REPLACE(@sSMS_Dtl_MC_DueAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

							--2 wDnPenalty
							SET @sSMS_Dtl_MC_PenaltyTmp = REPLACE(@sTemplate_Dtl_MC_Penalty ,'<wDnPenalty>', dbo.FormatNumber(@cMultiCurr_Penalty, default, default));
							SET @sSMS_Dtl_MC_PenaltyTmp = REPLACE(@sSMS_Dtl_MC_PenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
						END
						ELSE BEGIN
							--1 wDnOutstandAmt
							SET @sSMS_Dtl_MC_OsAmtTmp = REPLACE(@sTemplate_Dtl_MC_OsAmt_Eng,'<wDnOutstandAmt>', dbo.FormatNumber(@cMultiCurr_Amt / 100, default, default));
							SET @sSMS_Dtl_MC_OsAmtTmp = REPLACE(@sSMS_Dtl_MC_OsAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

							--2 wDnOverDueAmt
							SET @sSMS_Dtl_MC_DueAmtTmp = REPLACE(@sTemplate_Dtl_MC_DueAmt_Eng,'<wDnOverDueAmt>', dbo.FormatNumber(@cMultiCurr_DueAmt / 100, default, default));
							SET @sSMS_Dtl_MC_DueAmtTmp = REPLACE(@sSMS_Dtl_MC_DueAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

							--2 wDnPenalty
							SET @sSMS_Dtl_MC_PenaltyTmp = REPLACE(@sTemplate_Dtl_MC_Penalty_Eng ,'<wDnPenalty>', dbo.FormatNumber(@cMultiCurr_Penalty / 100, default, default));
							SET @sSMS_Dtl_MC_PenaltyTmp = REPLACE(@sSMS_Dtl_MC_PenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);
						END

						SET @sSMS_Dtl_MC_OsAmt = ISNULL(@sSMS_Dtl_MC_OsAmt,'') + ISNULL(@sSMS_Dtl_MC_OsAmtTmp,'');
						SET @sSMS_Dtl_MC_DueAmt = @sSMS_Dtl_MC_DueAmt + @sSMS_Dtl_MC_DueAmtTmp;
						SEt @sSMS_Dtl_MC_Penalty = @sSMS_Dtl_MC_Penalty + @sSMS_Dtl_MC_PenaltyTmp;

						FETCH NEXT FROM smsdtl_amt_cursor  INTO @cMultiCurr_Amt , @cMultiCurr_DueAmt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName ,@cMultiCurr_CurrCodeName_Eng
					END
					CLOSE smsdtl_amt_cursor;
					DEALLOCATE smsdtl_amt_cursor;

					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<DTL_MULTI_CURR_OSAMT>', ISNULL(@sSMS_Dtl_MC_OsAmt,''));
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<DTL_MULTI_CURR_DUEAMT>', ISNULL(@sSMS_Dtl_MC_DueAmt,''));
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<DTL_MULTI_CURR_PENALTY>', ISNULL(@sSMS_Dtl_MC_Penalty,''));
					/*******end dtl 多貨幣************/
					
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnOutstandAmt, @cDnOverDueAmt, @cMaxDnOverdueDay, @cDnPenalty, @cDnAgentEName, @cDnAgentCode_Display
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
										       @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
--Select '#sIOUWarnSMS', * from #sIOUWarnSMS;
 -----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 只有利息 (戶口) *********/
        else if (@pShowOverDue = 'I' AND @pShowSubLevel = 'N') begin	
				Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode> <wmType>逾期費用共 <MULTI_CURR_AMT>' + char(13) + 
									 N'<SMS_DETAIL>' + N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上11:00至晚上7:00'
				SET @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotPenalty> 萬,'
				--Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
				Set @sTemplate_Dtl = N'<wCageCName>-單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
				--SET @sTemplate_Dtl_MultiCurrAmt = N'逾期 <wOverDueDay> 天,費用 <wPenalty> 萬'
				Set @sTemplate_Hdr_Eng = N'This is to inform you that <wAgentCode> have <wmType> overdue charge is <MULTI_CURR_AMT> (by <wCutOffDate>)' + char(13) +
									 N'<SMS_DETAIL>' +
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 ';
				Set @sTemplate_Dtl_Eng = N'<wCageCName>-marker number <wRefNo>, <wOverDueDay> days overdue, charge (<wCurrCodeName>) <wPenalty> million(s),'
									 --  <wTotOutstandAmt> 萬
				Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotPenalty> million(s).';
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'DD' And wOverDueAmt = 0 and s.wPenalty > 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotPenalty, wd.wLineGrp , m.wWrittenLang , m.wAgentCode_Display
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join dbo.mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			WHILE @@FETCH_STATUS = 0
			BEGIN
				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(cast(cast(substring(@cCutOffDateStr,5,2) as int) as varchar)+ N'月'+
																				cast(cast(substring(@cCutOffDateStr,7,2) as int) as varchar)+ N'日',''))
					Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
					--Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
					Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				END
				ELSE BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wCutOffDate>', isnull(CONVERT(VARCHAR(10),cast(@cCutOffDateStr AS DATE), 103),''))
					Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode_Display,''))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
					Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'markes(s) signed oversea overdue charge' WHEN @pMType = 'Y' THEN N'overdue YS Marker charge' ELSE '' END))	
				END
				------------------------------------------------------------------------------------------------------------

				---------轉為多貨幣顯示
				if @pShowSubLevel = 'N' begin
					SET @sSMS_MultiCurrAmt = '';
					DECLARE sms_amt_cursor CURSOR FOR
						With TmpWarnDtl as (
							Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
							From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
							Where wRecType = 'DD_MC' And wOverDueAmt = 0 and s.wPenalty > 0
						)		
						Select s.wTotPenalty, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
						From #sIOUWarnList s 					
							inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
							LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
						Where wRecType = 'H_MC' AND wReportType = @cReportType AND s.wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3

					OPEN sms_amt_cursor
					FETCH NEXT FROM sms_amt_cursor INTO  @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
					WHILE @@FETCH_STATUS = 0
					BEGIN
						if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN 
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sTemplate_MultiCurrAmt,'<wTotPenalty>', dbo.FormatNumber(@cMultiCurr_Penalty, default, default));		
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
						SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + ' ' + @sSMS_MultiCurrAmtTmp;
						END
						ELSE BEGIN
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sTemplate_MultiCurrAmt_Eng,'<wTotPenalty>', dbo.FormatNumber(@cMultiCurr_Penalty / 100, default, default));		
						SET @sSMS_MultiCurrAmtTmp = REPLACE(@sSMS_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);
						SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + ' ' + @sSMS_MultiCurrAmtTmp;
						END

						FETCH NEXT FROM sms_amt_cursor INTO  @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
					END

					CLOSE sms_amt_cursor;
					DEALLOCATE sms_amt_cursor;

					SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT>',@sSMS_MultiCurrAmt);

					Set @sSMS_Dtl = '';
					DECLARE smsdtlcursor CURSOR FOR				
						--Select s.wCompName, s.wRefNo, s.wPenalty, s.wOverdueDay
						Select s.wCageCName, s.wRefNo, s.wPenalty, s.wOverdueDay, ISNULL(c.wCName,s.wCurrCode), ca.wEName , s.wCurrCode
						From #sIOUWarnList s
						LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
						INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
						Where wRecType = 'DD_MC' And wOverDueAmt = 0 And s.wPenalty > 0 And wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverDueDay, wRecType, wRefNo
					OPEN smsdtlcursor;
					--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cIOUAmt, @cOverDueDay, @cMultiCurr_CurrCodeName, @cCageEName, @cMultiCurr_CurrCodeName_ENG
					WHILE @@FETCH_STATUS = 0
					BEGIN
						if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') begin 
						--Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
							Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', isnull(@cCageCName, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cIOUAmt, default, default))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', isnull(@cMultiCurr_CurrCodeName,''))
						end
						else begin
							Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wCageCName>', isnull(@cCageEName, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cIOUAmt / 100, default, default))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', isnull(@cMultiCurr_CurrCodeName_ENG,''))
						end

						Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
						----
						--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
						FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cIOUAmt, @cOverDueDay, @cMultiCurr_CurrCodeName, @cCageEName, @cMultiCurr_CurrCodeName_ENG
					END;
				end
				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 只有利息 (股東或直接授信) *********/
        else if (@pShowOverDue = 'I' AND @pShowSubLevel IN ('Y', 'D')) begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate>' + N'您的下線' + char(13) +
									 N'<SMS_DETAIL>' +
									 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上10:00至晚上7:30'
			Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> <wmType>逾期費用 <wDnPenalty> 萬 (最長 <wMaxDnOverdueDay> 天),'
				 --<wDnOutstandAmt> 萬
			Set @sTemplate_Dtl_MultiCurrAmt = N'<wCurrCodeName> <wPenalty> 萬,';
			Set @sTemplate_Hdr_Eng = N'This is to inform you that your Sub-Agent (by <wCutOffDate>)' + char(13) +
									 N'<SMS_DETAIL>' +
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 ';
			Set @sTemplate_Dtl_Eng = N'The balance of <wDnAgentCode> <wDnAgentCName> have <wmType> is <wDnPenalty> million(s),(the longest is <wMaxDnOverdueDay> days overdue).'
			Set @sTemplate_Dtl_MultiCurrAmt_Eng = N'<wCurrCodeName> <wPenalty> million(s),';
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'D' And wDnOverDueAmt = 0 and s.wDnPenalty > 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotPenalty, wd.wLineGrp , m.wWrittenLang , m.wAgentCode_Display
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join dbo.mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			WHILE @@FETCH_STATUS = 0
			BEGIN
				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(cast(cast(substring(@cCutOffDateStr,5,2) as int) as varchar)+ N'月'+
																				cast(cast(substring(@cCutOffDateStr,7,2) as int) as varchar)+ N'日',''))
					Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
					--Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				END
				ELSE BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wCutOffDate>', isnull(CONVERT(VARCHAR(10),cast(@cCutOffDateStr AS DATE), 103),''))
					Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode_Display,''))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END)) 
				END
				------------------------------------------------------------------------------------------------------------

				---------轉為多貨幣顯示
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR				
					Select s.wDnAgentCode, s.wDnAgentName, s.wMaxOverdueDay, s.wDnPenalty, m.wEName, m.wAgentCode_Display
					From #sIOUWarnList s
					LEFT JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wDnAgentCodeIn
					Where s.wRecType in ('H','D') And s.wDnOverDueAmt = 0 and s.wDnPenalty > 0  And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cMaxDnOverdueDay, @cDnPenalty , @cDnAgentEName, @cDnAgentCode_Display
				WHILE @@FETCH_STATUS = 0
				BEGIN
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
					BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>','')
						
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>',@cMaxDnOverdueDay)
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
					END
					ELSE BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wDnAgentCode>', isnull(@cDnAgentCode_Display, ''))
						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>','')					
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', @cMaxDnOverdueDay)
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty / 100, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'marker(s) signed oversea overdue charge' WHEN @pMType = 'Y' THEN N'overdue YS Marker charge' ELSE '' END))
					END
					----
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 

					FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cMaxDnOverdueDay, @cDnPenalty , @cDnAgentEName, @cDnAgentCode_Display
				END;
				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
--Select * from #sIOUWarnSMS;

		-----------------------------------------------------------------------------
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
					Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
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
			Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0 AND s.wTotPenalty > 0 AND s.wTotOutstandAmt<>0) or (s.wRecType = 'DD' And s.wOverDueAmt <>0 AND s.wPenalty > 0 AND s.wOutStandAmt <> 0)) --判斷wPenalty和wOutStandAmt是因為生成sms的時候判斷了
			Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
		end
		else begin
			if (@pShowOverDue ='Y') begin
				Select s.* from #sIOUWarnList s
				Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0 AND s.wTotPenalty > 0 AND s.wTotOutstandAmt<>0) or (s.wRecType = 'D' And s.wDnOverDueAmt <>0 AND s.wPenalty > 0 AND s.wOutStandAmt <> 0)) --判斷wPenalty和wOutStandAmt是因為生成sms的時候判斷了
				--Where wDnAgentCodeIn In ('9000028847', '1000011872')
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo 
			end
			else if (@pShowOverDue ='N') begin
				Select s.* from #sIOUWarnList s
					Where wRecType In ('H','D')			
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo 
			end
			else if (@pShowOverDue ='I') begin
				;With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn
					From #sIOUWarnList s 
					Where wRecType = 'DD' And wOverDueAmt = 0 and s.wPenalty > 0
				)	
				SELECT s.* from #sIOUWarnList s
				inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					Where s.wRecType In ('H','D')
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
	EXEC spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, 'GetSpecialIOUWarnList', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
								   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
	SELECT @sCageCodeIn = wCageCodeIn FROM mCage WHERE wCompNo = @sDefaultMainCompNo
	--
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sAfterRtnList_MC') IS NOT NULL
		DROP TABLE #sAfterRtnList_MC
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpLevelList2') IS NOT NULL
		DROP TABLE #sTmpLevelList2
	IF OBJECT_ID('tempdb..#sIOUWarnList') IS NOT NULL
		DROP TABLE #sIOUWarnList
	IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
		DROP TABLE #sIOUPenalty
	IF OBJECT_ID('tempdb..#sIOUPenalty_MC') IS NOT NULL
		DROP TABLE #sIOUPenalty_MC
	IF OBJECT_ID('tempdb..#sIOUPenalty_CurDate') IS NOT NULL
		DROP TABLE #sIOUPenalty_CurDate
	IF OBJECT_ID('tempdb..#sIOUPenalty_CurDate_MC') IS NOT NULL
		DROP TABLE #sIOUPenalty_CurDate_MC
	IF OBJECT_ID('tempdb..#sIOUWarnSMS') IS NOT NULL
		DROP TABLE #sIOUWarnSMS
	IF OBJECT_ID('tempdb..#sIOUSettleList') IS NOT NULL
		DROP TABLE #sIOUSettleList
	IF OBJECT_ID('tempdb..#sIOUPenaltyList') IS NOT NULL
		DROP TABLE #sIOUPenaltyList
	IF OBJECT_ID('tempdb..#sIOUPenaltyDtl') IS NOT NULL
		DROP TABLE #sIOUPenaltyDtl
	IF OBJECT_ID('tempdb..#sAllCapitalTran') IS NOT NULL
		DROP TABLE #sAllCapitalTran;
	IF OBJECT_ID('tempdb..#sShareList_IOUWarn') IS NOT NULL
		DROP TABLE #sShareList_IOUWarn;
END


GO
