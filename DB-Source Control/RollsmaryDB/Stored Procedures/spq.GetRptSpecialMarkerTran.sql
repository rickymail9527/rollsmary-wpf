SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸提存表(營運/海外)
*/
CREATE PROCEDURE [spq].[GetRptSpecialMarkerTran]
(
	/*
		版面: 借貸提存表(營運/海外)
		2020-05-12 OP#38394,HIDE前外團櫃數報表記錄
		2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
		2020-06-01_15:35:23  OP#38394, OP#38832  原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
		declare @sCompNoXML xml
		set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
		declare @sCageXML xml
		set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		EXEC [spq].[GetRptSpecialMarkerTran] 
			@pAgentCodeIn = '', -- varchar(14)
			@pShowSubLevel = 'N', -- varchar(1)
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,			
			@pFDate = '01/10/2015', -- datetime
			@pTDate = '11/10/2013', -- datetime
			@pIOUGroup = '', -- varchar(5)
			@pRefNo = '', -- varchar(15)
			@pLineGrp = N'', -- nvarchar(10)
			@pType = 'Y', -- varchar(1)
			@pLang = 'en-GB',
			@pIncludeNonSettle = 'Y',
			@pIncludeInactiveAccount = 'N'

	*/
		
	@pAgentCodeIn		VARCHAR(14),
	@pShowSubLevel		VARCHAR(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCompNoXML				XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
	@pFDate				DATETIME,
	@pTDate				DATETIME,
	@pIOUGroup			VARCHAR(5),		-- 借貸類型 : 股本 (S) / IOU (I) / 公司 IOU (CI)/ 暫存 (TS) / 全部 empty
	@pRefNo				VARCHAR(15),
	@pLineGrp			NVARCHAR(10),
	@pType				VARCHAR(1), --Y is 營運,F 海外, C 現金借貸
	@pLang				VARCHAR(10),
	@pIncludeNonSettle  AS VARCHAR(1),  --Y 包括未結算
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSpecialIOUTran  VARCHAR(1);

		SET @sTable = 'eSpecialIOUTran ';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSpecialIOUTran  OUTPUT;	--varchar(1)

	DECLARE	@sDocHandle INT;

	DECLARE @sAmtUnit int = 10000

	-- dbml
	
	/*DECLARE @sResult TABLE 
	(
    	wRowId bigint,
		wRptType nvarchar(5),
		wAgentCodeIn varchar(14),
    	wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentName nvarchar(40),
		wTranDate datetime,
		wShotName NVARCHAR(10),
		wCName_LANG nvarchar(100),
		wCompName nvarchar(40),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wORefNo varchar(15),
		wRRefNo varchar(15),
		wOAmt numeric(18, 4),
		wRAmt numeric(18, 4),
		wBalAmt numeric(18, 4),
		wFxRate numeric(18, 4),
		wTranTypeDesc nvarchar(10),
		wSite nvarchar(40),
		wSiteCName nvarchar(30),
		wCheckOutDateTime DateTime,
		wLoanDateTime DateTime
   )
	SELECT * FROM @sResult sr RETURN
	--*/
    
    CREATE TABLE #taResult
    (
    	wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		wRptType			VARCHAR(1) NOT NULL,
		wCompNo				INT NOT NULL,
		wCageCodeIn			VARCHAR(14),
		wAgentCodeIn		VARCHAR(14) NOT NULL,
		wTranDate			DATETIME,
		wLoanDate			DATETIME,
		wCheckOutDate		DATETIME,
		wORefNo				VARCHAR(15) NULL DEFAULT '',
		wRRefNo				VARCHAR(15) NULL DEFAULT '',
		wTranType			VARCHAR(5)	NULL DEFAULT '',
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

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC
	
	declare @taCompList table 
	( 
		wCompNo int 
	);

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

	declare @exAgentList table 
	(
		rAgentCodeIn varchar(14)
	)
	----	
	declare @sBFAmt numeric(18, 4)
	declare @cuRowId bigint, @cuTranAmt numeric(18, 4), @cuBalAmt numeric(18, 4), @cuAgentCodeIn varchar(14), @pvAgentCodeIn varchar(14)
	declare @sOTranType varchar(5), @sRTranType varchar(5)
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sDefaultMainCage VARCHAR(14)
	declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)	
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @taCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 	
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage and wComplete=0)
		SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
	END
	----
	if (@pAgentCodeIn = '') begin
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y'))
	end
	ELSE BEGIN
		INSERT #sTmpLevelList
			SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 FROM mAgentLevel vs
			WHERE (wEffectYearMth <= @sYearMth AND (wExpireYearMth ='' OR wExpireYearMth >= @sYearMth)) AND
					((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
					(@pShowSubLevel IN ('Y') AND wLvlAgentCodeIn = @pAgentCodeIn))
	END
	---------------------------------------------------------------------------------------------------
	set @sOTranType = @pIOUGroup + 'O'
	set @sRTranType = @pIOUGroup + 'R'
	----
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		@taCompList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT
	    );

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
	    
	INSERT INTO
		@sCageList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCageCodeIn VARCHAR(14)
	    );

	delete from @taCompList where wCompNo = '';
	delete from @sCageList where wCageCodeIn = '';
	--Vaildate if company & cage filter is empty, Add all available company & cage into temp table 
	IF NOT EXISTS (SELECT 1 from @taCompList)
	BEGIN
		INSERT INTO
			@taCompList
		SELECT distinct
			c.wCompNo
		FROM
			dbo.mCompany c
		WHERE
			c.wStatus = 'A'
	END

	--Handle No Cage Input from API Problem
	IF NOT EXISTS (SELECT 1 from @sCageList) 
	BEGIN
		IF EXISTS (SELECT 1 from @taCompList)
			BEGIN
				INSERT INTO @sCageList
				SELECT distinct ca.wCageCodeIn
				from dbo.mCage ca
				INNER JOIN @taCompList sc ON sc.wCompNo = ca.wCompNo
			END
		ELSE BEGIN
			INSERT INTO
					@sCageList
			SELECT distinct
					ca.wCageCodeIn
			FROM
					dbo.mCage ca
			WHERE
				ca.wStatus = 'A'
		END
	END 
	----
	INSERT INTO @exAgentList(rAgentCodeIn)	
		SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @taCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,''))) Group by rAgentCodeIn
	----
	--Insert into @taCompList 
	--	Select item from dbo.fnSplit(@pCompNo,',');
	--delete from @taCompList where wCompNo is null;
	----
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wLoanDateTime, wCheckOutDateTime, wTranType, wRefNo,
		wSite, wFxRate, wAmountHKD, wType, wPeriodCodeIn
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wLoanDateTime, wCheckOutDateTime, wTranType, wRefNo,
		wSite, wFxRate, wAmountHKD, wType, wPeriodCodeIn
		FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran  = 'Y'
	)
	Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wORefNo, wRRefNo , 
				wTranType,wSite,wSiteCName, wFxRate, wOAmt, wRAmt, wTranAmt, wBalAmt)
		select 'D', iou.wCompNo, iou.wCageCodeIn, iou.wAgentCodeIn, iou.wCurDateTime,iou.wLoanDateTime,iou.wCheckOutDateTime, 
				(case when right(iou.wTranType,1) = 'O' then iou.wRefNo else '' end),
				(case when right(iou.wTranType,1) = 'R' then iou.wRefNo else '' end),
				iou.wTranType,
				iou.wSite, lk.wTitle,  
				iou.wFxRate,
				(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end),
				(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end),
				(case when right(iou.wTranType,1) = 'O' then 1 else -1 end) * iou.wAmountHKD,
				0
		--from eIOUTran iou 
		from cteAllSpecialIOUTran iou
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			left join mLookup lk on iou.wSite = lk.wCode  and lk.wType IN ('IOUSITE','F_GAMESITE')
			Left join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType = 'Agent'
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			--Left Join @taCompList c on c.wCompNo = iou.wCompNo
			INNER JOIN @taCompList c on c.wCompNo = iou.wCompNo
			Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			--LEFT JOIN @sCageList scl ON scl.wCageCodeIn = iou.wCageCodeIn
			INNER JOIN @sCageList scl ON scl.wCageCodeIn = iou.wCageCodeIn
			LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
			OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
		where 
		--(@pCompNo = '' or (@pCompNo != '' And c.wCompNo is not null))
		--AND		(@pCageCodeIn = '' OR (@pCageCodeIn != '' AND scl.wCageCodeIn IS NOT NULL))
				convert(date, iou.wLoanDateTime) between @pFDate and @pTDate 
		and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
		and		(@pRefNo = '' or iou.wRefNo = @pRefNo)
		and		((@pLineGrp = '' and at.rAgentCodeIn is null) or ag.wLineGrp = @pLineGrp 
					OR ag.wViewGrp = @pLineGrp   --20170505  R#30577 加上wLineGrp處理
				)
		AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		--and		iou.wType=@pType
		and     ((@pType = 'F' and lk.wType IN ('IOUSITE','F_GAMESITE') and lk.wActive='Y' and iou.wType='F') or (@pType in ('Y','C') and iou.wType = @pType and isNull(iou.wSite,'') = ''))
		and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
				(iou.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
	    AND     (iou.wCheckOutDateTime IS NOT NULL OR @pIncludeNonSettle = 'Y')
	--select * from #taResult order by wTranDate 
	--select sum(wOAmt) as O ,sum(wRAmt) as R,sum(wTranAmt) as T,sum(wBalAmt) as B from #taResult 
	-----------------------------------------------------------------------------------------------------
	IF @pRefNo = '' BEGIN
		with cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wLoanDateTime, wCheckOutDateTime, wTranType, wRefNo,
				wSite, wFxRate, wAmountHKD, wType, wPeriodCodeIn
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurDateTime, wLoanDateTime, wCheckOutDateTime, wTranType, wRefNo,
				wSite, wFxRate, wAmountHKD, wType, wPeriodCodeIn
				FROM arch.vwSpecialIOUTran AS vsit
			)
			,SumIOU as (
			select iou.wAgentCodeIn,
				sum(case when right(iou.wTranType,1) = 'O' then iou.wAmountHKD else 0 end) as wSumOAmt,
				sum(case when right(iou.wTranType,1) = 'R' then iou.wAmountHKD else 0 end) as wSumRAmt
			--from eIOUTran iou
			from cteAllSpecialIOUTran iou
				left  join mLookup lk on iou.wSite = lk.wCode
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn and ag.wType = 'Agent' 
				inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn and ag2.wType = 'Agent'
				inner join @taCompList c on c.wCompNo = IOU.wCompNo
				inner join @sCageList ca on ca.wCageCodeIn = iou.wCageCodeIn
				LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
				OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
			where 
			--		(@pCompNo = '' or iou.wCompNo in (select wCompNo from @taCompList))
			--AND		(@pCageCodeIn = '' OR (@pCageCodeIn != '' AND iou.wCageCodeIn IS NOT NULL))
					CONVERT(date, wLoanDateTime) < @pFDate 
			and		((iou.wTranType in (@sOTranType, @sRTranType)) or @pIOUGroup = '')
			and		(iou.wTranType In ('IO','CIO','IR','CIR') or  
					(iou.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			--and		(@pType in ('Y','C')  and iou.wType=@pType)
			and     ((@pType = 'F' and lk.wType IN ('IOUSITE','F_GAMESITE') and lk.wActive='Y' and iou.wType='F') or (@pType in ('Y','C') and iou.wType = @pType and isNull(iou.wSite,'') = ''))
			AND    (iou.wCheckOutDateTime IS NOT NULL OR @pIncludeNonSettle = 'Y')
			AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
			group by iou.wAgentCodeIn )
		----
		Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt)
			select 'B', 0, '', iou.wAgentCodeIn, @pFDate,@pFDate,@pFDate, iou.wSumOAmt, iou.wSumRAmt 
			from SumIOU iou
			 	inner join mAgent a on iou.wAgentCodeIn = a.wAgentCodeIn and a.wType = 'Agent'
				Left Join @exAgentList at on at.rAgentCodeIn = iou.wAgentCodeIn
			where  ((@pLineGrp = '' and at.rAgentCodeIn is null) or a.wLineGrp = @pLineGrp
						OR a.wViewGrp = @pLineGrp --20170505  R#30577 加上wLineGrp處理
					)
		---------------------------------------------------------------------------------------------------
		Insert into #taResult (wRptType, wCompNo, wCageCodeIn, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt)
			select distinct 'B', 0, '', m.wAgentCodeIn, @pFDate,@pFDate,@pFDate, 0, 0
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
				SET @cuBalAmt = (SELECT wTranAmt FROM #taResult WHERE wRptType = 'B' AND wAgentCodeIn = @cuAgentCodeIn)
			END
			set @cuBalAmt = @cuBalAmt + @cuTranAmt
			Update #taResult set wBalAmt = @cuBalAmt where wRowId = @cuRowId

			FETCH NEXT FROM cuTran INTO @cuRowId, @cuAgentCodeIn, @cuTranAmt
		END
		CLOSE cuTran
		DEALLOCATE cuTran
		---------------------------------------------------------------------------------------------------
		if (@pType in ('Y','C')) BEGIN
		INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt, wBalAmt)
			SELECT 'S', 0, wAgentCodeIn, @pTDate,@pTDate,@pTDate, sum(wOAmt), sum(wRAmt), sum(wTranAmt)
				FROM #taResult
				GROUP BY wAgentCodeIn 
		END

		if (@pType in ('F')) BEGIN
		INSERT INTO #taResult (wRptType, wCompNo, wAgentCodeIn, wTranDate,wLoanDate,wCheckOutDate, wOAmt, wRAmt, wBalAmt,wFxRate)
			SELECT 'S', 0, wAgentCodeIn, @pTDate,@pTDate,@pTDate, sum(wOAmt), sum(wRAmt), sum(wTranAmt),wFxRate
				FROM #taResult
				GROUP BY wAgentCodeIn ,wFxRate
		END


		----
		Delete from #taResult 
			from #taResult m
			where m.wRptType = 'B' 
			and not exists (select wRowID from #taResult d where d.wRptType = 'D' and d.wAgentCodeIn = m.wAgentCodeIn)
	END

	--select * from #taResult order by wTranDate 
	--select sum(wOAmt) as O ,sum(wRAmt) as R,sum(wTranAmt) as T,sum(wBalAmt) as B from #taResult 

	-------------------------------------------------------------------------------------------------------

	SELECT 
		t.wRowId, 
		t.wRptType,
		t.wAgentCodeIn, 
		a.wAgentCode,
		a.wAgentCode_Display, 
		a.wCName AS wAgentName, 
		t.wTranDate, 
		mc.wShortName AS wShotName, 
		short.wTitle AS wCName_LANG,
		c.wCName AS wCompCName,
		comp.wTitle AS wCompCName_TT,
		mc.wCName AS wCageCName,
		cage.wTitle AS wCageCName_TT,
		t.wORefNo, 
		t.wRRefNo,
		(t.wOAmt/@sAmtUnit) AS wOAmt, 
		(t.wRAmt/@sAmtUnit) AS wRAmt, 
		(t.wBalAmt/@sAmtUnit) AS wBalAmt, 
		t.wFxRate, 
		t.wTranTypeDesc,
		t.wSite,
		t.wSiteCName,
		t.wCheckOutDate AS wCheckOutDateTime,
		t.wLoanDate AS wLoanDateTime
	FROM #taResult t
		INNER JOIN mAgent a ON t.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mCompany c ON t.wCompNo = c.wCompNo 
		LEFT JOIN dbo.mCage mc ON mc.wCageCodeIn = t.wCageCodeIn
		LEFT JOIN mLookUpLang short ON short.wType = 'TT_COMP' AND short.wCode = t.wCompNo AND short.wLang = @pLang 
		LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = t.wCompNo AND comp.wLang = @pLang
		LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = t.wCageCodeIn AND cage.wLang = @pLang
	WHERE 
		 (a.wStatus='A' OR @pIncludeInactiveAccount='Y')
	ORDER BY a.wAgentCode, wRptType, wTranDate
	------

 
	IF OBJECT_ID('tempdb..#taResult') IS NOT NULL
		DROP TABLE #taResult
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') is not null
	    DROP TABLE #sCompanyLineGrp;

	EXEC sp_xml_removedocument @sDocHandle
END






GO
