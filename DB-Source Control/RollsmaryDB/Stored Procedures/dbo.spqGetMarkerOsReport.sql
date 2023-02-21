SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	海外借貸現況表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerOsReport]
(
-- AgentLevel =0
	-- exec spqGetMarkerOsReport N'', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', N'', 'Y', 0, N''
	-- exec spqGetMarkerOsReport '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '10/10/2013','3', '0', '', 'Y', null, ''	
-- AgentLevel >0 
	-- exec spqGetMarkerOsReport N'', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '10/10/2013','3', '3', N'', 'Y', null, N''
	-- exec spqGetMarkerOsReport '', 'N','O','G','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '10/10/2013','3', '1', N'', 'Y', null, N''
	@pAgentCodeIn		AS			varchar(14) = null,
	@pIOUType			AS			VARCHAR(10) = NULL, -- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType varchar(10) = NULL, -- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly   AS			varchar(1),		 -- Y = 只顯示過期M / N= 全部
	@pCompNo			AS			NVARCHAR(200) = NULL,
	@pRefNo				AS			varchar(15) = NULL,
	@pDate				AS			DATETIME = NULL,
	@pShift	            AS          varchar(1) ,
	@pShowLevel			as 			varchar(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp		AS			nvarchar(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp AS 			varchar(1),			-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays		AS int,				--  (-5) 5 日後到期
	@pLineGrp nvarchar(10)
)
AS
BEGIN

	SET NOCOUNT ON	
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );
    Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt numeric(18, 4) default 0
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
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaltMainCompNo int
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)	
	
	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
	END
    ----
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null
    -------------------------------------------------------------------------------
    -- Get AgentLevel List
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaltMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate 
	----
	if @pShowLevel = 0 begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y','G'))
		end
		else begin
			Insert #sTmpLevelList
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y','G') And wLvlAgentCodeIn = @pAgentCodeIn))
		end							
	end
	else begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList 
				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
				Where wLevel = @pShowLevel And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y','G'))
		end
		else begin
			Insert #sTmpLevelList 
				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
				Where wLevel = @pShowLevel And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
						(@pShowSubLevel In ('Y','G') And wLvlAgentCodeIn = @pAgentCodeIn))
		end	
	end
	-- Get Return IOU List after the cutoffDate
    Insert into #sAfterRtnList
		--Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) From eIOUTran e
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, convert(decimal(18,4),sum(e.wAmount)) From eSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR','TSR')
			And e.wType = 'F'
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
--Select * from #sAfterRtnList order by wRefNo
--Select * from @sCompList
--Select * from @sAgentList
--select * from #sTmpLevelList
    ---------------------------------------------------------------------
    if @pShowLevel = 0 begin
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
			iou.wDate, iou.wCurDateTime, comp.wShortName AS wCName,	iou.wRefNo,	iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
			ag.wAgentCode as wAgentCode, ag.wAgentCode_Display as wAgentCode_Display, ag.wCName as wAgentCName, 
			ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp,
			convert(nvarchar(20), mc.RowID) as wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(date, wCurDateTime)) AS wDueDate,
			iou.wCurrCode, 
			convert(decimal(18,4), (iou.wAmount / 10000)) AS wAmount,        
			convert(decimal(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
			iou.wAgentCodeInRoll, m2.wAgentCode as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
			--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
			datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
			convert(decimal(18,4), iou.wPenaltyRate) as wPenaltyRate, 
			usr.wCName as wUpdateUser,
			lk.wTitle as wSiteCName,
			iou.wType, iou.wSite, iou.wFxRate
		FROM
			--eIOUTran iou
			eSpecialIOUTran iou	
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			inner join mLookup lk on lk.wCode=iou.wSite
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			LEFT JOIN mCustomer mc on iou.wCustomerRid=mc.RowID
		WHERE		
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		And
			(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO','TSO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		AND
			(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO'))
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
			ag.wLineGrp = @pLineGrp)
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
			iou.wType='F'
		AND
			lk.wType='IOUSite' and lk.wActive='Y'
		ORDER BY
			ag.wSort1,ag.wSort2,ag.wSort3, dbo.fnIOUTranGroup(iou.wTranType), m2.wAgentCode, iou.wCurDateTime
	end
    else begin
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    		iou.wDate, iou.wCurDateTime, comp.wShortName AS wCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode, 
			(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) as wAgentCode_Display, 
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) as wAgentCName, 
			ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp,
			convert(nvarchar(20), mc.RowID) as wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(date, wCurDateTime)) AS wDueDate,
			iou.wCurrCode,
			convert(decimal(18,4), (iou.wAmount / 10000)) AS wAmount,        
			convert(decimal(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
			iou.wAgentCodeInRoll, m2.wAgentCode as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
			--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
			datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
			convert(decimal(18,4), iou.wPenaltyRate) as wPenaltyRate, 
			usr.wCName as wUpdateUser,
			lk.wTitle as wSiteCName,
			iou.wType,iou.wFxRate, iou.wSite
		FROM
			--eIOUTran iou
			eSpecialIOUTran iou		
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join mLookup lk on lk.wCode=iou.wSite
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll
			Left Join mCustomer mc on mc.RowID = iou.wCustomerRid
		WHERE
    		(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		And
			(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO','TSO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		AND
			(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO'))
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
			ag.wLineGrp = @pLineGrp)
		AND	
			--((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
			--(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
			((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) > 
			(case when @pShowOverDueOnly = 'N' then 
				((datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)+1-iou.wCreditDay) -1) 
			 else 0 end))
		AND 
			(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
		AND
			iou.wType='F'		
		AND
			lk.wType='IOUSite' and lk.wActive='Y'
		ORDER BY
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort1 ELSE ag.wSort1 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort2 ELSE ag.wSort2 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort3 ELSE ag.wSort3 END),     		
    		dbo.fnIOUTranGroup(iou.wTranType), ag.wSort1,ag.wSort2,ag.wSort3, iou.wCurDateTime
   end

/*
-- use for edmx (wcf)
Declare @sMarkerOsReport Table
	(
	RowID bigint,
	wAgentCName nvarchar(30),
	wAgentCode nvarchar(20),
	wAgentCodeIn varchar(14),
	wAgentCodeInRoll varchar(18),
	wAgentRoll nvarchar(18),
	wAgentRollCName nvarchar(30),
	wAmount numeric(18, 4),
	wBorrower nvarchar(30),
	wCName nvarchar(30),
	wCreditDay int,
	wCurDateTime datetime,
	wCurrCode nvarchar(20),
	wDate datetime,
	wDnAgentCName nvarchar(30),
	wDnAgentCode nvarchar(18),
	wDueDate datetime,
	wIOUType nvarchar(5),
	wLineGrp nvarchar(10),
	wOrgDate datetime,
	wOutstanding numeric(18, 4),
	wOverdueDay int,
	wPassDays int,
	wPenaltyRate numeric(18, 4),
	wRefNo varchar(15),
	wRemark nvarchar(500),
	wTranGroup nvarchar(5),
	wTranType varchar(5),
	wUpdateUser nvarchar(18),
	wSite nvarchar(15),
	wSiteCName nvarchar(30),
	wFxRate numeric(18, 4) 
);
 SELECT * from @sMarkerOsReport;
 */
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END




GO
