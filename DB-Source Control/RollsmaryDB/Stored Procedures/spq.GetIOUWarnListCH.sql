SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUWarnListCH]
(
/*
   版面：信貸->信貸提示(個人)    （參考[spq].[GetIOUWarnList]）
   2020-06-12 OP#38752,借貸提示新增現金M Filter

   exec [spq].[GetIOUWarnListCH] '1000010180','O','N','Y','2019-08-27','0','',null,'','N',1000001432
*/		

	@pAgentCodeIn	    AS			VARCHAR(14) = NULL,	
	@pTranType			AS			VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
	@pShowSubLevel      AS			VARCHAR(1) = NULL,  -- N = 單一 
	@pShowOverDue	    AS			VARCHAR(1),		 -- Y = 只顯示過期M / I = 只有利息	
	@pDate				AS			DATETIME = NULL,
	@pShowLevel			AS VARCHAR(2),					 -- 層 : 0 = 全部
	@pShowLineGrp		AS  NVARCHAR(10),				 -- 只顯示 one line Group (A-Z)	
	@pOverDueDays		AS INT,							 -- (-5) 5 日後到期
	@pLineGrp NVARCHAR(10),
	@pGenSMS VARCHAR(1) = 'N',
	@pUpdBy BIGINT
)
AS
BEGIN
	SET NOCOUNT ON	
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    CREATE TABLE #sAfterRtnList
    (
		wTranType VARCHAR(5),
		wRefNo VARCHAR(15),		
        wAgentCodeIn VARCHAR(14),
        wAfterSettleAmt NUMERIC(18,4) DEFAULT 0
    );	
	--Multi Currency
	CREATE TABLE #sAfterRtnList_MC
    (
		wTranType VARCHAR(5),
		wRefNo VARCHAR(15),		
        wAgentCodeIn VARCHAR(14),
        wAfterSettleAmt NUMERIC(18,4) DEFAULT 0,
		wCurrCode	   VARCHAR(3)
    );	
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentLevel INT,
		wLvlAgentLevel INT,
		wLevelDiff INT,
		wAgentCodeInGrp VARCHAR(14)		
	);	
	CREATE CLUSTERED INDEX IDX_TVF1 ON #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn)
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
		wCageCName nvarchar(30),
		wIOURid bigint,
		wRefNo varchar(15) default '',
		wIOUAmt NUMERIC(18,4),
		wOutstandAmt NUMERIC(18,4),
		wOverDueAmt NUMERIC(18,4),
		wOverdueDay NUMERIC(18,4),
		wDaysPassed INT,        -- 2020-06-12 OP#38752,已簽天數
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
		--wDnAgentCodeIn varchar(18),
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
		wCurrCode VARCHAR(3),
		wTotSetAmt NUMERIC(18,4), 
		wMthSetAmt NUMERIC(18,4)		
	)
	CREATE CLUSTERED INDEX IDX_IOUSET1 ON #sIOUSettleList (wPenaltyRID, wCurrCode)
	Create table #sIOUPenaltyList (
		wPenaltyRID BIGINT, 
		wCurrCode VARCHAR(3),
		wRefNo VARCHAR(15),
		wAgentCodeIn_IOU VARCHAR(14),
		wAgentCodeIn_ROLL VARCHAR(14),
		wCurPenalty NUMERIC(18,4), 
		wSettleAmt NUMERIC(18,4)
	)
	CREATE CLUSTERED INDEX IDX_IOUPEN1 ON #sIOUPenaltyList (wPenaltyRID)
	Create table #sIOUPenaltyDtl (
		wPenaltyRID BIGINT, 
		wCurrCode VARCHAR(3),
		wIOURid BIGINT, 
		wTotPenalty NUMERIC(18,4), 
		wMthPenalty NUMERIC(18,4),
		wMthSettle NUMERIC(18,4)
	)
	--CREATE CLUSTERED INDEX IDX_IOUPENDTL1 ON #sIOUPenaltyDtl (wPenaltyRID)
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
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30),
		wIOURid bigint,
		wRefNo nvarchar(15) default '',
		wIOUAmt NUMERIC(18,4) default 0,
		wOutstandAmt NUMERIC(18,4) default 0,
		wOverDueAmt NUMERIC(18,4),
		wOverdueDay NUMERIC(18,4) default 0,
		wDaysPassed INT,  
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
	RETURN
    --*/
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime, @sInclude smallint
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6), @sCutOffDateStr varchar(10)
    Declare @sYearMth_CutOff varchar(6), @sYear_CutOff varchar(4), @sMonth_CutOff varchar(2)
    Declare @sDefaultMainCompNo int, @sBase int, @sReportType varchar(20), @sDefaultMainCageCodeIn varchar(14)
	Declare @sCurDateTime datetime, @sMType varchar(10),@sSMSMType varchar(10), @sIsTelb VARCHAR(1)
	SELECT @sIsTelb = wValue FROM dbo.mSysTable WHERE wItemCode = 'ON_TELB' --2019-08-15 11:00 OP#32722，UE罰息報表（現況及歸還）， UE 環球客戶SMS
	SET @sCurDateTime = getdate();
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	print(@sCurrentDate)
	SET @sCutOffDate = @pDate;
	SET @sCutOffDateStr = convert(varchar(10), @sCutOffDate,112);
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn from dbo.mCage Where wCompNo = @sDefaultMainCompNo And wCageCode ='001';
	SET @sBase = 10000;
	SET @sMType = 'IOU';
	SET @sSMSMType = 'CH'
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
	Select @sYearMth=wYear+wMonth From dbo.mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			And convert(date, GETDATE()) between wStartDate And wEndDate 	
	Select @sYearMth_CutOff=wYear+wMonth, @sYear_CutOff=wYear, @sMonth_CutOff=wMonth From dbo.mSettlePeriod 
		Where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			And @sCutOffDate between wStartDate And wEndDate 			
	-----
	IF ISNULL(@sYearMth,'') = '' SET @sYearMth = CONVERT(VARCHAR(6), GETDATE(),112)

	--IF @pShowSubLevel = 'D' BEGIN
	--	INSERT #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
	--	select wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeIn 
	--	FROM dbo.fnGetDirectCreditAccAgentList(@pAgentCodeIn, 'Y') 
 --   END
 --   ELSE 
	IF @pShowLevel = 0 begin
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
	DELETE tll FROM #sTmpLevelList AS tll 
	INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = tll.wAgentCodeIn
	WHERE ma.wLineGrp IN ('U');

	-------------------------------------------------------------------------------
	/****************HKD start****************************************/
	------------正常數據(HKD)-------------------------------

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

	-- Get Return IOU List after the cutoffDate
   ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCheckOutDateTime, wCurDateTime,wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wCheckOutDateTime, wCurDateTime,wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
   )
   Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From cteAllIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			Convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) > @pDate
			And e.wTranType IN ('SR','IR','CIR','PR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			AND e.wIOUType = @sSMSMType
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
--Select * from #sAfterRtnList order by wRefNo
--select * from #sTmpLevelList Where wAgentCodeIn <> wAgentCodeInGrp

    ---------------------------------------------------------------------
    if (@pShowOverDue IN ('Y', 'I')) begin
		-- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
		;WITH cteAllIOUPenalty AS 
	     (
		  SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM dbo.eIOUPenalty AS eip
		  UNION ALL
		  SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM arch.vwIOUPenalty AS vip
	     ),
		cteAllIOUPenaltySettle AS (
		  SELECT wPenaltyRID, wAmountHKD, wSettleRID FROM dbo.eIOUPenaltySettle AS eips WITH (NOLOCK)
		  UNION ALL
		  SELECT wPenaltyRID, wAmountHKD, wSettleRID FROM arch.vwIOUPenaltySettle AS vips WITH (NOLOCK)
	     )
		INSERT INTO #sIOUSettleList (wPenaltyRID, wTotSetAmt, wMthSetAmt)
			Select bs.wPenaltyRID, SUM(bs.wAmountHKD) as wTotSetAmt, 
				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmountHKD ELSE 0 END)),0) as wMthSetAmt
			From cteAllIOUPenaltySettle bs
				inner join cteAllIOUPenalty m WITH (NOLOCK) on m.RowID = bs.wSettleRID 
				inner join dbo.mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join dbo.mAgent ag WITH (NOLOCK) on m.wAgentCodeIn = ag.wAgentCodeIn				
			Where (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <=@sMonth_CutOff))
				AND m.wMType = @sMType
			Group by bs.wPenaltyRID

		;WITH cteAllIOUPenalty AS 
	      (
		  SELECT
			 RowID, wAgentCodeIn, wCurPenaltyHKD, wPeriodCodeIn, wIOURid, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate, wMType
		  FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		  UNION ALL
		  SELECT
			 RowID, wAgentCodeIn, wCurPenaltyHKD, wPeriodCodeIn, wIOURid, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wLastSettleDate, wMType
		  FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	      ),
		 cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll,wIOUType FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll,wIOUType FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		)
		INSERT INTO #sIOUPenaltyList (wPenaltyRID, wRefNo, wAgentCodeIn_IOU, wAgentCodeIn_ROLL, wCurPenalty, wSettleAmt)
			Select ip.RowID as wPenaltyRID, e.wRefNo, 
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
							(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
				   ip.wCurPenaltyHKD as wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
			From dbo.mSettlePeriod p WITH (NOLOCK)
				inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn				
				inner Join dbo.mAgent ag WITH (NOLOCK) on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join dbo.mSettlePeriod pg WITH (NOLOCK) on pg.wCompNo=p.wCompNo And pg.wCageCodeIn = p.wCageCodeIn
							And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
				LEFT Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp OR g.wLineGrp =  ag.wViewGrp
				Left Join #sIOUSettleList s on s.wPenaltyRID = ip.RowID
				Left Join cteAllIOUTran e on e.RowID = ip.wIOURid
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ip.wMType = @sMType
				AND e.wIOUType = @sSMSMType
			Group by ip.RowID, e.wRefNo, ip.wCurPenaltyHKD
			Having (isnull(ip.wCurPenaltyHKD,0)- isnull(SUM(s.wTotSetAmt),0))<>0;

	    ;WITH cteAllIOUPenaltyDtl AS (
			SELECT wIOURid, wCurPenaltyHKD, wYearMth, wPenaltyRID, wStatus, wType FROM dbo.eIOUPenaltyDtl AS eipd
			UNION ALL
			SELECT wIOURid, wCurPenaltyHKD, wYearMth, wPenaltyRID, wStatus, wType FROM arch.vwIOUPenaltyDtl AS vipd
		) 
		INSERT INTO #sIOUPenaltyDtl (wPenaltyRID, wIOURid, wTotPenalty, wMthPenalty, wMthSettle)
			Select i.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenaltyHKD) as wTotPenalty,
				   Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenaltyHKD ELSE 0 END)) as wMthPenalty,
				   Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle
			From #sIOUPenaltyList i
				Left Join #sIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
				Left join cteAllIOUPenaltyDtl sd WITH (NOLOCK) on sd.wPenaltyRID = i.wPenaltyRID
			Where sd.wStatus = 'A' And sd.wType='D'				
			Group by i.wPenaltyRID, sd.wIOURid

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
	end

	if @pShowLevel = 0 begin	

		;With TmpTotPenalty as (
			Select wIOURid, SUM(wDnTotPenalty) as wTotMthPenalty From #sIOUPenalty
			Group by wIOURid
		),
		cteAllIOUTran AS (
			 SELECT wCreditDay, wCheckOutDateTime, wCurDateTime, wCompNo, wCageCodeIn, RowID, wRefNo, wAmountHKD, wTotSetAmtHKD, 
			 wAgentCodeIn, wUpdBy, wTranType, wAgentCodeInRoll, wLastSettleDate, wStatus, wIOUType FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT wCreditDay, wCheckOutDateTime, wCurDateTime, wCompNo, wCageCodeIn, RowID, wRefNo, wAmountHKD, wTotSetAmtHKD, 
			 wAgentCodeIn, wUpdBy, wTranType, wAgentCodeInRoll, wLastSettleDate, wStatus, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty, wDaysPassed)
		Select 
			@sReportType, 'DD', 
			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName, iou.RowID as wIOURid, iou.wRefNo, 
			(iou.wAmountHKD / @sBase) as wIOUAmt,
			((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0),
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1) as wDaysPassed
		From
			cteAllIOUTran iou		
			inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
			Inner join	dbo.mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID
		Where 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','PO')
			AND (@pTranType = 'C' or @pShowOverDue = 'I' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--AND	((@pShowOverDue = 'Y' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0) Or
			--	(@pShowOverDue = 'N' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) <= 0))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)	
			AND iou.wIOUType = @sSMSMType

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
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN null ELSE MAX(i.wOverdueDay) END) as wMaxOverdueDay, 
			null as wCurMthPenalty,
			--(CASE WHEN @pShowOverDue ='N' THEN null ELSE SUM(i.wPenalty) END) as wCurMthPenalty, 
			(CASE WHEN @pShowOverDue ='N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty 
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn			
		Where i.wRecType = 'DD'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3
	end	

    ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCheckOutDateTime, wCurDateTime, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCheckOutDateTime, wCurDateTime, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
    )
    Insert into #sAfterRtnList_MC(wTranType,wRefNo,wAgentCodeIn,wAfterSettleAmt,wCurrCode)
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount),e.wCurrCode From cteAllIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			Convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) > @pDate
			And e.wTranType IN ('SR','IR','CIR','PR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			AND e.wIOUType = @sSMSMType
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn,e.wCurrCode

    ---------------------------------------------------------------------
    if (@pShowOverDue IN ('Y', 'I')) begin
		TRUNCATE TABLE #sIOUSettleList
		TRUNCATE TABLE #sIOUPenaltyList
		TRUNCATE TABLE #sIOUPenaltyDtl
		-- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
		;WITH cteAllIOUPenalty AS 
	     (
		  SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM dbo.eIOUPenalty AS eip
		  UNION ALL
		  SELECT RowID, wPeriodCodeIn, wAgentCodeIn, wMType FROM arch.vwIOUPenalty AS vip
	     ),
		cteAllIOUPenaltySettle AS (
		  SELECT wPenaltyRID, wAmount, wCurrCode, wSettleRID FROM dbo.eIOUPenaltySettle AS eips
		  UNION ALL
		  SELECT wPenaltyRID, wAmount, wCurrCode, wSettleRID FROM arch.vwIOUPenaltySettle AS vips
	     )
		INSERT INTO #sIOUSettleList (wPenaltyRID, wTotSetAmt, wMthSetAmt, wCurrCode)
			Select bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt, 
				isnull(Sum((CASE WHEN p.wYear+p.wMonth = @sYearMth_CutOff THEN bs.wAmount ELSE 0 END)),0) as wMthSetAmt,bs.wCurrCode
			From cteAllIOUPenaltySettle bs 
				inner join cteAllIOUPenalty m on m.RowID = bs.wSettleRID 
				inner join dbo.mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join dbo.mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn				
			Where (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <=@sMonth_CutOff))
				AND m.wMType = @sMType
			Group by bs.wPenaltyRID,bs.wCurrCode

		 ;WITH cteAllIOUPenalty AS 
	      (
		  SELECT RowID, wAgentCodeIn, wCurPenalty, wCurrCode, wPeriodCodeIn, wIOURid, wActionType, wDisable_Current, wDisable_Permanent,
		  wStatus, wLastSettleDate, wMType FROM dbo.eIOUPenalty AS eip
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wCurPenalty, wCurrCode, wPeriodCodeIn, wIOURid, wActionType, wDisable_Current, wDisable_Permanent,
		  wStatus, wLastSettleDate, wMType FROM arch.vwIOUPenalty AS vip
	      ),
		 cteAllIOUTran AS (
		  SELECT wRefNo, wAgentCodeIn, wAgentCodeInRoll, RowID, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, wAgentCodeInRoll, RowID, wIOUType FROM arch.vwIOUTran AS vit
		)
		 Insert into #sIOUPenaltyList (wPenaltyRID, wRefNo, wAgentCodeIn_IOU, wAgentCodeIn_ROLL, wCurPenalty, wSettleAmt, wCurrCode)
			Select ip.RowID as wPenaltyRID, e.wRefNo, 
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END) as wAgentCodeIn_IOU,
				   max(CASE WHEN e.wAgentCodeIn is null THEN ip.wAgentCodeIn ELSE 
							(CASE WHEN isnull(e.wAgentCodeInRoll, '') ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) END) as wAgentCodeIn_ROLL, 
				   ip.wCurPenalty as wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt, ip.wCurrCode
			From dbo.mSettlePeriod p
				inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn				
				inner Join dbo.mAgent ag on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join dbo.mSettlePeriod pg on pg.wCompNo=p.wCompNo And pg.wCageCodeIn = p.wCageCodeIn
							 And pg.wYear=@sYear_CutOff And pg.wMonth=@sMonth_CutOff
				Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
				Left Join #sIOUSettleList s on s.wPenaltyRID = ip.RowID AND s.wCurrCode = ip.wCurrCode
				Left Join cteAllIOUTran e on e.RowID = ip.wIOURid
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				And (p.wYear < @sYear_CutOff Or (p.wYear = @sYear_CutOff And p.wMonth <= @sMonth_CutOff))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ip.wMType = @sMType
				AND e.wIOUType = @sSMSMType
			Group by ip.RowID, e.wRefNo, ip.wCurPenalty, ip.wCurrCode
			Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0;

	     ;WITH cteAllIOUPenaltyDtl AS (
			SELECT wIOURid, wCurPenaltyHKD, wYearMth, wCurPenalty, wPenaltyRID, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd
			UNION ALL
			SELECT wIOURid, wCurPenaltyHKD, wYearMth, wCurPenalty, wPenaltyRID, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd
		)
		INSERT INTO #sIOUPenaltyDtl (wPenaltyRID, wIOURid, wTotPenalty, wMthPenalty, wMthSettle, wCurrCode)
			Select i.wPenaltyRID, sd.wIOURid, SUM(sd.wCurPenaltyHKD) as wTotPenalty,
				   Sum((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)) as wMthPenalty,
				   Max((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) as wMthSettle, 
				   i.wCurrCode
			From #sIOUPenaltyList i
				Left join cteAllIOUPenaltyDtl sd on sd.wPenaltyRID = i.wPenaltyRID And sd.wType='D'
				Left Join #sIOUSettleList ss on ss.wPenaltyRID = i.wPenaltyRID
			Where sd.wStatus = 'A'
			Group by i.wPenaltyRID, sd.wIOURid,i.wCurrCode

	     ;WITH cteAllIOUPenalty AS 
	     (
		  SELECT wIOURid, RowID, wMType FROM dbo.eIOUPenalty AS eip
		  UNION ALL
		  SELECT wIOURid, RowID, wMType FROM arch.vwIOUPenalty AS vip
	     )
		INSERT INTO #sIOUPenalty_MC
			Select
				(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END) as wAgentCodeIn,
				v.wAgentCodeInGrp as wDnAgentCodeIn, v.wAgentCodeIn as wDnAgentCodeInOrg,				
				s.wIOURid, i.wRefNo, 
				sum((CASE WHEN (@pShowSubLevel IN ('Y', 'D') or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(i.wCurPenalty,0) - ISNULL(i.wSettleAmt,0) ELSE 0 END))/@sBase as wDnTotPenalty,
				sum((CASE WHEN (@pShowSubLevel IN ('Y', 'D') or (@pShowSubLevel = 'N' And i.wAgentCodeIn_IOU=i.wAgentCodeIn_ROLL)) THEN
						ISNULL(sd.wMthPenalty,0)-ISNULL(sd.wMthSettle,0) ELSE 0 END))/@sBase as wDnMthPenalty,
				i.wCurrCode
			From #sIOUPenaltyList i
				inner Join cteAllIOUPenalty s on s.RowID = i.wPenaltyRID
				Left Join #sIOUPenaltyDtl sd on sd.wPenaltyRID = s.RowID
				inner join #sTmpLevelList v on v.wAgentCodeIn= i.wAgentCodeIn_IOU
			Where (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And s.wMType = @sMType
			Group by 
				(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN v.wLvlAgentCodeIn ELSE v.wAgentCodeInGrp END),
				v.wAgentCodeInGrp, v.wAgentCodeIn, s.wIOURid, i.wRefNo,i.wCurrCode

	end

    if @pShowLevel = 0 begin	-- Show Agent			
		--***********(DD_C) Detail of iou wCurrCode 多貨幣************************
		;With TmpTotPenalty as (
			Select wIOURid, SUM(wDnTotPenalty) as wTotMthPenalty, wCurrCode From #sIOUPenalty_MC
			Group by wIOURid, wCurrCode
		),
		cteAllIOUTran AS (
		  SELECT wCheckOutDateTime, wCurDateTime, wCreditDay, wCompNo, wCageCodeIn, RowID, wRefNo, wAmount, wTotSetAmt, wCurrCode,
		  wAgentCodeIn, wUpdBy, wTranType, wAgentCodeInRoll, wStatus, wLastSettleDate, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wCheckOutDateTime, wCurDateTime, wCreditDay, wCompNo, wCageCodeIn, RowID, wRefNo, wAmount, wTotSetAmt, wCurrCode,
		  wAgentCodeIn, wUpdBy, wTranType, wAgentCodeInRoll, wStatus, wLastSettleDate, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty,
			 wCurrCode, wDaysPassed)
		Select 
			@sReportType, 'DD_MC', 
			ag.wAgentCodeIn, ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, ag.wSort1, ag.wSort2, ag.wSort3, 
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
			ag.wAgentCodeIn, null as wDnAgentCode, null as wDnAgentName, ag.wSort1, ag.wSort2, ag.wSort3, ag.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName, iou.RowID as wIOURid, iou.wRefNo, 
			(iou.wAmount / @sBase) as wIOUAmt,
			((iou.wAmount- ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
					((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0),
			iou.wCurrCode, ((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1) as wDaysPassed
		From
			cteAllIOUTran iou		
			inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join dbo.mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList_MC ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn AND ir.wCurrCode = iou.wCurrCode
			Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID AND p.wCurrCode = iou.wCurrCode
		Where 
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And (iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND iou.wTranType IN ('SO','IO','CIO','PO')
			AND (@pTranType = 'C' or @pShowOverDue = 'I' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) <= @pDate
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--AND	((@pShowOverDue = 'Y' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 0) Or
			--	(@pShowOverDue = 'N' And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) <= 0))
			AND (@pOverDueDays is null or (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND iou.wIOUType = @sSMSMType
		/*****************end (DD_C) Detail of iou  wCurrCode多貨幣***********************************/

		/**********start H wCurrCode********************************/
		-- (H_C) Detail of agent (group all iou,wCurrCode)
		-- Need to Update Monthly and Total Penalty
		;With TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty, wCurrCode From #sIOUPenalty_MC
			Group by wAgentCodeIn, wCurrCode
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wTotPenalty, 
			 wCurrCode)
		Select 
			@sReportType, 'H_MC', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt),
			(CASE WHEN @pShowOverDue IN ('Y', 'I') THEN null ELSE MAX(i.wOverdueDay) END) as wMaxOverdueDay, 
			null as wCurMthPenalty,
			--(CASE WHEN @pShowOverDue ='N' THEN null ELSE SUM(i.wPenalty) END) as wCurMthPenalty, 
			(CASE WHEN @pShowOverDue ='N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty ,
			i.wCurrCode
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn AND p.wCurrCode = i.wCurrCode
		Where i.wRecType = 'DD_MC'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, i.wCurrCode

		/*****************end H wCurrCode***********************************/

	end		

	if @pGenSMS = 'Y' begin
		Declare @sTemplate_Hdr nvarchar(1000), @sTemplate_Dtl nvarchar(1000),@sTemplate_Hdr_Eng nvarchar(1000), @sTemplate_Dtl_Eng nvarchar(1000), @sSMS nvarchar(MAX), @sSMS_Dtl nvarchar(max), @sSMS_DtlTmp nvarchar(max)
		Declare @sTemplate_MultiCurrAmt nvarchar(1000),@sTemplate_MultiCurrAmt_Eng nvarchar(max),@sSMS_MultiCurrAmt nvarchar(max),@sSMS_MultiCurrAmtTmp nvarchar(max),
				@sTemplate_Dtl_MultiCurrAmt nvarchar(1000),@sTemplate_Dtl_MultiCurrAmt_Eng nvarchar(1000),@sSMS_Dtl_MultiCurrAmt nvarchar(max),@sSMS_Dtl_MultiCurrAmtTmp nvarchar(max),
				@sTemplate_MultiCurrAmt_Other nvarchar(1000), @sTemplate_MultiCurrAmt_Other_Eng nvarchar(1000),@sSMS_MultiCurrAmt_Other nvarchar(max),@sSMS_MultiCurrAmtTmp_Other nvarchar(max);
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
		Declare @sPrvDate DATETIME
		Declare @cReportType nvarchar(20), @cAgentCode nvarchar(20), @cAgentCodeIn varchar(14), @cAgentCode_Display nvarchar(30), @cIOUDateStr varchar(10), @cOverDueAmt NUMERIC(18,4), @cMaxOverDueDay int, 
				@cDueDateStr varchar(10), @cLineGrp nvarchar(10), @cWrittenLang varchar(50), @cCutOffDateStr varchar(10) , @cTotPenalty NUMERIC(18,4), @cShareGrp nvarchar(10),
				@cFreezeAmt NUMERIC(18,4), @cMasterCasinoCreditAmt NUMERIC(18,4), @cMthInterestAmt NUMERIC(18,4), @cBadDebtAmt NUMERIC(18,4), @cCurDatePenalty NUMERIC(18,4),
				@cCurMthPenalty NUMERIC(18,4), @cIOUAmt NUMERIC(18,4)
		Declare @cMultiCurr_OutstandAmt NUMERIC(18,4), @cMultiCurr_CurrCodeName nvarchar(20),@cMultiCurr_CurrCodeName_Eng nvarchar(20),
				@cMultiCurr_Amt NUMERIC(18,4), @cMultiCurr_Penalty NUMERIC(18,4), @cMultiCurr_Day int;
		DECLARE @cMultiCurr_OsAmt NUMERIC(18,4), @cMultiCurr_DebtAmt NUMERIC(18,4),@cMultiCurr_DueAmt NUMERIC(18,4),
				@cMultiCurr_FreezeAmt NUMERIC(18,4), @cMultiCurr_CreditAmt NUMERIC(18,4),@cMultiCurr_DatePenalty NUMERIC(18,4),
				@cMultiCurr_MthPenalty NUMERIC(18,4), @cMultiCurr_InterestAmt NUMERIC(18,4);
		Declare @cDnAgentCode nvarchar(20),@cDnAgentCode_Display nvarchar(30), @cDnAgentCodeIn varchar(14), @cDnAgentCName nvarchar(30),@cDnAgentEName nvarchar(40), @cDnIOUDateStr varchar(10), @cDnIOUAmt NUMERIC(18,4), @cDnOutstandAmt NUMERIC(18,4), @cDnOverDueAmt NUMERIC(18,4),
				@cMaxDnOverdueDay int, @cDnPenalty NUMERIC(18,4)
		Declare @cCompName nvarchar(30), @cRefNo varchar(15), @cOutStandAmt NUMERIC(18,4), @cOverDueDay int, @cPenalty NUMERIC(18,4)	
		Declare @cCageCName nvarchar(30), @cCageEName nvarchar(30), @cPreCageName nvarchar(30)
		Declare @sCompanyGrpName nvarchar(30), @sCompanyGrpId varchar(30), @sPenaltyDecPls int , @sCompanyGrpName_ENG nvarchar(30)
		Declare @sAcctPhoneNo_LineA varchar(50), @sAcctPhoneNo_LineOther varchar(50), @sDeptmentName nvarchar(40),@sDeptmentName_Eng nvarchar(40)
		Select @sCompanyGrpName =  wValue from dbo.mSysTable Where wItemCode ='COMPANY_GROUP'
		Select @sCompanyGrpId = wValue from dbo.mSysTable Where wItemCode ='COMPANY_GROUP_ID'
		Select @sCompanyGrpName_ENG = wValue from dbo.mSysTable Where wItemCode ='COMPANY_GROUP_ENG'
		SET @sPenaltyDecPls = 4;
		SET @sAcctPhoneNo_LineA = '';
		SET @sAcctPhoneNo_LineOther = '';
		SET @sDeptmentName = N'中央信貸部';
		SET @sDeptmentName_Eng = 'Central Credit Hotline';
		if (@sCompanyGrpId = 'SUNCITY' And @pLineGrp = '') begin
			-- SET @sCompanyGrpName = @sCompanyGrpName;
			SET @sPenaltyDecPls = 1;
			SET @sAcctPhoneNo_LineA = '+85388911282';
			SET @sAcctPhoneNo_LineOther = '+85388911282';
		END
        
		--2019-08-15 11:00 OP#32722，UE罰息報表（現況及歸還）， UE 環球客戶SMS
		--因為COMPANY_GROUP， COMPANY_GROUP_ID，COMPANY_GROUP_ENG 多個地方用，又和SMS不同，所以這裡先寫死
		IF @sIsTelb = 'Y'
		BEGIN
			SET @sCompanyGrpName = N'環球'
			SET @sCompanyGrpName_ENG = N'Universal'
			SET @sDeptmentName = N'貸款部';
			SET @sDeptmentName_Eng = 'Credit Hotline';
			SET @sAcctPhoneNo_LineA = '+85388911282';
			SET @sAcctPhoneNo_LineOther = '+85388911282';
		END
		---
		SET @sPrvDate = DATEADD(day, -1, @pDate);
		
		/******* 過期簽賬 (戶口) *********/
		if (@pShowOverDue = 'Y' And @pShowSubLevel = 'N') begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期 個人簽賬共 <MULTI_CURR_AMT>費用共 <MULTI_CURR_AMT_OTHER>' + char(13) + char(13) +
								 N'<SMS_DETAIL>'+ char(13) + N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 10:00至19:30';
			Set @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOverDueAmt> 萬,';
			SET @sTemplate_MultiCurrAmt_Other=N'<wCurrCodeName> <wTotPenalty> 萬 '

			Set @sTemplate_Hdr_Eng = N'This is to inform you that <wAgentCode> have overdue marker(s) <MULTI_CURR_AMT>' + char(13) + 'and charge is <MULTI_CURR_AMT_OTHER> (by <wCutOffDate>):' + char(13) + char(13) + 
									N'<SMS_DETAIL>' + char(13) + N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									N'Office hour: 10:00-19:30';
			Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOverDueAmt> million(s) ';
			SET @sTemplate_MultiCurrAmt_Other_Eng =N'(<wCurrCodeName>) <wTotPenalty> misllion(s) '
			
			IF @sIsTelb = 'Y'
			BEGIN
				SET @sTemplate_Dtl = N'單號 <wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, 已簽 <wDaysPassed> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
			    SET @sTemplate_Dtl_Eng = N'marker number <wRefNo>,<wOutStandAmt> million(s),<wDaysPassed> days overdue,charge <wCurrCodeName> <wPenalty> millions(s),'
			END
			ELSE
			BEGIN
				SET @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, 已簽 <wDaysPassed> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
			    SET @sTemplate_Dtl_Eng = N'<wCageCName>marker number <wRefNo>,<wOutStandAmt> million(s),<wDaysPassed> days overdue,charge <wCurrCodeName> <wPenalty> millions(s),'
			END
			
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp , m.wWrittenLang, m.wAgentCode_Display
					From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where s.wRecType = 'DD' And s.wOverDueAmt <> 0 and s.wPenalty > 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOverDueAmt, 
					   s.wTotPenalty, wd.wLineGrp, wd.wWrittenLang, wd.wAgentCode_Display
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
				Where s.wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			WHILE @@FETCH_STATUS = 0
			BEGIN
				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(cast(cast(substring(@cCutOffDateStr,5,2) as int) as varchar)+N'月'+
																			cast(cast(substring(@cCutOffDateStr,7,2) as int) as varchar)+N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				--轉為多貨幣
				--Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				--Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				END
				ELSE BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wCutOffDate>', isnull(CONVERT(VARCHAR(10),cast(@cCutOffDateStr AS DATE), 103),''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode_Display,''))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				END

				 -------轉為多貨幣顯示
				SET @sSMS_MultiCurrAmt = '';
				SET @sSMS_MultiCurrAmt_Other = ''
				DECLARE sms_amt_cursor CURSOR FOR
					With TmpWarnDtl as (
						Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
						From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
						Where s.wRecType = 'DD_MC' And s.wOverDueAmt <> 0 and s.wPenalty > 0
					)		
					Select  s.wTotOverDueAmt, s.wTotPenalty, ISNULL(c.wCName,s.wCurrCode) , s.wCurrCode
					From #sIOUWarnList s inner join 
						TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn LEFT OUTER JOIN
						dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
					Where s.wRecType = 'H_MC' AND s.wTotPenalty > 0 AND s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3;

				OPEN sms_amt_cursor
				FETCH NEXT FROM sms_amt_cursor INTO  @cMultiCurr_Amt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
				WHILE @@FETCH_STATUS = 0
				BEGIN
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

				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT>',@sSMS_MultiCurrAmt);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT_OTHER>',@sSMS_MultiCurrAmt_Other);
				-----end多貨幣顯示-----------------------------------
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				SET @cPreCageName = NULL;
				DECLARE smsdtlcursor CURSOR FOR				
					--Select s.wCompName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty
					Select s.wCageCName,ca.wEName, s.wRefNo, s.wOutstandAmt, s.wDaysPassed, s.wPenalty, ISNULL(c.wCName,s.wCurrCode) , s.wCurrCode
					From #sIOUWarnList s
					INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
					LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
					Where s.wRecType = 'DD_MC' And s.wOverDueAmt <> 0 And s.wPenalty > 0 And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverdueDay, s.wRecType, s.wRefNo
				OPEN smsdtlcursor;
				--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cCageEName , @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty, @cMultiCurr_CurrCodeName , @cMultiCurr_CurrCodeName_Eng
				WHILE @@FETCH_STATUS = 0
				BEGIN
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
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
					--轉為多貨幣
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDaysPassed>', isnull(convert(varchar(5), @cOverDueDay),''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName)
					END
					ELSE BEGIN
						IF @cPreCageName IS NULL OR @cPreCageName <> @cCageEName
						BEGIN
							SET @cPreCageName = ISNULL(@cCageEName, '')
							SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', CONCAT(@cPreCageName, ' – '))
						END
						ELSE
						BEGIN
							SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', '')
						END
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt / 100, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDaysPassed>', isnull(convert(varchar(5), @cOverDueDay),''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty / 100, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng)
					END --Set Common value
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
					
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName,@cCageEName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
				END;
				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTotPenalty, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
		/******* 只有利息 (戶口) *********/
        else if (@pShowOverDue = 'I' AND @pShowSubLevel = 'N') begin	
				--Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode> 逾期費用共 <MULTI_CURR_AMT>' + char(13) + 
				--					 N'<SMS_DETAIL>' + N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
				--					 N'辦公時間: 早上11:00至晚上7:00'
				--SET @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotPenalty> 萬,'
				----Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
				--Set @sTemplate_Dtl = N'<wCageCName>-單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
				----SET @sTemplate_Dtl_MultiCurrAmt = N'逾期 <wOverDueDay> 天,費用 <wPenalty> 萬'
				--Set @sTemplate_Hdr_Eng = N'This is to inform you that <wAgentCode> have overdue charge is <MULTI_CURR_AMT> (by <wCutOffDate>)' + char(13) +
				--					 N'<SMS_DETAIL>' +
				--					 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
				--					 N'Office hour: 10:00-19:30 ';
				--Set @sTemplate_Dtl_Eng = N'<wCageCName>-marker number <wRefNo>, <wOverDueDay> days overdue, charge (<wCurrCodeName>) <wPenalty> million(s),'
				--					 --  <wTotOutstandAmt> 萬
				--Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotPenalty> million(s).';

				Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期 個人簽賬共 <MULTI_CURR_AMT>費用共 <MULTI_CURR_AMT_OTHER>' + char(13) + char(13) +
								 N'<SMS_DETAIL>'+ char(13) + N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 10:00至19:30';
				Set @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOverDueAmt> 萬,';
				SET @sTemplate_MultiCurrAmt_Other=N'<wCurrCodeName> <wTotPenalty> 萬 '

				Set @sTemplate_Hdr_Eng = N'This is to inform you that <wAgentCode> have overdue marker(s) <MULTI_CURR_AMT>' + char(13) +  'and charge is <MULTI_CURR_AMT_OTHER> (by <wCutOffDate>):' + char(13) + char(13) + 
										N'<SMS_DETAIL>' + char(13) + N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
										N'Office hour: 10:00-19:30';
				Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOverDueAmt> million(s) ';
				SET @sTemplate_MultiCurrAmt_Other_Eng =N'(<wCurrCodeName>) <wTotPenalty> misllion(s) '
			
				IF @sIsTelb = 'Y'
				BEGIN
					SET @sTemplate_Dtl = N'單號 <wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, 已簽 <wDaysPassed> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
					SET @sTemplate_Dtl_Eng = N'marker number <wRefNo>,<wOutStandAmt> million(s),<wDaysPassed> days overdue,charge <wCurrCodeName> <wPenalty> millions(s),'
				END
				ELSE
				BEGIN
					SET @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, 已簽 <wDaysPassed> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
					SET @sTemplate_Dtl_Eng = N'<wCageCName>marker number <wRefNo>,<wOutStandAmt> million(s),<wDaysPassed> days overdue,charge <wCurrCodeName> <wPenalty> millions(s),'
				END
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where s.wRecType = 'DD' And s.wOverDueAmt = 0 and s.wPenalty > 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotPenalty, wd.wLineGrp , m.wWrittenLang , m.wAgentCode_Display
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join dbo.mAgent m on s.wAgentCodeIn = m.wAgentCodeIn
				Where s.wRecType = 'H'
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
				if @pShowSubLevel = 'N' begin
					SET @sSMS_MultiCurrAmt = '';
					DECLARE sms_amt_cursor CURSOR FOR
						With TmpWarnDtl as (
							Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
							From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
							Where s.wRecType = 'DD_MC' And s.wOverDueAmt = 0 and s.wPenalty > 0
						)		
						Select s.wTotOverDueAmt, s.wTotPenalty, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
						From #sIOUWarnList s 					
							inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
							LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
						Where s.wRecType = 'H_MC' AND s.wTotPenalty > 0 AND s.wReportType = @cReportType AND s.wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3

					OPEN sms_amt_cursor
					FETCH NEXT FROM sms_amt_cursor INTO  @cMultiCurr_Amt,@cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
					WHILE @@FETCH_STATUS = 0
					BEGIN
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

						FETCH NEXT FROM sms_amt_cursor INTO  @cMultiCurr_Amt,@cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
					END

					CLOSE sms_amt_cursor;
					DEALLOCATE sms_amt_cursor;

					SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT>',@sSMS_MultiCurrAmt);
					SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_AMT_OTHER>',@sSMS_MultiCurrAmt_Other);

					Set @sSMS_Dtl = '';
					SET @cPreCageName = NULL;
					DECLARE smsdtlcursor CURSOR FOR				
						--Select s.wCompName, s.wRefNo, s.wPenalty, s.wOverdueDay
						Select s.wCageCName, s.wRefNo, s.wPenalty, s.wDaysPassed, ISNULL(c.wCName,s.wCurrCode), ca.wEName , s.wCurrCode, s.wOutstandAmt
						From #sIOUWarnList s
						LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
						INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
						Where s.wRecType = 'DD_MC' And s.wOverDueAmt = 0 And s.wPenalty > 0 And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverdueDay, s.wRecType, s.wRefNo
					OPEN smsdtlcursor;
					--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cIOUAmt, @cOverDueDay, @cMultiCurr_CurrCodeName, @cCageEName, @cMultiCurr_CurrCodeName_ENG, @cOutStandAmt
					WHILE @@FETCH_STATUS = 0
					BEGIN
						if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') begin 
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
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cIOUAmt, default, default))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDaysPassed>', isnull(convert(varchar(5), @cOverDueDay),''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', isnull(@cMultiCurr_CurrCodeName,''))
						end
						else begin
							IF @cPreCageName IS NULL OR @cPreCageName <> @cCageEName
							BEGIN
								SET @cPreCageName = ISNULL(@cCageEName, '')
								SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', CONCAT(@cPreCageName, ' – '))
							END
							ELSE
							BEGIN
								SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', '')
							END
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cIOUAmt / 100, default, default))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDaysPassed>', isnull(convert(varchar(5), @cOverDueDay),''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', isnull(@cMultiCurr_CurrCodeName_ENG,''))
						end

						Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
						----
						--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
						FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cIOUAmt, @cOverDueDay, @cMultiCurr_CurrCodeName, @cCageEName, @cMultiCurr_CurrCodeName_ENG, @cOutStandAmt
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
		
		-- Update data
		BEGIN TRY
			BEGIN TRAN	
			--- Clear Old Data
			Update w set w.wStatus = 'X'
				From dbo.eIOUWarn w
					inner Join dbo.mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
					Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
				Where w.wDate = @pDate and w.wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)		
					And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
					AND (w.wMType = @sSMSMType)
			--- Update Need Not Send to 'N'
			Update #sIOUWarnSMS Set wNeedNotSend = 'N'
			--- Find Last Status of Warn List of each agent (some agent need to set to Not Send)
			;With TmpWarnList as (
				Select wReportType, wAgentCodeIn, max(wDate) as wLastDate--, MAX(wUpdDt) AS wLastUpdDt 
				From dbo.eIOUWarn Where wReportType = @sReportType And wMType = @sSMSMType 
				Group by wReportType, wAgentCodeIn
			), cteTmpWarnUpdDtList AS (
				SELECT eiw.wReportType, eiw.wAgentCodeIn, MAX(eiw.wUpdDt) AS wLastUpdDt 
				FROM dbo.eIOUWarn eiw
				INNER JOIN TmpWarnList twl
					ON twl.wAgentCodeIn = eiw.wAgentCodeIn
					AND twl.wReportType = eiw.wReportType
					AND eiw.wDate = twl.wLastDate
					And eiw.wMType = @sSMSMType 
				Group by eiw.wReportType, eiw.wAgentCodeIn
			)
			Update s Set s.wNeedNotSend = 'Y'
				From #sIOUWarnSMS s
					Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left Join cteTmpWarnUpdDtList ctw on ctw.wReportType = @sReportType And ctw.wAgentCodeIn = s.wAgentCodeIn
					Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
						And iw.wNeedNotSend = 'Y' And iw.wMType = @sSMSMType AND iw.wUpdDt = ctw.wLastUpdDt
				Where iw.RowID is not null
			Insert into dbo.eIOUWarn 
				(wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt, wMType)
			Select @pDate, @sReportType, 'H', s.wAgentCodeIn, @pShowOverDue, @pShowSubLevel, @pOverDueDays, s.wMessage, s.wNeedNotSend, null, 'O', @pUpdBy, @sCurDateTime, @sSMSMType 
				From #sIOUWarnSMS s
					Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate 
							And iw.wStatus != 'X' And iw.wMType = @sSMSMType
				Where iw.RowID is null
			-----------------------------------------------------------------------------
			COMMIT;			
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
		END CATCH	
	end


		---- Update data
		--BEGIN TRY
		--	BEGIN TRAN	
		--	--- Clear Old Data
		--	Update w set w.wStatus = 'X'
		--		From dbo.eIOUWarn w
		--			inner Join dbo.mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
		--			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
		--			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
		--		Where w.wDate = @pDate and w.wReportType = @sReportType
		--			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		--			And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)		
		--			And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
		--			AND (w.wMType = @sSMSMType)
		--	--- Update Need Not Send to 'N'
		--	Update #sIOUWarnSMS Set wNeedNotSend = 'N'
		--	--- Find Last Status of Warn List of each agent (some agent need to set to Not Send)
		--	;With TmpWarnList as (
		--		Select wReportType, wAgentCodeIn, max(wDate) as wLastDate--, MAX(wUpdDt) AS wLastUpdDt 
		--		From dbo.eIOUWarn Where wReportType = @sReportType And wMType = @sSMSMType 
		--		Group by wReportType, wAgentCodeIn
		--	), cteTmpWarnUpdDtList AS (
		--		SELECT eiw.wReportType, eiw.wAgentCodeIn, MAX(eiw.wUpdDt) AS wLastUpdDt 
		--		FROM dbo.eIOUWarn eiw
		--		INNER JOIN TmpWarnList twl
		--			ON twl.wAgentCodeIn = eiw.wAgentCodeIn
		--			AND twl.wReportType = eiw.wReportType
		--			AND eiw.wDate = twl.wLastDate
		--			And eiw.wMType = @sSMSMType 
		--		Group by eiw.wReportType, eiw.wAgentCodeIn
		--	)
		--	Update s Set s.wNeedNotSend = 'Y'
		--		From #sIOUWarnSMS s
		--			Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
		--			Left Join cteTmpWarnUpdDtList ctw on ctw.wReportType = @sReportType And ctw.wAgentCodeIn = s.wAgentCodeIn
		--			Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
		--				And iw.wNeedNotSend = 'Y' And iw.wMType = @sSMSMType AND iw.wUpdDt = ctw.wLastUpdDt
		--		Where iw.RowID is not null
		--	--- Insert SMS Message (Status - S [Send], O [Have Not Send])
		--	Insert into dbo.eIOUWarn 
		--		(wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt, wMType)
		--	Select @pDate, @sReportType, 'H', s.wAgentCodeIn, @pShowOverDue, @pShowSubLevel, @pOverDueDays, s.wMessage, s.wNeedNotSend, null, 'O', @pUpdBy, @sCurDateTime, @sSMSMType 
		--		From #sIOUWarnSMS s
		--			Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate 
		--					And iw.wStatus != 'X' And iw.wMType = @sSMSMType
		--		Where iw.RowID is null
		--	-----------------------------------------------------------------------------
		--	COMMIT;			
		--END TRY
		--BEGIN CATCH
		--	if @@TRANCOUNT <> 0 ROLLBACK;
		--END CATCH	
	end

	--select * FROM #sIOUWarnSMS
	-------------------------------------------------------------------------------------------------------------
	if @pGenSMS = 'Y' begin
		Select top 1 s.* from #sIOUWarnList s
			Where s.wRecType In ('H')
			Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo
	end
	else begin
		if (@pShowOverDue ='Y' And @pShowSubLevel ='N') begin
			Select s.* from #sIOUWarnList s
			Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0 AND s.wTotPenalty > 0) or (s.wRecType = 'DD' And s.wOverDueAmt <>0 AND s.wPenalty > 0)) --2017-04-09在生成SMS的時候有判斷wDnPenalty > 0 
			Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo
		end
		else begin
			if (@pShowOverDue = 'Y') BEGIN --2017-03-22 直接授信（包括下線） 和 股東（包括下線）找出wRecType = 'D'
				Select s.* from #sIOUWarnList s
				Where ((s.wRecType = 'H' And s.wTotOverDueAmt <>0 AND s.wTotPenalty > 0) or (s.wRecType = 'D' And s.wDnOverDueAmt <>0 AND s.wDnPenalty > 0)) --2017-04-09在生成SMS的時候有判斷wDnPenalty > 0 
				--Where wDnAgentCodeIn In ('9000028847', '1000011872')
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo 
			end
			else if (@pShowOverDue ='N') begin
				Select s.* from #sIOUWarnList s
					Where s.wRecType In ('H','D')			
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo 
			END
            else if (@pShowOverDue ='I') begin
				;With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn
					From #sIOUWarnList s 
					Where s.wRecType = 'DD' And s.wOverDueAmt = 0 and s.wPenalty > 0
				)	
				SELECT s.* from #sIOUWarnList s
				inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					Where s.wRecType In ('H','D')
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo 
			end
		end
	end
exitsp:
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
	exec spa.WriteTableLog @sDefaultMainCompNo, @sCageCodeIn, @sAgentCodeIn, 0, 'spqGetIOUWarnList', null, @sContentNew, 'i', @pUpdBy, @sUpdDt, 
								   @sLogRtnCode output, @sLogErrMsg output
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



GO
