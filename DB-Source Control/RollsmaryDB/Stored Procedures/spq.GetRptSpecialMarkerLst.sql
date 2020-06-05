SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸現況列表 (營運/海外)
*/
CREATE PROCEDURE [spq].[GetRptSpecialMarkerLst]
(
	/*
	   2020-05-12 OP#38394,HIDE前外團櫃數報表記錄
	   2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
	   2020-06-01_15:35:23  OP#38394, OP#38832  原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.

		declare @sCompNoXML xml
		set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
		declare @sCageXML xml
		set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		EXEC spq.GetRptSpecialMarkerLst 
			@pAgentCodeIn = '', -- varchar(14)
			@pShowSubLevel = 'N', -- varchar(1)
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,
			@pRefNo = '', -- varchar(15)
			@pShowOverDueOnly = 'N', -- varchar(1)
			@pCutOffDate = '11/10/2015', -- datetime
			@pShowLineGrp = N'', -- nvarchar(10)
			@pIncludeOthLineGrp = 'Y', -- varchar(1)
			@pLineGrp = N'', -- nvarchar(10)
			@pType = 'Y', -- varchar(1)
			@pLang = 'en-GB', -- varchar(10)
			@pShowByCurrCode = 'Y',
			@pIncludeNonSettle = 'N',
			@pIncludeInactiveAccount = 'N'

	*/


	@pAgentCodeIn			VARCHAR(14) = NULL,
	@pShowSubLevel			VARCHAR(1) = NULL,  -- Y = 下線 / N = 單一
    @pCompNoXML				XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
    @pRefNo					VARCHAR(15) = NULL,
	@pShowOverDueOnly		VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate			DATETIME = NULL,
	@pShowLineGrp			NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		VARCHAR(1),			-- Include Other Line Group Counter (Y/N)	
	@pLineGrp				NVARCHAR(10),
	@pType					VARCHAR(1), --Y is 營運,F 海外, C 現金借貸
	@pLang					VARCHAR(10),
	@pShowByCurrCode		VARCHAR(1),
	@pIncludeNonSettle      VARCHAR(1),  --Y 包括未結算
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON

	
	--use for edmx (wcf)
	/*Declare @specialMarkerList Table
	(
		wCompCName nvarchar(30), -- wCName (Old)
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wShareCode  nvarchar(20),
		wShareName nvarchar(40),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wBorrower nvarchar(30),
		wCurDateTime datetime,
		wCheckOutDateTime DateTime,
		wRefNo varchar(15),
		wCurrCode varchar(15),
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
	SELECT * from @specialMarkerList; RETURN;
	--*/
	DECLARE	@sDocHandle INT;
	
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
		wAgentCName nvarchar(50),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20)
	);

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime
	--Declare @CurFxRate numeric(18, 4)
	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pCutOffDate END)
	--Set @CurFxRate = (SELECT MAX(wYearMth), wCurrCode, wFxRate from mCurrencyPeriod WHERE (SUBSTRING(wYearMth, 0, 5) <= year(getdate()))  AND (SUBSTRING(wYearMth, 5, 7) <= Month(getdate()))GROUP BY wCurrCode)
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		@sCompList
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

	delete from @sCompList where wCompNo = '';
	delete from @sCageList where wCageCodeIn = '';
	--Vaildate if company & cage filter is empty, Add all available company & cage into temp table 
	IF NOT EXISTS (SELECT 1 from @sCompList)
	BEGIN
		INSERT INTO
			@sCompList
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
		IF EXISTS (SELECT 1 from @sCompList)
			BEGIN
				INSERT INTO @sCageList
				SELECT distinct ca.wCageCodeIn
				from dbo.mCage ca
				INNER JOIN @sCompList sc ON sc.wCompNo = ca.wCompNo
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

	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))	
	END
	--
    --Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    --Delete from @sCompList Where wCompNo is null    
	---------------------------------------------------------------------------------------------------	
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

	SELECT fgcla.wCurrCode AS wCurrCode, fgcla.wToCurrCode AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrList_All('', 'HKD', '', '') fgcla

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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pCutOffDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSpecialIOUTran VARCHAR(1);

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = @pCutOffDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)
	
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmount, wType, wCheckOutDateTime FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmount, wType, wCheckOutDateTime FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
	)
    Insert into #sAfterRtnList
		--Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) 
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, 
			sum(e.wAmount) 
		From cteAllSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			e.wType = @pType
			And Convert(date, e.wCheckOutDateTime) > @pCutOffDate
			And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
	--------------------------------------------------------------------------------------------------- 
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCurDateTime, wCheckOutDateTime, wRefNo, wCurrCode, wAmount, wTotSetAmt, wTranType, wRemark, wSite,
		wCreditDay, wFxRate, wType, wLoanDateTime, wBetLocation, wOperateRefNo, wForeignRefNo, wCompNo, wCageCodeIn, wAgentCodeIn,
		wCustomerRid, wStatus, wRateType, wLastSettleDate, wFxRateHKD, wPeriodCodeIn
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCurDateTime, wCheckOutDateTime, wRefNo, wCurrCode, wAmount, wTotSetAmt, wTranType, wRemark, wSite,
		wCreditDay, wFxRate, wType, wLoanDateTime, wBetLocation, wOperateRefNo, wForeignRefNo, wCompNo, wCageCodeIn, wAgentCodeIn,
		wCustomerRid, wStatus, wRateType, wLastSettleDate, wFxRateHKD, wPeriodCodeIn 
		FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
	)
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
		CASE WHEN @pShowByCurrCode = 'Y' THEN iou.wCurrCode ELSE 'HKD' END AS wCurrCode,
		--CONVERT(DECIMAL(18,4), (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) ) AS wOutstanding,
		CASE WHEN @pShowByCurrCode = 'Y' THEN
			CONVERT(DECIMAL(18,4), (iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) )  
		ELSE
			CONVERT(DECIMAL(18,4), (iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) * CASE WHEN iou.wRateType = 'D' THEN scr.wFxRate ELSE iou.wFxRateHKD END )  
		END AS wOutstanding,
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
		cteAllSpecialIOUTran iou	
        INNER JOIN mCompany comp ON iou.wCompNo = comp.wCompNo 
		INNER JOIN dbo.mCage mc2 ON mc2.wCageCodeIn = iou.wCageCodeIn
        INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn=iou.wAgentCodeIn
		INNER JOIN mAgent ag ON iou.wAgentCodeIn = ag.wAgentCodeIn 
		INNER JOIN mAgent ag2 ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		LEFT JOIN mLookup lk ON lk.wCode=iou.wSite  AND lk.wType IN ('IOUSITE','F_GAMESITE')
		LEFT JOIN mAgent agParent ON agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		LEFT JOIN #sAfterRtnList ir ON ir.wTranType=iou.wTranType AND ir.wRefNo=iou.wRefNo AND ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN mCustomer mc ON iou.wCustomerRid=mc.RowID
		LEFT JOIN dbo.mLookUpLang compT ON compT.wType = 'TT_COMPANY' AND compT.wCode = iou.wCompNo AND compT.wLang = @pLang
		LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = iou.wCageCodeIn AND cage.wLang = @pLang
		INNER JOIN @sCompList c ON c.wCompNo = iou.wCompNo
		LEFT JOIN #sCurrRate scr ON iou.wCurrCode = scr.wCurrCode
		LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
    WHERE
		--(@pCompNo = '' OR iou.wCompNo IN (SELECT wCompNo FROM @sCompList))
  --  AND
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
    AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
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
	AND (iou.wCheckOutDateTime IS NOT NULL OR @pIncludeNonSettle = 'Y')
	AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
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
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL
	    DROP TABLE #sCompanyLineGrp;
	EXEC sp_xml_removedocument @sDocHandle
END

GO
