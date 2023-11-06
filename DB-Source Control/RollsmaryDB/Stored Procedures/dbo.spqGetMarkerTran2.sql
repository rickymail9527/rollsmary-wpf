SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸提存表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerTran2]
(
	/*	
		exec spqGetMarkerTran2 '', 'N', '21',  '10/01/2013', '12/31/2013', '', '', 'V',''
		exec spqGetMarkerTran2 '', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90',  '01/01/2013', '12/31/2013', '', '', '',''
		exec spqGetMarkerTran2 '', 'N', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90',  '10/01/2013', '12/31/2013', '', '', 'V',''
		exec spqGetMarkerTran2 '1000010035', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90',  '01/01/2013', '12/31/2013', '', '', 'V',''
		exec spqGetMarkerTran2 '1000010035', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90',  '01/01/2013', '12/31/2013', '', '', '',''
		exec spqGetMarkerTran2 '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', '01/01/2014', '01/14/2014', '', '', '',''
		exec spqGetMarkerTran2 '1000010295', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90',  '12/01/2013', '01/13/2014', '', '', '',''
		exec spqGetMarkerTran2 '1000010016', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', '01/01/2014', '01/14/2014', '', '', '',''
		exec spqGetMarkerTran2 '1000010017', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', '05/01/2013', '10/30/2013', '', '', ''
		exec spqGetMarkerTran2 '1000010053', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', '01/01/2015', '1/1/2015', '', '', '', ''

	*/
	@pAgentCodeIn 	AS varchar(14),
	@pShowSubLevel  AS varchar(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCompNo		AS nvarchar(200),	
	@pFDate			AS DATETIME,
	@pTDate			AS DATETIME,
	@pIOUGroup		AS varchar(5),		-- 借貸類型 : 股本 (S) / IOU (I) / 公司 IOU (CI)
	@pRefNo 		AS varchar(15),
	@pLineGrp 		AS nvarchar(10),
	@pType			AS VARCHAR(5) -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
)
AS
BEGIN

		
	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000

 --   declare @taResult table 
 --   (
 --   	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
	--	wRptType			NVARCHAR(1) NOT NULL,
	--	wAgentCodeIn varchar(14) NOT NULL,
	--	wAgentCode			NVARCHAR(30) NULL,
	--	wAgentCode_Display	NVARCHAR(40) NULL,
	--	wAgentName			NVARCHAR(40) NULL,
	--	wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
	--	wCompName			NVARCHAR(40) NULL,
	--	wORefNo varchar(15) NULL DEFAULT '',
	--	wRRefNo varchar(15) NULL DEFAULT '',		
	--	wOAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	wOAmtHKD			NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	wRAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	wRAmtHKD			NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	wBalAmtHKD			NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	wCurrCode varchar(3) NULL DEFAULT ''
	--	--wSubLineOAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	--wSubLineRAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	--wSubLineTranAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
	--	--wSubLineBalAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0
 --   )
	--SELECT * FROM @taResult tr RETURN
    
    CREATE TABLE #taResult
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wAgentCodeIn 		varchar(14) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wORefNo 			varchar(15) NULL DEFAULT '',
		wRRefNo varchar(15) NULL DEFAULT '',
		wTranType varchar(5)	NULL DEFAULT '',
		wOAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wOAmtHKD			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wRAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wRAmtHKD			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmtHKD			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSortID				BIGINT DEFAULT 0,
		wCurrCode varchar(3) NULL DEFAULT ''
		--wSubLineOAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		--wSubLineRAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		--wSubLineTranAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		--wSubLineBalAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		
    )

	Create table #subLineBalAmt(
		--wRowId				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType 			VARCHAR(5)	NULL DEFAULT '',
		wAgentCodeIn 		varchar(14) NOT NULL,
		wAgentCode			NVARCHAR(50) NOT NULL,
		wAgentCode_Display  NVARCHAR(50)	NULL DEFAULT '',
		wAgentName			NVARCHAR(50)   NULL DEFAULT '',
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wCompName			NVARCHAR(5)	NULL DEFAULT '',
		wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmtHKD			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSubLineIOUAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSubLineIOUAmtHKD	NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSubLineSIOUAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSubLineSIOUAmtHKD	NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wCurrCode 			varchar(3) NULL DEFAULT ''
	)
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #tempSubLevelList(
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wSumOAmt NUMERIC(18,4),
		wSumRAmt NUMERIC(18,4),
		wSubLineIOUBF NUMERIC(18,4)
	)

	Create table #sTmpSubLineBfList(
		wLvlAgentCodeIn varchar(14),
		wSumSubLineOAmt NUMERIC(18,4),
		wSumSubLineRAmt NUMERIC(18,4)
		
	);

	declare @taCompList table ( wCompNo int );
	--declare @exAgentList table (rAgentCodeIn varchar(14))
	--modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
	declare @exAgentList table (rAgentCodeIn varchar(14),
								rCompNo int)
	----	
	declare @sBFAmt NUMERIC(18,4)
	declare @cuRowId bigint, @cuTranAmt NUMERIC(18,4), @cuBalAmt NUMERIC(18,4), @cuAgentCodeIn varchar(14), @pvAgentCodeIn varchar(14)
	declare @cuSubLineTranAmt NUMERIC(18,4),@cuSubLineBalAmt NUMERIC(18,4)
	declare @sOTranType varchar(5), @sRTranType varchar(5)
	declare @sYearMth varchar(6), @sDefaultMainCompNo int
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @taCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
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
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = vs.wAgentCodeIn
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
					((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y'))
					AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
	end
	else begin
	-- SHR_MODE ---------------------------------------------------------------- 
			Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y') vs
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = vs.wAgentCodeIn
			where
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
				AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
	------------------------------------------------------------------------------
	end
	---------------------------------------------------------------------------------------------------
	set @sOTranType = @pIOUGroup + 'O'
	set @sRTranType = @pIOUGroup + 'R'
	----
	--INSERT INTO @exAgentList(rAgentCodeIn)	
	--	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo) Group by rAgentCodeIn
    --modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
	--Remark On 2014-06-10
	INSERT INTO @exAgentList(rAgentCodeIn,rCompNo)	
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo) Group by rAgentCodeIn,rCompNo
	--End Of Remark On 2014-06-10
	----
	Insert into @taCompList 
		Select item from dbo.fnSplit(@pCompNo,',');
	delete from @taCompList where wCompNo is null;
	----
	-- Normal Marker
	Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wORefNo, wRRefNo , 
				wTranType, wOAmt, wOAmtHKD, wRAmt, wRAmtHKD, wTranAmt, wBalAmt, wBalAmtHKD, wCurrCode)
		select 'D', iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime, 
				(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
				(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
				iou.wTranType, 
				(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end),
				(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end),
				(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmount,
				0,
				0,
				wCurrCode
		from eIOUTran iou 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			Left Join @taCompList c on c.wCompNo = iou.wCompNo
			--Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			--modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
			Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo
		where  (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
			--and		(@pAgentCodeIn = '' or 
			--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
			--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
			--			SELECT wAgentCodeIn FROM mAgentLevel l 
	  --  					WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
			--				And (l.wEffectYearMth <= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')  And (l.wExpireYearMth='' or l.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')))	
			--			)
			--		))
		and		(convert(date, iou.wCurDateTime) between @pFDate and @pTDate) 
		and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
		and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
		and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		and		(iou.wTranType In ('IO','CIO','PO','IR','CIR','PR') or  
				(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
				(@pType = '' Or iou.wIOUType = @pType)

 -- select * from #taResult
	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wORefNo, wRRefNo , 
					wTranType, wOAmt, wOAmtHKD, wRAmt, wRAmtHKD, wTranAmt, wBalAmt, wBalAmtHKD, wCurrCode)
			select 'D', iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime, 
					(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
					(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
					iou.wTranType, 
					(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end),
					(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end),
					(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end),
					(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end),
					(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmount,
					0,
					0,
					wCurrCode
			from eSpecialIOUTran iou 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Left Join @taCompList c on c.wCompNo = iou.wCompNo
				--Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo 
			where  
				iou.wType In ('F','Y')
			And (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
				--and		(@pAgentCodeIn = '' or 
				--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
				--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
				--			SELECT wAgentCodeIn FROM mAgentLevel l 
		  --  					WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
				--				And (l.wEffectYearMth <= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')  And (l.wExpireYearMth='' or l.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')))	
				--			)
				--		))
			and		(convert(date, iou.wCurDateTime) between @pFDate and @pTDate) 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
			and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp)
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			And 
					(@pType = '' Or iou.wIOUType = @pType)

	END

	-- select * from #taResult
	---------------------------------------------------------------------------------------------------
	if @pRefNo = '' begin
		with tmpSumIOU as (
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end) as wSumOAmtHKD,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end) as wSumRAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end) as wSumRAmtHKD,
				wCurrCode
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo 
			where  (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
				--and		(@pAgentCodeIn = '' or 
				--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
				--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
				--			SELECT wAgentCodeIn FROM mAgentLevel l 
    --							WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
				--				And (l.wEffectYearMth <= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')  And (l.wExpireYearMth='' or l.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')))	
				--			)
				--		))
			and		(CONVERT(date, wCurDateTime) < @pFDate) 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','PO','IR','CIR','PR') or  
					(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			And 
					(@pType = '' Or iou.wIOUType = @pType)
			and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp) 
			--and		((@pLineGrp = '' and iou.wAgentCodeIn not in (select rAgentCodeIn from @exAgentList))
			--		or a.wLineGrp = @pLineGrp)
			group by iou.wAgentCodeIn, wCurrCode
		Union All
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end) as wSumOAmtHKD,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end) as wSumRAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end) as wSumRAmtHKD,
				wCurrCode
			from eSpecialIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo  
			where  
				iou.wType In ('F','Y')
			And (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
				--and		(@pAgentCodeIn = '' or 
				--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
				--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
				--			SELECT wAgentCodeIn FROM mAgentLevel l 
    --							WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
				--				And (l.wEffectYearMth <= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')  And (l.wExpireYearMth='' or l.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')))	
				--			)
				--		))
			and		(CONVERT(date, wCurDateTime) < @pFDate) 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			And		(@sSHRInterfaceOn = 'Y')
			--and		((@pLineGrp = '' and iou.wAgentCodeIn not in (select rAgentCodeIn from @exAgentList))
			--		or a.wLineGrp = @pLineGrp)
			And 
					(@pType = '' Or iou.wIOUType = @pType)
			and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp) 
			group by iou.wAgentCodeIn, wCurrCode

			 )
		
		---------------------------------------------------------------------------------------------------------------
				Select 
					wAgentCodeIn,Sum(wSumOAmt) as wSumOAmt, Sum(wSumOAmtHKD) as wSumOAmtHKD,sum(wSumRAmt) as wSumRAmt, sum(wSumRAmtHKD) as wSumRAmtHKD, wCurrCode
				into #SumIOU
				From
					tmpSumIOU
				Group by wAgentCodeIn, wCurrCode

		--select wAgentCodeIn,count(wAgentCodeIn) from #SumIOU group by wAgentCodeIn
		--select * from #sTmpLevelList
---------------------------------------------------------------------------------------------------------------------------------------------------------------------

		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wOAmtHKD, wRAmt, wRAmtHKD, wCurrCode)
			select 'B', 0, iou.wAgentCodeIn, @pFDate, iou.wSumOAmt, iou.wSumOAmtHKD, iou.wSumRAmt, iou.wSumRAmtHKD, wCurrCode
			from #SumIOU iou
				inner join mAgent a on iou.wAgentCodeIn = a.wAgentCodeIn and a.wType = 'Agent'
				--Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
				-- Remarked by Lego 2014/02/17
				Left Join (Select rAgentCodeIn from @exAgentList group by rAgentCodeIn) as at on at.rAgentCodeIn = iou.wAgentCodeIn
				where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp)
			--where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp)
        ---------------------------------------------------------------------------------------------------
		--select * from #taResult
		---------------------------------------------------------------------------------------------------
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wOAmtHKD, wRAmt, wRAmtHKD, wCurrCode)
			select distinct 'B', 0, m.wAgentCodeIn, @pFDate, 0, 0, 0, 0, wCurrCode
				from #taResult m 
				where wRptType = 'D' 
				and not exists(select wRowID from #taResult bf where bf.wRptType = 'B' and bf.wAgentCodeIn = m.wAgentCodeIn)
		----
		update #taResult set wTranAmt = wOAmt - wRAmt, wBalAmt = wOAmt - wRAmt
   		where wRptType = 'B'
		---------------------------------------------------------------------------------------------------
		--select * from #taResult
		---------------------------------------------------------------------------------------------------
		Set @cuBalAmt = 0
		--Set @cuSubLineBalAmt = 0
		set @pvAgentCodeIn = ''
		/*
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
		*/
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wORefNo, wRRefNo , 
								wTranType, wOAmt, wOAmtHKD, wRAmt, wRAmtHKD, wTranAmt, wBalAmt, wCurrCode)
					Select  'A' , 0, wAgentCodeIn, '1900/01/01', '', '', '', 0,0, 0, 0, wTranAmt, wBalAmt, wCurrCode from #taResult where wRptType ='B'

		update t set wSortID = v.rSortID
		from #taResult t 
		left join (Select wRowID, (ROW_NUMBER() over (ORDER BY wAgentCodeIn, wTranDate)) as rSortID 
							from #taResult where wRptType in ('A', 'D') ) as v
		on t.wRowID = v.wRowID
		where t.wRptType in ('A', 'D')		
	 
		update t set wBalAmt = wTranAmt+
								isnull((Select sum(wTranAmt) from #taResult 
									where wAgentCodeIn=t.wAgentCodeIn and wRptType in ('A', 'D')
										and wSortID <t.wSortID),0)
		from #taResult t where wRptType in ('A', 'D') 
		
		delete from #taResult where wRptType ='A'

		---------------------------------------------------------------------------------------------------
		INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wOAmtHKD, wRAmt, wRAmtHKD, wBalAmt, wCurrCode)
			SELECT 'S', 0, wAgentCodeIn, @pTDate, sum(wOAmt), SUM(wOAmtHKD), sum(wRAmt), sum(wRAmtHKD), sum(wTranAmt), wCurrCode
				FROM #taResult
				GROUP BY wAgentCodeIn ,wCurrCode
		----
		Delete from #taResult 
			from #taResult m
			where m.wRptType = 'B' 
			and not exists (select wRowID from #taResult d where d.wRptType = 'D' and d.wAgentCodeIn = m.wAgentCodeIn)

	---------------------------------------------------------------------------------------------------
		--select * from #taResult
	---------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------	
--To calculate the subline amount for each agent in the #taResult	
		INSERT INTO #sublineBalAmt (wRptType,wAgentCodein,wAgentCode,wAgentCode_Display,wAgentName,wTranDate,wCompName,wBalAmt,wSubLineIOUAmt, wSubLineIOUAmtHKD,wSubLineSIOUAmt, wSubLineSIOUAmtHKD, wCurrCode)
		    SELECT 'T',wAgentCodein,'','','',wTranDate,'',0 ,0,0, 0, 0, wCurrCode
			FROM   #taResult 	
			WHERE  wRptType = 'S'

		;with tmpIouSubLineAmt as (
			SELECT mgl.wLvlAgentCodeIn as wAgentCodeIn,
			SUM((case when right(e.wTranType,1) = 'O' then 1 else -1 end) * e.wAmount) as wIouBalAmt, 
			SUM((case when right(e.wTranType,1) = 'O' then 1 else -1 end) * e.wAmountHKD) as wIouBalAmtHKD, 
			t.wCurrCode as wCurrCode FROM #subLineBalAmt t
									  left join #sTmpLevelList s on  t.wAgentCodeIn = s.wAgentCodeIn
									  left join mAgentLevel mgl on s.wAgentCodeIn = mgl.wLvlAgentCodeIn 
									  left join eIOUTRan e on mgl.wAgentCodeIn = e.wAgentCodeIn
									  where  (CONVERT(date, e.wCurDateTime) <= Convert(date,t.wTranDate)) 
											  AND e.wAgentCodeIn <> t.wAgentCodeIn 
										      AND (@pCompNo = '' or e.wCompNo in (select wCompNo from @taCompList)) --add this condition  for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
											  AND (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) --add this condition for Coding #117
									  group by mgl.wLvlAgentCodeIn, t.wCurrCode
		)

		update tempSub set tempSub.wSubLineIOUAmt = t.wIouBalAmt, tempSub.wSubLineIOUAmtHKD = t.wIouBalAmtHKD
		  from #subLineBalAmt tempSub 
	inner join tmpIouSubLineAmt t on tempSub.wAgentCodeIn = t.wAgentCodeIn and tempSub.wCurrCode = t.wCurrCode
	
	----------------------------------------------------------------------------------------------------------------------
		--select * from #subLineBalAmt
-----------------------------------------------------------------------------------------------------------------------

	IF (@sSHRInterfaceOn = 'Y') 
	BEGIN
	 ;with tmpSIouSubLineAmt as(
		select  mgl.wLvlAgentCodeIn as wAgentCodeIn,
		SUM((case when right(e.wTranType,1) = 'O' then 1 else -1 end) * e.wAmount) as wSIouBalAmt, 
		SUM((case when right(e.wTranType,1) = 'O' then 1 else -1 end) * e.wAmountHKD) as wSIouBalAmtHKD, 
		t.wCurrCode
		  from #subLineBalAmt t
			left join mAgentLevel mgl on t.wAgentCodeIn = mgl.wLvlAgentCodeIn 
		    left join #sTmpLevelList s on mgl.wAgentCodeIn = s.wAgentCodeIn 
			left join eSpecialIOUTRan e on mgl.wAgentCodeIn = e.wAgentCodeIn
			where  (CONVERT(date, e.wCurDateTime) <= Convert(date,t.wTranDate)) AND e.wType In ('F','Y') 
					 AND e.wAgentCodeIn <> t.wAgentCodeIn 
					 AND (@pCompNo = '' or e.wCompNo in (select wCompNo from @taCompList)) --add this condition  for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
					 AND (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) --add this condition for Coding #117
					 AND e.wCurrCode = t.wCurrCode
		 group by  mgl.wLvlAgentCodeIn, t.wCurrCode
		)

	 -- SELECT * from tmpSIouSubLineAmt

	  update tempSub set tempSub.wSubLineSIOUAmt = t.wSIouBalAmt, tempSub.wSubLineSIOUAmtHKD = t.wSIouBalAmtHKD
		  from #subLineBalAmt tempSub 
	  inner join tmpSIouSubLineAmt t on tempSub.wAgentCodeIn = t.wAgentCodeIn and tempSub.wCurrCode = t.wCurrCode

	END

	update #subLineBalAmt  set wBalAmt = wSubLineIOUAmt + wSubLineSIOUAmt, wBalAmtHKD = wSubLineIOUAmtHKD + wSubLineSIOUAmtHKD

	----------------------------------------------------------------------------------------------------------------------
		--select * from #subLineBalAmt
-----------------------------------------------------------------------------------------------------------------------
	INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wBalAmt, wCurrCode)
		SELECT wRptType, 0, wAgentCodeIn, wTranDate, 0, 0, wBalAmt, wCurrCode
				FROM #subLineBalAmt

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	end
	---------------------------------------------------------------------------------------------------
	SELECT t.wRowId as wRowId, t.wRptType as wRptType,t.wAgentCodeIn as wAgentCodeIn, a.wAgentCode as wAgentCode, a.wAgentCode_Display as wAgentCode_Display,
		   a.wCName as wAgentName, t.wTranDate, c.wShortName as wCompName, t.wORefNo, t.wRRefNo,
			(t.wOAmt/@sAmtUnit) as wOAmt, (t.wOAmtHKD/@sAmtUnit) as wOAmtHKD, 
			(t.wRAmt/@sAmtUnit) as wRAmt, (t.wRAmtHKD/@sAmtUnit) as wRAmtHKD, 
			(t.wBalAmt/@sAmtUnit) as wBalAmt, (t.wBalAmtHKD/@sAmtUnit) as wBalAmtHKD, t.wCurrCode as wCurrCode
	FROM #taResult t
		inner join mAgent a on t.wAgentCodeIn = a.wAgentCodeIn
		left join mCompany c on t.wCompNo = c.wCompNo 
	-- where wCurrCode  = 'RMB'
	Order by t.wCurrCode, a.wAgentCode, wRptType, wTranDate 
	

--	----

--		--SELECT 0 as wRowId, '' as wRptType,'' as wAgentCodeIn, '' as wAgentCode, '' as wAgentCode_Display, '' as wAgentName, getDate() as wTranDate,
--	--	   '' as wCompName, '' as wORefNo, '' as wRRefNo,
--	--		0 as wOAmt, 0 as wRAmt, 0 as wBalAmt
--	--FROM @taResult t


--Select * from @taResult


	IF OBJECT_ID('tempdb..#taResult') IS NOT NULL
		DROP TABLE #taResult
	IF OBJECT_ID('tempdb..#subLineBalAmt') IS NOT NULL
		DROP TABLE #subLineBalAmt
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#tempSubLevelList') IS NOT NULL
		DROP TABLE #tempSubLevelList
	IF OBJECT_ID('tempdb..#sTmpSubLineBfList') IS NOT NULL
		DROP TABLE #sTmpSubLineBfList

END






GO
