SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	海外借貸現況列表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerOsList]
(
	/*
		exec spqGetMarkerOsList N'', N'N', N'10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', N'', N'N', N'07/15/2013', N'', N'Y', N''
	*/
	@pAgentCodeIn      	AS varchar(14) = null,
	@pShowSubLevel      AS	varchar(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo			AS	NVARCHAR(200) = NULL,
    @pRefNo     		AS varchar(15) = NULL,
	@pShowOverDueOnly   AS	varchar(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate		AS  DATETIME = NULL,
	@pShowLineGrp		AS   nvarchar(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp	AS   varchar(1),			-- Include Other Line Group Counter (Y/N)	
	@pLineGrp			AS   nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON
	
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
        wAfterSettleAmt float default 0
    );
	
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	
	Create table #sTmpShareLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20)
	);
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime
	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pCutOffDate END)
	
	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
	END
	--
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null    
	---------------------------------------------------------------------------------------------------	
	declare @sYearMth varchar(6), @sDefaltMainCompNo int
    -- Get AgentLevel List
    SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaltMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
	----
	if (@pAgentCodeIn = '') begin
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y'))
		---- Get 股東表
		Insert #sTmpShareLevelList
			Select v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m.wCName, m.wSort1, m.wSort2, m.wSort3
				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') v
				inner join mAgent m on m.wAgentCodeIn=v.wLvlAgentCodeIn
			Where wLevel = 3
	end
	else begin
		Insert #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
					(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		---- Get 股東表
		Insert #sTmpShareLevelList
			Select v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m.wCName, m.wSort1, m.wSort2, m.wSort3 
				From dbo.fnGetLevelList(null, @sYearMth, 'N', 'Y') v
				inner join #sTmpLevelList vt on vt.wAgentCodeIn = v.wAgentCodeIn 
				inner join mAgent m on m.wAgentCodeIn=v.wLvlAgentCodeIn
			Where v.wLevel = 3
	end	
--select * from #sTmpLevelList
--select * from #sTmpShareLevelList
	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) From eSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			e.wType = 'F'
			And Convert(date, e.wCurDateTime) > @pCutOffDate
			And e.wTranType IN ('SR','IR','CIR','TSR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
--Select * from #sAfterRtnList order by wRefNo		
	---------------------------------------------------------------------------------------------------   
    SELECT
        comp.wCName,
        '' as wShareCode,
        '' as wShareName,
        ag.wAgentCode, ag.wAgentCode_Display,
        ag.wCName as wAgentCName,
		convert(nvarchar(20), mc.RowID) as wBorrower, 
        iou.wCurDateTime,
        iou.wRefNo,
		convert(decimal(18,4), (iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0))) AS wOutstanding,
		--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
		--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
		(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
				else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
        iou.wTranType, 
		dbo.fnIOUTranTypeDesc(iou.wTranType) as wTranTypeDesc,
        iou.wRemark,
		iou.wSite as wSite, lk.wTitle as wSiteCName,
		--datediff(day, iou.wdate, getdate())+1 as wPassDays, 
		datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
		iou.wCreditDay,
		--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
		(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @pCutOffDate)) + 1-iou.wCreditDay as wOverDueDays,
		iou.wFxRate
    FROM
		--eIOUTran iou
		eSpecialIOUTran iou	
        inner join mCompany comp on iou.wCompNo = comp.wCompNo 
        inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
		inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
		inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		inner join mLookup lk on lk.wCode=iou.wSite
		left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		Left Join #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN 	mCustomer mc on iou.wCustomerRid=mc.RowID

		--Left Join #sTmpShareLevelList vs on vs.wAgentCodeIn = v.wAgentCodeIn		
    WHERE
		(@pCompNo = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
    AND
		iou.wTranType in ('SO', 'IO', 'CIO','TSO')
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
	AND ((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @pCutOffDate)+1-iou.wCreditDay) > 
		(case when @pShowOverDueOnly = 'N' then 
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @pCutOffDate)+1-iou.wCreditDay) -1) 
		 else 0 end))
	And	(iou.wTranType In ('IO','CIO') or  
			(iou.wTranType IN ('SO','TSO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
	AND
		Convert(date, iou.wCurDateTime) <= @pCutOffDate	
	And 
		(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
	AND
			iou.wType='F'
	AND
			lk.wType='IOUSite' and lk.wActive='Y'
    ORDER BY
		ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	
		--vs.wSort1, vs.wSort2, vs.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	
/*
-- use for edmx (wcf)
Declare @sMarkerOsList Table
	(
	wAgentCName nvarchar(30),
	wAgentCode nvarchar(20),
	wBorrower nvarchar(30),
	wCName nvarchar(30),
	wCreditDay int,
	wCurDateTime datetime,
	wOutstanding numeric(18, 4),
	wOverDueDays int,
	wParentAgent nvarchar(51),
	wPassDays int,
	wRefNo varchar(15),
	wRemark nvarchar(500),
	wShareCode  nvarchar(20),
	wShareName nvarchar(40),
	wTranType varchar(5),
	wTranTypeDesc nvarchar(5),
	wSite varchar(18),
	wSiteCName nvarchar(30)
);
 SELECT * from @sMarkerOsList;
 */

	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpShareLevelList') IS NOT NULL
		DROP TABLE #sTmpShareLevelList
END




GO
