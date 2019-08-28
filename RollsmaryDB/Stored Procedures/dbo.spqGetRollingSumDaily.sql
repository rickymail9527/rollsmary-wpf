SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------------------------------
/* 
	轉碼日報表

	Note :
	if ShowSubLevel is 'Y' must input the agentcode
	
	if AgentLevel = 0 ,
	-	allow to select AgentCode
	-   AgentCode not allow empty
	-	ShowSubLevel allow N & Y

	if AgentLevel is 1 or 2
	-	allow to select AgentCode
	-	showSubLevel must be 'G'

	if AgentLevel is 3 or 4
	-	allow to select AgentCode
	-	showSubLevel can be 'N' or 'G'
*/

CREATE PROCEDURE [dbo].[spqGetRollingSumDaily]
(	
-- AgentLevel =0
	-- exec spqGetRollingSumDaily 0, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'Y'
	-- exec spqGetRollingSumDaily 0, '1000010180', '', 'Y', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'N', 'V', 'N'	
-- exec spqGetRollingSumDaily 0, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '12/31/2014', 'N', '', 'Y'	


-- AgentLevel >0 
	-- exec spqGetRollingSumDaily 3, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'N'
	-- exec spqGetRollingSumDaily 3, '1000033701', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '01/30/2013', 'Y', '', 'N'
	-- exec spqGetRollingSumDaily 1, '', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'N'

	-- exec spqGetRollingSumDaily 2, '', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '06/09/2015', 'Y', '', 'Y', '', 'HKD', '', 'A', '', '', '', ''

	@pAgentLevel		as	int,		-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pAgentCodeIn		AS	varchar(14),       -- (available if @pAgentLevel = 0 else set empty)
	@pShowLineGrp		AS  nvarchar(10),		-- 只顯示 one line Group (A-Z)
	@pShowSubLevel      AS	varchar(1),		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    @pCompNo			AS	varchar(200) ,    
    @pDate				AS	DATE = NULL,
	@pIncludeOthLineGrp AS	varchar(1),			-- Include Other Line Group Counter (Y/N)
	@pLineGrp			AS	nvarchar(10),
	@pGroupByCardCode	AS	varchar(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS	varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur			AS	VARCHAR(3) = '',
	@pLocationGrp		AS	VARCHAR(15) = 'mac01',
	@pChipType			AS	VARCHAR(1) = '',
	@pChipCode	  AS	VARCHAR(10) = '',
	@pCurrCode	  AS	VARCHAR(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON

	-- Handle Parameter sniffing
	declare 
	@sAgentLevel as	int,
	@sAgentCodeIn AS varchar(14),
	@sShowLineGrp as nvarchar(10),
	@sShowSubLevel as varchar(1),
	@sCompNo as varchar(200), 
	@sDate as DATE,
	@sIncludeOthLineGrp as varchar(1),
	@sLineGrp as nvarchar(10),
	@sGroupByCardCode AS varchar(1),
	@sShowTour AS varchar(1),
	@sRtnCur AS VARCHAR(3),	
	@sChipType AS VARCHAR(1),
	@sChipCode AS VARCHAR(10),
	@sCurrCode AS VARCHAR(3),
	@sPlayType AS VARCHAR(10),
	@sCustType AS VARCHAR(1);

	
	SET @pCustType = Replace(@pCustType,',','')

	set @sAgentLevel = @pAgentLevel;
	set @sAgentCodeIn = @pAgentCodeIn;
	set @sShowLineGrp = @pShowLineGrp;
	set @sShowSubLevel = @pShowSubLevel
	set @sCompNo = @pCompNo;
	set @sDate = @pDate;
	set @sIncludeOthLineGrp = @pIncludeOthLineGrp;
	set @sLineGrp = @pLineGrp;
	set @sGroupByCardCode = @pGroupByCardCode;
	set @sShowTour = @pShowTour;
	set @sRtnCur = @pRtnCur;
	set @sChipType = @pChipType;
	set @sChipCode = @pChipCode;
	set @sCurrCode = @pCurrCode;
	set @sPlayType = @pPlayType;
	set @sCustType = @pCustType;

	DECLARE 
    	@sYearMth VARCHAR(6);

	--for edmx
	/*
	DECLARE @sRollList TABLE
    (		
		RecType varchar(2),		
		wCompNo int,
		wCompName nvarchar(30),
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		--wViewGrp nvarchar(10),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),		
		wDayCashRollS NUMERIC(22,4) default 0, 
		wDayCashRollC NUMERIC(22,4) default 0, 
		wDayIOURoll NUMERIC(22,4) default 0, 
		wDayCIOURoll NUMERIC(22,4) default 0, 
		wDayTotRollAmt NUMERIC(22,4) default 0,
		wMthCashRollS NUMERIC(22,4) default 0, 
		wMthCashRollC NUMERIC(22,4) default 0, 
		wMthIOURoll NUMERIC(22,4) default 0, 
		wMthCIOURoll NUMERIC(22,4) default 0, 
		wMthTotRollAmt NUMERIC(22,4) default 0,
		wCardCode nvarchar(20),	
		wCurrCode varchar(3)
    );

	Select * from @sRollList return
	*/
	-------------------------------------
	create table #sCompList
	(
		wCompNo Int
	);

	create table #sCageList
	(
		wCageCodeIn VARCHAR(14)
	);

	Create table #sRollList (
		wRowID int IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10),
		wDayCashRollS NUMERIC(22,4) default 0,		-- Daily Rolling Amount
		wDayCashRollC NUMERIC(22,4) default 0,
		wDayIOURoll NUMERIC(22,4) default 0,
		wDayCIOURoll NUMERIC(22,4) default 0,
        wDayTotRollAmt NUMERIC(22,4) default 0,
		wMthCashRollS NUMERIC(22,4) default 0,		-- Month Rolling Amount
		wMthCashRollC NUMERIC(22,4) default 0,
		wMthIOURoll NUMERIC(22,4) default 0,
		wMthCIOURoll NUMERIC(22,4) default 0,
		wMthTotRollAmt NUMERIC(22,4) default 0,
        wRecType varchar(2),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wCurrCode varchar(3) NULL DEFAULT ''
	)
	
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
	CREATE CLUSTERED INDEX idx_tmp_taTmpLevelList ON #sTmpLevelList(wAgentCodeIn)

	Create table #sTmpLevelListOwn (		
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wShareLevel int,
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10)
	)
	CREATE CLUSTERED INDEX idx_tmp_taTmpLevelListOwn ON #sTmpLevelListOwn(wAgentCodeIn)
 
   	Create table #sExcludeAgentLst
	(
		wCompNo			INT,
		wAgentCodeIn	VARCHAR(14),
		unique (wCompNo, wAgentCodeIn)
	) 

	Create table #sSettlePeriod
	(
		wCompNo			INT,
		wCageCodeIn	   VARCHAR(14),
		wStartDate		DATE,
		wEndDate		DATE,
		wYearMth		VARCHAR(6),
        wPeriodCodeIn	VARCHAR(14)
	)
     CREATE CLUSTERED INDEX idx_tmp_taSettlePeriod ON #sSettlePeriod(wCompNo)

    CREATE TABLE #sRollTranNo (
    	wTranNo			VARCHAR(14) 
    )
	 CREATE CLUSTERED INDEX idx_tmp_taRollTranNo ON #sRollTranNo(wTranNo)


	-------------------------------------------------------------------------------
	Insert into #sCompList (wCompNo) Select item from dbo.fnSplit(@sCompNo, ',') WHERE item != '';

	INSERT INTO #sCageList (wCageCodeIn) SELECT DISTINCT mc.wCageCodeIn FROM dbo.mCage AS mc INNER JOIN #sCompList AS scl ON scl.wCompNo = mc.wCompNo;

	--SELECT * FROM #sCageList AS scl;
	-------------------------------------------------------------------------------
	IF (@sIncludeOthLineGrp = 'N' AND @pLineGrp = '') begin
		Insert into #sExcludeAgentLst (wCompNo, wAgentCodeIn)
			select rCompNo, rAgentCodeIn FROM dbo.fnCounterExcludeLineGrpByStr(@sCompNo)
	END

	INSERT INTO 
    	#sSettlePeriod (wCompNo, wCageCodeIn, wStartDate, wEndDate, wYearMth, wPeriodCodeIn)
	SELECT 
    	ms.wCompNo, ms.wCageCodeIn, wStartDate, wEndDate, wYear + wMonth, wPeriodCodeIn
    FROM 
    	mSettlePeriod ms
    INNER JOIN
    	#sCompList sc ON sc.wCompNo = ms.wCompNo
	INNER JOIN #sCageList ON #sCageList.wCageCodeIn = ms.wCageCodeIn
	WHERE
		@sDate BETWEEN wStartDate and wEndDate

	SELECT TOP 1 @sYearMth = wYearMth FROM #sSettlePeriod
	
	-- SHR_MODE ----------------------------------------------------------------
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    DECLARE @sSHRMode VARCHAR(1) = 'N'
   	SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'    	
	--
	IF dbo.fnSHRInterfaceOn(@sAgentCodeIn)  = 'Y' OR (@sAgentLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

    ----------------------------------------------------------------------------    
	if @sAgentLevel = 0 begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as mAgentLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@sAgentCodeIn,@sAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where
				((@sShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@sShowSubLevel In ('Y','G')))

		Insert #sTmpLevelListOwn
			Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp, m.wViewGrp
				From mAgentLevel vs
					Left Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn
	end
	else begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@sAgentCodeIn,@sAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where wLevel = @sAgentLevel And
				((@sShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@sShowSubLevel In ('Y','G')))
	end

    --------------------------------------------------------------------------------------
 	-- Target RollTranNo
    --------------------------------------------------------------------------------------
    INSERT INTO
    	#sRollTranNo (wTranNo)
    SELECT 
    	wTranNo
    FROM
    	eRollTran rt
	INNER JOIN
		#sTmpLevelList filAgent ON rt.wAgentCodeIn = filAgent.wAgentCodeIn  
	INNER JOIN
		mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		#sCompList c ON rt.wCompNo = c.wCompNo
     INNER JOIN
		#sCageList AS scl ON scl.wCageCodeIn = rt.wCageCodeIn
	LEFT JOIN
		#sExcludeAgentLst fil ON rt.wCompNo = fil.wCompNo AND rt.wAgentCodeIn = fil.wAgentCodeIn  
    WHERE
		(@sShowTour ='' or 
		(@sShowTour ='N' and rt.wRefNoForeign = '') or
		(@sShowTour ='T' and rt.wRefNoForeign != ''))
	AND 
    	(@sChipType = '' OR 
		(@sChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
		(@sChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
    AND (@sPlayType = '' or @sPlayType = rt.wPlayType)
    AND (@sChipCode = '' or @sChipCode = rt.wChipCode)
    AND (@sCurrCode = '' or @sCurrCode = rt.wCurrCode)
    AND (@sCustType = '' or @sCustType = rt.wCustType)
	AND (
			(@pLineGrp = '' AND fil.wCompNo IS NULL)
		OR
			(@pLineGrp != '' AND (a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp))
		)      
	GROUP BY
		wTranNo  
	ORDER BY
		wTranNo 
    --------------------------------------------------------------------------------------
    
	if @sAgentLevel = 0 begin
		--;WITH cteRollTranDtlRatio AS (
		--	SELECT 
		--		wReferRID, S = SUM(ISNULL([s], 0)), C = SUM(ISNULL([C], 0)), I=SUM(ISNULL([I], 0)), CI = SUM(ISNULL([CI], 0))
		--	FROM 
		--		eRollTranDtlRatio rr
		--		PIVOT(SUM(wRollRatio) FOR wRollTypeCode IN ([S],[C],[I],[CI])) AS pt
		--	GROUP BY
		--		wReferRID
		--)
		;WITH cteRollTranDtlRatio AS (
			SELECT 
				wReferRID, S = SUM(ISNULL([s], 0) + ISNULL([MI], 0)), C = SUM(ISNULL([C], 0)), I=SUM(ISNULL([I], 0)), CI = SUM(ISNULL([CI], 0))
			FROM 
				(Select rr.* from eRollTranDtl rd 
						inner join eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
						inner join #sSettlePeriod sp on sp.wCompNo = rd.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
						INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
					Where 
						rd.wDate between sp.wStartDate and @sDate
						AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
				) as rr
				PIVOT(SUM(wRollRatio) FOR wRollTypeCode IN ([S],[C],[I],[CI],[MI])) AS pt
			GROUP BY
				wReferRID
		)
		, RollSum as (
				Select rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn,
					-- Day Rolling Sum
					Sum(case When rd.wDate = @sDate THEN rr.S *
							(CASE WHEN @sRtnCur = 'HKD' THEN  rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayCashRollS,
					Sum(case When rd.wDate = @sDate THEN rr.c * 				
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayCashRollC,
					Sum(case When rd.wDate = @sDate then rr.i * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayIOURoll,
					Sum(case When rd.wDate = @sDate THEN rr.ci * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayCIOURoll,

					-- Month Rolling Sum
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.s * rd.wFxRate * rd.wFxRateChip ELSE rr.s END)) as wMthCashRollS,
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.c * rd.wFxRate * rd.wFxRateChip ELSE rr.c END)) as wMthCashRollC,
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.i * rd.wFxRate * rd.wFxRateChip ELSE rr.i END)) as wMthIOURoll,
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.ci * rd.wFxRate * rd.wFxRateChip ELSE rr.ci END)) as wMthCIOURoll,

					rt.wCurrCode,
					wCustType = ISNULL(rt.wCustType,''),
					wPlayType = ISNULL(rt.wPlayType,''),
					wChipCode = ISNULL(rt.wChipCode,'')
				From cteRollTranDtlRatio rr
					inner Join eRollTranDtl rd ON rd.RowID = rr.wReferRid
					inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					INNER JOIN #sRollTranNo filRT ON rd.wTranNo = filRT.wTranNo            
					inner join mCompany mc on rd.wCompNo = mc.wCompNo
					INNER JOIN dbo.mCage AS mc2 ON mc2.wCageCodeIn = rd.wCageCodeIn
					inner join #sSettlePeriod sp on sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rt.wCageCodeIn
				--Where 
				--	rd.wDate between sp.wStartDate and @sDate
				Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wChipCode, rt.wCustType)
		----
		Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, 
				wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayTotRollAmt,
				wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
			Select rs.wCompNo, rs.wCageCodeIn,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
				m.wLineGrp, m.wViewGrp,
				rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll),
				rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll),
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
				rs.wCurrCode
			From RollSum rs 
				inner Join #sTmpLevelList v on v.wAgentCodeIn = rs.wAgentCodeIn				
				Left Join #sTmpLevelListOwn m on m.wAgentCodeIn = rs.wAgentCodeIn
				Left Join mAgent m2 on m2.wAgentCodeIn = v.wLvlAgentCodeIn				
			Where (@sShowLineGrp='' or m2.wLineGrp=@sShowLineGrp)
				AND (@sLineGrp = '' OR m2.wLineGrp = @sLineGrp OR m2.wViewGrp = @sLineGrp)
				And (v.wShareLevel is null or v.wShareLevel=m.wShareLevel)
	end
	-- for case of AgentLevel > 0
	else begin
		-- 不包括下線
		if @sShowSubLevel ='N' begin
			;WITH cteRollTranDtlRatio AS (
				SELECT 
					wReferRID, S = SUM(ISNULL([s], 0) + ISNULL([MI], 0)), C = SUM(ISNULL([C], 0)), I=SUM(ISNULL([I], 0)), CI = SUM(ISNULL([CI], 0))
				FROM 
					(Select rr.* from eRollTranDtl rd 
							inner join eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
							inner join #sSettlePeriod sp on sp.wCompNo = rd.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
							INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
						Where 
							rd.wDate between sp.wStartDate and @sDate
							AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
					) as rr
					PIVOT(SUM(wRollRatio) FOR wRollTypeCode IN ([S],[C],[I],[CI],[MI])) AS pt
				GROUP BY
					wReferRID
			), 
				RollSum as (
					SELECT rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn,
						-- Day Rolling Sum
						Sum(case When rd.wDate = @sDate THEN rr.S *
								(CASE WHEN @sRtnCur = 'HKD' THEN  rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayCashRollS,
						Sum(case When rd.wDate = @sDate THEN rr.c * 				
								(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayCashRollC,
						Sum(case When rd.wDate = @sDate then rr.i * 
								(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayIOURoll,
						Sum(case When rd.wDate = @sDate THEN rr.ci * 
								(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayCIOURoll,

						-- Month Rolling Sum
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.s * rd.wFxRate * rd.wFxRateChip ELSE rr.s END)) as wMthCashRollS,
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.c * rd.wFxRate * rd.wFxRateChip ELSE rr.c END)) as wMthCashRollC,
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.i * rd.wFxRate * rd.wFxRateChip ELSE rr.i END)) as wMthIOURoll,
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.ci * rd.wFxRate * rd.wFxRateChip ELSE rr.ci END)) as wMthCIOURoll,
						rt.wCurrCode,
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From cteRollTranDtlRatio rr
						inner Join eRollTranDtl rd ON rd.RowID = rr.wReferRid
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner join mCompany mc on rd.wCompNo = mc.wCompNo
						INNER JOIN dbo.mCage AS mc2 ON mc2.wCageCodeIn = rd.wCageCodeIn
						inner join #sSettlePeriod sp on sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rt.wCageCodeIn
						INNER JOIN
							#sRollTranNo fil ON rd.wTranNo = fil.wTranNo                      
					Where 
						rd.wDate between sp.wStartDate and @sDate
					Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wCustType, rt.wChipCode)
			----
			Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
				Select rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
					rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll),
					rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll),
					m.wSort1, m.wSort2, m.wSort3,
					rs.wCurrCode
				From RollSum rs 
					--inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn					
					Left Join mAgent m on m.wAgentCodeIn = rs.wAgentCodeIn
				Where (@sShowLineGrp='' or m.wLineGrp=@sShowLineGrp)
					AND (@sLineGrp = '' OR m.wLineGrp = @sLineGrp OR m.wViewGrp = @sLineGrp)
		end		
		-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
		else if @sShowSubLevel ='G' begin

			;WITH cteRollTranDtlRatio AS (
				SELECT 
					wReferRID, S = SUM(ISNULL([s], 0) + ISNULL([MI], 0)), C = SUM(ISNULL([C], 0)), I=SUM(ISNULL([I], 0)), CI = SUM(ISNULL([CI], 0))
				FROM 
					(Select rr.* from eRollTranDtl rd 
							inner join eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
							inner join #sSettlePeriod sp on sp.wCompNo = rd.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
							INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
						Where 
							rd.wDate between sp.wStartDate and @sDate
							AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
					) as rr
					PIVOT(SUM(wRollRatio) FOR wRollTypeCode IN ([S],[C],[I],[CI],[MI])) AS pt
				GROUP BY
					wReferRID
			), 
				RollSum as (
					SELECT rt.wCompNo, rt.wCageCodeIn, l.wLvlAgentCodeIn AS wAgentCodeIn,
						-- Day Rolling Sum
						Sum(case When rd.wDate = @sDate THEN rr.S *
								(CASE WHEN @sRtnCur = 'HKD' THEN  rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayCashRollS,
						Sum(case When rd.wDate = @sDate THEN rr.c * 				
								(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayCashRollC,
						Sum(case When rd.wDate = @sDate then rr.i * 
								(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayIOURoll,
						Sum(case When rd.wDate = @sDate THEN rr.ci * 
								(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
							else
								0
							end) as wDayCIOURoll,

						-- Month Rolling Sum
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.s * rd.wFxRate * rd.wFxRateChip ELSE rr.s END)) as wMthCashRollS,
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.c * rd.wFxRate * rd.wFxRateChip ELSE rr.c END)) as wMthCashRollC,
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.i * rd.wFxRate * rd.wFxRateChip ELSE rr.i END)) as wMthIOURoll,
						Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.ci * rd.wFxRate * rd.wFxRateChip ELSE rr.ci END)) as wMthCIOURoll,
						rt.wCurrCode,
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From cteRollTranDtlRatio rr
						inner Join eRollTranDtl rd ON rd.RowID = rr.wReferRid
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner join #sTmpLevelList l on l.wAgentCodeIn = rt.wAgentCodeIn
						INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = l.wLvlAgentCodeIn AND l.wShareLevel = ma.wShareLevel
						inner join mCompany mc on rd.wCompNo = mc.wCompNo
						INNER JOIN dbo.mCage AS mc2 ON mc2.wCageCodeIn = rd.wCageCodeIn
						inner join #sSettlePeriod sp on sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rt.wCageCodeIn
						INNER JOIN
							#sRollTranNo fil ON rd.wTranNo = fil.wTranNo                      
					Where 
						rd.wDate between sp.wStartDate and @sDate
					Group by rt.wCompNo, rt.wCageCodeIn, l.wLvlAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wCustType, rt.wChipCode )
			----
			Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
				Select rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
					rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll),
					rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll),
					m.wSort1, m.wSort2, m.wSort3, rs.wCurrCode
				From RollSum rs
					inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn
					Left Join mAgent m on m.wAgentCodeIn = v.wLvlAgentCodeIn AND m.wShareLevel = v.wShareLevel
				Where (@sShowLineGrp='' or m.wLineGrp=@sShowLineGrp)
					AND (@sLineGrp = '' OR m.wLineGrp = @sLineGrp OR m.wViewGrp = @sLineGrp)
		end
	end -- end of case of AgentLevel > 0

	delete from #sRollList
		from #sRollList m 
		where (m.wCompNo not in (select wCompNo from #sCompList) AND m.wCageCodeIn NOT IN (SELECT wCageCodeIn FROM #sCageList AS scl))
		or not ((@sLineGrp = '' and not exists (select * from #sExcludeAgentLst tmp where tmp.wCompNo=m.wCompNo and tmp.wAgentCodeIn=m.wAgentCodeIn))
				or
					(m.wLineGrp =  @sLineGrp OR m.wViewGrp = @sLineGrp)
				)

	-- Output the result

		if (select count(*) from #sCompList ) > 1 begin
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wDayCashRollS) as wDayCashRollS, sum(wDayCashRollC) as wDayCashRollC, 
					sum(wDayIOURoll) as wDayIOURoll, sum(wDayCIOURoll) as wDayCIOURoll, sum(wDayTotRollAmt) as wDayTotRollAmt,
					sum(wMthCashRollS) as wMthCashRollS, sum(wMthCashRollC) as wMthCashRollC, 
					sum(wMthIOURoll) as wMthIOURoll, sum(wMthCIOURoll) as wMthCIOURoll, sum(wMthTotRollAmt) as wMthTotRollAmt,
					N'' as wCardCode,
					(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo INNER JOIN dbo.mCage AS mc ON mc.wCageCodeIn = m.wCageCodeIn
				Group by m.wCompNo, m.wCageCodeIn, comp.wCName, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName, wLineGrp, m.wSort1, m.wSort2, m.wSort3,
						 (CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END)
			union all
			Select 'S' as RecType, 0, N'集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wDayCashRollS), sum(wDayCashRollC), sum(wDayIOURoll), sum(wDayCIOURoll), sum(wDayTotRollAmt),
					sum(wMthCashRollS), sum(wMthCashRollC), sum(wMthIOURoll), sum(wMthCIOURoll), sum(wMthTotRollAmt),
					N'' as wCardCode,
					(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo INNER JOIN dbo.mCage AS mc ON mc.wCageCodeIn = m.wCageCodeIn
				Group by wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
						 (CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END)
			order by RecType,  m.wCompNo, wAgentCode
		end
		else begin		
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wDayCashRollS) as wDayCashRollS, sum(wDayCashRollC) as wDayCashRollC, 
					sum(wDayIOURoll) as wDayIOURoll, sum(wDayCIOURoll) as wDayCIOURoll, sum(wDayTotRollAmt) as wDayTotRollAmt,
					sum(wMthCashRollS) as wMthCashRollS, sum(wMthCashRollC) as wMthCashRollC, 
					sum(wMthIOURoll) as wMthIOURoll, sum(wMthCIOURoll) as wMthCIOURoll, sum(wMthTotRollAmt) as wMthTotRollAmt,
					N'' as wCardCode,
					(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo INNER JOIN dbo.mCage AS mc ON mc.wCageCodeIn = m.wCageCodeIn
			Group by m.wCompNo, m.wCageCodeIn, comp.wCName, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					 (CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END)	
			order by  m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		end

	--select * from @sRollList
	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpLevelListown') IS NOT NULL 
		DROP TABLE #sTmpLevelListown

	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

	IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
		DROP TABLE #sSettlePeriod

    IF OBJECT_ID('tempdb..#sCageList') IS NOT NULL
		DROP TABLE #sCageList
        
 	DROP TABLE #sRollTranNo, #sExcludeAgentLst

END
GO
