SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	海外借貸提存表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerOsTran]
(
	-- exec spqGetMarkerOsTran N'', 'N', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '01/10/2013', '11/10/2013', N'', N'', N''
	-- exec spqGetMarkerOsTran '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '10/01/2013', '10/16/2013', '', N'', N''
	@pAgentCodeIn varchar(14),
	@pShowSubLevel  AS	nvarchar(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCompNo		AS nvarchar(200),	
	@pFDate			AS DATETIME,
	@pTDate			AS DATETIME,
	@pIOUGroup		AS nvarchar(5),		-- 借貸類型 : 股本 (S) / IOU (I) / 公司 IOU (CI)
	@pRefNo varchar(15),
	@pLineGrp nvarchar(10)
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
    
    CREATE TABLE #taResult
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			VARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wAgentCodeIn 		varchar(14) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wORefNo 			varchar(15) NULL DEFAULT '',
		wRRefNo 			varchar(15) NULL DEFAULT '',
		wTranType 			varchar(5)	NULL DEFAULT '',
		wTranTypeDesc		NVARCHAR(30) NULL DEFAULT '',
		wSite				VARCHAR(15)	NULL DEFAULT '',
		wSiteCName			NVARCHAR(30)	NULL DEFAULT '',
		wFxRate				numeric(12,6)	NOT NULL DEFAULT 0,
		wOAmt				numeric(18, 4)	NOT NULL DEFAULT 0,
		wRAmt				numeric(18, 4)	NOT NULL DEFAULT 0,
		wTranAmt			numeric(18, 4)	NOT NULL DEFAULT 0,
		wBalAmt				numeric(18, 4)	NOT NULL DEFAULT 0
    )
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	
	declare @taCompList table ( wCompNo int );
	declare @exAgentList table (rAgentCodeIn varchar(14))
	----	
	declare @sBFAmt numeric(18, 4)
	declare @cuRowId bigint, @cuTranAmt numeric(18, 4), @cuBalAmt numeric(18, 4), @cuAgentCodeIn varchar(14), @pvAgentCodeIn varchar(14)
	declare @sOTranType varchar(5), @sRTranType varchar(5)
	declare @sYearMth varchar(6), @sDefaltMainCompNo int
	---------------------------------------------------------------------------------------------------	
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
	Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wORefNo, wRRefNo , 
				wTranType, wSite, wSiteCName, wFxRate, wOAmt, wRAmt, wTranAmt, wBalAmt)
		select 'D', iou.wCompNo, iou.wAgentCodeIn, iou.wCurDateTime,
				(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
				(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
				iou.wTranType, 
				iou.wSite, lk.wTitle, 
				iou.wFxRate,
				(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmount,
				0
		--from eIOUTran iou 
		from eSpecialIOUTran iou
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			inner join mLookup lk on lk.wCode=iou.wSite
			Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			Left Join @taCompList c on c.wCompNo = iou.wCompNo
			Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
		where  (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
		and		convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
		and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
		and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
		and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp)
		and     iou.wType='F'
		and		lk.wType='IOUSite' and lk.wActive='Y'
		and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
				(iou.wTranType IN ('SO','SR','TSO','TSR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null);


	
	---------------------------------------------------------------------------------------------------
	if @pRefNo = '' begin
		with SumIOU as (
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end) as wSumRAmt
			--from eIOUTran iou
			from eSpecialIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
				inner join mLookup lk on lk.wCode=iou.wSite
			where  (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))

			and		CONVERT(date, wCurDateTime) < @pFDate 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR','TSO','TSR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			and     iou.wType='F'
			and		lk.wType='IOUSite' and lk.wActive='Y'
			group by iou.wAgentCodeIn )
		----
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt)
			select 'B', 0, iou.wAgentCodeIn, @pFDate, iou.wSumOAmt, iou.wSumRAmt 
			from SumIOU iou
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
		INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wBalAmt, wFxRate)
			SELECT 'S', 0, wAgentCodeIn, @pTDate, sum(wOAmt), sum(wRAmt), sum(wTranAmt), wFxRate
				FROM #taResult
				GROUP BY wAgentCodeIn, wFxRate
		----
		Delete from #taResult 
			from #taResult m
			where m.wRptType = 'B' 
			and not exists (select wRowID from #taResult d where d.wRptType = 'D' and d.wAgentCodeIn = m.wAgentCodeIn)
	end

	
	
	---------------------------------------------------------------------------------------------------
	SELECT t.wRowId, t.wRptType,t.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, a.wCName as wAgentName, t.wTranDate, c.wShortName as wCompName, t.wORefNo, t.wRRefNo,
			(t.wOAmt/@sAmtUnit) as wOAmt, (t.wRAmt/@sAmtUnit) as wRAmt, (t.wBalAmt/@sAmtUnit) as wBalAmt, t.wSite, t.wSiteCName, t.wFxRate, t.wTranTypeDesc
	FROM #taResult t
		inner join mAgent a on t.wAgentCodeIn = a.wAgentCodeIn
		left join mCompany c on t.wCompNo = c.wCompNo 
	Order by a.wAgentCode, wRptType, wTranDate
	--

/*
-- use for edmx (wcf)
Declare @tmpTblResult Table
	(
	wAgentCode nvarchar(20),
	wAgentCodeIn varchar(14),
	wAgentName nvarchar(40),
	wBalAmt numeric(18, 4),
	wCompName nvarchar(40),
	wOAmt numeric(18, 4),
	wORefNo varchar(15),
	wRAmt numeric(18, 4),
	wRowId bigint,
	wRptType nvarchar(5),
	wRRefNo varchar(15),
	wTranDate datetime,
	wSite nvarchar(18),
	wSiteCName nvarchar(30),
	wFxRate numeric(18, 4)
);
 SELECT * from @tmpTblResult;
 */
	IF OBJECT_ID('tempdb..#taResult') IS NOT NULL
		DROP TABLE #taResult
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END




GO
