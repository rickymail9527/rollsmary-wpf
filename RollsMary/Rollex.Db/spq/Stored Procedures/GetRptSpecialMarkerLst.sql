/*
	借貸現況列表 (營運/海外)
*/
CREATE PROCEDURE [spq].[GetRptSpecialMarkerLst]
(
	/*
		EXEC spq.GetRptSpecialMarkerLst 
			@pAgentCodeIn = '', -- varchar(14)
			@pShowSubLevel = 'N', -- varchar(1)
			@pCompNo = N'10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', -- nvarchar(200)
			@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1700000001,1800000001,1900000001,2100000001,2200000001,2300000001,2500000001,2600000001,4000000001,5000000001,6000000001,7000000001,9000000001', -- varchar(2000)
			@pRefNo = '', -- varchar(15)
			@pShowOverDueOnly = 'N', -- varchar(1)
			@pCutOffDate = '11/10/2013', -- datetime
			@pShowLineGrp = N'', -- nvarchar(10)
			@pIncludeOthLineGrp = 'Y', -- varchar(1)
			@pLineGrp = N'', -- nvarchar(10)
			@pType = 'Y', -- varchar(1)
			@pLang = 'en-GB' -- varchar(10)

	*/


	@pAgentCodeIn			VARCHAR(14) = NULL,
	@pShowSubLevel			VARCHAR(1) = NULL,  -- Y = 下線 / N = 單一
    @pCompNo				NVARCHAR(200) = NULL,
	@pCageCodeIn			VARCHAR(2000) = NULL,
    @pRefNo					VARCHAR(15) = NULL,
	@pShowOverDueOnly		VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate			DATETIME = NULL,
	@pShowLineGrp			NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		VARCHAR(1),			-- Include Other Line Group Counter (Y/N)	
	@pLineGrp				NVARCHAR(10),
	@pType					VARCHAR(1), --Y is 營運,F 海外, C 現金借貸
	@pLang					VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	--use for edmx (wcf)
	Declare @specialMarkerList Table
	(
		wCompCName nvarchar(30), -- wCName (Old)
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wShareCode  nvarchar(20),
		wShareName nvarchar(40),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wBorrower nvarchar(30),
		wCurDateTime datetime,
		wCheckOutDateTime DateTime,
		wRefNo varchar(15),
		wOutstanding numeric(18, 4),
		wParentAgent nvarchar(51),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(5),
		wRemark nvarchar(500),
		wSite nvarchar(40),
		wSiteCName nvarchar(30),
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wFxRate numeric(18, 4),
		wType NVARCHAR(1),
		wLoanDateTime DateTime,
		wBetLocation nvarchar(50),
		wOperateRefNo varchar(15),
		wForeignRefNo varchar(15)
	);
	SELECT * from @specialMarkerList;
	--*/

	
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)
    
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
    Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null    
	---------------------------------------------------------------------------------------------------	
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sCompShiftDate datetime, @sDefaultMainCage VARCHAR(14)
	Declare @sLocationGrp varchar(15)
    -- Get AgentLevel List	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And Convert(date, GETDATE()) between wStartDate And wEndDate 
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
		---- Get 股東表
		INSERT #sTmpShareLevelList
			SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m.wCName, m.wSort1, m.wSort2, m.wSort3
				FROM dbo.fnGetLevelList(NULL, @sYearMth, 'N', 'N') v
				INNER JOIN mAgent m ON m.wAgentCodeIn=v.wLvlAgentCodeIn
			WHERE wLevel = 3
	END
	ELSE BEGIN
		Insert #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
					(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		---- Get 股東表
		INSERT #sTmpShareLevelList
			SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m.wCName, m.wSort1, m.wSort2, m.wSort3 
				FROM dbo.fnGetLevelList(NULL, @sYearMth, 'N', 'Y') v
				INNER JOIN #sTmpLevelList vt ON vt.wAgentCodeIn = v.wAgentCodeIn 
				INNER JOIN mAgent m ON m.wAgentCodeIn=v.wLvlAgentCodeIn
			WHERE v.wLevel = 3
	END	
	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From eSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			e.wType = @pType
			And Convert(date, e.wCheckOutDateTime) > @pCutOffDate
			And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
	---------------------------------------------------------------------------------------------------   
    SELECT
        comp.wCName AS wCompCName,
		compT.wTitle AS wCompCName_TT,
		mc2.wCName AS wCageCName,
		cage.wTitle AS wCageCName_TT,
        '' AS wShareCode,
        '' AS wShareName,
        ag.wAgentCode,
		ag.wAgentCode_Display,
        ag.wCName AS wAgentCName,
		--convert(nvarchar(20), mc.RowID) as wBorrower, 
		ISNULL(mc.wCustCName,'') AS wBorrower, 
		iou.wCurDateTime,
        iou.wCheckOutDateTime,
        iou.wRefNo,
		CONVERT(DECIMAL(18,4), (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) ) AS wOutstanding,
		--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
		--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
		(CASE WHEN agParent.wAgentCode = agParent.wCName THEN agParent.wAgentCode_Display 
				ELSE agParent.wAgentCode_Display + '/' + agParent.wCName END) AS wParentAgent,
        iou.wTranType, 
		dbo.fnIOUTranTypeDesc(iou.wTranType) AS wTranTypeDesc,
        iou.wRemark,
		iou.wSite AS wSite, lk.wTitle AS wSiteCName,
		DATEDIFF(DAY, CONVERT(DATE, iou.wCheckOutDateTime), @sCurrentDate) + 1 AS wPassDays, 
		iou.wCreditDay,
		(DATEDIFF(DAY, CONVERT(DATE, iou.wCheckOutDateTime), @pCutOffDate)) + 1-iou.wCreditDay AS wOverDueDays,
		iou.wFxRate,
		iou.wType,
		iou.wLoanDateTime,
		iou.wBetLocation,
		iou.wOperateRefNo,
		iou.wForeignRefNo
    FROM
		eSpecialIOUTran iou	
        INNER JOIN mCompany comp ON iou.wCompNo = comp.wCompNo 
		INNER JOIN dbo.mCage mc2 ON mc2.wCageCodeIn = iou.wCageCodeIn
        INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn=iou.wAgentCodeIn
		INNER JOIN mAgent ag ON iou.wAgentCodeIn = ag.wAgentCodeIn 
		INNER JOIN mAgent ag2 ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		LEFT JOIN mLookup lk ON lk.wCode=iou.wSite  AND lk.wType IN ('IOUSITE','F_GAMESITE')
		LEFT JOIN mAgent agParent ON agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		LEFT JOIN #sAfterRtnList ir ON ir.wTranType=iou.wTranType AND ir.wRefNo=iou.wRefNo AND ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN 	mCustomer mc ON iou.wCustomerRid=mc.RowID
		LEFT JOIN dbo.mLookUpLang compT ON compT.wType = 'TT_COMPANY' AND compT.wCode = iou.wCompNo AND compT.wLang = @pLang
		LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = iou.wCageCodeIn AND cage.wLang = @pLang
    WHERE
		(@pCompNo = '' OR iou.wCompNo IN (SELECT wCompNo FROM @sCompList))
    AND
		iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO')
	AND
    	(iou.wStatus = 'O' OR CONVERT(DATE, iou.wLastSettleDate) > @pCutOffDate)
    AND
    	(@pRefNo = '' OR iou.wRefNo = @pRefNo)
	AND
		((@pLineGrp = '' AND NOT EXISTS 
			(SELECT * FROM #TmpExcludeAgentLst t 
				WHERE t.rAgentCodeIn = iou.wAgentCodeIn AND t.rCompNo = iou.wCompNo))
		 OR ag.wLineGrp = @pLineGrp
		 OR ag.wViewGrp = @pLineGrp  --20170505  R#30577 加上wLineGrp處理
		 )
	AND ((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@pCutOffDate)), @pCutOffDate)+1-iou.wCreditDay) > 
		(CASE WHEN @pShowOverDueOnly = 'N' THEN 
			((DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@pCutOffDate)), @pCutOffDate)+1-iou.wCreditDay) -1) 
		 ELSE 0 END))
	AND	(iou.wTranType IN ('IO','CIO') OR  
			(iou.wTranType IN ('SO','TSO','CWO') AND ag2.wShareLevel = ag.wShareLevel) OR ag2.wShareLevel IS NULL)	
	AND
		CONVERT(DATE, iou.wLoanDateTime) <= @pCutOffDate	
	AND 
		(@pShowLineGrp='' OR ag2.wLineGrp=@pShowLineGrp)
	--AND
	--	iou.wType=@pType
	AND
	   ((@pType = 'F' AND lk.wType IN ('IOUSITE','F_GAMESITE') AND lk.wActive='Y' AND iou.wType='F') OR iou.wType=@pType)
    ORDER BY
		ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime DESC	

	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpShareLevelList') IS NOT NULL
		DROP TABLE #sTmpShareLevelList

END