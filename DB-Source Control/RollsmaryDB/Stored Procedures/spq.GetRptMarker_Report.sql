SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸現況表
*/
CREATE PROCEDURE [spq].[GetRptMarker_Report]
(
	/*
	Remark (for Testing) :	
	大股東 (包括下線) Total Amount <> 股東組 (包括下線) because 股東組 (包括下線) will show same iou twice time if it is 2線股東的IOU or CIOU
	股東組 (包括下線) Total Amount = 股東 (包括下線) Total Amount
	大股東 (包括下線) Total Amount = 代理 (單一) Total Amount
	-- AgentLevel =0
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/01/2012','3', '0', '', 'Y', -5, '', 'IOU'
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', -5, '', 'IOU'
		 exec [spq].[GetRptMarker] '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '0', '', 'Y', null, ''	, 'IOU'
		 exec [spq].[GetRptMarker] '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', null, ''	, 'IOU'
	-- AgentLevel >0 
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '3', '', 'Y', null, ''
		 exec [spq].[GetRptMarker] '', 'N','O','G','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '1', '', 'Y', null, '','IOU'


		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '9/8/2012','', '0', '', 'Y', 0, '','IOU'

		 exec [spq].[GetRptMarker] '4000029818', 'N','O','Y','N', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95,30,33,34,36,37,38,35,31,96','', '2016-04-19','3', '0', '', '', null, '', ''
		 exec [spq].[GetRptMarker_Report] '4000029818', 'N','O','Y','N', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95,30,33,34,36,37,38,35,31,96','', '2016-04-19','3', '0', '', '', null, '', ''


		 EXEC spq.GetRptMarker_Report @pAgentCodeIn = '', -- varchar(14)
			@pIOUType = 'N', -- varchar(10)
			@pTranType = 'O', -- varchar(10)
			@pShowSubLevel = 'Y', -- varchar(1)
			@pShowOverDueOnly = 'N', -- varchar(1)
			@pCompNo = '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95,30,33,34,36,37,38,35,31,96', -- varchar(200)
			@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1800000001,1900000001,2100000001,2200000001,2300000001,2400000001,2500000001,2600000001,2700000001,2800000001,2900000001,3000000001,3100000001,3300000001,3400000001,3500000001,3600000001,3700000001,3800000001,4000000001,5000000001,6000000001,6100000001,6200000001,7000000001,8000000001,8500000001,8600000001,9000000001,9500000001,9600000001', -- varchar(2000)
			@pRefNo = '', -- varchar(15)
			@pDate = '2016-04-19', -- datetime
			@pShift = '3', -- varchar(1)
			@pShowLevel = '0', -- varchar(2)
			@pShowLineGrp = N'', -- nvarchar(10)
			@pIncludeOthLineGrp = '', -- varchar(1)
			@pOverDueDays = null, -- int
			@pLineGrp = N'', -- nvarchar(10)
			@pType = '', -- varchar(5)
			@pLang = 'en-GB' -- varchar(10)
	*/

	@pAgentCodeIn			VARCHAR(14) = null,
	@pIOUType				VARCHAR(10) = NULL, -- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType				VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel			varchar(1) = null,  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly		varchar(1),		 -- Y = 只顯示過期M / N= 全部
	@pCompNo				VARCHAR(200) = NULL,
	@pCageCodeIn			VARCHAR(2000),
	@pRefNo					VARCHAR(15) = NULL,
	@pDate					DATETIME = NULL,
	@pShift					VARCHAR(1) ,
	@pShowLevel				VARCHAR(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp			NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		VARCHAR(1),			-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays			INT,				--  (-5) 5 日後到期
	@pLineGrp				NVARCHAR(10),
	@pType					VARCHAR(5), -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pLang					VARCHAR(10)
)
AS
BEGIN

	SET NOCOUNT ON	
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

    Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0
    );

	Create table #sAfterSpecialRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0
    );

   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	 --For DBML/EDMX
	 /*
	Declare  @MarkerReport table(
		RowID bigint,
		wCompNo int,
		wCompCName nvarchar(30),
		wCompCName_TT NVARCHAR(100),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wDate datetime,
		wCurDateTime datetime,
		wLocationEName varchar(50),
		wLocationCName nvarchar(50),
		wLocationGrp varchar(15),
		wCName nvarchar(10) , 
		wRefNo varchar(15) , 
		wTranType varchar(5) , 
		wIOUType nvarchar(10) , 
		wAgentCodeIn varchar(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCName nvarchar(50) ,
		wAgentCode_Display nvarchar(40) ,  
		wDnAgentCode nvarchar(20) , 		
		wDnAgentCName nvarchar(30) ,
		wDnAgentCode_Display nvarchar(40) , 
		wLineGrp nvarchar(10) , 
		wBorrower nvarchar(100) , 
		wDueDate datetime,
		wCurrCode varchar(3) , 
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay int,
		wRemark  nvarchar(500) , 
		wTranGroup nvarchar(5) , 
		wAgentCodeInRoll varchar(18) , 
		wAgentRoll nvarchar(20) , 
		wAgentRollCName nvarchar(30) , 
		wOrgDate datetime,
		wCreditDay int,
		wPassDays int,
		wUpdateUser  nvarchar(30),
		wPenalty NUMERIC(18,4),
		wCurrCodeCName nvarchar(20),
		wCurrCodeEName nvarchar(20),
		wTotIOURateDiff NUMERIC(18,4),
		wTotIOURateDiffHKD NUMERIC(18,4)
		--ag1Sort1 nvarchar(20) ,
		--ag1Sort2 nvarchar(20) ,
		--ag1Sort3 nvarchar(20) ,
		--ag2Sort1 nvarchar(20) ,
		--ag2Sort2 nvarchar(20) ,
		--ag2Sort3 nvarchar(20) 
	);
	  Select * from @MarkerReport;
	return;
	*/
	

	Create   table #Markertmp(
		RowID bigint identity(1,1) primary key,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wDate datetime,
		wCurDateTime datetime,
		wLocationGrp VARCHAR(15),
		wCName nvarchar(10) , 
		wRefNo varchar(15) , 
		wTranType varchar(5) , 
		wIOUType varchar(10) , 
		wAgentCodeIn varchar(14) , 
		wAgentCode nvarchar(20) ,  
		wAgentCName nvarchar(50) ,
		wAgentCode_Display nvarchar(40) , 
		wDnAgentCode nvarchar(20) , 		
		wDnAgentCName nvarchar(30) ,
		wDnAgentCode_Display nvarchar(40) , 
		wLineGrp nvarchar(10) , 
		wBorrower nvarchar(100) , 
		wDueDate datetime,
		wCurrCode varchar(3) , 
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay int,
		wRemark  nvarchar(500) , 
		wTranGroup nvarchar(5) , 
		wAgentCodeInRoll varchar(18) , 
		wAgentRoll nvarchar(20) , 
		wAgentRollCName nvarchar(30) , 
		wOrgDate datetime,
		wCreditDay int,
		wPassDays int,
		wUpdateUser  nvarchar(30) ,
		wTotIOURateDiff NUMERIC(18,4),
		wTotIOURateDiffHKD  NUMERIC(18,4)
		--ag1Sort1 nvarchar(20) ,
		--ag1Sort2 nvarchar(20) ,
		--ag1Sort3 nvarchar(20) ,
		--ag2Sort1 nvarchar(20) ,
		--ag2Sort2 nvarchar(20) ,
		--ag2Sort3 nvarchar(20) 
	);
	Create   table #MarkerReport(
		RowID bigint,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wDate datetime,
		wCurDateTime datetime,
		wLocationGrp VARCHAR(15),
		wCName nvarchar(10) , 
		wRefNo varchar(15) , 
		wTranType varchar(5) , 
		wIOUType varchar(10) , 
		wAgentCodeIn varchar(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCode_Display nvarchar(40) , 
		wAgentCName nvarchar(50) , 
		wDnAgentCode nvarchar(20) , 		
		wDnAgentCName nvarchar(30) ,
		wDnAgentCode_Display nvarchar(40) , 
		wLineGrp nvarchar(10) , 
		wBorrower nvarchar(100) , 
		wDueDate datetime,
		wCurrCode varchar(3) , 
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay int,
		wRemark  nvarchar(500) , 
		wTranGroup nvarchar(5) , 
		wAgentCodeInRoll varchar(18) , 
		wAgentRoll nvarchar(20) , 
		wAgentRollCName nvarchar(30) , 
		wOrgDate datetime,
		wCreditDay int,
		wPassDays int,
		wUpdateUser  nvarchar(30) ,
		ag2Sort1 nvarchar(20) ,
		ag2Sort2 nvarchar(20) ,
		ag2Sort3 nvarchar(20) ,
		ag1Sort1 nvarchar(20) ,
		ag1Sort2 nvarchar(20) ,
		ag1Sort3 nvarchar(20) 

	);
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
	Declare @stmpAgentCodeIn varchar(14)=''  
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaultMainCompNo INT
	Declare @sDefaultMainCageCodeIn VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	--Declare @sType nvarchar(5) = 'IOU'
	--IF (@pType = 'C') BEGIN
	--	Set @sType = 'CH'
	--END
	--SET @sType ='';
	
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	--		
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'

	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
	END
    ----
    Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null
    -------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn and wComplete=0)
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end

	----
	 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    DECLARE @sSHRMode VARCHAR(1) = 'N'
    SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'  
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y'  Or (@pShowLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------

	if @pShowLevel = 0 begin
			Insert into #sTmpLevelList
				Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
				From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y') vs 
				Where ((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
					    (@pShowSubLevel In ('Y','G')))
	end
	else begin
			Insert into #sTmpLevelList
				Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
				From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y') vs 
				 where
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y','G'))
	end
	-- Get Return IOU List after the cutoffDate
	-- Normal Marker

    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) From eIOUTran e  with (nolock) 
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR') 
			And (@pType = '' Or e.wIOUType = @pType)
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pDate, '1900-01-01'))

	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArch = 'Y'
		)
		Insert into #sAfterSpecialRtnList
			Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From cteAllSpecialIOUTran e  with (nolock) 
				inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
			Where 
				--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
				e.wType In ('F','Y')
				And Convert(date, e.wCurDateTime) > @pDate
				And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
				And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
	END
	---SHR Mode----


	------
--Select * from #sAfterRtnList order by wRefNo
--Select * from @sCompList
--Select * from @sAgentList
--select * from #sTmpLevelList
--RETURN;
    ---------------------------------------------------------------------
    if @pShowLevel = 0 begin
		-- Normarl Marker
		Insert into #MarkerReport
				(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wLocationGrp,	wCName,	wRefNo,	wTranType, wIOUType, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,	wDnAgentCode,	
				 wDnAgentCName, wDnAgentCode_Display, wLineGrp, wBorrower, wDueDate, wCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark, wTranGroup, wAgentCodeInRoll, wAgentRoll,
				 wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser, ag2Sort1, ag2Sort2, ag2Sort3, ag1Sort1, ag1Sort2, ag1Sort3)
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
				iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, comp.wLocationGrp AS wLocationGrp, comp.wShortName AS wCName,	iou.wRefNo,	iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
				ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wAgentCode_Display AS wAgentCode_Display,
				ag.wAgentCode as wDnAgentCode, ag.wCName as wDnAgentCName, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wLineGrp
				, 
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(date, wCurDateTime)) AS wDueDate,
				iou.wCurrCode, 
				(iou.wAmount / 10000) AS wAmount,        
				((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
				iou.wRemark,
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
				--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				 usr.wCName as wUpdateUser,ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
			FROM
				eIOUTran iou with (nolock) 		
				inner join mCompany comp  with (nolock) on iou.wCompNo = comp.wCompNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				inner join mAgent ag  with (nolock) on ag.wAgentCodeIn = v.wAgentCodeIn 
				inner join mAgent ag2 with (nolock)  on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join mUsr usr  with (nolock) on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent m2  with (nolock) on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN mCustomer mc  with (nolock) on iou.wCustomerRid=mc.RowID
			WHERE		
				(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO'))
			AND
				(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
			AND 
				(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
			AND
				(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND
				(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				Convert(date, iou.wCurDateTime) <= @pDate
			AND
				((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
				or 
				ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
			AND	
				--((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
				--(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
				((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			And 
				(@pType = '' Or iou.wIOUType = @pType)
			--ORDER BY
			--	ag.wSort1,ag.wSort2,ag.wSort3, dbo.fnIOUTranGroup(iou.wTranType), m2.wAgentCode, iou.wCurDateTime
		-- Special Marker
	    -- 外線唔顯示SHR MODE的營運借貸數
		IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp,'') = '') BEGIN
			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType
				FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArch = 'Y'
			)
			Insert into #MarkerReport
				(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wLocationGrp,	wCName,	wRefNo,	wTranType, wIOUType, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,	wDnAgentCode,	
				 wDnAgentCName, wDnAgentCode_Display, wLineGrp, wBorrower, wDueDate, wCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark, wTranGroup, wAgentCodeInRoll, wAgentRoll,
				 wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser, ag2Sort1, ag2Sort2, ag2Sort3, ag1Sort1, ag1Sort2, ag1Sort3)
				SELECT
					ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
					iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, comp.wLocationGrp AS wLocationGrp, comp.wCName AS wCName, iou.wRefNo,	iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
					ag.wAgentCode as wAgentCode, ag.wAgentCode_Display as wAgentCode_Display, ag.wCName as wAgentCName, 
					ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp,
					isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(date, wCurDateTime)) AS wDueDate,
					iou.wCurrCode, 
					convert(decimal(18,4), (iou.wAmountHKD / 10000)) AS wAmount,        
					convert(decimal(18,4), ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
					(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
					iou.wRemark,        
					dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
					iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
					datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
					usr.wCName as wUpdateUser,
					ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
				FROM
					cteAllSpecialIOUTran iou with (nolock) 	
					inner join mCompany comp  with (nolock) on iou.wCompNo = comp.wCompNo 
					inner join #sTmpLevelList v  on v.wAgentCodeIn=iou.wAgentCodeIn 
					inner join mAgent ag  with (nolock) on ag.wAgentCodeIn = v.wAgentCodeIn 
					inner join mAgent ag2  with (nolock) on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
					left join mUsr usr  with (nolock) on iou.wUpdBy = usr.RowID 
					LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
					Left join mAgent m2  with (nolock) on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
					LEFT JOIN mCustomer mc  with (nolock) on iou.wCustomerRid=mc.RowID
				WHERE		
					iou.wType In ('F','Y')
				And
					(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And 
					( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
				And
					(iou.wTranType In ('IO','CIO') or  
						(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
				AND
					(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
				AND
					(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
				AND 
					(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
				AND
					(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
				AND
					(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
				AND
					Convert(date, iou.wCurDateTime) <= @pDate
				AND
					((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
					or 
					ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
				AND	
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
					(case when @pShowOverDueOnly = 'N' then 
						((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
					 else 0 end))
				AND 
					(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			END

			-- Return Result
			insert into #Markertmp
					( wCompNo, wCageCodeIn, wDate, wCurDateTime, wLocationGrp, wCName, wRefNo, wTranType, wIOUType, wAgentCodeIn,
						wAgentCode, wAgentCName, wAgentCode_Display, wDnAgentCode, wDnAgentCName, wDnAgentCode_Display, wLineGrp,
						wBorrower, wDueDate, wCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark, wTranGroup, wAgentCodeInRoll,
						wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser, wTotIOURateDiff, wTotIOURateDiffHKD)
			Select 
				wCompNo,
				wCageCodeIn,
				wDate ,
				wCurDateTime ,
				wLocationGrp ,
				wCName , 
				wRefNo, 
				wTranType , 
				wIOUType , 
				wAgentCodeIn, 
				wAgentCode , 
				wAgentCode_Display, 
				wAgentCName , 
				wDnAgentCode , 		
				wDnAgentCName ,
				wDnAgentCode_Display, 
				wLineGrp, 
				wBorrower, 
				wDueDate ,
				wCurrCode, 
				wAmount ,
				wOutstanding ,
				wOverdueDay ,
				wRemark , 
				wTranGroup , 
				wAgentCodeInRoll, 
				wAgentRoll, 
				wAgentRollCName , 
				wOrgDate ,
				wCreditDay ,
				wPassDays ,
				wUpdateUser,
				0 AS wTotIOURateDiff,
				0 AS wTotIOURateDiffHKD
			from 
				#MarkerReport
			ORDER BY
    			ag1Sort1,ag1Sort2,ag1Sort3, wAgentRoll, dbo.fnIOUTranGroup(wTranType), wCurDateTime
	end
    else begin
		-- Normal Marker
		Insert into #MarkerReport
				(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wLocationGrp,	wCName,	wRefNo,	wTranType, wIOUType, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,	wDnAgentCode,	
				 wDnAgentCName, wDnAgentCode_Display, wLineGrp, wBorrower, wDueDate, wCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark, wTranGroup, wAgentCodeInRoll, wAgentRoll,
				 wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser, ag2Sort1, ag2Sort2, ag2Sort3, ag1Sort1, ag1Sort2, ag1Sort3)
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, comp.wLocationGrp AS wLocationGrp, comp.wCName AS wCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) as wAgentCName, 
				ag.wAgentCode as wDnAgentCode, ag.wCName as wDnAgentCName, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wLineGrp
				,
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(date, wCurDateTime)) AS wDueDate,
				iou.wCurrCode,
				(iou.wAmount / 10000) AS wAmount,        
				((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
				iou.wRemark,        
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
				--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				usr.wCName as wUpdateUser,ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
			FROM
				eIOUTran iou		
				inner join mCompany comp  with (nolock) on iou.wCompNo = comp.wCompNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join mAgent ag  with (nolock) on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join mAgent ag2  with (nolock) on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join mUsr usr  with (nolock) on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent m2  with (nolock) on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN mCustomer mc  with (nolock) on iou.wCustomerRid=mc.RowID
			WHERE
    			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO'))
			AND
				(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
			AND 
				(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
			AND
    			(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND
    			(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				Convert(date, iou.wCurDateTime) <= @pDate
			AND
				((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
				or 
				ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
			AND	
				--((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
				--(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
				((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND
				(@pType = '' Or iou.wIOUType = @pType)
		-- Special Marker
        -- 外線不用 SHR 包含外海營運單
		IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp, '') = '') BEGIN
			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType
				FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArch = 'Y'
			)
			Insert into #MarkerReport
				(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wLocationGrp,	wCName,	wRefNo,	wTranType, wIOUType, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,	wDnAgentCode,	
				 wDnAgentCName, wDnAgentCode_Display, wLineGrp, wBorrower, wDueDate, wCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark, wTranGroup, wAgentCodeInRoll, wAgentRoll,
				 wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser, ag2Sort1, ag2Sort2, ag2Sort3, ag1Sort1, ag1Sort2, ag1Sort3)
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, comp.wLocationGrp AS wLocationGrp, comp.wCName AS wCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) as wAgentCName, 
				ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp
				,
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(date, wCurDateTime)) AS wDueDate,
				iou.wCurrCode,
				convert(decimal(18,4), (iou.wAmountHKD / 10000)) AS wAmount,        
		 		convert(decimal(18,4), ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
				iou.wRemark,        
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay,
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				usr.wCName as wUpdateUser,
				ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
			FROM

				cteAllSpecialIOUTran iou	 with (nolock) 	
				inner join mCompany comp  with (nolock) on iou.wCompNo = comp.wCompNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join mAgent ag  with (nolock) on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join mAgent ag2  with (nolock) on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join mUsr usr  with (nolock) on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent m2  with (nolock) on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll
				Left Join mCustomer mc  with (nolock) on mc.RowID = iou.wCustomerRid
			WHERE
				iou.wType In ('F','Y')
			And
    			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
			AND
				(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
			AND 
				(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
			AND
    			(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND
    			(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				Convert(date, iou.wCurDateTime) <= @pDate
			AND
				((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
				or 
				ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
			AND	
				((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)

			--ORDER BY
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort1 ELSE ag.wSort1 END), 
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort2 ELSE ag.wSort2 END), 
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort3 ELSE ag.wSort3 END),     		
	  --  		dbo.fnIOUTranGroup(iou.wTranType), ag.wSort1,ag.wSort2,ag.wSort3, iou.wCurDateTime
		END

		-- Return Result
		insert into #Markertmp
				( wCompNo, wCageCodeIn, wDate, wCurDateTime, wLocationGrp, wCName, wRefNo, wTranType, wIOUType, wAgentCodeIn,
					wAgentCode, wAgentCName, wAgentCode_Display, wDnAgentCode, wDnAgentCName, wDnAgentCode_Display, wLineGrp,
					wBorrower, wDueDate, wCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark, wTranGroup, wAgentCodeInRoll,
					wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser, wTotIOURateDiff, wTotIOURateDiffHKD)
		Select  wCompNo, 
				wCageCodeIn,
				wDate ,
				wCurDateTime ,
				wLocationGrp ,
				wCName , 
				wRefNo, 
				wTranType , 
				wIOUType , 
				wAgentCodeIn, 
				wAgentCode , 
				wAgentCode_Display, 
				wAgentCName , 
				wDnAgentCode , 		
				wDnAgentCName ,
				wDnAgentCode_Display, 
				wLineGrp, 
				wBorrower, 
				wDueDate ,
				wCurrCode, 
				wAmount ,
				wOutstanding ,
				wOverdueDay ,
				wRemark , 
				wTranGroup , 
				wAgentCodeInRoll, 
				wAgentRoll, 
				wAgentRollCName , 
				wOrgDate ,
				wCreditDay ,
				wPassDays ,
				wUpdateUser,
				0 AS wTotIOURateDiff,
				0 AS wTotIOURateDiffHKD
		from 
			#MarkerReport
		ORDER BY			
			(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort1 ELSE ag1Sort1 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort2 ELSE ag1Sort2 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort3 ELSE ag1Sort3 END),     		
    		wAgentRoll, dbo.fnIOUTranGroup(wTranType), ag1Sort1,ag1Sort2,ag1Sort3, wCurDateTime
   end

    -- OP#21076  加   特批差額

	 DECLARE @sCurDate DATE,
			 @sDiffCommShiftStartDateTime DATETIME2(7),--佣差8月31 第1更 開始時間起才算
			 @sIsDisableCheckDiffCommStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
			 @sBase INT = 10000;
	 
	SET @sCutOffDate = @pDate;
	 -- CONVERT(date, GETDATE());
	SET @sCurDate = @pDate;
	  --CONVERT(date, GETDATE());

	SELECT @sIsDisableCheckDiffCommStartDate = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	SET @sIsDisableCheckDiffCommStartDate = ISNULL(@sIsDisableCheckDiffCommStartDate,'');
	SELECT @sDiffCommShiftStartDateTime = MIN(cs.wStartDateTime)  FROM dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';
	

	--2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
	--DECLARE @sEndDateStr VARCHAR(8); --@sDefaultMainCompNo INT = 95, 
	--				--@sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	--SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
	--	FROM dbo.mSettlePeriod 
	--		WHERE wCompNo=95 AND wCageCodeIn = '9500000001' And --wYear + wMonth = @pYearMth
	--		@sCurDate BETWEEN wStartDate AND wEndDate --2018-10-04 原本月結的Logic用的是@pYearMth的, 現時是某張單的用了時間作Check, 參考了下面的cteCurYearMonth Rolling過濾
 
	--;WITH    cteAllIOUTran
 --         AS ( SELECT   wAgentCodeIn ,
 --                       wCompNo ,
 --                       wCageCodeIn ,
 --                       wCurrCode ,
 --                       wRefNo ,
 --                       RowID ,
 --                       wTranType ,
 --                       wCurDateTime ,
 --                       wCreditDay ,
 --                       wAmount ,
 --                       wTotSetAmt,
	--					wRollSource
 --              FROM     dbo.eIOUTran WITH ( NOLOCK )
 --              UNION ALL
 --              SELECT   wAgentCodeIn ,
 --                       wCompNo ,
 --                       wCageCodeIn ,
 --                       wCurrCode ,
 --                       wRefNo ,
 --                       RowID ,
 --                       wTranType ,
 --                      wCurDateTime ,
 --                       wCreditDay ,
 --                       wAmount ,
 --                       wTotSetAmt,
	--					wRollSource
 --              FROM     arch.vwIOUTran WITH ( NOLOCK )
 --            ),
 --       cteCurYearMonth
 --         AS ( SELECT   wPeriodCodeIn ,
 --                       wStartDateTime ,
 --                       wEndDateTime ,
 --                       wCompNo ,
 --                       wCageCodeIn ,
 --                       wYear + wMonth AS wYearMth
 --              FROM     dbo.mSettlePeriod
 --              WHERE    @sCurDate BETWEEN wStartDate AND wEndDate
 --            ),
 --       cteIOUTran
 --         AS ( SELECT   iou.wAgentCodeIn ,
 --                       iou.wCompNo ,
 --                       iou.wCageCodeIn ,
 --                       iou.wCurrCode ,
 --                       iou.wRefNo,
	--					iou.wCurDateTime,
	--					iou.wRollSource,
 --                      -- iou.wCurDateTime ,
 --                       wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay - 1, CONVERT(DATE, iou.wCurDateTime)) < @sCutOffDate THEN 'Y'
 --                                         ELSE 'N'
 --                                    END 
 --                    --   wExpirDate = DATEADD(d, iou.wCreditDay - 1, CONVERT(DATE, iou.wCurDateTime)) ,
 --                    --   wOutstandingAmt = ( wAmount - wTotSetAmt )
 --              FROM     cteAllIOUTran iou
	--		   INNER JOIN #MarkerReport m ON m.wRefNo = iou.wRefNo
 --              WHERE    --(iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND 
 --                       iou.wTranType IN ( 'SO', 'IO', 'CIO' )
 --            ),
 --       cteAllRollTranDtl
 --         AS ( SELECT   RowID ,
 --                       wTranNo ,
 --                       wFxRate ,
 --                       wCurrCode ,
 --                       wYear + wMonth AS wYearMth ,
 --                       wPeriodCodeIn ,
 --                       wCompNo ,
 --                       wCageCodeIn
 --              FROM     dbo.eRollTranDtl WITH ( NOLOCK )
 --              UNION ALL
 --              SELECT   RowID ,
 --                       wTranNo ,
 --                       wFxRate ,
 --                       wCurrCode ,
 --                       wYear + wMonth AS wYearMth ,
 --                       wPeriodCodeIn ,
 --                       wCompNo ,
 --                       wCageCodeIn
 --              FROM     arch.vwRollTranDtl WITH ( NOLOCK )
 --            ),
 --       cteAllRollTran
 --         AS ( SELECT   RowID ,
 --                       wTranNo ,
 --                       wPlayType
 --              FROM     dbo.eRollTran WITH ( NOLOCK )
 --              UNION ALL
 --              SELECT   RowID ,
 --                       wTranNo ,
 --                       wPlayType
 --              FROM     arch.vwRollTran WITH ( NOLOCK )
 --            ),
 --       cteRollTranDtlIOURatio
 --         AS ( SELECT   rtdi.wRollTypeCode ,
 --                       rt.wPlayType ,
 --                       rtdi.wRatio ,
 --                       rtdi.wAmount ,
 --                       rtd.wFxRate ,
 --                       rtdi.wIOURefNo ,
 --                       iou.wAgentCodeIn ,
 --                       iou.wCompNo ,
 --                       iou.wCageCodeIn ,
 --                       iou.wCurrCode ,
 --                       rtd.wCurrCode AS wRollCurrCode ,
	--					iou.wRollSource,
	--					iou.wIsIOUOverdue,
	--					iou.wCurDateTime
 --                     --  iou.wExpirDate ,
 --                     --  iou.wOutstandingAmt ,
 --                     --  rtd.wYearMth
 --              FROM     dbo.eRollTranDtlIOURatio rtdi
 --                       INNER JOIN cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID
 --                       INNER JOIN cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo
 --                       INNER JOIN cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo
 --                       INNER JOIN cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth
 --                                                            AND rtd.wCompNo = cym.wCompNo
 --                                                            AND rtd.wCageCodeIn = cym.wCageCodeIn
 --             -- WHERE    iou.wIsIOUOverdue = 'N'
 --             --         AND iou.wCurDateTime >= @sDiffCommShiftStartDateTime
	--			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
 --            ),
	--	cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
	--		 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
	--		   FROM dbo.eCreditTran e
	--		   INNER JOIN (
	--				  SELECT wAgentCodeIn,
	--						 e.wCurrCode,
	--						 max(wCurDateTime) AS wInputDateTime
	--				  FROM dbo.eCreditTran e
	--				  WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
	--				  GROUP BY wAgentCodeIn,
	--						 e.wCurrCode
	--				  ) c
	--				  ON e.wAgentCodeIn = c.wAgentCodeIn
	--						 AND e.wCurrCode = c.wCurrCode
	--						 AND e.wCurDateTime = c.wInputDateTime
	--		   WHERE (
	--						 e.wCapitalAmt > 0
	--						 OR e.wForeignCapitalAmt > 0
	--						 )
	--				  AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
	--		   GROUP BY e.wAgentCodeIn
	--	),
 --       cteSettleItemSet
 --         AS ( SELECT   esis.wCompNo ,
 --                       esis.wCageCodeIn ,
 --                       esis.wCurrCode ,
 --                       esis.wRollTypeCode ,
	--					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
 --                       esis.wCommRate02+esis.wCommRate10 AS wShareCommRate ,
 --                       esis.wCommRate10
 --              FROM     dbo.eSettleItemSet esis
 --              WHERE    esis.wType = 'D'
 --                       AND esis.wExpireYearMth = ''
 --                       AND esis.wLineGrp = ''
 --                       AND esis.wRollTypeCode <> 'C'
 --            ),
 --       cteAllIOURateDiff
 --         AS ( SELECT   esis.wCompNo ,
 --                       esis.wCageCodeIn ,
 --                       esis.wCurrCode ,
 --                       esis.wRollTypeCode ,
 --                       ISNULL(esis.wPlayType,'') AS wPlayType ,
 --                       esis.wAgentCodeIn ,						
	--				--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
	--				-- dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
	--				-- dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff

	--				--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
	--				--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
	--			    dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
	--				dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
 --              FROM     cteSettleItemSet csis
 --                       INNER JOIN dbo.eSettleItemSet esis ON esis.wCompNo = csis.wCompNo
 --                                                             AND esis.wCageCodeIn = csis.wCageCodeIn
 --                                                             AND esis.wRollTypeCode = csis.wRollTypeCode
 --                                                             AND esis.wCurrCode = csis.wCurrCode
	--			LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
	--				 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
 --              WHERE    --esis.wAgentCodeIn = @sAgentCodeIn AND
 --                      -- esis.wExpireYearMth = ''
	--					 --2018-10-04 參照[spq].[GetCommRate_Settlement] 月結數據不一致,所以eSettleItemSet加上 wEffectYearMth Filter
	--					 esis.wEffectYearMth <= @sYearMth And (esis.wExpireYearMth='' or esis.wExpireYearMth>= @sYearMth)
 --                       AND esis.wRollTypeCode <> 'C'
 --                       AND esis.wType = 'I'
 --                       AND esis.wStatus = 'C'
 --            ),
 --       cteAllIOURateDiffGroup
 --         AS ( SELECT   aird.wCompNo ,
 --                       aird.wCageCodeIn ,
 --                       aird.wAgentCodeIn ,
 --                       aird.wCurrCode ,
 --                       aird.wRollTypeCode ,
 --                       aird.wPlayType ,
 --                       MAX(aird.wBasicRate) AS wBasicRate ,
 --                       MAX(aird.wIOURateDiff) AS wIOURateDiff
 --              FROM     cteAllIOURateDiff aird
 --              GROUP BY aird.wCompNo ,
 --                       aird.wCageCodeIn ,
 --                       aird.wAgentCodeIn ,
 --                       aird.wCurrCode ,
 --                       aird.wRollTypeCode ,
 --                       aird.wPlayType
 --            ),--D073929-BR
 --       cteIOURateDiffList
 --         AS ( SELECT   esis.wCompNo ,
 --                       esis.wCageCodeIn ,
 --                       esis.wCurrCode ,
 --                       esis.wRollTypeCode ,
 --                       esis.wBasicRate ,
 --                       esis.wIOURateDiff ,
 --                       rtdir.wAmount ,
 --                       rtdir.wIOURefNo ,
 --                       rtdir.wRatio ,
 --                       rtdir.wAgentCodeIn ,
 --                       rtdir.wFxRate ,
 --                       rtdir.wCurrCode AS wIOUCurrCode ,
 --                       rtdir.wRollCurrCode,
	--					rtdir.wCurDateTime,
	--					rtdir.wRollSource,
	--					rtdir.wIsIOUOverdue
						
 --                       --rtdir.wExpirDate ,
 --                       --rtdir.wOutstandingAmt ,
 --                       --rtdir.wYearMth
 --              FROM     cteAllIOURateDiffGroup esis
 --                       INNER JOIN cteRollTranDtlIOURatio rtdir ON esis.wCompNo = rtdir.wCompNo
 --                                                                  AND esis.wCageCodeIn = rtdir.wCageCodeIn
 --                                                                  AND esis.wCurrCode = rtdir.wCurrCode
 --                                                                  AND esis.wRollTypeCode = rtdir.wRollTypeCode
 --                                                                  AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
 --                                                                  AND esis.wPlayType = rtdir.wPlayType
	--		   WHERE  
	--			  rtdir.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
	--			AND 
	--				 rtdir.wRollTypeCode IN ('I','CI')
	--		--INNER JOIN  dbo.eRollTranDtl rtd ON
	--			--ORDER BY esis.wCurrCode
 --            ),
 --       cteTotal
 --         AS ( SELECT  -- ird.wCompNo ,
 --                      -- ird.wCageCodeIn ,
 --                      -- ird.wAgentCodeIn ,
 --                       ird.wIOURefNo ,
 --                       ird.wRollTypeCode ,
 --                      -- wTotIOURateDiff = SUM(IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount) ,
	--				   --2018-09-30 佣差從8月31 第1更 開始時間起才算,除非是設置了@sIsDisableCheckDiffCommStartDate = 'Y'
	--					wTotIOURateDiff = SUM(CASE WHEN wIsIOUOverdue = 'N' AND  (@sIsDisableCheckDiffCommStartDate = 'Y' OR ird.wCurDateTime >= @sDiffCommShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0,ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
 --                       ird.wFxRate ,
 --                       ird.wCurrCode ,
 --                       --wTotIOURateDiffHKD = SUM(IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount * ird.wFxRate) 
	--					wTotIOURateDiffHKD = SUM(CASE WHEN wIsIOUOverdue = 'N' AND (@sIsDisableCheckDiffCommStartDate = 'Y' OR ird.wCurDateTime >= @sDiffCommShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0,ird.wIOURateDiff) * ird.wAmount * ird.wFxRate ELSE 0 END)
 --                     --  ird.wExpirDate ,
 --                   --    wOutstandingAmt ,
 --                    --   wYearMth
 --              FROM     cteIOURateDiffList ird
 --              GROUP BY --ird.wAgentCodeIn ,
 --                       --ird.wCompNo ,
 --                      -- ird.wCageCodeIn ,
 --                       ird.wIOURefNo ,
 --                       ird.wRollTypeCode ,
 --                       ird.wCurrCode ,
 --                       ird.wIOUCurrCode ,
 --                       ird.wFxRate 
 --                     --  wExpirDate ,
 --                     --  wOutstandingAmt ,
 --                      -- wYearMth
 --            ),
 --       cteResultList
 --         AS ( SELECT --  t.wCompNo ,
 --                     --  t.wCageCodeIn ,
 --                      -- t.wAgentCodeIn ,
 --                       --a.wAgentCode_Display ,
 --                       --a.wAgentCode_Old ,
 --                       t.wIOURefNo ,
 --                       --wExpirDate ,
 --                       --wOutstandingAmt ,
 --                       --t.wRollTypeCode ,
 --                       t.wCurrCode ,
 --                       t.wFxRate ,
 --                       --wYearMth ,
 --                       t.wTotIOURateDiff ,
 --                       t.wTotIOURateDiffHKD
 --              FROM     cteTotal AS t
 --                  --     INNER JOIN dbo.mAgent a ON t.wAgentCodeIn = a.wAgentCodeIn
 --              WHERE    t.wTotIOURateDiff <> 0
 --            )
 --   SELECT  *
 --   INTO    #ResultList_IOU
 --   FROM    cteResultList;
	
	--UPDATE m SET m.wTotIOURateDiff=rli.wTotIOURateDiff,
	--			 m.wTotIOURateDiffHKD=rli.wTotIOURateDiffHKD
	----SELECT *
	--FROM #Markertmp m 
	--INNER JOIN #ResultList_IOU rli ON rli.wIOURefNo=m.wRefNo
	

	-- 暫時頂住先 by nick
	;WITH cteSpecialComm AS (
		SELECT estisctr.wIOURefNo, estisctr.wAgentCodeIn, estisctr.wSpecialComm
		FROM dbo.eSettleTranIOUSpecialComm_TryRun estisctr
		WHERE 
			estisctr.wYearMth = convert(VARCHAR(6), DATEADD(MONTH, -1, @sCurDate), 112)
			AND (estisctr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND estisctr.wRecType IN ('HOLD_COMM')

		UNION ALL
        
		SELECT estisctr.wIOURefNo, estisctr.wAgentCodeIn, estisctr.wSpecialComm
		FROM dbo.eSettleTranIOUSpecialComm_TryRun estisctr
		WHERE 
			estisctr.wYearMth = @sYearMth
			AND (estisctr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND estisctr.wRecType IN ('CUR_COMM')
	), cteTotal AS (
		SELECT cs.wIOURefNo,
			   cs.wAgentCodeIn,
			   SUM(cs.wSpecialComm) AS wSpecialComm
		FROM cteSpecialComm cs
		GROUP BY cs.wIOURefNo,
				 cs.wAgentCodeIn
	)
	UPDATE m SET m.wTotIOURateDiff=rli.wSpecialComm
	FROM #Markertmp m 
	INNER JOIN cteTotal rli ON rli.wIOURefNo=m.wRefNo


	;WITH cteAllIOUPenalty AS 
     (
		SELECT wRefNo, wCurrCode, wTotSettleAmt, wItemType, wActionType, wMType, wDisable_Permanent, wDisable_Current, wAgentCodeIn, wInAmt, wStatus FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		-- UNION ALL
		-- SELECT wRefNo, wCurrCode, wTotSettleAmt, wItemType, wActionType, wMType, wDisable_Permanent, wDisable_Current, wAgentCodeIn, wInAmt, wStatus FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
     ),
	cteIOUPenalty AS (
		SELECT e.wRefNo,
		   e.wCurrCode,
		   SUM(e.wInAmt - e.wTotSettleAmt) as wPenalty
		From cteAllIOUPenalty e 
		Where e.wItemType ='' And e.wActionType ='' And e.wStatus = 'O'
			And e.wMType = 'IOU'
			And e.wDisable_Permanent != 1 And e.wDisable_Current != 1
			And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)
		GROUP BY e.wRefNo, e.wCurrCode
	)
	---- Return Result List
	Select m.RowID ,
		   m.wCompNo ,
		   mc.wCName AS wCompCName,
		   comp.wTitle AS wCompCName_TT,
		   m.wCageCodeIn,
		   c.wCName AS wCageCName,
		   cage.wTitle AS wCageCName_TT,
           m.wDate ,
           m.wCurDateTime ,
		   mc.wLocation AS wLocationEName,
		   mlu.wTitle AS wLocationCName,
		   m.wLocationGrp , 
           m.wCName ,
           m.wRefNo ,
           m.wTranType ,
           m.wIOUType ,
           m.wAgentCodeIn ,
           m.wAgentCode ,
           m.wAgentCName ,
           m.wAgentCode_Display ,
           m.wDnAgentCode ,
           m.wDnAgentCName ,
           m.wDnAgentCode_Display ,
           m.wLineGrp ,
           m.wBorrower ,
           m.wDueDate ,
           m.wCurrCode ,
		   mc2.wCName AS wCurrCodeCName,
		   mc2.wEName AS wCurrCodeEName,
           m.wAmount ,
           m.wOutstanding ,
           m.wOverdueDay ,
           m.wRemark ,
           m.wTranGroup ,
           m.wAgentCodeInRoll ,
           m.wAgentRoll ,
           m.wAgentRollCName ,
           m.wOrgDate ,
           m.wCreditDay ,
           m.wPassDays ,
           m.wUpdateUser ,
           (ISNULL(cip.wPenalty, 0) / 10000) AS wPenalty,
		   (m.wTotIOURateDiff / 10000) AS wTotIOURateDiff,
		   (m.wTotIOURateDiffHKD / 10000) AS wTotIOURateDiffHKD
	FROM #Markertmp m
	LEFT JOIN dbo.mCompany mc  with (nolock) ON mc.wCompNo = m.wCompNo 
	LEFT JOIN dbo.mCage c WITH (NOLOCK) ON c.wCageCodeIn = m.wCageCodeIn
	LEFT JOIN dbo.mLookUp mlu  with (nolock) ON mlu.wType = 'COUNTRY' AND mc.wLocation = mlu.wCode
	LEFT JOIN dbo.mCurrency mc2  with (nolock) ON m.wCurrCode = mc2.wCurrCode
	LEFT JOIN cteIOUPenalty cip ON cip.wRefNo = m.wRefNo AND cip.wCurrCode = m.wCurrCode
	LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = m.wCompNo AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = m.wCageCodeIn AND cage.wLang = @pLang
	ORDER by m.wLocationGrp, m.wCName

	IF OBJECT_ID('tempdb..#Markertmp') IS NOT NULL
		DROP TABLE #Markertmp
	IF OBJECT_ID('tempdb..#MarkerReport') IS NOT NULL
		DROP TABLE #MarkerReport
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sAfterSpecialRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecialRtnList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#ResultList_IOU') IS NOT NULL
		DROP TABLE #ResultList_IOU 
END


GO
