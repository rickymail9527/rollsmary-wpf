CREATE PROCEDURE [spq].[GetRptMarkerTran]
(
	/*	借貸提存表
		
		exec [spq].[GetRptMarkerTran] 
			@pAgentCodeIn ='1000010180', 
			@pShowSubLevel = 'Y', 
			@pCompNo = '10,15,16,17,18,19,21,22,23,25,26,28,40,50,60,70,90', 
			@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1700000001,1800000001,1900000001,2100000001,2200000001,2300000001,2500000001,2600000001,2800000001,4000000001,5000000001,6000000001,7000000001,9000000001',
			@pFDate = '01/01/2014', 
			@pTDate = '01/14/2014', 
			@pIOUGroup = '', 
			@pRefNo = '',
			@pLineGrp = '',
			@pType = '',
			@pRollSource = '', 
			@pLang = 'en-GB'

	*/
	@pAgentCodeIn	VARCHAR(14),
	@pShowSubLevel  VARCHAR(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCompNo		VARCHAR(200),
	@pCageCodeIn	VARCHAR(2000),
	@pFDate			DATETIME,
	@pTDate			DATETIME,
	@pIOUGroup		VARCHAR(5),		-- 借貸類型 : 股本 (S) / IOU (I) / 公司 IOU (CI)
	@pRefNo			VARCHAR(15),
	@pLineGrp		NVARCHAR(10),
	@pType			VARCHAR(5), -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pRollSource	VARCHAR(10),
	@pLang			VARCHAR(5)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
	--DECLARE @taResult TABLE
    CREATE TABLE #taResult
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wCageCodeIn			VARCHAR(14),
		wAgentCodeIn		VARCHAR(14) NOT NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wORefNo				VARCHAR(15) NULL DEFAULT '',
		wRRefNo				VARCHAR(15) NULL DEFAULT '',
		wRollSource			VARCHAR(15),
		wTranType			VARCHAR(5)	NULL DEFAULT '',
		wOAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wRAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSortID				BIGINT DEFAULT 0,
		wCurrCode			VARCHAR(3) NULL DEFAULT ''
    )

	/*
	--for edmx
	DECLARE @taResult TABLE
	(
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			NVARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wAgentCodeIn		VARCHAR(14) NOT NULL,
		wAgentCode			NVARCHAR(20) NOT NULL,
		wAgentCode_Display	NVARCHAR(30) NULL,
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wORefNo				VARCHAR(15) NULL DEFAULT '',
		wRRefNo				VARCHAR(15) NULL DEFAULT '',
		wRollSource			VARCHAR(15),
		wTranType			VARCHAR(5)	NULL DEFAULT '',
		wOAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wRAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSortID				BIGINT DEFAULT 0,
		wCurrCode			VARCHAR(3) NULL DEFAULT '',
		wTranTypeDesc		VARCHAR(5),
		wAgentName			NVARCHAR(50) NULL,
		wShortName			NVARCHAR(5)	NULL, -- wCompName (Old)
		wShortName_LANG		NVARCHAR(10) NULL, -- wCompName_LANG (Old)
		wCompCName			NVARCHAR(30),
		wCompCName_TT		NVARCHAR(100),
		wCageCName			NVARCHAR(30),
		wCageCName_TT		NVARCHAR(100)
    )
	select * from  @taResult
	return
	--*/

	CREATE TABLE #subLineBalAmt(
		--wRowId				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType 			VARCHAR(5)	NULL DEFAULT '',
		wAgentCodeIn varchar(14) NOT NULL,
		wAgentCode			NVARCHAR(50) NOT NULL,
		wAgentCode_Display  NVARCHAR(50)	NULL DEFAULT '',
		wAgentName			NVARCHAR(50)   NULL DEFAULT '',
		wTranDate			DATETIME NOT NULL DEFAULT GETDATE(),
		wCompName			NVARCHAR(5)	NULL DEFAULT '',
		wBalAmt				NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSubLineIOUAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wSubLineSIOUAmt		NUMERIC(18,4)	NOT NULL DEFAULT 0,
		wCurrCode varchar(3) NULL DEFAULT ''
	)
    --DECLARE @sTmpLevelList TABLE
    CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	--DECLARE @tempSubLevelList TABLE
	CREATE TABLE #tempSubLevelList(
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wSumOAmt NUMERIC(18,4),
		wSumRAmt NUMERIC(18,4),
		wSubLineIOUBF NUMERIC(18,4)
	)
	--DECLARE @sTmpSubLineBfList TABLE
	CREATE TABLE #sTmpSubLineBfList(
		wLvlAgentCodeIn varchar(14),
		wSumSubLineOAmt NUMERIC(18,4),
		wSumSubLineRAmt NUMERIC(18,4)
		
	);

	declare @taCompList table 
	( 
		wCompNo int 
	);

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

	--declare @exAgentList table (rAgentCodeIn varchar(14))
	--modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
	declare @exAgentList table (rAgentCodeIn varchar(14),
								rCompNo int)
	----	
	declare @sBFAmt NUMERIC(18,4)
	declare @cuRowId bigint, @cuTranAmt NUMERIC(18,4), @cuBalAmt NUMERIC(18,4), @cuAgentCodeIn varchar(14), @pvAgentCodeIn varchar(14)
	declare @cuSubLineTranAmt NUMERIC(18,4),@cuSubLineBalAmt NUMERIC(18,4)
	declare @sOTranType varchar(5), @sRTranType varchar(5)
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sDefaultMainCage VARCHAR(14)
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @taCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And wComplete=0)
		SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
	END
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
	ELSE BEGIN
	-- SHR_MODE ---------------------------------------------------------------- 
			INSERT INTO #sTmpLevelList
			SELECT wAgentCodeIn, wLvlAgentCodeIn, 0 AS wLevel
			FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
			WHERE
				((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
				(@pShowSubLevel IN ('Y') AND wLvlAgentCodeIn = @pAgentCodeIn))
	------------------------------------------------------------------------------
	END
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
	-------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
	----
	-- Normal Marker
	Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wORefNo, wRRefNo,wRollSource , 
				wTranType, wOAmt, wRAmt, wTranAmt, wBalAmt, wCurrCode)
		select 'D', iou.wCompNo, iou.wCageCodeIn, iou.wAgentCodeIn, iou.wCurDateTime, 
				(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
				(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
				iou.wRollSource,
				iou.wTranType, 
				(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end),
				(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmount,
				0,
				wCurrCode
		from eIOUTran iou 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			Left Join @taCompList c on c.wCompNo = iou.wCompNo
			left JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
			--Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			--modify for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
			Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo
		where  (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
			AND (@pCageCodeIn = '' OR (@pCageCodeIn != '' AND mca.wCageCodeIn IS NOT null))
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
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			And 
					(@pType = '' Or iou.wIOUType = @pType)
		
			AND 
					(@pRollSource = '' OR iou.wRollSource = @pRollSource)

 -- select * from #taResult
	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		
		Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wORefNo, wRRefNo,wRollSource , 
					wTranType, wOAmt, wRAmt, wTranAmt, wBalAmt, wCurrCode)
			select 'D', iou.wCompNo, iou.wCageCodeIn, iou.wAgentCodeIn, iou.wCurDateTime, 
					(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
					(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
					iou.wIOUType,
					iou.wTranType, 
					(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end),
					(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end),
					(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmount,
					0,
					wCurrCode
			from eSpecialIOUTran iou 
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				Left Join @taCompList c on c.wCompNo = iou.wCompNo
				INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
				--Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo 
			where  
				iou.wType In ('F','Y')
				And (@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
				AND (@pCageCodeIn = '' OR (@pCageCodeIn != '' AND mca.wCageCodeIn IS NOT null))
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
				and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp 
						  OR ag.wViewGrp = @pLineGrp -- 20170503  R#30577 加上wLineGrp處理
						 )
				and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
						(iou.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
				And 
						(@pType = '' Or iou.wIOUType = @pType)
		
				AND 
						(@pRollSource = '' OR iou.wRollSource = @pRollSource)

	END

	-- select * from #taResult
	---------------------------------------------------------------------------------------------------
	IF @pRefNo = '' BEGIN
		with tmpSumIOU as (
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmount else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmount else 0 end) as wSumRAmt,
				wCurrCode
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo 
			where  (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
				AND (@pCageCodeIn = '' OR iou.wCageCodeIn in (SELECT wCageCodeIn FROM @sCageList))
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
				And 
						(@pType = '' Or iou.wIOUType = @pType)
				and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
			
		
				AND 
						(@pRollSource = '' OR iou.wRollSource = @pRollSource) 
				--and		((@pLineGrp = '' and iou.wAgentCodeIn not in (select rAgentCodeIn from @exAgentList))
				--		or a.wLineGrp = @pLineGrp)
				group by iou.wAgentCodeIn, wCurrCode
		Union All
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end) as wSumRAmt,
				wCurrCode
			from eSpecialIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn and at.rCompNo = iou.wCompNo  
			where  
				iou.wType In ('F','Y')
				And (@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
				AND (@pCageCodeIn = '' OR iou.wCageCodeIn in (SELECT wCageCodeIn FROM @sCageList))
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
				and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp 
							  OR ag.wViewGrp = @pLineGrp -- 20170503  R#30577 加上wLineGrp處理 
						  )
				AND 
						(@pRollSource = '' OR iou.wRollSource = @pRollSource)
				group by iou.wAgentCodeIn, wCurrCode

			 )
		
		---------------------------------------------------------------------------------------------------------------
				Select 
					wAgentCodeIn,Sum(wSumOAmt) as wSumOAmt,sum(wSumRAmt) as wSumRAmt, wCurrCode
				into #SumIOU
				From
					tmpSumIOU
				Group by wAgentCodeIn, wCurrCode

		--select wAgentCodeIn,count(wAgentCodeIn) from #SumIOU group by wAgentCodeIn
		--select * from #sTmpLevelList
---------------------------------------------------------------------------------------------------------------------------------------------------------------------

		Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wCurrCode)
			select 'B', 0, '', iou.wAgentCodeIn, @pFDate, iou.wSumOAmt, iou.wSumRAmt , wCurrCode
			from #SumIOU iou
				inner join mAgent a on iou.wAgentCodeIn = a.wAgentCodeIn and a.wType = 'Agent'
				--Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
				-- Remarked by Lego 2014/02/17
				Left Join (Select rAgentCodeIn from @exAgentList group by rAgentCodeIn) as at on at.rAgentCodeIn = iou.wAgentCodeIn
				where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp
						 OR a.wViewGrp = @pLineGrp -- 20170503  R#30577 加上wLineGrp處理 
						)
			--where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp)
        ---------------------------------------------------------------------------------------------------
		--select * from #taResult
		---------------------------------------------------------------------------------------------------
		Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wCurrCode)
			select distinct 'B', 0, '', m.wAgentCodeIn, @pFDate, 0, 0, wCurrCode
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
		Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wORefNo, wRRefNo,wRollSource , 
								wTranType, wOAmt, wRAmt, wTranAmt, wBalAmt, wCurrCode)
					Select  'A' , 0, '', wAgentCodeIn, '1900/01/01', '', '', '','', 0,0, wTranAmt, wBalAmt, wCurrCode from #taResult where wRptType ='B'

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
		INSERT INTO #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wBalAmt, wCurrCode)
			SELECT 'S', 0, '', wAgentCodeIn, @pTDate, sum(wOAmt), sum(wRAmt), sum(wTranAmt), wCurrCode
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
		INSERT INTO #sublineBalAmt (wRptType,wAgentCodein,wAgentCode,wAgentCode_Display,wAgentName,wTranDate,wCompName,wBalAmt,wSubLineIOUAmt,wSubLineSIOUAmt, wCurrCode)
		    SELECT 'T',wAgentCodein,'','','',wTranDate,'',0 ,0,0, wCurrCode
			FROM   #taResult 	
			WHERE  wRptType = 'S'

		;with tmpIouSubLineAmt as (
			SELECT mgl.wLvlAgentCodeIn as wAgentCodeIn,sum((case when right(e.wTranType,1) = 'O' then 1 else -1 end) * e.wAmount) as wIouBalAmt, t.wCurrCode as wCurrCode FROM #subLineBalAmt t
									  left join #sTmpLevelList s on  t.wAgentCodeIn = s.wAgentCodeIn
									  left join mAgentLevel mgl on s.wAgentCodeIn = mgl.wLvlAgentCodeIn 
									  left join eIOUTRan e on mgl.wAgentCodeIn = e.wAgentCodeIn
									  where  (CONVERT(date, e.wCurDateTime) <= Convert(date,t.wTranDate)) 
											  AND e.wAgentCodeIn <> t.wAgentCodeIn 
										      AND (@pCompNo = '' or e.wCompNo in (select wCompNo from @taCompList)) --add this condition  for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
											  AND (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) --add this condition for Coding #117
									  group by mgl.wLvlAgentCodeIn, t.wCurrCode
		)

		update tempSub set tempSub.wSubLineIOUAmt = t.wIouBalAmt
		  from #subLineBalAmt tempSub 
	inner join tmpIouSubLineAmt t on tempSub.wAgentCodeIn = t.wAgentCodeIn and tempSub.wCurrCode = t.wCurrCode
	
	----------------------------------------------------------------------------------------------------------------------
		--select * from #subLineBalAmt
-----------------------------------------------------------------------------------------------------------------------

	IF (@sSHRInterfaceOn = 'Y') 
	BEGIN
	 ;WITH tmpSIouSubLineAmt AS(
		SELECT  mgl.wLvlAgentCodeIn AS wAgentCodeIn,SUM((CASE WHEN RIGHT(e.wTranType,1) = 'O' THEN 1 ELSE -1 END) * e.wAmount) AS wSIouBalAmt, t.wCurrCode
		  FROM #subLineBalAmt t
			LEFT JOIN mAgentLevel mgl ON t.wAgentCodeIn = mgl.wLvlAgentCodeIn 
		    LEFT JOIN #sTmpLevelList s ON mgl.wAgentCodeIn = s.wAgentCodeIn 
			LEFT JOIN eSpecialIOUTRan e ON mgl.wAgentCodeIn = e.wAgentCodeIn
			WHERE  (CONVERT(DATE, e.wCurDateTime) <= CONVERT(DATE,t.wTranDate)) AND e.wType IN ('F','Y') 
					 AND e.wAgentCodeIn <> t.wAgentCodeIn 
					 AND (@pCompNo = '' OR e.wCompNo IN (SELECT wCompNo FROM @taCompList)) --add this condition  for the Bug #219 借貸提存報表 有揀場館和沒揀場館, 同一館的數量不同 (eg. 永1)
					 AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth ='' OR wExpireYearMth >= @sYearMth)) --add this condition for Coding #117
					 AND e.wCurrCode = t.wCurrCode
		 GROUP BY  mgl.wLvlAgentCodeIn, t.wCurrCode
		)

	 -- SELECT * from tmpSIouSubLineAmt

	  UPDATE tempSub SET tempSub.wSubLineSIOUAmt = t.wSIouBalAmt
		  FROM #subLineBalAmt tempSub 
	  INNER JOIN tmpSIouSubLineAmt t ON tempSub.wAgentCodeIn = t.wAgentCodeIn AND tempSub.wCurrCode = t.wCurrCode

	END

	update #subLineBalAmt  set wBalAmt = wSubLineIOUAmt + wSubLineSIOUAmt 

	----------------------------------------------------------------------------------------------------------------------
		--select * from #subLineBalAmt
-----------------------------------------------------------------------------------------------------------------------
	INSERT INTO #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate, wOAmt, wRAmt, wBalAmt, wCurrCode)
		SELECT wRptType, 0, '', wAgentCodeIn, wTranDate, 0, 0, wBalAmt, wCurrCode
				FROM #subLineBalAmt

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	END
	---------------------------------------------------------------------------------------------------
	SELECT 
		t.wRowId AS wRowId, 
		t.wRptType AS wRptType,
		t.wAgentCodeIn AS wAgentCodeIn, 
		a.wAgentCode AS wAgentCode, 
		a.wAgentCode_Display AS wAgentCode_Display,
		a.wCName AS wAgentName, 
		t.wTranDate, 
		t.wORefNo, 
		t.wRRefNo,t.wRollSource,
		(t.wOAmt/@sAmtUnit) AS wOAmt, 
		(t.wRAmt/@sAmtUnit) AS wRAmt, 
		(t.wBalAmt/@sAmtUnit) AS wBalAmt, 
		t.wCurrCode AS wCurrCode,
		t.wTranType AS wTranTypeDesc,
		mc.wShortName AS wShortName, 
		mlul.wTitle AS wShortName_LANG,
		c.wCName AS wCompCName,
		comp.wTitle AS wCompCName_TT,
		mc.wCName AS wCageCName,
		cage.wTitle AS wCageCName_TT
	FROM #taResult t
		INNER JOIN mAgent a ON t.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mCompany c ON t.wCompNo = c.wCompNo 
		LEFT JOIN dbo.mCage mc ON t.wCageCodeIn = mc.wCageCodeIn
		LEFT JOIN mLookUpLang mlul ON mlul.wCode = t.wCompNo AND mlul.wType = 'TT_COMP' AND mlul.wLang = @pLang
		LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = t.wCompNo AND comp.wLang = @pLang
		LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = mc.wCageCodeIn AND cage.wLang = @pLang
	-- where wCurrCode  = 'RMB'
	ORDER BY t.wCurrCode, a.wAgentCode, wRptType, wTranDate 
	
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