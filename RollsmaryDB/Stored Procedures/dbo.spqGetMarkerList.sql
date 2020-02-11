SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸現況列表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerList]
(
	-- exec spqGetMarkerList '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', 'N', '09/01/2012', '', 'Y', '', ''
	-- exec spqGetMarkerList '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', 'N', '09/01/2012', '', 'Y', '', 'C'
	-- exec spqGetMarkerList '1000031428', 'Y', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', 'N', '09/01/2012', '', 'Y', '', ''
	@pAgentCodeIn	    as	varchar(18) = null,
	@pShowSubLevel      AS	varchar(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo			AS	NVARCHAR(200) = NULL,
    @pRefNo				AS	VARCHAR(15) = NULL,
	@pShowOverDueOnly   AS	varchar(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate		AS  DATETIME = NULL,
	@pShowLineGrp		AS  nvarchar(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp AS varchar(1),			-- Include Other Line Group Counter (Y/N)	
	@pLineGrp NVARCHAR(10),
	@pType				AS VARCHAR(5) -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
)
AS
BEGIN
	SET NOCOUNT ON

	----- use for create complex type at wcf
	-- declare @TmpExcludeAgentLst table (
	--	rCompNo			INT,
	--	rAgentCodeIn	NVARCHAR(20)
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

	--Declare  @MarkerList table(
	--	wCName nvarchar(30),
	--	wShareCode nvarchar(20),
	--	wShareName nvarchar(30),
	--	wAgentCode  nvarchar(20),
	--	wAgentCode_Display nvarchar(40),
	--	wAgentCName nvarchar(30),
	--	wBorrower nvarchar(100),
	--	wCurDateTime datetime,
	--	wRefNo nvarchar(15),
	--	wOutstanding NUMERIC(18,4),
	--	wOutstandingHKD NUMERIC(18,4),
	--	wParentAgent nvarchar(30),
	--	wTranType nvarchar(5),
	--	wTranTypeDesc nvarchar(50),
	--	wRemark nvarchar(500),
	--	wPassDays int,
	--	wCreditDay int,
	--	wOverDueDays int,
	--	wCurrCode VARCHAR(3) NULL DEFAULT ''
	----	wSort1 nvarchar(30),
	----	wSort2 nvarchar(30),
	----	wSort3 nvarchar(30)
	--);
	--SELECT * FROM @MarkerList ml RETURN

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn	VARCHAR(14)
	) 	

	Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0,
		wAfterSettleAmtHKD NUMERIC(18,4) default 0,
		wCurrCode VARCHAR(3) NULL DEFAULT ''
    );
	Create table #sAfterSpecialRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0,
		wAfterSettleAmtHKD NUMERIC(18,4) default 0,
		wCurrCode VARCHAR(3) NULL DEFAULT ''
    );

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #MarkerList(
		wCName nvarchar(30),
		wShareCode nvarchar(20),
		wShareName nvarchar(30),
		wAgentCode  nvarchar(20),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(30),
		wBorrower nvarchar(100),
		wCurDateTime datetime,
		wRefNo varchar(15),
		wOutstanding NUMERIC(18,4),
		wOutstandingHKD NUMERIC(18,4),
		wParentAgent nvarchar(40),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wCurrCode VARCHAR(3) NULL DEFAULT ''
	);
	
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime
	Declare @stmpAgentCodeIn as varchar(18)=''  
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
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null    
	---------------------------------------------------------------------------------------------------	
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sCompShiftDate datetime
    -- Get AgentLevel List
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo and wComplete=0)
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end
	----
	if (@pAgentCodeIn = '') begin		
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
				INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = vs.wAgentCodeIn
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
						((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
						AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
	end
	else begin
		-------------SHR--MODE-------------------
		Insert into #sTmpLevelList
		Select vs.wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y') vs
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = vs.wAgentCodeIn
		 where
			((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
			(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
			AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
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
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount), sum(e.wAmountHKD), wCurrCode 
		From eIOUTran e
		inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pCutOffDate
			And e.wTranType IN ('SR','IR','CIR','PR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pType ='' Or e.wIOUType = @pType)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn, wCurrCode
--Select * from #sAfterRtnList order by wRefNo		
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		Insert into #sAfterSpecialRtnList
			Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD),sum(e.wAmountHKD), 'HKD' as wCurrCode 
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
    SELECT
        comp.wCName,
        '' as wShareCode,
        '' as wShareName,
        ag.wAgentCode,
		ag.wAgentCode_Display,
        ag.wCName as wAgentCName,
		isnull(mc.wCustCName,'') as wBorrower, 
        iou.wCurDateTime,
        iou.wRefNo,
		(iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) AS wOutstanding,
		(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmtHKD,0)) AS wOutstandingHKD,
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
        inner join mCompany comp on iou.wCompNo = comp.wCompNo 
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
		iou.wTranType in ('SO', 'IO', 'CIO','PO')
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
	And	(iou.wTranType In ('IO','CIO','PO') or  
			(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
	AND
		Convert(date, iou.wCurDateTime) <= @pCutOffDate	
	And 
		(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
	And 
		(@pType ='' Or iou.wIOUType = @pType)
  --  ORDER BY
		--ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	
		----vs.wSort1, vs.wSort2, vs.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	

	------------------------------------------------------------------------------------------------------------
	-- Special Marker
    -- 外線唔顯示SHR MODE的營運借貸數
	IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp,'') = '') BEGIN
		Insert into #MarkerList
		SELECT
			comp.wCName,
			'' as wShareCode,
			'' as wShareName,
			ag.wAgentCode,
			ag.wAgentCode_Display,
			ag.wCName as wAgentCName,
			isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime,
			iou.wRefNo,
			(iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) AS wOutstanding,
			(iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmtHKD,0)) AS wOutstandingHKD,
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
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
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
			iou.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
		AND
    		(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pCutOffDate)
		AND
    		(@pRefNo = '' OR iou.wRefNo = @pRefNo)
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
			 OR ag.wLineGrp = @pLineGrp)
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
	END

	Select 
		wCName ,
		wShareCode,
		wShareName,
		wAgentCode,
		wAgentCode_Display,
		wAgentCName,
		wBorrower ,
		wCurDateTime,
		wRefNo ,
		wOutstanding ,
		wOutstandingHKD ,
		wParentAgent,
		wTranType,
		wTranTypeDesc,
		wRemark,
		wPassDays,
		wCreditDay,
		wOverDueDays,
		wCurrCode
	from 
		#MarkerList
	ORDER BY
		wSort1, wSort2, wSort3, wCurDateTime desc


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

END





GO
