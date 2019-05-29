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
	/* --For DBML/EDMX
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
		wAgentCName nvarchar(30) ,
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
		wCurrCodeEName nvarchar(20)
		--ag1Sort1 nvarchar(20) ,
		--ag1Sort2 nvarchar(20) ,
		--ag1Sort3 nvarchar(20) ,
		--ag2Sort1 nvarchar(20) ,
		--ag2Sort2 nvarchar(20) ,
		--ag2Sort3 nvarchar(20) 
	);
	  Select * from @MarkerReport;
	return;
	--*/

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
		wAgentCName nvarchar(30) ,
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
		wAgentCName nvarchar(30) , 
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
						wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser )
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
				wUpdateUser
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
					wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wUpdateUser )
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
				wUpdateUser

		from 
			#MarkerReport
		ORDER BY			
			(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort1 ELSE ag1Sort1 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort2 ELSE ag1Sort2 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort3 ELSE ag1Sort3 END),     		
    		wAgentRoll, dbo.fnIOUTranGroup(wTranType), ag1Sort1,ag1Sort2,ag1Sort3, wCurDateTime
   end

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
           (ISNULL(cip.wPenalty, 0) / 10000) AS wPenalty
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

END


GO
