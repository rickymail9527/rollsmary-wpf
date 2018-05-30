SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSpecialMarkerTran]
(
	/*
		exec spqGetSpecialMarkerTran '', 'N', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '10/10/2013', '11/10/2013', N'', N'', N'','Y'
		exec spqGetSpecialMarkerTran '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '10/01/2013', '10/16/2013', '', '', '','F'
	*/
	@pAgentCodeIn 	AS varchar(14),
	@pShowSubLevel  AS varchar(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCompNo		AS nvarchar(200),	
	@pFDate			AS DATETIME,
	@pTDate			AS DATETIME,
	@pIOUGroup		AS varchar(5),		-- 借貸類型 : 股本 (S) / IOU (I) / 公司 IOU (CI)/ 暫存 (TS) / 全部 empty
	@pRefNo 		AS varchar(15),
	@pLineGrp 		AS nvarchar(10),
	@pType			AS VARCHAR(1) --Y is 營運,F 海外, C 現金借貸
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
    
    CREATE TABLE #taResult
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wAgentCodeIn 		varchar(14) NOT NULL,
		wTranDate			DATETIME,-- NOT NULL DEFAULT GETDATE(),
		wLoanDate			DATETIME,-- NOT NULL DEFAULT GETDATE(),
		wCheckOutDate		DATETIME,-- NOT NULL DEFAULT GETDATE(),
		wORefNo 			varchar(15) NULL DEFAULT '',
		wRRefNo 			varchar(15) NULL DEFAULT '',
		wTranType 			varchar(5)	NULL DEFAULT '',
		wTranTypeDesc		NVARCHAR(30) NULL DEFAULT '',
		wSite				VARCHAR(40)	NULL DEFAULT '',
		wSiteCName			NVARCHAR(30)	NULL DEFAULT '',
		wFxRate				numeric(12,6)	NOT NULL DEFAULT 0,
		wOAmt				numeric(18, 4)	NOT NULL DEFAULT 0,
		wRAmt				numeric(18, 4)	NOT NULL DEFAULT 0,
		wTranAmt			numeric(18, 4)	NOT NULL DEFAULT 0,
		wBalAmt				numeric(18, 4)	NOT NULL DEFAULT 0,
		wSettleCurrCode		VARCHAR(3)
    )
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	

	
-- --use for edmx (wcf)
--Declare @tmpTblResult Table
--	(
--	wAgentCode nvarchar(20),
--	wAgentCodeIn varchar(14),
--	wAgentName nvarchar(40),
--	wBalAmt numeric(18, 4),
--	wCompName nvarchar(40),
--	wOAmt numeric(18, 4),
--	wORefNo varchar(15),
--	wRAmt numeric(18, 4),
--	wRowId bigint,
--	wRptType nvarchar(5),
--	wRRefNo varchar(15),
--	wTranDate datetime,
--	wFxRate numeric(18, 4),
--	wAgentCode_Display nvarchar(30),
--	wTranTypeDesc nvarchar(10),
--	wSite nvarchar(40),
--	wSiteCName nvarchar(30),
--	wCheckOutDateTime DateTime,
--	wLoanDateTime DateTime,
--	wSettleCurrCode VARCHAR(3)
--);
-- SELECT * from @tmpTblResult;

	declare @taCompList table ( wCompNo int );
	declare @exAgentList table (rAgentCodeIn varchar(14))
	----	
	declare @sBFAmt numeric(18, 4)
	declare @cuRowId bigint, @cuTranAmt numeric(18, 4), @cuBalAmt numeric(18, 4), @cuAgentCodeIn varchar(14), @pvAgentCodeIn varchar(14)
	declare @sOTranType varchar(5), @sRTranType varchar(5)
	declare @sYearMth varchar(6), @sDefaultMainCompNo int
	declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)	
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @taCompList))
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
	end
	else begin
		Insert #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
					(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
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
	
	Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wORefNo, wRRefNo , 
				wTranType,wSite,wSiteCName, wFxRate, wOAmt, wRAmt, wTranAmt, wBalAmt,wSettleCurrCode)
		select 'D', iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime,iou.wLoanDateTime,iou.wCheckOutDateTime, 
				(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
				(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
				iou.wTranType,
				iou.wSite, lk.wTitle,  
				iou.wFxRate,
				(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmount,
				0,wSettleCurrCode
		--from eIOUTran iou 
		from eSpecialIOUTran iou
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			left join mLookup lk on iou.wSite = lk.wCode  and lk.wType ='IOUSITE'
			Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			Left Join @taCompList c on c.wCompNo = iou.wCompNo
			Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
		where (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
		and		convert(date, iou.wLoanDateTime) between @pFDate and @pTDate 
		and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
		and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
		and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp)
		--and		iou.wType=@pType
		and     ((@pType = 'F' and lk.wType='IOUSITE' and lk.wActive='Y' and iou.wType='F') or (@pType in ('Y','C') and iou.wType = @pType and isNull(iou.wSite,'') = ''))
		and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
				(iou.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null);
	
	--select * from #taResult order by wTranDate 
	--select sum(wOAmt) as O ,sum(wRAmt) as R,sum(wTranAmt) as T,sum(wBalAmt) as B from #taResult 
	-----------------------------------------------------------------------------------------------------
	if @pRefNo = '' begin
		with SumIOU as (
			select iou.wAgentCodeIn,
				iou.wSettleCurrCode,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end) as wSumRAmt
			--from eIOUTran iou
			from eSpecialIOUTran iou
				left  join mLookup lk on iou.wSite = lk.wCode
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
			where 
					(@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
			and		CONVERT(date, wLoanDateTime) < @pFDate 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			--and		(@pType in ('Y','C')  and iou.wType=@pType)
			and     ((@pType = 'F' and lk.wType='IOUSITE' and lk.wActive='Y' and iou.wType='F') or (@pType in ('Y','C') and iou.wType = @pType and isNull(iou.wSite,'') = ''))
			group by iou.wAgentCodeIn,iou.wSettleCurrCode )
		----
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt,wSettleCurrCode)
			select 'B', 0, iou.wAgentCodeIn, @pFDate,@pFDate,@pFDate, iou.wSumOAmt, iou.wSumRAmt,iou.wSettleCurrCode 
			from SumIOU iou
			 	inner join mAgent a on iou.wAgentCodeIn = a.wAgentCodeIn and a.wType = 'Agent'
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp)
		---------------------------------------------------------------------------------------------------
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt,wSettleCurrCode)
			select distinct 'B', 0, m.wAgentCodeIn, @pFDate,@pFDate,@pFDate, 0, 0,wSettleCurrCode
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
		if (@pType in ('Y','C')) BEGIN
		INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt, wBalAmt,wSettleCurrCode)
			SELECT 'S', 0, wAgentCodeIn, @pTDate,@pTDate,@pTDate, sum(wOAmt), sum(wRAmt), sum(wTranAmt),wSettleCurrCode
				FROM #taResult
				GROUP BY wAgentCodeIn ,wSettleCurrCode
		END

		if (@pType in ('F')) BEGIN
		INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt, wBalAmt,wFxRate,wSettleCurrCode)
			SELECT 'S', 0, wAgentCodeIn, @pTDate,@pTDate,@pTDate, sum(wOAmt), sum(wRAmt), sum(wTranAmt),wFxRate,wSettleCurrCode
				FROM #taResult
				GROUP BY wAgentCodeIn ,wFxRate,wSettleCurrCode
		END


		----
		Delete from #taResult 
			from #taResult m
			where m.wRptType = 'B' 
			and not exists (select wRowID from #taResult d where d.wRptType = 'D' and d.wAgentCodeIn = m.wAgentCodeIn)
	end

	--select * from #taResult order by wTranDate 
	--select sum(wOAmt) as O ,sum(wRAmt) as R,sum(wTranAmt) as T,sum(wBalAmt) as B from #taResult 

	-------------------------------------------------------------------------------------------------------

	SELECT t.wRowId, t.wRptType,t.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, t.wTranDate, c.wShortName as wCompName, t.wORefNo, t.wRRefNo,
			(t.wOAmt/@sAmtUnit) as wOAmt, (t.wRAmt/@sAmtUnit) as wRAmt, (t.wBalAmt/@sAmtUnit) as wBalAmt, t.wFxRate, t.wTranTypeDesc,t.wSite,t.wSiteCName,t.wCheckOutDate as wCheckOutDateTime,t.wLoanDate as wLoanDateTime,wSettleCurrCode
	FROM #taResult t
		inner join mAgent a on t.wAgentCodeIn = a.wAgentCodeIn
		left join mCompany c on t.wCompNo = c.wCompNo 
	Order by a.wAgentCode, wRptType, wTranDate
	------


 
	IF OBJECT_ID('tempdb..#taResult') IS NOT NULL
		DROP TABLE #taResult
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END







GO
