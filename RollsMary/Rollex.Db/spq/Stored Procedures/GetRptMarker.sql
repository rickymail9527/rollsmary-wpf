/*
	借貸現況表
*/
CREATE PROCEDURE [spq].[GetRptMarker]
(
	/*
	Remark (for Testing) :	
	大股東 (包括下線) Total Amount <> 股東組 (包括下線) because 股東組 (包括下線) will show same iou twice time if it is 2線股東的IOU or CIOU
	股東組 (包括下線) Total Amount = 股東 (包括下線) Total Amount
	大股東 (包括下線) Total Amount = 代理 (單一) Total Amount
	-- AgentLevel =0
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/01/2012','3', '0', '', 'Y', -5, '', 'IOU'
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', -5, '', '','IOU'
		 exec [spq].[GetRptMarker] '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '0', '', 'Y', null, ''	, 'IOU'
		 exec [spq].[GetRptMarker] '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', null, ''	, 'IOU'
	-- AgentLevel >0 
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '3', '', 'Y', null, ''
		 exec [spq].[GetRptMarker] '', 'N','O','G','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '1', '', 'Y', null, '','IOU'


		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '9/8/2012','', '0', '', 'Y', 0, '','IOU','',''

	---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		 EXEC spq.GetRptMarker @pAgentCodeIn = '', -- varchar(14)
			@pIOUType = 'N', -- varchar(10)
			@pTranType = 'O', -- varchar(10)
			@pShowSubLevel = 'N', -- varchar(1)
			@pShowOverDueOnly = 'N', -- varchar(1)
			@pCompNo = '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', -- varchar(200)
			@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1700000001,1800000001,1900000001,2100000001,2200000001,2300000001,2500000001,2600000001,4000000001,5000000001,6000000001,7000000001,9000000001', -- varchar(2000)
			@pRefNo = '', -- varchar(15)
			@pDate = '09/01/2014', -- datetime
			@pShift = '3', -- varchar(1)
			@pShowLevel = '0', -- varchar(2)
			@pShowLineGrp = N'', -- nvarchar(10)
			@pIncludeOthLineGrp = 'Y', -- varchar(1)
			@pOverDueDays = null, -- int
			@pLineGrp = N'', -- nvarchar(10)
			@pType = 'IOU', -- varchar(5)
			@pRollSource = '', -- varchar(10)
			@pLang = 'en-GB' -- varchar(10)
			
	*/

	@pAgentCodeIn			AS 			VARCHAR(14) = null,
	@pIOUType				AS			VARCHAR(10) = NULL,		-- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType				AS			VARCHAR(10) = NULL,		-- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel			AS			varchar(1) = null,		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly		AS			varchar(1),				-- Y = 只顯示過期M / N= 全部
	@pCompNo				AS			VARCHAR(200) = NULL,
	@pCageCodeIn			AS			VARCHAR(2000) = NULL,
	@pRefNo					AS			VARCHAR(15) = NULL,
	@pDate					AS			DATETIME = NULL,
	@pShift					AS			VARCHAR(1) ,
	@pShowLevel				AS			VARCHAR(2),				-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp			AS			NVARCHAR(10),			-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		AS			VARCHAR(1),				-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays			AS			INT,					--  (-5) 5 日後到期
	@pLineGrp				AS			NVARCHAR(10),
	@pType					AS			VARCHAR(5),				-- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pRollSource			AS			VARCHAR(10),
	@pLang					AS			VARCHAR(10)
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

	-------------------------------------------------------------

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
	--Declare  @MarkerReport table(
	--	RowID bigint,
	--	wDate datetime,
	--	wCurDateTime datetime,
	--	wCName nvarchar(10) , 
	--	wCName_LANG	nvarchar(100),
	--	wCompCName NVARCHAR(30),
	--	wCompCName_TT NVARCHAR(100),
	--	wCageCName NVARCHAR(30),
	--	wCageCName_TT NVARCHAR(100),
	--	wRefNo varchar(15) , 
	--	wTranType varchar(5) , 
	--	wIOUType nvarchar(10) , 
	--	wAgentCodeIn varchar(14) , 
	--	wAgentCode nvarchar(20) , 
	--	wAgentCName nvarchar(30) ,
	--	wAgentCode_Display nvarchar(40) ,  
	--	wDnAgentCode nvarchar(20) , 		
	--	wDnAgentCName nvarchar(30) ,
	--	wDnAgentCode_Display nvarchar(40) , 
	--	wLineGrp nvarchar(10) , 
	--	wBorrower nvarchar(100) , 
	--	wDueDate datetime,
	--	wCurrCode varchar(3) , 
	--	wCurrCode_LANG nvarchar(100),
	--	wAmount NUMERIC(18,4),
	--	wOutstanding NUMERIC(18,4),
	--	wOverdueDay int,
	--	wRemark  nvarchar(500) , 
	--	wTranGroup nvarchar(5) , 
	--	wAgentCodeInRoll varchar(18) , 
	--	wAgentRoll nvarchar(20) , 
	--	wAgentRollCName nvarchar(30) , 
	--	wOrgDate datetime,
	--	wCreditDay int,
	--	wPassDays int,
	--	wUpdateUser  nvarchar(30),
	--	wUsrId nvarchar(15),
	--	wRollSource VARCHAR(15) 
	--	--ag1Sort1 nvarchar(20) ,
	--	--ag1Sort2 nvarchar(20) ,
	--	--ag1Sort3 nvarchar(20) ,
	--	--ag2Sort1 nvarchar(20) ,
	--	--ag2Sort2 nvarchar(20) ,
	--	--ag2Sort3 nvarchar(20) 
	--);
	--  Select * from @MarkerReport;
	--return;
	

	Create   table #Markertmp(
		RowID bigint identity(1,1) primary key,
		wDate datetime,
		wCurDateTime datetime,
		wCName nvarchar(10) , 
		wCName_LANG nvarchar(100),
		wCompCName NVARCHAR(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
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
		wCurrCode_LANG nvarchar(100),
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
		wUsrId nvarchar(15),
		wRollSource VARCHAR(15)
		--ag1Sort1 nvarchar(20) ,
		--ag1Sort2 nvarchar(20) ,
		--ag1Sort3 nvarchar(20) ,
		--ag2Sort1 nvarchar(20) ,
		--ag2Sort2 nvarchar(20) ,
		--ag2Sort3 nvarchar(20) 
	);
	Create   table #MarkerReport(
		RowID bigint,
		wDate datetime,
		wCurDateTime datetime,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCName nvarchar(10) , 
		wCompCName NVARCHAR(30),
		wCageCName NVARCHAR(30),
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
		wUsrId nvarchar(15),
		ag2Sort1 nvarchar(20) ,
		ag2Sort2 nvarchar(20) ,
		ag2Sort3 nvarchar(20) ,
		ag1Sort1 nvarchar(20) ,
		ag1Sort2 nvarchar(20) ,
		ag1Sort3 nvarchar(20) ,
		wRollSource VARCHAR(15)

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
    --Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
	Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is NULL
    -------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------
    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn and wComplete=0)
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
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) From eIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR') 
			And (@pType = '' Or e.wIOUType = @pType)
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn

	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		Insert into #sAfterSpecialRtnList
			Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From eSpecialIOUTran e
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
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
				iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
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
				 usr.wCName as wUpdateUser, usr.wUsrId, ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
				 iou.wRollSource
			FROM
				eIOUTran iou		
				inner join mCompany comp on iou.wCompNo = comp.wCompNo 
				INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
				inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN mCustomer mc on iou.wCustomerRid=mc.RowID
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
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
			--ORDER BY
			--	ag.wSort1,ag.wSort2,ag.wSort3, dbo.fnIOUTranGroup(iou.wTranType), m2.wAgentCode, iou.wCurDateTime
		-- Special Marker
	    -- 外線唔顯示SHR MODE的營運借貸數
		IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp,'') = '') BEGIN
			Insert into #MarkerReport
				SELECT
					ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
					iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
					ag.wAgentCode as wAgentCode, ag.wAgentCode_Display as wAgentCode_Display, ag.wCName as wAgentCName, 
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
					usr.wCName as wUpdateUser, usr.wUsrId,
					ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
					iou.wRollSource
				FROM
					eSpecialIOUTran iou	
					inner join mCompany comp on iou.wCompNo = comp.wCompNo 
					INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
					inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
					inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
					inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
					left join mUsr usr on iou.wUpdBy = usr.RowID 
					LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
					Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
					LEFT JOIN mCustomer mc on iou.wCustomerRid=mc.RowID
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
					(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn In (Select wCageCodeIn From @sCageList))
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
				AND 
					(@pRollSource = '' OR iou.wRollSource = @pRollSource)
			END


			;WITH cteGroupResult AS (			
				SELECT wDate ,
						wCurDateTime ,
						wCName , 
						short.wTitle as wCName_LANG,
						rpt.wCompCName,
						comp.wTitle AS wCompCName_TT,
						rpt.wCageCName,
						cage.wTitle AS wCageCName_TT,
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
						curr.wTitle as wCurrCode_LANG,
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
						wUsrId,
						wRollSource,
						ag1Sort1,
						ag1Sort2,
						ag1Sort3
				FROM #MarkerReport rpt
					left join mLookUpLang curr on curr.wType = 'TT_CURRENCY' and curr.wCode = rpt.wCurrCode and curr.wLang = @pLang
					left join mLookUpLang short on short.wType = 'TT_COMP' and short.wCode = rpt.wCompNo and short.wLang = @pLang
					LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = rpt.wCompNo AND comp.wLang = @pLang
					LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = rpt.wCageCodeIn AND cage.wLang = @pLang
				GROUP BY wDate ,
						wCurDateTime ,
						wCName , 
						short.wTitle,
						rpt.wCompCName,
						comp.wTitle,
						rpt.wCageCName,
						cage.wTitle,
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
						curr.wTitle,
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
						wUsrId,
						wRollSource,
						ag1Sort1,
						ag1Sort2,
						ag1Sort3
			)


			-- Return Result
			insert into #Markertmp 
			Select 				
				wDate ,
				wCurDateTime ,
				wCName , 
				wCName_LANG,
				wCompCName,
				wCompCName_TT,
				wCageCName,
				wCageCName_TT,				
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
				wCurrCode_LANG,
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
				wUsrId,
				wRollSource
			from 
				cteGroupResult
			ORDER BY
    			ag1Sort1,ag1Sort2,ag1Sort3, wAgentRoll, dbo.fnIOUTranGroup(wTranType), wCurDateTime
	end
    else begin
		-- Normal Marker
		Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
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
				usr.wCName as wUpdateUser, usr.wUsrId, ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
				iou.wRollSource
			FROM
				eIOUTran iou		
				inner join mCompany comp on iou.wCompNo = comp.wCompNo 
				INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN mCustomer mc on iou.wCustomerRid=mc.RowID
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
				(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn In (Select wCageCodeIn From @sCageList))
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
			
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
		-- Special Marker
        -- 外線不用 SHR 包含外海營運單
		IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp, '') = '') BEGIN
			Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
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
				usr.wCName as wUpdateUser, usr.wUsrId,
				ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
				iou.wRollSource
			FROM

				eSpecialIOUTran iou		
				inner join mCompany comp on iou.wCompNo = comp.wCompNo 
				INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll
				Left Join mCustomer mc on mc.RowID = iou.wCustomerRid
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
				(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn In (SELECT wCageCodeIn From @sCageList))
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
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)

			--ORDER BY
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort1 ELSE ag.wSort1 END), 
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort2 ELSE ag.wSort2 END), 
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort3 ELSE ag.wSort3 END),     		
	  --  		dbo.fnIOUTranGroup(iou.wTranType), ag.wSort1,ag.wSort2,ag.wSort3, iou.wCurDateTime
		END

		;WITH cteGroupResult AS (	
		
			SELECT wDate ,
					wCurDateTime ,
					wCName , 
					short.wTitle as wCName_LANG,
					rpt.wCompCName,
					comp.wTitle AS wCompCName_TT,
					rpt.wCageCName,
					cage.wTitle AS wCageCName_TT,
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
					curr.wTitle as wCurrCode_LANG,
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
					wUsrId,
					wRollSource,
					ag1Sort1,
					ag1Sort2,
					ag1Sort3,
					ag2Sort1,
					ag2Sort2,
					ag2Sort3			
			FROM #MarkerReport rpt
				left join mLookUpLang curr on curr.wType = 'TT_CURRENCY' and curr.wCode = rpt.wCurrCode and curr.wLang = @pLang
				left join mLookUpLang short on short.wType = 'TT_COMP' and short.wCode = rpt.wCompNo and short.wLang = @pLang 
				LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = rpt.wCompNo AND comp.wLang = @pLang
				LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = rpt.wCageCodeIn AND cage.wLang = @pLang
			GROUP BY wDate ,
					wCurDateTime ,
					wCName , 
					short.wTitle,
					rpt.wCompCName,
					comp.wTitle,
					rpt.wCageCName,
					cage.wTitle,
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
					curr.wTitle,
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
					wUsrId,
					wRollSource,
					ag1Sort1,
					ag1Sort2,
					ag1Sort3,
					ag2Sort1,
					ag2Sort2,
					ag2Sort3
		)

		-- Return Result
		insert into #Markertmp
		Select 
				wDate ,
				wCurDateTime ,
				wCName , 
				wCName_LANG,
				wCompCName,
				wCompCName_TT,
				wCageCName,
				wCageCName_TT,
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
				wCurrCode_LANG,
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
				wUsrId,
				wRollSource

		from 
			cteGroupResult
		ORDER BY			
			(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort1 ELSE ag1Sort1 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort2 ELSE ag1Sort2 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2Sort3 ELSE ag1Sort3 END),     		
    		wAgentRoll, dbo.fnIOUTranGroup(wTranType), ag1Sort1,ag1Sort2,ag1Sort3, wCurDateTime
   end

	---- Return Result List
	Select * From #Markertmp Order by RowID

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