SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸提存表
*/
CREATE PROCEDURE [test].[spqGetMarkerTran2Test]
(
	/*	
		exec spqGetMarkerTran2 '', 'N', '10',  '10/01/2013', '10/31/2013', '', '', '',''
		exec test.spqGetMarkerTran2Test '', 'N', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90',  '02/01/2014', '02/28/2014', '', '', '',''
		exec spqGetMarkerTran2 '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', '01/01/2014', '01/14/2014', '', '', '',''
		exec spqGetMarkerTran2 '1000010295', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90',  '12/01/2013', '01/13/2014', '', '', '',''
		exec spqGetMarkerTran2 '1000010016', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', '01/01/2014', '01/14/2014', '', '', '',''
		exec spqGetMarkerTran2 '1000010017', 'Y', '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', '05/01/2013', '10/30/2013', '', '', ''

	*/
	@pAgentCodeIn   as varchar(18),
	@pShowSubLevel  AS	nvarchar(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCompNo		AS nvarchar(200),	
	@pFDate			AS DATETIME,
	@pTDate			AS DATETIME,
	@pIOUGroup		AS nvarchar(5),		-- 借貸類型 : 股本 (S) / IOU (I) / 公司 IOU (CI)
	@pRefNo			AS NVARCHAR(15),
	@pLineGrp		AS VARCHAR(5),
	@pType			AS NVARCHAR(5) -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
)
AS
BEGIN

	
	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
	
  --  declare @taResult table 
  --  (
  --  	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		--wRptType			NVARCHAR(1) NOT NULL,
		--wAgentCodeIn		varchar(18) NOT NULL,
		--wAgentCode			NVARCHAR(30) NULL,
		--wAgentCode_Display	NVARCHAR(40) NULL,
		--wAgentName			NVARCHAR(40) NULL,
		--wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		--wCompName			NVARCHAR(40) NULL,
		--wORefNo				NVARCHAR(15) NULL DEFAULT '',
		--wRRefNo				NVARCHAR(15) NULL DEFAULT '',
		--wTranType			NVARCHAR(5)	NULL DEFAULT '',
		--wOAmt				FLOAT	NOT NULL DEFAULT 0,
		--wRAmt				FLOAT	NOT NULL DEFAULT 0,
		--wTranAmt			FLOAT	NOT NULL DEFAULT 0,
		--wBalAmt				FLOAT	NOT NULL DEFAULT 0
		----wSubLineOAmt		FLOAT	NOT NULL DEFAULT 0,
		----wSubLineRAmt		FLOAT	NOT NULL DEFAULT 0,
		----wSubLineTranAmt		FLOAT	NOT NULL DEFAULT 0,
		----wSubLineBalAmt		FLOAT	NOT NULL DEFAULT 0
  --  )
    
    CREATE TABLE #taResult
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wAgentCodeIn		varchar(18) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wORefNo				NVARCHAR(15) NULL DEFAULT '',
		wRRefNo				NVARCHAR(15) NULL DEFAULT '',
		wTranType			NVARCHAR(5)	NULL DEFAULT '',
		wOAmt				FLOAT	NOT NULL DEFAULT 0,
		wRAmt				FLOAT	NOT NULL DEFAULT 0,
		wTranAmt			FLOAT	NOT NULL DEFAULT 0,
		wBalAmt				FLOAT	NOT NULL DEFAULT 0,
		--wSubLineOAmt		FLOAT	NOT NULL DEFAULT 0,
		--wSubLineRAmt		FLOAT	NOT NULL DEFAULT 0,
		--wSubLineTranAmt		FLOAT	NOT NULL DEFAULT 0,
		--wSubLineBalAmt		FLOAT	NOT NULL DEFAULT 0,
    )

	Create table #subLineBalAmt(
		--wRowId				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType 			NVARCHAR(5)	NULL DEFAULT '',
		wAgentCodeIn		varchar(18) NOT NULL,
		wAgentCode			NVARCHAR(50) NOT NULL,
		wAgentCode_Display  NVARCHAR(50)	NULL DEFAULT '',
		wAgentName			NVARCHAR(50)   NULL DEFAULT '',
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wCompName			NVARCHAR(5)	NULL DEFAULT '',
		wBalAmt				FLOAT	NOT NULL DEFAULT 0,
		wSubLineIOUAmt		FLOAT	NOT NULL DEFAULT 0,
		wSubLineSIOUAmt		FLOAT	NOT NULL DEFAULT 0
	)
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(18),
		wLvlAgentCodeIn varchar(18),
		wLevel int
	);

	Create table #tempSubLevelList(
		wAgentCodeIn varchar(18),
		wLvlAgentCodeIn varchar(18),
		wSumOAmt float,
		wSumRAmt float,
		wSubLineIOUBF float
	)

	Create table #sTmpSubLineBfList(
		wLvlAgentCodeIn varchar(18),
		wSumSubLineOAmt float,
		wSumSubLineRAmt float
		
	);

	declare @taCompList table ( wCompNo int );
	--declare @exAgentList table (rAgentCodeIn NVARCHAR(20))
	--modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
	declare @exAgentList table (rAgentCodeIn NVARCHAR(20),
								rCompNo int)
	----	
	declare @sBFAmt Float
	declare @cuRowId bigint, @cuTranAmt float, @cuBalAmt float, @cuAgentCodeIn varchar(18), @pvAgentCodeIn varchar(18)
	declare @cuSubLineTranAmt float,@cuSubLineBalAmt float
	declare @sOTranType nvarchar(5), @sRTranType nvarchar(5)
	declare @sYearMth nvarchar(6), @sDefaltMainCompNo int
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
    SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaltMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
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
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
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
	--INSERT INTO @exAgentList(rAgentCodeIn)	
	--	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo) Group by rAgentCodeIn
    --modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
	INSERT INTO @exAgentList(rAgentCodeIn,rCompNo)	
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo) Group by rAgentCodeIn,rCompNo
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
			--Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			--modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
			Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo
		where  (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
			--and		(@pAgentCodeIn = '' or 
			--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
			--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
			--			SELECT wAgentCodeIn FROM mAgentLevel l 
	  --  					WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
			--				And (l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)  And (l.wExpireYearMth='' or l.wExpireYearMth>= SUBSTRING(iou.wPeriodCodeIn,4,6)))	
			--			)
			--		))
		and		(convert(date, iou.wCurDateTime) between @pFDate and @pTDate) 
		and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
		and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
		and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp)
		and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
				(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
				(@pType = '' Or iou.wIOUType = @pType)



 -- select * from #taResult
	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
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
			from eSpecialIOUTran iou 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Left Join @taCompList c on c.wCompNo = iou.wCompNo
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			where  
				iou.wType In ('F','Y')
			And (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
				--and		(@pAgentCodeIn = '' or 
				--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
				--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
				--			SELECT wAgentCodeIn FROM mAgentLevel l 
		  --  					WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
				--				And (l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)  And (l.wExpireYearMth='' or l.wExpireYearMth>= SUBSTRING(iou.wPeriodCodeIn,4,6)))	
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
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end) as wSumRAmt
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
			where  (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
				--and		(@pAgentCodeIn = '' or 
				--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
				--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
				--			SELECT wAgentCodeIn FROM mAgentLevel l 
    --							WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
				--				And (l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)  And (l.wExpireYearMth='' or l.wExpireYearMth>= SUBSTRING(iou.wPeriodCodeIn,4,6)))	
				--			)
				--		))
			and		(CONVERT(date, wCurDateTime) < @pFDate) 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			And 
					(@pType = '' Or iou.wIOUType = @pType)
			--and		((@pLineGrp = '' and iou.wAgentCodeIn not in (select rAgentCodeIn from @exAgentList))
			--		or a.wLineGrp = @pLineGrp)
			group by iou.wAgentCodeIn
		Union All
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end) as wSumRAmt
			from eSpecialIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
			where  
				iou.wType In ('F','Y')
			And (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
				--and		(@pAgentCodeIn = '' or 
				--		(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
				--		(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN (
				--			SELECT wAgentCodeIn FROM mAgentLevel l 
    --							WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
				--				And (l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)  And (l.wExpireYearMth='' or l.wExpireYearMth>= SUBSTRING(iou.wPeriodCodeIn,4,6)))	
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
			group by iou.wAgentCodeIn

			 )
		
		---------------------------------------------------------------------------------------------------------------
				Select 
					wAgentCodeIn,Sum(wSumOAmt) as wSumOAmt,sum(wSumRAmt) as wSumRAmt
				into #SumIOU
				From
					tmpSumIOU
				Group by wAgentCodeIn

		--select wAgentCodeIn,count(wAgentCodeIn) from #SumIOU group by wAgentCodeIn
		--select * from #sTmpLevelList
---------------------------------------------------------------------------------------------------------------------------------------------------------------------
		
		Insert into #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt)
			select 'B', 0, iou.wAgentCodeIn, @pFDate, iou.wSumOAmt, iou.wSumRAmt 
			from #SumIOU iou
				inner join mAgent a on iou.wAgentCodeIn = a.wAgentCodeIn and a.wType = 'Agent'
				-- Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
				-- Remarked by Lego 2014/02/17
				Left Join (Select rAgentCodeIn from @exAgentList group by rAgentCodeIn) as at on at.rAgentCodeIn = iou.wAgentCodeIn
			where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp)
        ---------------------------------------------------------------------------------------------------
		--select * from #taResult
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
								wTranType, wOAmt, wRAmt, wTranAmt, wBalAmt)
					Select  'A' , 0, wAgentCodeIn, '1900/01/01', '', '', '', 0,0, wTranAmt, wBalAmt from #taResult where wRptType ='B'

		update t set wBalAmt = wTranAmt+
								isnull((Select sum(wTranAmt) from #taResult 
									where wAgentCodeIn=t.wAgentCodeIn 
										and wTranDate <=t.wTranDate and wRowID <>t.wRowID),0)
		from #taResult t where wRptType in ('A', 'D') 
		
		delete from #taResult where wRptType ='A' 
			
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

	

	---------------------------------------------------------------------------------------------------
		--select * from #taResult
	---------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------	
--To calculate the subline amount for each agent in the #taResult	
		INSERT INTO #sublineBalAmt (wRptType,wAgentCodein,wAgentCode,wAgentCode_Display,wAgentName,wTranDate,wCompName,wBalAmt,wSubLineIOUAmt,wSubLineSIOUAmt)
		    SELECT 'T',wAgentCodein,'','','',wTranDate,'',0 ,0,0
			FROM   #taResult 	
			WHERE  wRptType = 'S'

		;with tmpIouSubLineAmt as (
			SELECT mgl.wLvlAgentCodeIn as wAgentCodeIn,sum((case when right(e.wTranType,1) = 'O' then 1 else -1 end) * e.wAmount) as wIouBalAmt FROM #subLineBalAmt t
									  left join #sTmpLevelList s on  t.wAgentCodeIn = s.wAgentCodeIn
									  left join mAgentLevel mgl on s.wAgentCodeIn = mgl.wLvlAgentCodeIn 
									  left join eIOUTRan e on mgl.wAgentCodeIn = e.wAgentCodeIn
									  where  (CONVERT(date, e.wCurDateTime) <= Convert(date,t.wTranDate)) 
											  AND e.wAgentCodeIn <> t.wAgentCodeIn 
										      AND (@pCompNo = '' or e.wCompNo in (select wCompNo from @taCompList)) --add this condition  for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
											  AND (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) --add this condition for Coding #117
									  group by mgl.wLvlAgentCodeIn
		)

		update tempSub set tempSub.wSubLineIOUAmt = t.wIouBalAmt
		  from #subLineBalAmt tempSub 
	inner join tmpIouSubLineAmt t on tempSub.wAgentCodeIn = t.wAgentCodeIn

	----------------------------------------------------------------------------------------------------------------------
		--select * from #subLineBalAmt
-----------------------------------------------------------------------------------------------------------------------

	
	IF (@sSHRInterfaceOn = 'Y') 
	BEGIN
	 ;with tmpSIouSubLineAmt as(
		select  mgl.wLvlAgentCodeIn as wAgentCodeIn,sum((case when right(e.wTranType,1) = 'O' then 1 else -1 end) * e.wAmount) as wSIouBalAmt
		  from #subLineBalAmt t
			left join mAgentLevel mgl on t.wAgentCodeIn = mgl.wLvlAgentCodeIn 
		    left join #sTmpLevelList s on mgl.wAgentCodeIn = s.wAgentCodeIn 
			left join eSpecialIOUTRan e on mgl.wAgentCodeIn = e.wAgentCodeIn
			where  (CONVERT(date, e.wCurDateTime) <= Convert(date,t.wTranDate)) AND e.wType In ('F','Y') 
					 AND e.wAgentCodeIn <> t.wAgentCodeIn 
					 AND (@pCompNo = '' or e.wCompNo in (select wCompNo from @taCompList)) --add this condition  for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
					 AND (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) --add this condition for Coding #117
		 group by  mgl.wLvlAgentCodeIn
		)

	 -- SELECT * from tmpSIouSubLineAmt

	  update tempSub set tempSub.wSubLineSIOUAmt = t.wSIouBalAmt
		  from #subLineBalAmt tempSub 
	   inner join tmpSIouSubLineAmt t on tempSub.wAgentCodeIn = t.wAgentCodeIn

	END

	update #subLineBalAmt  set wBalAmt = wSubLineIOUAmt + wSubLineSIOUAmt 

	----------------------------------------------------------------------------------------------------------------------
		--select * from #subLineBalAmt
-----------------------------------------------------------------------------------------------------------------------

	INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wBalAmt)
		SELECT wRptType, 0, wAgentCodeIn, wTranDate, 0, 0, wBalAmt 
				FROM #subLineBalAmt

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	end
	---------------------------------------------------------------------------------------------------
	SELECT t.wRowId as wRowId, t.wRptType as wRptType,t.wAgentCodeIn as wAgentCodeIn, a.wAgentCode as wAgentCode, a.wAgentCode_Display as wAgentCode_Display,
		   a.wCName as wAgentName, t.wTranDate, c.wShortName as wCompName, t.wORefNo, t.wRRefNo,
			(t.wOAmt/@sAmtUnit) as wOAmt, (t.wRAmt/@sAmtUnit) as wRAmt, (t.wBalAmt/@sAmtUnit) as wBalAmt
	FROM #taResult t
		inner join mAgent a on t.wAgentCodeIn = a.wAgentCodeIn
		left join mCompany c on t.wCompNo = c.wCompNo 
	Order by a.wAgentCode, wRptType, wTranDate 
	
	
--	----

--		--SELECT 0 as wRowId, '' as wRptType,'' as wAgentCodeIn, '' as wAgentCode, '' as wAgentCode_Display, '' as wAgentName, getDate() as wTranDate,
--	--	   '' as wCompName, '' as wORefNo, '' as wRRefNo,
--	--		0 as wOAmt, 0 as wRAmt, 0 as wBalAmt
--	--FROM @taResult t


--Select * from @taResult
END



GO
