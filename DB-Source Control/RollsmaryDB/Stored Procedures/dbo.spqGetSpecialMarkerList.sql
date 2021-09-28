SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸現況列表 (營運/海外)
*/
CREATE PROCEDURE [dbo].[spqGetSpecialMarkerList]
(
	/*
		exec spqGetSpecialMarkerList N'', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', N'', 'N', '11/10/2013', N'', 'Y', N'','Y'
		exec spqGetMarkerOpList '1000010180', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', N'', 'N', '07/15/2013', N'', 'Y', N''
		exec spqGetSpecialMarkerList '1000010188', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', N'', 'N', '11/10/2013', N'', 'Y', N'','Y'
		exec spqGetSpecialMarkerList '1000010188', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', N'', 'N', '11/10/2013', N'', 'Y', N'','C'
		exec spqGetSpecialMarkerList N'', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', 'YS000002', 'N', '11/10/2013', N'', 'Y', N'','Y'
	*/
	@pAgentCodeIn 		AS 	varchar(14) = null,
	@pShowSubLevel      AS	varchar(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo			AS	NVARCHAR(200) = NULL,
    @pRefNo 			AS 	varchar(15) = NULL,
	@pShowOverDueOnly   AS	varchar(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate		AS  DATETIME = NULL,
	@pShowLineGrp 		AS 	nvarchar(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp AS 	varchar(10),			-- Include Other Line Group Counter (Y/N)	
	@pLineGrp 			AS 	nvarchar(10),
	@pType				AS  VARCHAR(1) --Y is 營運,F 海外, C 現金借貸
)
AS
BEGIN
	SET NOCOUNT ON

/*
-- use for edmx (wcf)
Declare @specialMarkerList Table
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
	wFxRate numeric(18, 4),
	wType	nvarchar(1),
	wAgentCode_Display nvarchar(30),
	wSite nvarchar(40),
	wSiteCName nvarchar(30),
	wCheckOutDateTime DateTime,
	wLoanDateTime DateTime,
	wBetLocation nvarchar(50),
	wOperateRefNo varchar(15),
	wForeignRefNo varchar(15),
	wSettleCurrCode varchar(3)
);
 SELECT * from @specialMarkerList;
 */

	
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
        wAfterSettleAmt numeric(18, 4) default 0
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
	--Declare @CurFxRate numeric(18, 4)
	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pCutOffDate END)
	--Set @CurFxRate = (SELECT MAX(wYearMth), wCurrCode, wFxRate from mCurrencyPeriod WHERE (SUBSTRING(wYearMth, 0, 5) <= year(getdate()))  AND (SUBSTRING(wYearMth, 5, 7) <= Month(getdate()))GROUP BY wCurrCode)
	
	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
	END
	--
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null    
	---------------------------------------------------------------------------------------------------	
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
    -- Get AgentLevel List	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo and wComplete=0)
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end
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
	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) From eSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			e.wType = @pType
			And Convert(date, e.wCheckOutDateTime) > @pCutOffDate
			And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
	---------------------------------------------------------------------------------------------------   
    SELECT
        comp.wCName,
        '' as wShareCode,
        '' as wShareName,
        ag.wAgentCode,
		ag.wAgentCode_Display,
        ag.wCName as wAgentCName,
		--convert(nvarchar(20), mc.RowID) as wBorrower, 
		isnull(mc.wCustCName,'') as wBorrower, 
		iou.wCurDateTime,
        iou.wCheckOutDateTime,
        iou.wRefNo,
		convert(decimal(18,4), (iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) ) AS wOutstanding,
		--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
		--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
		(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
				else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
        iou.wTranType, 
		dbo.fnIOUTranTypeDesc(iou.wTranType) as wTranTypeDesc,
        iou.wRemark,
		iou.wSite as wSite, lk.wTitle as wSiteCName,
		datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCurrentDate) + 1 as wPassDays, 
		iou.wCreditDay,
		(datediff(day, CONVERT(date, iou.wCheckOutDateTime), @pCutOffDate)) + 1-iou.wCreditDay as wOverDueDays,
		iou.wFxRate,
		iou.wType,
		iou.wCheckOutDateTime,
		iou.wLoanDateTime,
		iou.wBetLocation,
		iou.wOperateRefNo,
		iou.wForeignRefNo,
		iou.wSettleCurrCode
    FROM
		eSpecialIOUTran iou	
        inner join mCompany comp on iou.wCompNo = comp.wCompNo 
        inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
		inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
		inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		left join mLookup lk on lk.wCode=iou.wSite  and lk.wType ='IOUSITE'
		left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		Left Join #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN 	mCustomer mc on iou.wCustomerRid=mc.RowID
    WHERE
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
	AND ((datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pCutOffDate)), @pCutOffDate)+1-iou.wCreditDay) > 
		(case when @pShowOverDueOnly = 'N' then 
			((datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pCutOffDate)), @pCutOffDate)+1-iou.wCreditDay) -1) 
		 else 0 end))
	And	(iou.wTranType In ('IO','CIO') or  
			(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
	AND
		Convert(date, iou.wLoanDateTime) <= @pCutOffDate	
	And 
		(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
	--AND
	--	iou.wType=@pType
	AND
	   ((@pType = 'F' and lk.wType='IOUSite' and lk.wActive='Y' and iou.wType='F') or iou.wType=@pType)
    ORDER BY
		ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	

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
