SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/* 借貸到期/過期表 */
CREATE  PROCEDURE [spq].[GetIOUWarnList]
(
	/*

	[{"pAgentCodeIn":"","pTranType":"O","pShowSubLevel":"N","pShowOverDue":"Y","pDate":"2018-02-17T00:00:00Z","pShowLevel":"0","pShowLineGrp":"X","pOverDueDays":null,"pLineGrp":"","pGenSMS":"Y","pUpdBy":1000003986,"pMType":"IOU","bSort":null,"bPageNum":1,"bPageSize":20,"bLangCd":null,"bTraceID":null,"bMainCompNo":null,"bMainCageCodeIn":null,"bMainCounter":null,"bCageCodeIn":null,"bCounter":null,"bUsrId":null,"bToken":null,"bIp":null,"bDelayTime":0,"bActionType":null,"bNonceToken":null,"bUserLineGrp":null,"bFromIPadUserId":null,"bIsOperateNewDbFlow":false}]

	exec [dbo].[spqGetIOUWarnList] '', 'O','Y','Y', '01/06/2014', '3', '', null, '', 'Y', 1000000001
	exec spqGetIOUWarnList '1000031423', 'O','N','N', '09/19/2014', '0', '', 0, '', 'Y', 1000000000
	-- AgentLevel =0
		-- (5天後/當天)到期簽賬
		exec spqGetIOUWarnList '', 'O','N','N', '02/01/2013', '0', '', -5, '', 'Y', 1000000000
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
	/*  *************************** ***************************
		加上處理多貨幣，Template table加上相應的Multi Currency Table即在原Table上面加上_MC. e.g. #sAfterRtnList_MC，
		而#sIOUWarnList的wRecType= DD_MC/D_MC/H_MC為多貨幣的數據,裏面的Filter或Logic按多貨幣處理

		2017-03-22 
		（1）報表和生成提示訊息用同一個sp，生成提示訊息要分多貨幣顯示，報表只顯示港幣的
		（2）只有利息 部分是參考sp:GetIOUWarnListRollex，然後分多貨幣
		（3）報表部分中直接授信（包括下線）跟股東（包括下線）一樣，都是顯示wRecType = 'D'部分

		2019-08-15 11:00 OP#32722，UE罰息報表（現況及歸還）， UE 環球客戶SMS
		2020-06-19 OP#39092,不包括個人借貸單所產生的罰息

		***************************   ***************************  */		

	@pAgentCodeIn	    AS			VARCHAR(14) = NULL,	
	@pTranType			AS			VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
	@pShowSubLevel      AS			VARCHAR(1) = NULL,  -- N = 單一 / Y = 包括下線 / D = 直接授信(包括下線) /
	@pShowOverDue	    AS			VARCHAR(1),		 -- Y = 只顯示過期M / N= 只顯示未過期M / I = 只有利息	
	@pDate				AS			DATETIME = NULL,
	@pShowLevel			AS VARCHAR(2),					 -- 層 : 0 = 全部, 3 = 股東  (vwLevelSet)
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
		wPenalty NUMERIC(18,4),
		wCurrCode  VARCHAR(3),
		-- Sorting
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wDnSort1 nvarchar(20),
		wDnSort2 nvarchar(20),
		wDnSort3 nvarchar(20),
		wIOUType varchar(10)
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
    */
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime, @sInclude smallint
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6), @sCutOffDateStr varchar(10)
    Declare @sYearMth_CutOff varchar(6), @sYear_CutOff varchar(4), @sMonth_CutOff varchar(2)
    Declare @sDefaultMainCompNo int, @sBase int, @sReportType varchar(20), @sDefaultMainCageCodeIn varchar(14)
	Declare @sCurDateTime datetime, @sMType varchar(10), @sIsTelb VARCHAR(1)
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
	--IF ISNULL(@sYearMth,'') = '' SET @sYearMth = CONVERT(VARCHAR(6), GETDATE(),112)
	IF @pShowSubLevel = 'D' BEGIN
		INSERT #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp)
		select wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeIn 
		FROM dbo.fnGetDirectCreditAccAgentList(@pAgentCodeIn, 'Y') 
    END
    ELSE IF @pShowLevel = 0 begin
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
				Select ag.wAgentCodeIn, ag.wLvlAgentCodeIn, ag.wLevel
				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') AS sh
				INNER JOIN dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') AS ag
				ON ag.wLvlAgentCodeIn = sh.wLvlAgentCodeIn
				Where (sh.wLevel = @pShowLevel AND sh.wIsShare = 1 AND sh.wLvlAgentCodeIn = sh.wAgentCodeIn) And
						((@pShowSubLevel = 'N' And ag.wAgentCodeIn = ag.wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		end
		else begin
			Insert #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
				SELECT ag.wAgentCodeIn, ag.wLvlAgentCodeIn, ag.wLevel 
				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') AS sh
				INNER JOIN dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') AS ag
				ON ag.wLvlAgentCodeIn = sh.wLvlAgentCodeIn
				Where (sh.wLevel = @pShowLevel AND sh.wIsShare = 1 AND sh.wLvlAgentCodeIn = sh.wAgentCodeIn) And
						((@pShowSubLevel = 'N' And ag.wAgentCodeIn = ag.wLvlAgentCodeIn And ag.wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y') And ag.wLvlAgentCodeIn = @pAgentCodeIn))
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
 --Select * from #sTmpLevelList2 Where wAgentCodeIn='1000010942'
 --Select * from #sTmpLevelList; return;
	END
	
	-- OP#15900, 借貸提示短訊不需顯示U線的M, 27/04/2018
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
		  SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wRefNo, wAgentCodeIn, wAgentCodeInRoll FROM arch.vwIOUTran AS vit WITH (NOLOCK)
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
			Group by ip.RowID, e.wRefNo, ip.wCurPenaltyHKD
			Having (isnull(ip.wCurPenaltyHKD,0)- isnull(SUM(s.wTotSetAmt),0))<>0;

	     WITH cteAllIOUPenaltyDtl AS (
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
			cteAllIOUTran AS (
				SELECT RowID, wAgentCodeIn, wTranType, wIOUType FROM dbo.eIOUTran AS eit
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType, wIOUType FROM arch.vwIOUTran AS vit
		     ),
			cteAllIOUPenaltyDtl AS (
			    SELECT wIOURid, wDate, wCurPenaltyHKD, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd
			    UNION ALL
			    SELECT wIOURid, wDate, wCurPenaltyHKD, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd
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
			)
			Insert into #sIOUPenalty_CurDate			
				Select v.wLvlAgentCodeIn as wAgentCodeIn, SUM(IIF(ISNULL(i.wIOUType,'') = 'CH',0, p.wDayPenalty)) --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
					   -- ag.wAgentCodeIn as wDnAgentCodeIn, i.wAgentCodeIn as wDnAgentCodeInOrg, p.wIOURid, wDayPenalty
				From TmpIOUPenaltyDaily p
					inner join cteAllIOUTran i on i.RowID = p.wIOURid
					inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn 
					inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
					Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Where p.wDayPenalty > 0
					  And (i.wTranType In ('IO','CIO') or  
						  (i.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
				Group by v.wLvlAgentCodeIn 	
--Select * from #sIOUPenalty_CurDate	
		end
	end

	  if @pShowLevel = 0 begin	-- Show Agent		
		-- (DD) Detail of iou

		;With TmpTotPenalty as (
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty From #sIOUPenalty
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
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty, wIOUType)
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
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0),iou.wIOUType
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

		-----------------------------------------------------------------------------------------------------					
		-- (H) Detail of agent (group all iou)
		-- Need to Update Monthly and Total Penalty
		;With cteAllIOUTran AS (
		  SELECT RowID, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		), TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty i
			INNER JOIN cteAllIOUTran t on i.wIOURid = t.RowID AND ISNULL(t.wIOUType,'') <> 'CH'   --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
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
	end		--- Show Share
    else begin
		-- (DD) Detail of iou

		;With TmpTotPenalty as (
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty From #sIOUPenalty
			Group by wIOURid
		),
		cteAllIOUTran AS (
		  SELECT wCreditDay, wCheckOutDateTime, wCurDateTime, wCageCodeIn, wAgentCodeIn, wCompNo, RowID, wRefNo, wStatus, wAmountHKD,
		  wTotSetAmtHKD, wTranType, wAgentCodeInRoll, wUpdBy, wLastSettleDate, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wCreditDay, wCheckOutDateTime, wCurDateTime, wCageCodeIn, wAgentCodeIn, wCompNo, RowID, wRefNo, wStatus, wAmountHKD,
		  wTotSetAmtHKD, wTranType, wAgentCodeInRoll, wUpdBy, wLastSettleDate, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty, wIOUType)
		Select 
			@sReportType, 'DD', 
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) as wAgentCodeIn,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wCName ELSE ag.wCName END) as wAgentName,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wTelSMS ELSE ag.wTelSMS END) as wAgentTelSMS,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort1 ELSE ag.wSort1 END) as wSort1,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort2 ELSE ag.wSort2 END) as wSort2,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort3 ELSE ag.wSort3 END) as wSort3,
			(CASE WHEN @pShowOverDue in ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName, iou.RowID as wIOURid, iou.wRefNo, 
			(CASE WHEN @pTranType = 'O' AND @pShowOverDue = 'I' AND iou.wStatus <> 'O' THEN 0 else iou.wAmountHKD END / @sBase) as wIOUAmt,
			((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
					((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,	
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0) as wPenlty
		    ,iou.wIOUType
		FROM
			cteAllIOUTran iou		
			inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join dbo.mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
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
		;With cteAllIOUTran AS (
		  SELECT RowID, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		),TmpTotPenalty as (
			Select wDnAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty i
			INNER JOIN cteAllIOUTran t on i.wIOURid = t.RowID AND ISNULL(t.wIOUType,'') <> 'CH'   --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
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
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverdueDay) END) as wDnMaxOverdueDay,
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
		;WITH cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wDate, ect.wType, ect.wAgentCodeIn, ect.wCurrCode, ect.wAmount, ect.wTranType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wDate, vct.wType, vct.wAgentCodeIn, vct.wCurrCode, vct.wAmount, vct.wTranType FROM arch.vwCapitalTran AS vct WITH (nolock)
		), cteAllCreditTran AS (
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		),cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		), TmpTotPenalty as (
				Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty From #sIOUPenalty i
				INNER JOIN cteAllIOUTran t ON i.wIOURid = t.RowID AND ISNULL(t.wIOUType,'') <> 'CH'   --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
				Group by wAgentCodeIn
		)
		, TmpCreditList as (
			Select c.wAgentCodeIn, isnull(c.wMasterCasinoCreditAmt,0)/@sBase as wMasterCasinoCreditAmt
				From cteAllCreditTran c
				Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate) AND (c.wCurrCode = 'HKD') --2017-03-22 這裡的wCurrCode要用港幣，參考GetIOUWarnListRollex		 		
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

 -------------End 正常數據(HKD)-------------------------
/****************End HKD ****************************************/


/**********多貨幣數據 Start***********************/
 -- Get Return IOU List after the cutoffDate
    ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCheckOutDateTime, wCurDateTime FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCheckOutDateTime, wCurDateTime FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
    )
    Insert into #sAfterRtnList_MC(wTranType,wRefNo,wAgentCodeIn,wAfterSettleAmt,wCurrCode)
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount),e.wCurrCode From cteAllIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			Convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) > @pDate
			And e.wTranType IN ('SR','IR','CIR','PR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn,e.wCurrCode
--Select * from #sAfterRtnList_MC order by wRefNo
--select * from #sTmpLevelList Where wAgentCodeIn <> wAgentCodeInGrp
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
		  SELECT wRefNo, wAgentCodeIn, wAgentCodeInRoll, RowID FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, wAgentCodeInRoll, RowID FROM arch.vwIOUTran AS vit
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
			Group by ip.RowID, e.wRefNo, ip.wCurPenalty, ip.wCurrCode
			Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0;

	     WITH cteAllIOUPenaltyDtl AS (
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
--Select * from #sIOUPenalty Order by wIOURid, wRefNo; return; 

		-- Find Daily Penalty if show downline
		if (@pShowSubLevel IN ('Y', 'D')) begin
			--Declare @sPrvCutOffDate datetime
			SET @sPrvCutOffDate = DATEADD(d, -1, @sCutOffDate);
			;WITH cteAllIOUPenalty AS 
		     (
			 SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM dbo.eIOUPenalty AS eip
			 UNION ALL
			 SELECT wIOURid, wDisable_Current, wDisable_Permanent, wMType FROM arch.vwIOUPenalty AS vip
		     ), 
			cteAllIOUPenaltyDtl AS (
			    SELECT wIOURid, wDate, wCurPenalty, wCurrCode, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd
			    UNION ALL
			    SELECT wIOURid, wDate, wCurPenalty, wCurrCode, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd
			),
			cteAllIOUTran AS (
				SELECT RowID, wAgentCodeIn, wTranType, wIOUType FROM dbo.eIOUTran AS eit
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType, wIOUType FROM arch.vwIOUTran AS vit
		     ),
		     TmpIOUPenaltyDaily as (
				Select d.wIOURid, isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wPrvDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wCurDayPenalty,
					isnull(SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase -
					isnull(SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)),0)/@sBase as wDayPenalty,
					d.wCurrCode
				From cteAllIOUPenaltyDtl d
				inner join cteAllIOUPenalty i on i.wIOURid = d.wIOURid
				Where d.wDate In (@sCutOffDate, @sPrvCutOffDate) And d.wType='D' And d.wStatus ='A'
					  And i.wDisable_Current != 1 And i.wDisable_Permanent != 1
					  And i.wMType = @sMType
				Group by d.wIOURid,d.wCurrCode
			)
			Insert into #sIOUPenalty_CurDate_MC		
				Select v.wLvlAgentCodeIn as wAgentCodeIn, SUM(p.wDayPenalty), p.wCurrCode
					   -- ag.wAgentCodeIn as wDnAgentCodeIn, i.wAgentCodeIn as wDnAgentCodeInOrg, p.wIOURid, wDayPenalty
				From TmpIOUPenaltyDaily p
					inner join cteAllIOUTran i on i.RowID = p.wIOURid
					inner join #sTmpLevelList v on v.wAgentCodeIn=i.wAgentCodeIn 
					inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
					Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Where p.wDayPenalty > 0
					  And (i.wTranType In ('IO','CIO') or  
						  (i.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
					  AND ISNULL(i.wIOUType,'') <> 'CH'    --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
				Group by v.wLvlAgentCodeIn, p.wCurrCode				
--Select * from #sIOUPenalty_CurDate					  
		end
	end

    if @pShowLevel = 0 begin	-- Show Agent			
		--***********(DD_C) Detail of iou wCurrCode 多貨幣************************
		;With TmpTotPenalty as (
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty, wCurrCode From #sIOUPenalty_MC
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
			 wCurrCode, wIOUType)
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
			iou.wCurrCode, iou.wIOUType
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
		/*****************end (DD_C) Detail of iou  wCurrCode多貨幣***********************************/

		/**********start H wCurrCode********************************/
		-- (H_C) Detail of agent (group all iou,wCurrCode)
		-- Need to Update Monthly and Total Penalty
		;With cteAllIOUTran AS (
		  SELECT RowID, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		),TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty, wCurrCode From #sIOUPenalty_MC i
			INNER JOIN cteAllIOUTran t on i.wIOURid = t.RowID AND ISNULL(t.wIOUType,'') <> 'CH'   --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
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

	end		--- Show Share
    else begin
		-- (DD) Detail of iou
		;With TmpTotPenalty as (
			Select wIOURid, SUM(CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END) as wTotMthPenalty, wCurrCode From #sIOUPenalty_MC
			Group by wIOURid, wCurrCode
		),
		cteAllIOUTran AS (
			 SELECT wCheckOutDateTime, wCurDateTime, wCreditDay, wCompNo, wCageCodeIn, RowID, wRefNo, wAmount, wTotSetAmt, wCurrCode,
			 wAgentCodeIn, wUpdBy, wTranType, wAgentCodeInRoll, wStatus, wLastSettleDate, wAmountHKD, wIOUType FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT wCheckOutDateTime, wCurDateTime, wCreditDay, wCompNo, wCageCodeIn, RowID, wRefNo, wAmount, wTotSetAmt, wCurrCode,
			 wAgentCodeIn, wUpdBy, wTranType, wAgentCodeInRoll, wStatus, wLastSettleDate, wAmountHKD, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
			 wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt, wOverdueDay, wPenalty, 
			 wCurrCode, wIOUType)
		Select 
			@sReportType, 'DD_MC', 
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) as wAgentCodeIn,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wCName ELSE ag.wCName END) as wAgentName,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wTelSMS ELSE ag.wTelSMS END) as wAgentTelSMS,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort1 ELSE ag.wSort1 END) as wSort1,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort2 ELSE ag.wSort2 END) as wSort2,
			(CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN ag2.wSort3 ELSE ag.wSort3 END) as wSort3,
			(CASE WHEN @pShowOverDue in ('Y', 'I') THEN @sCutOffDate ELSE Convert(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) END) as wCutOffDate, 
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))) AS wDueDate,
			ag.wAgentCodeIn, ag.wAgentCode, ag.wCName, ag.wSort1, ag.wSort2, ag.wSort3, iou.wAgentCodeIn as wDnAgentCodeInOrg,
			iou.wCompNo, comp.wCName as wCompName, iou.wCageCodeIn, cg.wCName, iou.RowID as wIOURid, iou.wRefNo, 
			(CASE WHEN @pTranType = 'O' AND @pShowOverDue = 'I' AND iou.wStatus <> 'O' THEN 0 else iou.wAmountHKD END / @sBase) as wIOUAmt,
			((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) AS wOutstandAmt,
			(CASE WHEN (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 0 THEN  
					((iou.wAmount- ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / @sBase) ELSE 0 END) as wOverDueAmt,	
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay) as wOverdueDay, isnull(p.wTotMthPenalty,0) as wPenlty,
			iou.wCurrCode, iou.wIOUType
		FROM
			cteAllIOUTran iou		
			inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join dbo.mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeInGrp
			Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList_MC ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn AND ir.wCurrCode = iou.wCurrCode
			Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
			Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
			Left Join TmpTotPenalty p on p.wIOURid = iou.RowID AND p.wCurrCode = iou.wCurrCode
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




		/*********D wCurrCode**************************************************************/
		-- (D_MC) Detail of downline agent (group all iou)
		;With cteAllIOUTran AS (
		  SELECT RowID, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		), TmpTotPenalty as (
			Select wDnAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty, wCurrCode From #sIOUPenalty_MC  i
			INNER JOIN cteAllIOUTran t on i.wIOURid = t.RowID AND ISNULL(t.wIOUType,'') <> 'CH'   --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
			Group by wDnAgentCodeIn, wCurrCode
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, wMaxOverdueDay,
			 wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3,
			 wDnIOUAmt, wDnOutstandAmt, wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty, 
			 wCurrCode)
		Select 
			@sReportType, 'D_MC', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate, MAX(i.wOverdueDay),
			i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3,
			SUM(i.wIOUAmt), SUM(i.wOutstandAmt), SUM(i.wOverDueAmt), 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(i.wOverdueDay) END) as wDnMaxOverdueDay,
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wDnPenalty,
			i.wCurrCode
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wDnAgentCodeIn=i.wDnAgentCodeIn AND p.wCurrCode = i.wCurrCode
		Where i.wRecType = 'DD_MC'
			  --And (@pShowOverDue = 'N' or (@pShowOverDue = 'Y' And i.wOverDueAmt <> 0))
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3,
				 i.wDnAgentCodeIn, i.wDnAgentCode, i.wDnAgentName, i.wDnSort1, i.wDnSort2, i.wDnSort3, i.wCurrCode

		/**************End D wCurrCode*************************************************************/


		/**********H wCurrCode************************************************/
		-- (H wCurrCode) Detail of Share (group all downline agent, wCurrCode)
		-- Need to Update Daily, Monthly and Total Penalty
		;WITH cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wDate, ect.wType, ect.wAgentCodeIn, ect.wCurrCode, ect.wAmount, ect.wTranType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wDate, vct.wType, vct.wAgentCodeIn, vct.wCurrCode, vct.wAmount, vct.wTranType FROM arch.vwCapitalTran AS vct WITH (nolock)
		),cteAllCreditTran AS (
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCreateDate, wUpdDt, wStatus, wMasterCasinoCreditAmt, wCurrCode, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteAllIOUTran AS (
		  SELECT RowID, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		), TmpTotPenalty as (
			Select wAgentCodeIn, SUM(wDnTotPenalty) as wTotPenalty, wCurrCode From #sIOUPenalty_MC i
			INNER JOIN cteAllIOUTran t on i.wIOURid = t.RowID AND ISNULL(t.wIOUType,'') <> 'CH'   --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
			Group by wAgentCodeIn, wCurrCode
		)
		, TmpCreditList as (
			Select c.wAgentCodeIn, MAX(isnull(c.wMasterCasinoCreditAmt,0)/@sBase) as wMasterCasinoCreditAmt, c.wCurrCode
				From cteAllCreditTran c
				Where c.wCreateDate <= @sCutOffDate And (c.wStatus = 'O' or c.wUpdDt > @sCutOffDate)
				GROUP BY c.wAgentCodeIn,c.wCurrCode --2018-2-27 R#44694,OP#13401 Bug 借貸提示訊息問題,參考借貸提示順便改了借貸提示(海外/營運)
		)
		, TmpMthInterestList as (
			SELECT ct.wAgentCodeIn,	SUM(isnull(ct.wAmount,0) * (CASE WHEN ct.wTranType='CS' THEN 1 ELSE -1 END))/@sBase as wMthInterestAmt,
				  ct.wCurrCode
				FROM cteAllCapitalTran ct 
				WHERE (ct.wDate<=@sCutOffDate) And ct.wType ='M'
				Group by ct.wAgentCodeIn, ct.wCurrCode
		)
		Insert into #sIOUWarnList
			(wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
			 wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay, wCurMthPenalty, wCurDatePenalty, wTotPenalty, wMasterCasinoCreditAmt, wMthInterestAmt, 
			 wCurrCode)
		Select 
			@sReportType, 'H_MC', 
			i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, MAX(i.wCutOffDate), 
			(CASE WHEN @pShowOverDue = 'N' THEN MAX(i.wDueDate) ELSE null END) as wDueDate,			
			SUM(i.wDnIOUAmt), SUM(i.wDnOutstandAmt), SUM(i.wDnOverDueAmt),  
			MAX(i.wMaxOverdueDay) as wMaxOverdueDay, 
			--(CASE WHEN @pShowOverDue = 'N' THEN null ELSE MAX(wDnMaxOverDueDay) END) as wMaxOverdueDay, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE sum(i.wDnPenalty) END) as wCurMthPenalty, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(pc.wDnDayPenalty),0) END) as wCurDatePenalty, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(p.wTotPenalty),0) END) as wTotPenalty, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(cr.wMasterCasinoCreditAmt),0) END) as wMasterCasinoCreditAmt, 
			(CASE WHEN @pShowOverDue = 'N' THEN null ELSE isnull(Max(mi.wMthInterestAmt),0) END) as wMthInterestAmt,
			i.wCurrCode
		From #sIOUWarnList i
			Left Join TmpTotPenalty p on p.wAgentCodeIn=i.wAgentCodeIn AND p.wCurrCode = i.wCurrCode
			Left Join TmpCreditList cr on cr.wAgentCodeIn=i.wAgentCodeIn AND cr.wCurrCode = i.wCurrCode
			Left Join TmpMthInterestList mi on mi.wAgentCodeIn=i.wAgentCodeIn AND mi.wCurrCode = i.wCurrCode
			Left Join #sIOUPenalty_CurDate_MC pc on pc.wAgentCodeIn=i.wAgentCodeIn	AND pc.wCurrCode = i.wCurrCode		
		Where i.wRecType = 'D_MC'
		Group by i.wAgentCodeIn, i.wAgentCode, i.wAgentName, i.wAgentTelSMS, i.wSort1, i.wSort2, i.wSort3, i.wCurrCode;

		/**********End H wCurrCode************************************************/

	End

/***********End 多貨幣數據***********************************/

--Select * from #sIOUWarnList where wRecType = 'D';
	-- Report No need get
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
		DECLARE @sTemplate_PenaltyDtl nvarchar(1000),@sTemplate_PenaltyDtl_Eng nvarchar(1000),@sSMS_PenaltyDtlTmp nvarchar(4000),@cIOUType varchar(10);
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
		SET @sDeptmentName_Eng = 'Central Credit Hotline: ';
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
			SET @sDeptmentName_Eng = 'Credit Hotline: ';
			SET @sAcctPhoneNo_LineA = '+85388911282';
			SET @sAcctPhoneNo_LineOther = '+85388911282';
		END
		---
		SET @sPrvDate = DATEADD(day, -1, @pDate);
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 未到期簽賬 (戶口/股東) *********/
		if (@pShowOverDue = 'N') begin
			-- (?天後/當天)到期簽賬
			if @pShowSubLevel = 'N' begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>閣下' +
									 (CASE WHEN @pOverDueDays is NULL THEN N'今天到期' WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'簽賬提示: ' + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
									 N'<wAgentCode> 簽賬共 <MULTI_CURR_AMT>' + char(13) +
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 10:00至19:30';

									 --  <wTotOutstandAmt> 萬
				Set @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOutstandAmt> 萬,';

				-- ENG Version
				Set @sTemplate_Hdr_Eng = N'This is to inform you that ' +
									 (CASE WHEN @pOverDueDays is NULL THEN N'today you have overdue marker(s) ' WHEN @pOverDueDays = 0 THEN N'today you have overdue marker(s) ' 
									 ELSE N'will have overdue markers(s) <wOverDueDays> days later ' END) + N'(by <wWarnDate>): ' + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
									 N'The balance of <wAgentCode> is <MULTI_CURR_AMT>' + char(13) +
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 ';

									 --  <wTotOutstandAmt> 萬
				Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOutstandAmt> million(s).,';
			end
			else begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>' + N'您的下線' + 
									 (CASE WHEN @pOverDueDays is NULL THEN N'今天到期' WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'簽賬提示: ' + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
								     N'<SMS_DETAIL>' +
									 (CASE WHEN @pOverDueDays is null THEN N'' WHEN @pOverDueDays = 0 THEN N'' ELSE N'於<wDueDate>到期' + char(13) END) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 10:00至19:30'
				Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 簽賬共 <DTL_MULTI_CURR_AMT>'
				 --<wDnOutstandAmt> 萬
				Set @sTemplate_Dtl_MultiCurrAmt = N'<wCurrCodeName> <wDnOutstandAmt> 萬,';

				-- ENG Version
				Set @sTemplate_Hdr_Eng = N'This is to inform you that your sub-agent ' + 
									 (CASE WHEN @pOverDueDays is NULL THEN N'today have overdue marker(s) ' WHEN @pOverDueDays = 0 THEN N'today have overdue marker(s) ' ELSE N'will have overdue marker(s) <wOverDueDays> days later ' END) + N'(by <wWarnDate>): ' + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
								     N'<SMS_DETAIL>' +
									 (CASE WHEN @pOverDueDays is null THEN N'expire on <wDueDate>' WHEN @pOverDueDays = 0 THEN N'expire on <wDueDate>' ELSE N'and will be expired on <wDueDate>' END) + char(13) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 '
				Set @sTemplate_Dtl_Eng = N'<wDnAgentCode> <wDnAgentCName> have <DTL_MULTI_CURR_AMT>'
				 --<wDnOutstandAmt> 萬
				Set @sTemplate_Dtl_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wDnOutstandAmt> marker(s),';
			end
			-- Generate
			DECLARE smscursor CURSOR FOR
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOutstandAmt, 
					   isnull(s.wMaxOverdueDay,0) * (CASE WHEN s.wMaxOverdueDay <0 THEN -1 ELSE 1 END) as wMaxOverdueDay, 
					   convert(varchar(10), s.wDueDate,112) as wDueDateStr, m.wLineGrp, m.wWrittenLang , m.wAgentCode_Display
				From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
				Where s.wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			WHILE @@FETCH_STATUS = 0
			BEGIN

				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN -- Checking agent main lang for sms format
					Set @sSMS = REPLACE(@sTemplate_Hdr, '<wAgentCode>', isnull(@cAgentCode,''))
					Set @sSMS = REPLACE(@sSMS, '<wWarnDate>', isnull(--cast(cast(substring(@sCutOffDateStr,1,4) as int) as varchar)+'年'+
																	 cast(cast(substring(@sCutOffDateStr,5,2) as int) as nvarchar)+N'月'+
				  													 cast(cast(substring(@sCutOffDateStr,7,2) as int) as nvarchar)+N'日',''))
					IF (ISNULL(@pOverDueDays, 0) != 0) BEGIN
						SET @sSMS = REPLACE(@sSMS, '<wOverDueDays>', cast(abs(@pOverDueDays) as varchar))
					END				
					--Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(cast(cast(substring(@cIOUDateStr,5,2) as int) as nvarchar)+N'月'+
					--												cast(cast(substring(@cIOUDateStr,7,2) as int) as nvarchar)+N'日',''))
					-----轉為多貨幣顯示
					-----Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
					--Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
					Set @sSMS = REPLACE(@sSMS, '<wDueDate>', isnull(cast(cast(substring(@cDueDateStr,5,2) as int) as nvarchar)+N'月'+
																	cast(cast(substring(@cDueDateStr,7,2) as int) as nvarchar)+N'日',''))
				end
				else begin
					Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wAgentCode>', isnull(@cAgentCode_Display,''))
					Set @sSMS = REPLACE(@sSMS, '<wWarnDate>', isnull(CONVERT(VARCHAR(10),cast(@sCutOffDateStr AS DATE), 103),'')) 
					IF (ISNULL(@pOverDueDays, 0) != 0) BEGIN
						SET @sSMS = REPLACE(@sSMS, '<wOverDueDays>', cast(abs(@pOverDueDays) as varchar))
					END				
					--Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(cast(cast(substring(@cIOUDateStr,5,2) as int) as nvarchar)+N'月'+
					--												cast(cast(substring(@cIOUDateStr,7,2) as int) as nvarchar)+N'日',''))
					-----轉為多貨幣顯示
					-----Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
					--Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
					Set @sSMS = REPLACE(@sSMS, '<wDueDate>', isnull(CONVERT(VARCHAR(10),cast(@cDueDateStr AS DATE), 103),''))
				end
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				 --轉為多貨幣顯示
				if @pShowSubLevel = 'N' begin
					SET @sSMS_MultiCurrAmt = '';
					DECLARE sms_osamt_cursor CURSOR FOR
						SELECT s.wTotOutstandAmt, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
							From #sIOUWarnList s LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
							WHERE s.wRecType = 'H_MC' AND s.wReportType = @cReportType AND s.wAgentCodeIn = @cAgentCodeIn;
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
				else if @pShowSubLevel IN ('Y','D') begin	--直接授信（包括下線） 和 股東（包括下線）
					print('@pShowSubLevel');
						print(@cReportType);
						print(@cAgentCodeIn);
						--select * from #sIOUWarnList;
					Set @sSMS_Dtl = '';				
					DECLARE smsdtlcursor CURSOR FOR				
						Select s.wDnAgentCode, s.wDnAgentName , convert(varchar(10), s.wCutOffDate,112), s.wDnOutstandAmt, m.wAgentCode_Display, m.wEName
						From #sIOUWarnList s INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wDnAgentCodeIn
						Where s.wRecType = 'D' And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo
					OPEN smsdtlcursor;
					FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt, @cDnAgentCode_Display, @cDnAgentEName
					WHILE @@FETCH_STATUS = 0
					BEGIN
						print('----');						
						if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') begin
							Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
							--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
							--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnIOUDate>', isnull(cast(cast(substring(@cDnIOUDateStr,5,2) as int) as nvarchar)+N'月'+
																							cast(cast(substring(@cDnIOUDateStr,7,2) as int) as nvarchar)+N'日',''))
						end
						else begin
							Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wDnAgentCode>', isnull(@cDnAgentCode_Display, ''))
							--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
							--	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
							SET @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>','')				
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnIOUDate>', isnull(CONVERT(VARCHAR(10),cast(@cDnIOUDateStr AS DATE), 103),''))
						end
					    --轉為多語言 
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))

						--轉為多貨幣顯示
						SET @sSMS_Dtl_MultiCurrAmt = '';
						DECLARE sms_dtl_osamt_cursor CURSOR FOR
							SELECT s.wDnOutstandAmt, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
								From #sIOUWarnList s LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
								WHERE s.wRecType = 'D_MC' AND s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn AND s.wDnAgentCode = @cDnAgentCode;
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
						FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt, @cDnAgentCode_Display, @cDnAgentEName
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
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cWrittenLang, @cAgentCode_Display
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (戶口) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel = 'N') begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期簽賬共 <MULTI_CURR_AMT>費用共 <MULTI_CURR_AMT_OTHER>' + char(13) + 
								 N'<SMS_DETAIL>' + N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 10:00至19:30';
			Set @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOverDueAmt> 萬,';
			SET @sTemplate_MultiCurrAmt_Other=N'<wCurrCodeName> <wTotPenalty> 萬,'

			Set @sTemplate_Hdr_Eng = N'This is to inform you that <wAgentCode> have overdue marker(s) <MULTI_CURR_AMT>' + char(13) +  'and charge is <MULTI_CURR_AMT_OTHER> (by <wCutOffDate>):' + char(13) + 
									N'<SMS_DETAIL>' + N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									N'Office hour: 10:00-19:30';
			Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOverDueAmt> million(s) ';
			SET @sTemplate_MultiCurrAmt_Other_Eng =N'(<wCurrCodeName>) <wTotPenalty> misllion(s) '
			IF @sIsTelb = 'Y'
			BEGIN
				SET @sTemplate_Dtl = N'<wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, <PENALTY_DETAIL>'
				Set @sTemplate_Dtl_Eng = N'<wRefNo>,<wOutStandAmt> million(s),<PENALTY_DETAIL>'
			END
			ELSE
			BEGIN
				SET @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, <PENALTY_DETAIL>'
				Set @sTemplate_Dtl_Eng = N'<wCageCName>marker number <wRefNo>,<wOutStandAmt> million(s),<PENALTY_DETAIL>'
			END
			SET @sTemplate_PenaltyDtl = N'逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
			SET @sTemplate_PenaltyDtl_Eng = N'<wOverDueDay> days overdue,charge <wCurrCodeName> <wPenalty> millions(s),'
			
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
					Where s.wRecType = 'H_MC' AND s.wAgentCodeIn = @cAgentCodeIn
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
					Select s.wCageCName,ca.wEName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty, ISNULL(c.wCName,s.wCurrCode) , s.wCurrCode, s.wIOUType
					From #sIOUWarnList s
					INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
					LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
					Where s.wRecType = 'DD_MC' And s.wOverDueAmt <> 0 And s.wPenalty > 0 And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverdueDay, s.wRecType, s.wRefNo
				OPEN smsdtlcursor;
				--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cCageEName , @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty, @cMultiCurr_CurrCodeName , @cMultiCurr_CurrCodeName_Eng, @cIOUType
				WHILE @@FETCH_STATUS = 0
				BEGIN
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
					BEGIN
						IF @cPreCageName IS NULL OR @cPreCageName <> @cCageCName
						BEGIN
							SET @cPreCageName = ISNULL(@cCageCName, '')
							SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', CONCAT(@cPreCageName, '-'))
						END
						ELSE
						BEGIN
							SET @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCageCName>', '')
						END
					--Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
						
					--轉為多貨幣
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName)
						SET @sSMS_PenaltyDtlTmp = REPLACE(@sTemplate_PenaltyDtl, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
						Set @sSMS_PenaltyDtlTmp = REPLACE(@sSMS_PenaltyDtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
						Set @sSMS_PenaltyDtlTmp = REPLACE(@sSMS_PenaltyDtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName)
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
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty / 100, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng)
                        SET @sSMS_PenaltyDtlTmp = REPLACE(@sTemplate_PenaltyDtl_Eng, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
						Set @sSMS_PenaltyDtlTmp = REPLACE(@sSMS_PenaltyDtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty / 100, default, default))
						Set @sSMS_PenaltyDtlTmp = REPLACE(@sSMS_PenaltyDtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng)
					END --Set Common value
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<PENALTY_DETAIL>', IIF(ISNULL(@cIOUType,'') = 'CH','',isnull(@sSMS_PenaltyDtlTmp,'')))  --2020-06-19 OP#39092,個人借貸單不顯示罰息
					--2017-03-22 Dtl不需要再分多貨幣了，一種貨幣對應一條記錄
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

					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName,@cCageEName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng, @cIOUType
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
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (股東) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel IN ('Y','D')) begin	 --股東（包括下線）和 直接授信（包括下線） 用相同的template
			--2019-08-15 11:00 OP#32722，UE罰息報表（現況及歸還）， UE 環球客戶SMS
			IF @sIsTelb = 'Y'
			BEGIN
				IF @pShowSubLevel = 'D'
				BEGIN
					Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 您的下線' + char(13) + N'<SMS_DETAIL>' + 
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 10:00至19:30';

					Set @sTemplate_Hdr_Eng = N'This is to inform you that your Sub-Agent (by <wCutOffDate>):' + char(13) + N'<SMS_DETAIL>' + 
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30';
				END
				ELSE
				BEGIN
					Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 您的下線' + char(13) + N'<SMS_DETAIL>' + 
									 N'<wShareGrp> 線本日逾期費用明細如下:' + char(13) + 
									 N'總簽賬: <MULTI_CURR_OSAMT>' + char(13) +
									 N'逾期簽賬: <MULTI_CURR_DUEAMT>' + char(13) + 
									 N'凍結數: <MULTI_CURR_FREEZEAMT>' + char(13) +							 
									 N'本月應收費用共 <MULTI_CURR_MTHPENALTY>' + char(13) +
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上10:00至19:30';

					Set @sTemplate_Hdr_Eng = N'This is to inform you that your Sub-Agent (by <wCutOffDate>):' + char(13) + N'<SMS_DETAIL>' + 
									 N'Outstanding balance: <MULTI_CURR_OSAMT>' + char(13) +
									 N'Overdue marker(s): <MULTI_CURR_DUEAMT>' + char(13) + 
									 N'Freeze amount: <MULTI_CURR_FREEZEAMT>' + char(13) + 
									 N'Total charge for current month: <MULTI_CURR_MTHPENALTY>' + char(13) +
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30';
				END
			END
			ELSE
			BEGIN
				Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 您的下線' + char(13) + N'<SMS_DETAIL>' + 
									 N'<wShareGrp> 線本日逾期費用明細如下:' + char(13) + 
									 N'總簽賬: <MULTI_CURR_OSAMT>' + char(13) +
									 N'逾期簽賬: <MULTI_CURR_DUEAMT>' + char(13) + N'凍結數: <MULTI_CURR_FREEZEAMT>' + char(13) +
									 N'全線本日逾期費用 <MULTI_CURR_DATEPENALTY>' + char(13) +
									 N'本月應收費用共 <MULTI_CURR_MTHPENALTY>' + char(13) +
									 N'月息存款: <MULTI_CURR_INTERESTAMT>' + char(13) +
									 -- N'累積費用合共: <wTotPenalty> 萬, ' + char(13) +
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 10:00至19:30';

				Set @sTemplate_Hdr_Eng = N'This is to inform you that your Sub-Agent (by <wCutOffDate>):' + char(13) + N'<SMS_DETAIL>' + 
									 N'Outstanding balance: <MULTI_CURR_OSAMT>' + char(13) + 
									 N'Overdue marker(s): <MULTI_CURR_DUEAMT>' + char(13) + N'Freeze amount: <MULTI_CURR_FREEZEAMT>' + char(13) + 
									 N'Overdue charge(s): <MULTI_CURR_DATEPENALTY>' + char(13) + 
									 N'Total charge for current month: <MULTI_CURR_MTHPENALTY>' + char(13) + N'Monthly fix deposit: <MULTI_CURR_INTERESTAMT>' + char(13) +  
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30';
			END


			Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 連下線簽賬共 <DTL_MULTI_CURR_OSAMT> 逾期 <DTL_MULTI_CURR_DUEAMT>(最長 <wMaxDnOverdueDay> 天), ' +
								 N'費用<DTL_MULTI_CURR_PENALTY> '

			Set @sTemplate_Dtl_Eng = N'The balance of <wDnAgentCode> <wDnAgentCName> (including sub-agent) is <DTL_MULTI_CURR_OSAMT> overdue amount is <DTL_MULTI_CURR_DUEAMT> ' +
									 N'(the longest is <wMaxDnOverdueDay> days overdue), charge <DTL_MULTI_CURR_PENALTY> .'

			Set @sTemplate_MC_OsAmt = N'(<wCurrCodeName>) <wTotOutstandAmt> 萬,';
			--Set @sTemplate_MC_DebtAmt = N'(<wCurrCodeName>) <wBadDebtAmt> 萬,';
			Set @sTemplate_MC_DueAmt = N'(<wCurrCodeName>) <wTotOverDueAmt> 萬,';
			Set @sTemplate_MC_FreezeAmt = N'(<wCurrCodeName>) <wFreezeAmt> 萬,';
			--Set @sTemplate_MC_CreditAmt = N'(<wCurrCodeName>) <wMasterCasinoCreditAmt> 萬,';
			Set @sTemplate_MC_DatePenalty = N'(<wCurrCodeName>) <wCurDatePenalty> 萬,';
			Set @sTemplate_MC_MthPenalty = N'(<wCurrCodeName>) <wCurMthPenalty> 萬,';
			Set @sTemplate_MC_InterestAmt = N'(<wCurrCodeName>) <wMthInterestAmt> 萬,';

			Set @sTemplate_Dtl_MC_OsAmt = N'(<wCurrCodeName>) <wDnOutstandAmt> 萬,';
			Set @sTemplate_Dtl_MC_DueAmt = N'(<wCurrCodeName>) <wDnOverDueAmt> 萬,';
			Set @sTemplate_Dtl_MC_Penalty = N'(<wCurrCodeName>) <wDnPenalty> 萬,';

			Set @sTemplate_MC_OsAmt_Eng = N'(<wCurrCodeName>) <wTotOutstandAmt> million(s),';
			--Set @sTemplate_MC_DebtAmt_Eng = N'(<wCurrCodeName>) <wBadDebtAmt>  million(s),';
			Set @sTemplate_MC_DueAmt_Eng = N'(<wCurrCodeName>) <wTotOverDueAmt>  million(s),';
			Set @sTemplate_MC_FreezeAmt_Eng = N'(<wCurrCodeName>) <wFreezeAmt>  million(s),';
			--Set @sTemplate_MC_CreditAmt_Eng = N'(<wCurrCodeName>) <wMasterCasinoCreditAmt>  million(s),';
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
					From dbo.mAgentLevel vs 
						inner join (Select s.wAgentCodeIn	From #sIOUWarnList s Where s.wRecType = 'H') a on a.wAgentCodeIn = vs.wAgentCodeIn
						inner join dbo.mAgent m on m.wAgentCodeIn = vs.wLvlAgentCodeIn
					Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And vs.wAgentLevel = 2
				)
				,TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp , m.wWrittenLang
					From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where s.wRecType = 'D' And s.wDnOverDueAmt <> 0 And s.wDnPenalty > 0
				)
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112), g.wShareGrp, isnull(s.wTotOutstandAmt, 0), isnull(s.wFreezeAmt, 0), 
					   isnull(s.wMasterCasinoCreditAmt, 0), isnull(s.wMthInterestAmt, 0), isnull(s.wBadDebtAmt, 0), isnull(s.wTotOverDueAmt, 0), isnull(s.wCurDatePenalty,0 ), 
					   isnull(s.wCurMthPenalty, 0), isnull(s.wTotPenalty, 0), wd.wLineGrp, wd.wWrittenLang
				From #sIOUWarnList s
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join TmpShareGrpList g on g.wAgentCodeIn = s.wAgentCodeIn
				Where s.wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										   @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp, @cWrittenLang
			WHILE @@FETCH_STATUS = 0
			BEGIN
				if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '') BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(cast(cast(substring(@cCutOffDateStr,5,2) as int) as varchar)+ N'月'+
																			cast(cast(substring(@cCutOffDateStr,7,2) as int) as varchar)+ N'日',''))
					Set @sSMS = REPLACE(@sSMS, '<wShareGrp>', isnull(@cShareGrp,''))
					--1 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
					--2 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wBadDebtAmt>', dbo.FormatNumber(@cBadDebtAmt, default, default))
					--3 轉為多貨幣  	Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
					--4 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wFreezeAmt>', dbo.FormatNumber(@cFreezeAmt, default, default))
					--5 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMasterCasinoCreditAmt, default, default))
					--6 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wMthInterestAmt>', dbo.FormatNumber(@cMthInterestAmt, default, default))
					--7 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wCurDatePenalty>', dbo.FormatNumber(@cCurDatePenalty, default, default))
					--8 轉為多貨幣 Set @sSMS = REPLACE(@sSMS, '<wCurMthPenalty>', dbo.FormatNumber(@cCurMthPenalty, default, default))
					-- Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				END
				ELSE BEGIN
					Set @sSMS = REPLACE(@sTemplate_Hdr_Eng, '<wCutOffDate>', isnull(CONVERT(VARCHAR(10),cast(@cCutOffDateStr AS DATE), 103),''))
					Set @sSMS = REPLACE(@sSMS, '<wShareGrp>', isnull(@cShareGrp,''))
					Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				END
				
				/******************1~8轉為多貨幣*****************/
				SET @sSMS_MC_OsAmt = '';
				SET @sSMS_MC_DebtAmt  = '';
				SET @sSMS_MC_DueAmt  = '';
				SET @sSMS_MC_FreezeAmt = '';
				SET @sSMS_MC_CreditAmt = '';
				SET @sSMS_MC_DatePenalty = '';
				SET @sSMS_MC_MthPenalty = '';
				SET @sSMS_MC_InterestAmt = '';
				DECLARE sms_amt_cursor CURSOR FOR				
					With TmpShareGrpList as (
						Select vs.wAgentCodeIn, m.wAgentCode as wShareGrp
						From dbo.mAgentLevel vs 
							inner join (SELECT DISTINCT s.wAgentCodeIn FROM #sIOUWarnList s Where s.wRecType = 'H_MC') a on a.wAgentCodeIn = vs.wAgentCodeIn
							inner join dbo.mAgent m on m.wAgentCodeIn = vs.wLvlAgentCodeIn
						Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And vs.wAgentLevel = 2
					)
					,TmpWarnDtl as (
						Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
						From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
						Where s.wRecType = 'D_MC' And s.wDnOverDueAmt <> 0 And s.wDnPenalty > 0
					)
					Select  isnull(s.wTotOutstandAmt, 0), isnull(s.wFreezeAmt, 0), isnull(s.wMasterCasinoCreditAmt, 0), 
						isnull(s.wMthInterestAmt, 0), isnull(s.wBadDebtAmt, 0), isnull(s.wTotOverDueAmt, 0), 
						isnull(s.wCurDatePenalty,0 ), isnull(s.wCurMthPenalty, 0), ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
					From #sIOUWarnList s
						inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
						inner join TmpShareGrpList g on g.wAgentCodeIn = s.wAgentCodeIn 
						LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
					Where s.wRecType = 'H_MC' AND s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3;
				OPEN sms_amt_cursor;
				FETCH NEXT FROM sms_amt_cursor INTO @cMultiCurr_OsAmt, @cMultiCurr_FreezeAmt, @cMultiCurr_CreditAmt,
													@cMultiCurr_InterestAmt,@cMultiCurr_DebtAmt,@cMultiCurr_DueAmt,
													@cMultiCurr_DatePenalty, @cMultiCurr_MthPenalty,@cMultiCurr_CurrCodeName,
													@cMultiCurr_CurrCodeName_Eng ;							
				WHILE @@FETCH_STATUS = 0
				BEGIN

					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
					BEGIN
						--1 wTotOutstandAmt
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sTemplate_MC_OsAmt,'<wTotOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OsAmt, default, default));
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sSMS_MC_OsAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--2 wBadDebtAmt
						--SET @sSMS_MC_DebtAmtTmp = REPLACE(@sTemplate_MC_DebtAmt,'<wBadDebtAmt>', dbo.FormatNumber(@cMultiCurr_DebtAmt, default, default));
						--SET @sSMS_MC_DebtAmtTmp = REPLACE(@sSMS_MC_DebtAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--3 wTotOverDueAmt
						SET @sSMS_MC_DueAmtTmp = REPLACE(@sTemplate_MC_DueAmt,'<wTotOverDueAmt>', dbo.FormatNumber(@cMultiCurr_DueAmt, default, default));
						SET @sSMS_MC_DueAmtTmp = REPLACE(@sSMS_MC_DueAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--4 wFreezeAmt
						SET @sSMS_MC_FreezeAmtTmp = REPLACE(@sTemplate_MC_FreezeAmt,'<wFreezeAmt>', dbo.FormatNumber(@cMultiCurr_FreezeAmt, default, default));
						SET @sSMS_MC_FreezeAmtTmp = REPLACE(@sSMS_MC_FreezeAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--5 wMasterCasinoCreditAmt
						--SET @sSMS_MC_CreditAmtTmp = REPLACE(@sTemplate_MC_CreditAmt,'<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMultiCurr_CreditAmt, default, default));
						--SET @sSMS_MC_CreditAmtTmp = REPLACE(@sSMS_MC_CreditAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--6 wCurDatePenalty
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sTemplate_MC_DatePenalty,'<wCurDatePenalty>', dbo.FormatNumber(@cMultiCurr_DatePenalty, default, default));
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sSMS_MC_DatePenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--7 wCurMthPenalty
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sTemplate_MC_MthPenalty,'<wCurMthPenalty>', dbo.FormatNumber(@cMultiCurr_MthPenalty, default, default));
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sSMS_MC_MthPenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

						--8 wMthInterestAmt
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sTemplate_MC_InterestAmt,'<wMthInterestAmt>', dbo.FormatNumber(@cMultiCurr_InterestAmt, default, default));
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sSMS_MC_InterestAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);
					END
					ELSE BEGIN
					--1 wTotOutstandAmt
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sTemplate_MC_OsAmt_Eng,'<wTotOutstandAmt>', dbo.FormatNumber(@cMultiCurr_OsAmt / 100, default, default));
						SET @sSMS_MC_OsAmtTmp = REPLACE(@sSMS_MC_OsAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--2 wBadDebtAmt
						--SET @sSMS_MC_DebtAmtTmp = REPLACE(@sTemplate_MC_DebtAmt_Eng,'<wBadDebtAmt>', dbo.FormatNumber(@cMultiCurr_DebtAmt / 100, default, default));
						--SET @sSMS_MC_DebtAmtTmp = REPLACE(@sSMS_MC_DebtAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--3 wTotOverDueAmt
						SET @sSMS_MC_DueAmtTmp = REPLACE(@sTemplate_MC_DueAmt_Eng,'<wTotOverDueAmt>', dbo.FormatNumber(@cMultiCurr_DueAmt / 100, default, default));
						SET @sSMS_MC_DueAmtTmp = REPLACE(@sSMS_MC_DueAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--4 wFreezeAmt
						SET @sSMS_MC_FreezeAmtTmp = REPLACE(@sTemplate_MC_FreezeAmt_Eng,'<wFreezeAmt>', dbo.FormatNumber(@cMultiCurr_FreezeAmt / 100, default, default));
						SET @sSMS_MC_FreezeAmtTmp = REPLACE(@sSMS_MC_FreezeAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--5 wMasterCasinoCreditAmt
						--SET @sSMS_MC_CreditAmtTmp = REPLACE(@sTemplate_MC_CreditAmt_Eng,'<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMultiCurr_CreditAmt / 100, default, default));
						--SET @sSMS_MC_CreditAmtTmp = REPLACE(@sSMS_MC_CreditAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--6 wCurDatePenalty
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sTemplate_MC_DatePenalty_Eng,'<wCurDatePenalty>', dbo.FormatNumber(@cMultiCurr_DatePenalty / 100, default, default));
						SET @sSMS_MC_DatePenaltyTmp = REPLACE(@sSMS_MC_DatePenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--7 wCurMthPenalty
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sTemplate_MC_MthPenalty_Eng,'<wCurMthPenalty>', dbo.FormatNumber(@cMultiCurr_MthPenalty / 100, default, default));
						SET @sSMS_MC_MthPenaltyTmp = REPLACE(@sSMS_MC_MthPenaltyTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

						--8 wMthInterestAmt
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sTemplate_MC_InterestAmt_Eng,'<wMthInterestAmt>', dbo.FormatNumber(@cMultiCurr_InterestAmt / 100, default, default));
						SET @sSMS_MC_InterestAmtTmp = REPLACE(@sSMS_MC_InterestAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

					END

					SET @sSMS_MC_OsAmt = @sSMS_MC_OsAmt + ISNULL(@sSMS_MC_OsAmtTmp,'');
					SET @sSMS_MC_DebtAmt = @sSMS_MC_DebtAmt + ISNULL(@sSMS_MC_DebtAmtTmp,'');
					SET @sSMS_MC_DueAmt = @sSMS_MC_DueAmt + ISNULL(@sSMS_MC_DueAmtTmp,'');
					SET @sSMS_MC_FreezeAmt = @sSMS_MC_FreezeAmt + ISNULL(@sSMS_MC_FreezeAmtTmp,'');
					SET @sSMS_MC_CreditAmt = @sSMS_MC_CreditAmt + ISNULL(@sSMS_MC_CreditAmtTmp,'');
					SET @sSMS_MC_DatePenalty = @sSMS_MC_DatePenalty + ISNULL(@sSMS_MC_DatePenaltyTmp,'');
					SET @sSMS_MC_MthPenalty  = @sSMS_MC_MthPenalty  + ISNULL(@sSMS_MC_MthPenaltyTmp,'');
					SET @sSMS_MC_InterestAmt = @sSMS_MC_InterestAmt + ISNULL(@sSMS_MC_InterestAmtTmp,'');

					FETCH NEXT FROM sms_amt_cursor INTO @cMultiCurr_OsAmt, @cMultiCurr_FreezeAmt, @cMultiCurr_CreditAmt,
													@cMultiCurr_InterestAmt,@cMultiCurr_DebtAmt,@cMultiCurr_DueAmt,
													@cMultiCurr_DatePenalty, @cMultiCurr_MthPenalty,@cMultiCurr_CurrCodeName,
													@cMultiCurr_CurrCodeName_Eng ; 

				END

				CLOSE sms_amt_cursor;
				DEALLOCATE sms_amt_cursor;	

				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_OSAMT>',@sSMS_MC_OsAmt);
				--SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_DEBTAMT>',@sSMS_MC_DebtAmt);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_DUEAMT>',@sSMS_MC_DueAmt);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_FREEZEAMT>',@sSMS_MC_FreezeAmt);
				--SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_CREDITAMT>',@sSMS_MC_CreditAmt);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_DATEPENALTY>',@sSMS_MC_DatePenalty);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_MTHPENALTY>',@sSMS_MC_MthPenalty);
				SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_INTERESTAMT>',@sSMS_MC_InterestAmt);
				/******************End 1~8轉為多貨幣*****************/
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR
					Select s.wDnAgentCode, s.wDnAgentName, s.wDnOutstandAmt, s.wDnOverDueAmt, s.wMaxOverdueDay, s.wDnPenalty, m.wEName, m.wAgentCode_Display
					From #sIOUWarnList s
					INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wDnAgentCodeIn
					Where s.wRecType = 'D' And s.wDnOverDueAmt <> 0 And s.wDnPenalty > 0  And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo
					--Order by  s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnOutstandAmt, @cDnOverDueAmt, @cMaxDnOverdueDay, @cDnPenalty , @cDnAgentEName, @cDnAgentCode_Display
				WHILE @@FETCH_STATUS = 0
				BEGIN
					----*******
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
					BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
							SET @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>','')		

						--1 dtl 設為多貨幣 Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
						--2 dtl 設為多貨幣  Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOverDueAmt>', dbo.FormatNumber(@cDnOverDueAmt, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', dbo.FormatNumber(@cMaxDnOverdueDay, default, default))
						--3 dtl 設為多貨幣  Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty, default, default))
					END
					ELSE BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wDnAgentCode>', isnull(@cDnAgentCode_Display, ''))

						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')
													   
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', dbo.FormatNumber(@cMaxDnOverdueDay, default, default))
					END

					/*******dtl 多貨幣*************/
					SET @sSMS_Dtl_MC_OsAmt  = '';
					SET @sSMS_Dtl_MC_DueAmt  = '';
					SET @sSMS_Dtl_MC_Penalty = '';
					DECLARE smsdtl_amt_cursor CURSOR FOR
						Select  s.wDnOutstandAmt, s.wDnOverDueAmt, s.wDnPenalty, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
						From #sIOUWarnList s LEFT OUTER JOIN 
							dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
						Where s.wRecType = 'D_MC' And s.wDnOverDueAmt <> 0 And s.wDnPenalty > 0  And s.wReportType = @cReportType And 
							s.wAgentCodeIn = @cAgentCodeIn AND s.wDnAgentCode = @cDnAgentCode
						Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo
						--Order by  s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
					OPEN smsdtl_amt_cursor;
					FETCH NEXT FROM smsdtl_amt_cursor  INTO @cMultiCurr_Amt , @cMultiCurr_DueAmt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng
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

						FETCH NEXT FROM smsdtl_amt_cursor  INTO @cMultiCurr_Amt , @cMultiCurr_DueAmt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName , @cMultiCurr_CurrCodeName_Eng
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
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										       @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp, @cWrittenLang
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		END
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 只有利息 (戶口) *********/
        else if (@pShowOverDue = 'I' AND @pShowSubLevel = 'N') begin	
				Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode> 逾期費用共 <MULTI_CURR_AMT>' + char(13) + 
									 N'<SMS_DETAIL>' + N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 11:00至19:00'
				SET @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotPenalty> 萬,'
				--Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
				Set @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬,'
				--SET @sTemplate_Dtl_MultiCurrAmt = N'逾期 <wOverDueDay> 天,費用 <wPenalty> 萬'
				Set @sTemplate_Hdr_Eng = N'This is to inform you that <wAgentCode> have overdue charge is <MULTI_CURR_AMT> (by <wCutOffDate>)' + char(13) +
									 N'<SMS_DETAIL>' +
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 ';
				Set @sTemplate_Dtl_Eng = N'<wCageCName>marker number <wRefNo>, <wOverDueDay> days overdue, charge (<wCurrCodeName>) <wPenalty> million(s),'
									 --  <wTotOutstandAmt> 萬
				Set @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotPenalty> million(s).';
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where s.wRecType = 'DD' And s.wOverDueAmt = 0 and s.wPenalty > 0 
					  AND ISNULL(s.wIOUType,'') <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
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
						Select s.wTotPenalty, ISNULL(c.wCName,s.wCurrCode), s.wCurrCode
						From #sIOUWarnList s 					
							inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
							LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
						Where s.wRecType = 'H_MC' AND s.wReportType = @cReportType AND s.wAgentCodeIn = @cAgentCodeIn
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
					SET @cPreCageName = NULL;
					DECLARE smsdtlcursor CURSOR FOR				
						--Select s.wCompName, s.wRefNo, s.wPenalty, s.wOverdueDay
						Select s.wCageCName, s.wRefNo, s.wPenalty, s.wOverdueDay, ISNULL(c.wCName,s.wCurrCode), ca.wEName , s.wCurrCode
						From #sIOUWarnList s
						LEFT JOIN dbo.mCurrency c ON c.wCurrCode = s.wCurrCode
						INNER JOIN dbo.mCage ca ON ca.wCageCodeIn = s.wCageCodeIn
						Where s.wRecType = 'DD_MC' And s.wOverDueAmt = 0 And s.wPenalty > 0 And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
						    AND ISNULL(s.wIOUType,'') <> 'CH'   --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverdueDay, s.wRecType, s.wRefNo
					OPEN smsdtlcursor;
					--FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
					FETCH NEXT FROM smsdtlcursor INTO @cCageCName, @cRefNo, @cIOUAmt, @cOverDueDay, @cMultiCurr_CurrCodeName, @cCageEName, @cMultiCurr_CurrCodeName_ENG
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
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cIOUAmt, default, default))
							Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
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
        else if (@pShowOverDue = 'I' AND @pShowSubLevel IN ('Y','D')) begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate>' + N'您的下線' + char(13) +
									 N'<SMS_DETAIL>' +
									 N'若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 10:00至19:30'
			Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 逾期費用 <wDnPenalty> 萬 (最長 <wMaxDnOverdueDay> 天),'
				 --<wDnOutstandAmt> 萬
			Set @sTemplate_Dtl_MultiCurrAmt = N'<wCurrCodeName> <wPenalty> 萬,';
			Set @sTemplate_Hdr_Eng = N'This is to inform you that your Sub-Agent (by <wCutOffDate>)' + char(13) +
									 N'<SMS_DETAIL>' +
									 N'For enquires, please contact '+ @sCompanyGrpName_ENG + ' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + char(13) +
									 N'Office hour: 10:00-19:30 ';
			Set @sTemplate_Dtl_Eng = N'The balance of <wDnAgentCode> <wDnAgentCName> have overdue charge <wDnPenalty> million(s),(the longest is <wMaxDnOverdueDay> days overdue).'
			Set @sTemplate_Dtl_MultiCurrAmt_Eng = N'<wCurrCodeName> <wPenalty> million(s),';
			-- Generate
			DECLARE smscursor CURSOR FOR		
				-- 只顯示本月有罰息之IOU
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where s.wRecType = 'D' And s.wDnOverDueAmt = 0 and s.wDnPenalty > 0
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
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR				
					Select s.wDnAgentCode, s.wDnAgentName, s.wMaxOverdueDay, s.wDnPenalty, m.wEName, m.wAgentCode_Display
					From #sIOUWarnList s
					LEFT JOIN dbo.mAgent m ON m.wAgentCodeIn = s.wDnAgentCodeIn
					Where s.wRecType in ('H','D') And s.wDnOverDueAmt = 0 and s.wDnPenalty > 0  And s.wReportType = @cReportType And s.wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cMaxDnOverdueDay, @cDnPenalty , @cDnAgentEName, @cDnAgentCode_Display
				WHILE @@FETCH_STATUS = 0
				BEGIN
					if(@cWrittenLang in ('CHN','HKG') OR @cWrittenLang = '')
					BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')

						
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty, default, default))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>',@cMaxDnOverdueDay)							
					END
					ELSE BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl_Eng, '<wDnAgentCode>', isnull(@cDnAgentCode_Display, ''))

						--2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
						--Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', '')
					
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', @cMaxDnOverdueDay)
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty / 100, default, default))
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
			Update w set w.wStatus = 'X'
				From dbo.eIOUWarn w
					inner Join dbo.mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
					Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
				Where w.wDate = @pDate and w.wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)		
					And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
					AND (w.wMType = @sMType)
			--- Update Need Not Send to 'N'
			Update #sIOUWarnSMS Set wNeedNotSend = 'N'
			--- Find Last Status of Warn List of each agent (some agent need to set to Not Send)
			;With TmpWarnList as (
				Select wReportType, wAgentCodeIn, max(wDate) as wLastDate--, MAX(wUpdDt) AS wLastUpdDt 
				From dbo.eIOUWarn Where wReportType = @sReportType And wMType = @sMType 
				Group by wReportType, wAgentCodeIn
			), cteTmpWarnUpdDtList AS (
				SELECT eiw.wReportType, eiw.wAgentCodeIn, MAX(eiw.wUpdDt) AS wLastUpdDt 
				FROM dbo.eIOUWarn eiw
				INNER JOIN TmpWarnList twl
					ON twl.wAgentCodeIn = eiw.wAgentCodeIn
					AND twl.wReportType = eiw.wReportType
					AND eiw.wDate = twl.wLastDate
					And eiw.wMType = @sMType 
				Group by eiw.wReportType, eiw.wAgentCodeIn
			)
			Update s Set s.wNeedNotSend = 'Y'
				From #sIOUWarnSMS s
					Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left Join cteTmpWarnUpdDtList ctw on ctw.wReportType = @sReportType And ctw.wAgentCodeIn = s.wAgentCodeIn
					Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
						And iw.wNeedNotSend = 'Y' And iw.wMType = @sMType AND iw.wUpdDt = ctw.wLastUpdDt
				Where iw.RowID is not null
			/*
			;With TmpWarnList as (
				Select wReportType, wAgentCodeIn, max(wDate) as wLastDate, MAX(wUpdDt) AS wLastUpdDt 
					From dbo.eIOUWarn Where wReportType = @sReportType And wMType = @sMType 
					Group by wReportType, wAgentCodeIn
			)
			Update s Set s.wNeedNotSend = 'Y'
				From #sIOUWarnSMS s
					Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
						And iw.wNeedNotSend = 'Y' And iw.wMType = @sMType AND iw.wUpdDt = tw.wLastUpdDt
				Where iw.RowID is not null
			*/
			--- Insert SMS Message (Status - S [Send], O [Have Not Send])
			Insert into dbo.eIOUWarn 
				(wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt, wMType)
			Select @pDate, @sReportType, 'H', s.wAgentCodeIn, @pShowOverDue, @pShowSubLevel, @pOverDueDays, s.wMessage, s.wNeedNotSend, null, 'O', @pUpdBy, @sCurDateTime, @sMType 
				From #sIOUWarnSMS s
					Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate 
							And iw.wStatus != 'X' And iw.wMType = @sMType
				Where iw.RowID is null
			-----------------------------------------------------------------------------
			COMMIT;			
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
		END CATCH	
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
			Update w set w.wStatus = 'X'
				From dbo.eIOUWarn w
					inner Join dbo.mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
					Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
				Where w.wDate = @pDate and w.wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)		
					And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
					AND (w.wMType = @sMType)
			--- Update Need Not Send to 'N'
			Update #sIOUWarnSMS Set wNeedNotSend = 'N'
			--- Find Last Status of Warn List of each agent (some agent need to set to Not Send)
			;With TmpWarnList as (
				Select wReportType, wAgentCodeIn, max(wDate) as wLastDate--, MAX(wUpdDt) AS wLastUpdDt 
				From dbo.eIOUWarn Where wReportType = @sReportType And wMType = @sMType 
				Group by wReportType, wAgentCodeIn
			), cteTmpWarnUpdDtList AS (
				SELECT eiw.wReportType, eiw.wAgentCodeIn, MAX(eiw.wUpdDt) AS wLastUpdDt 
				FROM dbo.eIOUWarn eiw
				INNER JOIN TmpWarnList twl
					ON twl.wAgentCodeIn = eiw.wAgentCodeIn
					AND twl.wReportType = eiw.wReportType
					AND eiw.wDate = twl.wLastDate
					And eiw.wMType = @sMType 
				Group by eiw.wReportType, eiw.wAgentCodeIn
			)
			Update s Set s.wNeedNotSend = 'Y'
				From #sIOUWarnSMS s
					Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left Join cteTmpWarnUpdDtList ctw on ctw.wReportType = @sReportType And ctw.wAgentCodeIn = s.wAgentCodeIn
					Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
						And iw.wNeedNotSend = 'Y' And iw.wMType = @sMType AND iw.wUpdDt = ctw.wLastUpdDt
				Where iw.RowID is not null
			--- Insert SMS Message (Status - S [Send], O [Have Not Send])
			Insert into dbo.eIOUWarn 
				(wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt, wMType)
			Select @pDate, @sReportType, 'H', s.wAgentCodeIn, @pShowOverDue, @pShowSubLevel, @pOverDueDays, s.wMessage, s.wNeedNotSend, null, 'O', @pUpdBy, @sCurDateTime, @sMType 
				From #sIOUWarnSMS s
					Left join dbo.eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate 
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
