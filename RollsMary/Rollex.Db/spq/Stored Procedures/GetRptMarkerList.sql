/*
	借貸現況列表
*/
CREATE PROCEDURE [spq].[GetRptMarkerList]
(	
	/*
		exec [spq].[GetRptMarkerList] 
			@pAgentCodeIn = '1000010180', 
			@pShowSubLevel = 'Y', 
			@pCompNo = '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90',
			@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1700000001,1800000001,1900000001,2100000001,2200000001,2300000001,2500000001,2600000001,4000000001,5000000001,6000000001,7000000001,9000000001',
			@pRefNo = '', 
			@pShowOverDueOnly = 'N', 
			@pCutOffDate = '09/01/2012', 
			@pShowLineGrp = '', 
			@pIncludeOthLineGrp = 'Y', 
			@pLineGrp = '', 
			@pType = '', 
			@pRollSource = '',
			@pLang = 'en-GB' 
	*/
	

	@pAgentCodeIn			VARCHAR(14) = null,
	@pShowSubLevel			VARCHAR(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo				VARCHAR(200) = NULL,
	@pCageCodeIn			VARCHAR(2000) = NULL,
    @pRefNo					VARCHAR(15) = NULL,
	@pShowOverDueOnly		VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate			DATETIME = NULL,
	@pShowLineGrp			NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		VARCHAR(1),			-- Include Other Line Group Counter (Y/N)	
	@pLineGrp				NVARCHAR(10),
	@pType					VARCHAR(5), -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pRollSource			VARCHAR(10),
	@pLang					VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON

	--dbml
	/*
	DECLARE  @RtnResult TABLE  
	(
		wCName nvarchar(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wShareCode nvarchar(20),
		wShareName nvarchar(30),
		wAgentCode  nvarchar(20),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(30),
		wBorrower nvarchar(100),
		wCurDateTime datetime2,
		wRefNo varchar(15),
		wOutstanding NUMERIC(18,4),
		wParentAgent nvarchar(40),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wCurrCode varchar(3) NULL,
		wRollSource VARCHAR(15)
	)

	SELECT * FROM @RtnResult
	RETURN
	--*/


	----- use for create complex type at wcf
	-- declare @TmpExcludeAgentLst table (
	--	rCompNo			INT,
	--	rAgentCodeIn varchar(14)
	--) 	

	--declare @sTmpLevelList table (		
	--	wAgentCodeIn varchar(14),
	--	wLvlAgentCodeIn varchar(14),
	--	wLevel int
	--);

	--declare @sTmpShareLevelList table (		
	--	wAgentCodeIn varchar(14),
	--	wLvlAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wAgentCName nvarchar(30),
	--	wSort1 nvarchar(20),
	--	wSort2 nvarchar(20),
	--	wSort3 nvarchar(20)
	--);    

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 	

	Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0,
		wCurrCode varchar(3) NULL DEFAULT ''
    );
	Create table #sAfterSpecialRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0,
		wCurrCode varchar(3) NULL DEFAULT ''
    );

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #MarkerList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wShareCode nvarchar(20),
		wShareName nvarchar(30),
		wAgentCode  nvarchar(20),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(30),
		wBorrower nvarchar(100),
		wCurDateTime datetime2,
		wRefNo varchar(15),
		wRollSource VARCHAR(15),
		wOutstanding NUMERIC(18,4),
		wParentAgent nvarchar(40),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wSort1 nvarchar(30),
		wSort2 nvarchar(30),
		wSort3 nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT ''
	);

	
    
	--Declare  @MarkerList table(
	--	wCName nvarchar(30),
	--	wShareCode nvarchar(20),
	--	wShareName nvarchar(30),
	--	wAgentCode  nvarchar(20),
	--	wAgentCode_Display nvarchar(40),
	--	wAgentCName nvarchar(30),
	--	wBorrower nvarchar(100),
	--	wCurDateTime datetime,
	--	wRefNo varchar(15),
	--	wOutstanding NUMERIC(18,4),
	--	wParentAgent nvarchar(30),
	--	wTranType varchar(5),
	--	wTranTypeDesc nvarchar(50),
	--	wRemark nvarchar(500),
	--	wPassDays int,
	--	wCreditDay int,
	--	wOverDueDays int,
	----	wSort1 nvarchar(30),
	----	wSort2 nvarchar(30),
	----	wSort3 nvarchar(30)
	--  wCurrCode varchar(3) NULL DEFAULT ''
	--);
	--select * from @MarkerList
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime
	Declare @stmpAgentCodeIn varchar(14)=''  
	--Declare @sType nvarchar(5) = 'IOU'
	--IF (@pType = 'C') BEGIN
	--	Set @sType = 'CH'
	--END
	--SET @sType = '';
	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pCutOffDate END)

	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
	END
	--
    Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null    
	-------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
	---------------------------------------------------------------------------------------------------	
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sCompShiftDate datetime, @sDefaultMainCage VARCHAR(14)
    -- Get AgentLevel List
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage and wComplete=0)
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end
	----
	if (@pAgentCodeIn = '') begin		
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
	end
	else begin
		-------------SHR--MODE-------------------
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
		 where
			((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
			(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		----------------------------------------------------------------------------
	end	

	-- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------
--select * from #sTmpLevelList
--select * from #sTmpShareLevelList
	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount), wCurrCode 
		From eIOUTran e
		inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pCutOffDate
			And e.wTranType IN ('SR','IR','CIR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pType ='' Or e.wIOUType = @pType)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn, wCurrCode
--Select * from #sAfterRtnList order by wRefNo		
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		Insert into #sAfterSpecialRtnList
			Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD), 'HKD' as wCurrCode 
			From eSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
			Where 
				--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
				e.wType In ('F','Y')
				And Convert(date, e.wCurDateTime) > @pCutOffDate
				And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
				And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			Group by e.wTranType, e.wRefNo, e.wAgentCodeIn, wCurrCode
	END

	---------------------------------------------------------------------------------------------------   
	-- Normal Marker
	Insert into #MarkerList
			( wCompNo, wCageCodeIn, wShareCode, wShareName, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower,
				wCurDateTime, wRefNo, wRollSource, wOutstanding, wParentAgent, wTranType, wTranTypeDesc, wRemark, wPassDays,
				wCreditDay, wOverDueDays, wSort1, wSort2, wSort3, wCurrCode )		
    SELECT
        iou.wCompNo,
		iou.wCageCodeIn,
        '' as wShareCode,
        '' as wShareName,
        ag.wAgentCode,
		ag.wAgentCode_Display,
        ag.wCName as wAgentCName,
		isnull(mc.wCustCName,'') as wBorrower, 
        iou.wCurDateTime,
        iou.wRefNo,
		iou.wRollSource,
		(iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) AS wOutstanding,
		--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
		--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
		(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
				else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
        iou.wTranType, 
		dbo.fnIOUTranTypeDesc(iou.wTranType) as wTranTypeDesc,
        iou.wRemark,
		--datediff(day, iou.wdate, getdate())+1 as wPassDays, 
		datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
		iou.wCreditDay,
		--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
		(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @pCutOffDate)) + 1-iou.wCreditDay as wOverDueDays ,
		ag.wSort1, ag.wSort2, ag.wSort3,
		iou.wCurrCode
    FROM
        eIOUTran iou
        inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
		inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
		inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		Left Join #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN 	mCustomer mc on iou.wCustomerRid=mc.RowID

		--Left Join #sTmpShareLevelList vs on vs.wAgentCodeIn = v.wAgentCodeIn		
    WHERE
			(@pCompNo = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
		AND
			(@pCageCodeIn = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
		AND 
			iou.wTranType in ('SO', 'IO', 'CIO')
		AND
    		(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pCutOffDate)
		AND
    		(@pRefNo = '' OR iou.wRefNo = @pRefNo)
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
			 OR (ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp))
		--AND ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
		--	(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
		AND ((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) > 
			(case when @pShowOverDueOnly = 'N' then 
				((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) -1) 
			 else 0 end))
		And	(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
		AND
			Convert(date, iou.wCurDateTime) <= @pCutOffDate	
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		And 
			(@pType ='' Or iou.wIOUType = @pType)
		
		AND 
			(@pRollSource = '' OR iou.wRollSource = @pRollSource)
  --  ORDER BY
		--ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	
		----vs.wSort1, vs.wSort2, vs.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	

	------------------------------------------------------------------------------------------------------------
	-- Special Marker
    -- 外線唔顯示SHR MODE的營運借貸數
	IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp,'') = '') BEGIN
		Insert into #MarkerList
				( wCompNo, wCageCodeIn, wShareCode, wShareName, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower,
					wCurDateTime, wRefNo, wRollSource, wOutstanding, wParentAgent, wTranType, wTranTypeDesc, wRemark, wPassDays,
					wCreditDay, wOverDueDays, wSort1, wSort2, wSort3, wCurrCode )
		SELECT
			iou.wCompNo,
			iou.wCageCodeIn,
			'' as wShareCode,
			'' as wShareName,
			ag.wAgentCode,
			ag.wAgentCode_Display,
			ag.wCName as wAgentCName,
			isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime,
			iou.wRefNo,
			iou.wRollSource,
			(iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) AS wOutstanding,
			--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
			--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
			(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
					else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
			iou.wTranType, 
			dbo.fnIOUTranTypeDesc(iou.wTranType) as wTranTypeDesc,
			iou.wRemark,
			--datediff(day, iou.wdate, getdate())+1 as wPassDays, 
			datediff(day, CONVERT(date, iou.wCurDateTime), @sCurrentDate) + 1 as wPassDays, 
			iou.wCreditDay,
			--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
			(datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)) + 1-iou.wCreditDay as wOverDueDays ,
			ag.wSort1, ag.wSort2, ag.wSort3,
			iou.wCurrCode
		FROM
			eSpecialIOUTran iou
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
			left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
			Left Join #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			LEFT JOIN 	mCustomer mc on iou.wCustomerRid=mc.RowID

			--Left Join #sTmpShareLevelList vs on vs.wAgentCodeIn = v.wAgentCodeIn		
		WHERE
			iou.wType In ('F','Y')
		AND
			(@pCompNo = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
		AND
			(@pCageCodeIn = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
		AND
			iou.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
		AND
    		(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pCutOffDate)
		AND
    		(@pRefNo = '' OR iou.wRefNo = @pRefNo)
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
			 OR ag.wLineGrp = @pLineGrp
				OR ag.wLineGrp = @pLineGrp  --20170503  R#30577 加上wLineGrp處理
			 )
		--AND ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
		--	(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
		AND ((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) > 
			(case when @pShowOverDueOnly = 'N' then 
				((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) -1) 
			 else 0 end))
		And	(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
		AND
			Convert(date, iou.wCurDateTime) <= @pCutOffDate	
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		
		AND 
			(@pRollSource = '' OR iou.wRollSource = @pRollSource)
	END

	Select 
		mc.wCName,
		comp.wTitle AS wCompCName_TT,
		mc2.wCName AS wCageCName,
		cage.wTitle AS wCageCName_TT,
		m.wShareCode,
		m.wShareName,
		m.wAgentCode,
		m.wAgentCode_Display,
		m.wAgentCName,
		m.wBorrower,
		m.wCurDateTime,
		m.wRefNo ,
		m.wOutstanding ,
		m.wParentAgent,
		m.wTranType,
		m.wTranTypeDesc,
		m.wRemark,
		m.wPassDays,
		m.wCreditDay,
		m.wOverDueDays,
		m.wCurrCode,
		m.wRollSource
	from 
		#MarkerList m
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = m.wCompNo
	INNER JOIN dbo.mCage mc2
		ON mc2.wCageCodeIn = m.wCageCodeIn
	LEFT JOIN dbo.mLookUpLang comp 
		ON comp.wType = 'TT_COMPANY' AND comp.wCode = m.wCompNo AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage 
		ON cage.wType = 'TT_CAGE' AND cage.wCode = m.wCageCodeIn AND cage.wLang = @pLang
	ORDER BY
		m.wSort1, 
		m.wSort2, 
		m.wSort3, 
		m.wCurDateTime DESC
        
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sAfterSpecialRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecialRtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#MarkerList') IS NOT NULL
		DROP TABLE #MarkerList
	/*
	SELECT  '' as wCName, '' as wShareCode, '' as wShareName,'' as wAgentCode, '' as wAgentCode_Display,'' as wAgentCName,
		'' as wBorrower,Convert(date,'09/01/2012') as wCurDateTime, '' as wRefNo,0 as wOutstanding, '' as wParentAgent,
		'' as wTranType,'' as wTranTypeDesc,'' as wRemark,0 as wPassDays,0 as wCreditDay,0 as wOverDueDays,'' as wCurrCode
	*/
END