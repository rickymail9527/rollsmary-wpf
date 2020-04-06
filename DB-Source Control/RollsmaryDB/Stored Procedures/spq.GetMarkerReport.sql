SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸現況表
*/
CREATE PROCEDURE [spq].[GetMarkerReport]
(
	/*
	Remark (for Testing) :	
	大股東 (包括下線) Total Amount <> 股東組 (包括下線) because 股東組 (包括下線) will show same iou twice time if it is 2線股東的IOU or CIOU
	股東組 (包括下線) Total Amount = 股東 (包括下線) Total Amount
	大股東 (包括下線) Total Amount = 代理 (單一) Total Amount
	-- AgentLevel =0
		 exec spq.GetMarkerReport '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/01/2012','3', '0', '', 'Y', -5, '', 'IOU'
		 exec spq.GetMarkerReport '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', -5, '', 'IOU'
		 exec spq.GetMarkerReport '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '0', '', 'Y', null, ''	, 'IOU'
		 exec spq.GetMarkerReport '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', null, ''	, 'IOU'
	-- AgentLevel >0 
		 exec spq.GetMarkerReport '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '3', '', 'Y', null, ''
		 exec spq.GetMarkerReport '', 'N','O','G','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '1', '', 'Y', null, '','IOU'
	*/
	@pAgentCodeIn 		AS			varchar(14) = null,
	@pIOUType			AS			VARCHAR(10) = NULL, -- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType 			AS			varchar(10) = NULL, -- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly   AS			varchar(1),		 -- Y = 只顯示過期M / N= 全部
	@pCompNo			AS			NVARCHAR(200) = NULL,
	@pCageCodeIn		AS			NVARCHAR(500) = NULL,
	@pRefNo				AS			varchar(15) = NULL,
	@pDate				AS			DATETIME = NULL,
	@pShift	            AS          varchar(1) ,
	@pShowLevel			as 		varchar(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp 		AS			nvarchar(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp AS 			varchar(1),			-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays		AS int,				--  (-5) 5 日後到期
	@pLineGrp 			AS			nvarchar(10),
	@pType				AS			VARCHAR(5) -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
)
AS
BEGIN
	SET NOCOUNT ON	
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
		--wCageCodeIn varchar(14) primary key
    );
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
		rCageCodeIN	 varchar(14),
		rAgentCodeIn varchar(14)
	) 

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	--Declare  @MarkerReport table(
	--	RowID bigint,
	--	wDate datetime,
	--	wCurDateTime datetime,
	--	wCName nvarchar(10) , 
	--	wCName_LANG nvarchar(100),
	--	wRefNo varchar(15) , 
	--	wTranType varchar(5) , 
	--	wIOUType nvarchar(10) , 
	--	wAgentCodeIn varchar(14) , 
	--	wAgentCode nvarchar(20) , 
	--	wAgentCode_Display nvarchar(40) , 
	--	wAgentCName nvarchar(50) , 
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
	--	wUpdateUser  nvarchar(30) 
	--	--ag1Sort1 nvarchar(20) ,
	--	--ag1Sort2 nvarchar(20) ,
	--	--ag1Sort3 nvarchar(20) ,
	--	--ag2Sort1 nvarchar(20) ,
	--	--ag2Sort2 nvarchar(20) ,
	--	--ag2Sort3 nvarchar(20) 
	--);

	Create   table #Markertmp(
		RowID bigint identity(1,1) primary key,
		wDate datetime,
		wCurDateTime datetime,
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
		wTranGroup varchar(5) , 
		wAgentCodeInRoll varchar(14) , 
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
		wDate datetime,
		wCurDateTime datetime,
		wCompNo int,
		wCName nvarchar(10) , 
		wCageCodeIn varchar(14),
		wCageCName varchar(14),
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
		wAgentCodeInRoll varchar(14) , 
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
	
	-- dbml
	--declare @sRtnList table (
	--	RowID bigint identity(1,1) primary key,
	--	wDate datetime,
	--	wCurDateTime datetime,
	--	wCName nvarchar(10) , 
	--	wRefNo varchar(15) , 
	--	wTranType varchar(5) , 
	--	wIOUType varchar(10) , 
	--	wAgentCodeIn varchar(14) , 
	--	wAgentCode nvarchar(20) ,  
	--	wAgentCName nvarchar(50) ,
	--	wAgentCode_Display nvarchar(40) , 
	--	wDnAgentCode nvarchar(20) , 		
	--	wDnAgentCName nvarchar(30) ,
	--	wDnAgentCode_Display nvarchar(40) , 
	--	wLineGrp nvarchar(10) , 
	--	wBorrower nvarchar(100) , 
	--	wDueDate datetime,
	--	wCurrCode varchar(3) , 
	--	wAmount NUMERIC(18,4),
	--	wOutstanding NUMERIC(18,4),
	--	wOverdueDay int,
	--	wRemark  nvarchar(500) , 
	--	wTranGroup varchar(5) , 
	--	wAgentCodeInRoll varchar(14) , 
	--	wAgentRoll nvarchar(20) , 
	--	wAgentRollCName nvarchar(30) , 
	--	wOrgDate datetime,
	--	wCreditDay int,
	--	wPassDays int,
	--	wUpdateUser  nvarchar(30)		
	--);
	--Select * From @sRtnList
	--return
	

    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
	Declare @stmpAgentCodeIn varchar(14)=''  
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaultMainCompNo int, @sDefaultMainCageCodeIn varchar(14)
	Declare @sLocationGrp varchar(15)
	--Declare @sType nvarchar(5) = 'IOU'
	--IF (@pType = 'C') BEGIN
	--	Set @sType = 'CH'
	--END
	--SET @sType ='';
	
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	--		
	SET @sLocationGrp = (Select top 1 wLocationGrp From dbo.mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCageCodeIn = (Select wCageCodeIn from dbo.mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001')

	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
	END
    ----
    Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null
    -------------------------------------------------------------------------------
    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Select @sYearMth=wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from dbo.eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn and wComplete=0)
		Select @sYearMth=wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end

	----
	 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    DECLARE @sSHRMode VARCHAR(1) = 'N'
    SELECT @sSHRMode = wValue FROM dbo.mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'  
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y'  Or (@pShowLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------

	if @pShowLevel = 0 begin
			Insert into #sTmpLevelList
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wLevel
				From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y') vs 
				Where ((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
					    (@pShowSubLevel In ('Y','G')))
	end
	else begin
			Insert into #sTmpLevelList
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wLevel
				From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y') vs 
				 where
					((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y','G'))
	end
	-- Get Return IOU List after the cutoffDate
	-- Normal Marker

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSpecialIOUTran VARCHAR(1),
			@sUseArcheIOUTran VARCHAR(1);
			
	SET @sTable = 'eSpecialIOUTran';
	SET @sDateTime = @pDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;

	SET @sTable = 'eIOUTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

    ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurDateTime, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurDateTime, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
    )
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) From cteAllIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR','PR') 
			And (@pType = '' Or e.wIOUType = @pType)
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn

	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArcheSpecialIOUTran = 'Y'
		)
		Insert into #sAfterSpecialRtnList
			Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From cteAllSpecialIOUTran e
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
		WITH cteAllIOUTran AS (
		  SELECT wDate, wCurDateTime, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCreditDay, wCurrCode, wAmount, wTotSetAmt, 
		  wCheckOutDateTime, wRemark, wAgentCodeInRoll, wOrgDate, wCompNo, wUpdBy, wCustomerRid, wCageCodeIn, wStatus, wLastSettleDate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wDate, wCurDateTime, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCreditDay, wCurrCode, wAmount, wTotSetAmt, 
		  wCheckOutDateTime, wRemark, wAgentCodeInRoll, wOrgDate, wCompNo, wUpdBy, wCustomerRid, wCageCodeIn, wStatus, wLastSettleDate FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
				iou.wDate, iou.wCurDateTime, cage.wShortName AS wCName,	iou.wRefNo,	iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
				ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wAgentCode_Display AS wAgentCode_Display,
				ag.wAgentCode as wDnAgentCode, ag.wCName as wDnAgentCName, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wLineGrp
				, 
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
				iou.wCurrCode, 
				(iou.wAmount / 10000) AS wAmount,        
				((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
				iou.wRemark,
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
				--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				 usr.wCName as wUpdateUser,ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
			FROM
				cteAllIOUTran iou		
				inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
				INNER JOIN  dbo.mCage cage ON iou.wCageCodeIn = cage.wCageCodeIn
			WHERE		
				(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','PO'))
			AND
				(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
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
				FROM arch.vwSpecialIOUTran AS vsit
			)
			Insert into #MarkerReport
				SELECT
					ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
					iou.wDate, iou.wCurDateTime, cage.wShortName AS wCName,	iou.wRefNo,	iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
					ag.wAgentCode as wAgentCode, ag.wAgentCode_Display as wAgentCode_Display, ag.wCName as wAgentCName, 
					ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp
					,
					isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
					iou.wCurrCode, 
					convert(decimal(18,4), (iou.wAmountHKD / 10000)) AS wAmount,        
					convert(decimal(18,4), ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
					(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
					iou.wRemark,        
					dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
					iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
					datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
					usr.wCName as wUpdateUser,
					ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
				FROM
					cteAllSpecialIOUTran iou	
					inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
					inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
					inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
					inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
					left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
					LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
					Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
					LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
					INNER JOIN  dbo.mCage cage ON iou.wCageCodeIn = cage.wCageCodeIn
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
			Select 				
				wDate ,
				wCurDateTime ,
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
		WITH cteAllIOUTran AS (
		  SELECT wDate, wCurDateTime, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCurrCode, wAmount, wTotSetAmt, wCreditDay, wCheckOutDateTime,
		  wRemark, wAgentCodeInRoll, wOrgDate, wCompNo, wUpdBy, wCustomerRid, wCageCodeIn, wStatus, wLastSettleDate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wDate, wCurDateTime, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCurrCode, wAmount, wTotSetAmt, wCreditDay, wCheckOutDateTime,
		  wRemark, wAgentCodeInRoll, wOrgDate, wCompNo, wUpdBy, wCustomerRid, wCageCodeIn, wStatus, wLastSettleDate FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		)
		Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wDate, iou.wCurDateTime, cage.wShortName AS wCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) as wAgentCName, 
				ag.wAgentCode as wDnAgentCode, ag.wCName as wDnAgentCName, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wLineGrp
				,
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
				iou.wCurrCode,
				(iou.wAmount / 10000) AS wAmount,        
				((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
				iou.wRemark,        
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
				--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				usr.wCName as wUpdateUser,ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
			FROM
				cteAllIOUTran iou		
				inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
				INNER JOIN  dbo.mCage cage ON iou.wCageCodeIn = cage.wCageCodeIn
			WHERE
    			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','PO'))
			AND
				(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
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
				FROM arch.vwSpecialIOUTran AS vsit
			)
			Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wDate, iou.wCurDateTime, cage.wShortName AS wCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) as wAgentCName, 
				ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp
				,
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
				iou.wCurrCode,
				convert(decimal(18,4), (iou.wAmountHKD / 10000)) AS wAmount,        
		 		convert(decimal(18,4), ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
				iou.wRemark,        
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay,
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				usr.wCName as wUpdateUser,
				ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3
			FROM

				cteAllSpecialIOUTran iou		
				inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll
				Left Join dbo.mCustomer mc on mc.RowID = iou.wCustomerRid
				INNER JOIN  dbo.mCage cage ON iou.wCageCodeIn = cage.wCageCodeIn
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
		Select 
				wDate ,
				wCurDateTime ,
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


GO
