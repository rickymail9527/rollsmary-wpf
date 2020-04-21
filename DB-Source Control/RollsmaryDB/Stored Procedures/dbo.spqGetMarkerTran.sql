SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



/*
	借貸提存表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerTran]
(
	/*	
		exec spqGetMarkerTran '', 'N', '10', '12/01/2013', '12/31/2013', '', '', ''
		exec spqGetMarkerTran '', 'N', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90',  '12/01/2013', '12/31/2013'', '', '', ''
		exec spqGetMarkerTran '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90','06/01/2013', '10/31/2013', '', '', ''
		exec spqGetMarkerTran '1000010016', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '07/01/2013', '11/30/2013', '', '', ''
		exec spqGetMarkerTran '1000010017', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '07/01/2013', '10/30/2013', '', '', ''
		
	*/
	@pAgentCodeIn 	AS varchar(14),
	@pShowSubLevel  AS	varchar(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCompNo		AS nvarchar(200),	
	@pFDate			AS DATETIME,
	@pTDate			AS DATETIME,
	@pIOUGroup		AS varchar(5),		-- 借貸類型 : 股本 (S) / IOU (I) / 公司 IOU (CI)
	@pRefNo 		AS varchar(15),
	@pLineGrp 		AS nvarchar(10)
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
    
  --  declare @taResult table 
  --  (
  --  	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		--wRptType			NVARCHAR(1) NOT NULL,
		--wCompNo				INT NOT NULL,
		--wAgentCodeIn varchar(14) NOT NULL,
		--wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		--wORefNo varchar(15) NULL DEFAULT '',
		--wRRefNo varchar(15) NULL DEFAULT '',
		--wTranType varchar(5)	NULL DEFAULT '',
		--wOAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		--wRAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		--wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		--wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0
  --  )
    
    CREATE TABLE #taResult
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wAgentCodeIn 		varchar(14) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wORefNo 			varchar(15) NULL DEFAULT '',
		wRRefNo 			varchar(15) NULL DEFAULT '',
		wTranType 			varchar(5)	NULL DEFAULT '',
		wOAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wRAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0
    )
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	
	declare @taCompList table ( wCompNo int );
	declare @exAgentList table (rAgentCodeIn varchar(14))
	----	
	declare @sBFAmt NUMERIC(18,4)
	declare @cuRowId bigint, @cuTranAmt NUMERIC(18,4), @cuBalAmt NUMERIC(18,4), @cuAgentCodeIn varchar(14), @pvAgentCodeIn varchar(14)
	declare @sOTranType varchar(5), @sRTranType varchar(5)
	declare @sYearMth varchar(6), @sDefaultMainCompNo int
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
    declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @taCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	

	SET @sDefaultMainCompNo=(Select wCompNo From mCompany Where wMain=1)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo and wComplete=0)
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end
	----
 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------
	if (@pAgentCodeIn = '') begin
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y'))
	end
	else begin
	-- SHR_MODE ---------------------------------------------------------------- 
			Insert into #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
			where
				((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
	------------------------------------------------------------------------------
	end
	---------------------------------------------------------------------------------------------------
	set @sOTranType = @pIOUGroup + 'O'
	set @sRTranType = @pIOUGroup + 'R'
	----
	INSERT INTO @exAgentList(rAgentCodeIn)	
		SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo) Group by rAgentCodeIn
	----
	Insert into @taCompList 
		Select item from dbo.fnSplit(@pCompNo,',');
	delete from @taCompList where wCompNo is null;
	----
	-- Normal Marker
	Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wORefNo, wRRefNo , 
				wTranType, wOAmt, wRAmt, wTranAmt, wBalAmt)
		select 'D', iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime, 
				(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
				(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
				iou.wTranType, 
				(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmount,
				0
		from eIOUTran iou 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			Left Join @taCompList c on c.wCompNo = iou.wCompNo
			Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
		where  (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
		and		convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
		and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
		and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
		and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp)
		and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
				(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null);

	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wORefNo, wRRefNo , 
					wTranType, wOAmt, wRAmt, wTranAmt, wBalAmt)
			select 'D', iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime, 
					(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
					(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
					iou.wTranType, 
					(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end),
					(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end),
					(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmountHKD,
					0
			from eSpecialIOUTran iou 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Left Join @taCompList c on c.wCompNo = iou.wCompNo
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			where  
				iou.wType In ('F','Y')
			And (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
			and		convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
			and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp)
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null);
	END
	---------------------------------------------------------------------------------------------------
	if @pRefNo = '' begin
		with tmpSumIOU as (
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end) as wSumRAmt
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
			where  (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
			and		CONVERT(date, wCurDateTime) < @pFDate 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			--and		((@pLineGrp = '' and iou.wAgentCodeIn not in (select rAgentCodeIn from @exAgentList))
			--		or a.wLineGrp = @pLineGrp)
			group by iou.wAgentCodeIn
		Union All
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end) as wSumRAmt
			from eSpecialIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
			where  
				iou.wType In ('F','Y')
			And (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))

			and		CONVERT(date, wCurDateTime) < @pFDate 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			And		(@sSHRInterfaceOn = 'Y')
			--and		((@pLineGrp = '' and iou.wAgentCodeIn not in (select rAgentCodeIn from @exAgentList))
			--		or a.wLineGrp = @pLineGrp)
			group by iou.wAgentCodeIn

			 )
			
		----
		
				Select 
					wAgentCodeIn,Sum(wSumOAmt) as wSumOAmt,sum(wSumRAmt) as wSumRAmt
				into #SumIOU
				From
					tmpSumIOU
				Group by wAgentCodeIn

		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt)
			select 'B', 0, iou.wAgentCodeIn, @pFDate, iou.wSumOAmt, iou.wSumRAmt 
			from #SumIOU iou
				inner join mAgent a on iou.wAgentCodeIn = a.wAgentCodeIn and a.wType = 'Agent'
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp)
		---------------------------------------------------------------------------------------------------
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt)
			select distinct 'B', 0, m.wAgentCodeIn, @pFDate, 0, 0
				from #taResult m 
				where wRptType = 'D' 
				and not exists(select wRowID from #taResult bf where bf.wRptType = 'B' and bf.wAgentCodeIn = m.wAgentCodeIn)
		----
		update #taResult set wTranAmt = wOAmt - wRAmt, wBalAmt = wOAmt - wRAmt 
			where wRptType = 'B'

		---------------------------------------------------------------------------------------------------
		Set @cuBalAmt = 0
		set @pvAgentCodeIn = ''
		DECLARE cuTran CURSOR local static read_only		
		FOR 
			SELECT wRowID, wAgentCodeIn, wTranAmt FROM #taResult where wRptType='D' order by wAgentCodeIn, wTranDate

		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @cuRowId, @cuAgentCodeIn, @cuTranAmt
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			if @cuAgentCodeIn <> @pvAgentCodeIn begin
				set @pvAgentCodeIn = @cuAgentCodeIn
				set @cuBalAmt = (select wTranAmt from #taResult where wRptType = 'B' and wAgentCodeIn = @cuAgentCodeIn)
			end
			set @cuBalAmt = @cuBalAmt + @cuTranAmt
			Update #taResult set wBalAmt = @cuBalAmt where wRowId = @cuRowId

			FETCH NEXT FROM cuTran INTO @cuRowId, @cuAgentCodeIn, @cuTranAmt
		END
		CLOSE cuTran
		DEALLOCATE cuTran
		---------------------------------------------------------------------------------------------------
		INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wBalAmt)
			SELECT 'S', 0, wAgentCodeIn, @pTDate, sum(wOAmt), sum(wRAmt), sum(wTranAmt)
				FROM #taResult
				GROUP BY wAgentCodeIn 
		----
		Delete from #taResult 
			from #taResult m
			where m.wRptType = 'B' 
			and not exists (select wRowID from #taResult d where d.wRptType = 'D' and d.wAgentCodeIn = m.wAgentCodeIn)
	end
	---------------------------------------------------------------------------------------------------
	SELECT t.wRowId, t.wRptType,t.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display as wAgentCode_Display, a.wCName as wAgentName, t.wTranDate, c.wShortName as wCompName, t.wORefNo, t.wRRefNo,
			(t.wOAmt/@sAmtUnit) as wOAmt, (t.wRAmt/@sAmtUnit) as wRAmt, (t.wBalAmt/@sAmtUnit) as wBalAmt
	FROM #taResult t
		inner join mAgent a on t.wAgentCodeIn = a.wAgentCodeIn
		left join mCompany c on t.wCompNo = c.wCompNo 
	Order by a.wAgentCode, wRptType, wTranDate
	----
	-- Select * from @taResult

	IF OBJECT_ID('tempdb..#taResult') IS NOT NULL
		DROP TABLE #taResult
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END





GO
