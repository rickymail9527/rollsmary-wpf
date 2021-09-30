CREATE PROCEDURE [spq].[GetRptSpecialMarker]
(
	/*
	版面:	報表->轉碼系統->營運借貸報表->借貸現況表
	Remark:  		@ExportExcelReport @ExportPDFReport  function

	-- AgentLevel =0
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', '', 'Y', null, '','F', null, null, 'N', ''
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', '', 'Y', null, '','F', '2013-10-02 00:00:00.000', '2013-10-10 00:00:00.000', 'N'	, ''

		exec [spq].[GetRptSpecialMarker] N'', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90',N'', '2014-04-20','3', '0', N'', 'Y', 0, N'','F', null, null, 'N',''
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', '', 'Y', null, '','F'	
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', '', 'Y', null, '','Y'	
		
		exec [spq].[GetRptSpecialMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '5/5/2014','3', '0', '', 'N', null, '','F',null,null,'N'	,''
	-- AgentLevel >0 
		exec [spq].[GetRptSpecialMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '3', '', 'Y', null, '','F'
		exec [spq].[GetRptSpecialMarker] '', 'N','O','G','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '1', '', 'Y', null, '','F'


		exec [spq].[GetRptSpecialMarker] '', 'N', 'O', 'N', '', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95', '', '09/17/2015', '1', '0',
											'', 'N', null, '', 'Y', null, null, 'N', '', ''


	*/
	@pAgentCodeIn AS VARCHAR(14) = NULL,
	@pIOUType			AS			VARCHAR(10) = NULL, -- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType   AS VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel      AS			VARCHAR(1) = NULL,  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly   AS			VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCompNo			AS			VARCHAR(200) = NULL,
	@pRefNo VARCHAR(15) = NULL,
	@pDate				AS			DATETIME = NULL,
	@pShift	            AS          VARCHAR(1) ,
	@pShowLevel			AS VARCHAR(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp  AS NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp  AS VARCHAR(10),			-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays		AS INT,				--  (-5) 5 日後到期
	@pLineGrp    AS NVARCHAR(10),
	@pType				AS          VARCHAR(1), --Y is 營運,F 海外, C 現金借貸
	@pFromDate			AS			DATETIME = NULL,
	@pToDate			AS			DATETIME = NULL,
	@pShowNonSettle		AS			VARCHAR(1),
	@pOperateRefNo   AS VARCHAR(20) = NULL,
	@pForeignTourNo		AS			VARCHAR(20) = NULL   -- 海外團號
)
AS
BEGIN

	SET NOCOUNT ON	
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );
    Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt numeric(18, 4) default 0
    );
    
   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 
	
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);


-- use for dbml (wcf)
/*
SELECT TOP 1
	i.RowID,
	i.wDate,
	i.wCurDateTime,
	wCName = CAST('' AS nvarchar(30)),
	i.wRefNo,
	i.wTranType,
	i.wIOUType,
	i.wAgentCodeIn,
	a.wAgentCode,
	a.wAgentCode_Display,
	wAgentCName = a.wCName,
	wDnAgentCode = a.wAgentCode,
	wDnAgentCode_Display = a.wAgentCode_Display,
	wDnAgentCName = a.wCName,
	a.wLineGrp,
	wBorrower = CAST('' AS nvarchar(30)),
	wDueDate = CAST(NULL AS DATE),
	i.wCurrCode,
	i.wSettleCurrCode,
	i.wAmount,
	wOutstanding = i.wAmount,
	wOverdueDay = CAST(0 AS INT),
	i.wRemark,
	wTranGroup = CAST('' AS VARCHAR(5)), 
	i.wAgentCodeInRoll,
	wAgentRoll = a.wAgentCode,
	wAgentRollCName = a.wCName,
	i.wOrgDate,
	i.wCreditDay,
	wPassDays = CAST(0 AS INT),
	i.wPenaltyRate,
	wUpdateUser = CAST('' AS nvarchar(30)),
	wSiteCName = CAST('' AS nvarchar(30)),
	wType = i.wIOUType,
	wSite = CAST('' AS varchar(30)),
	i.wFxRate,
	i.wInputDateTime,
	wLoanDateTime = i.wCurDateTime,
	i.wCheckOutDateTime,
	wBetLocation = CAST('' AS varchar(30)),
	i.wOperateRefNo,
	wStatus = CAST('' AS VARCHAR(1)),
	i.wForeignTourNo,
	AmountForeign = i.wAmount
	FROM eSpecialIOUTran i
	LEFT JOIN (SELECT TOP 1 * FROM mAgent) a ON i.wAgentCodeIn = a.wAgentCodeIn
RETURN
*/


    -------------------------------------------------------------------------------
	Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null
    -------------------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaultMainCompNo int
	Declare @sLocationGrp varchar(15)
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	--
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))	
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();	
	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
	END
    -------------------------------------------------------------------------------    
    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo and wComplete=0)
		SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
	END
	----
	if @pShowLevel = 0 begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
				Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y','G'))
		end
		ELSE BEGIN
			INSERT #sTmpLevelList
				SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 FROM mAgentLevel vs
				WHERE (wEffectYearMth <= @sYearMth AND (wExpireYearMth ='' OR wExpireYearMth >= @sYearMth)) AND
						((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
						(@pShowSubLevel IN ('Y','G') AND wLvlAgentCodeIn = @pAgentCodeIn))
		END							
	END
	ELSE BEGIN
		IF (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList 
				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
				Where wLevel = @pShowLevel And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y','G'))
		end
		ELSE BEGIN
			INSERT #sTmpLevelList 
				SELECT wAgentCodeIn, wLvlAgentCodeIn, wLevel FROM dbo.fnGetLevelList(NULL, @sYearMth, 'N', 'N') 
				WHERE wLevel = @pShowLevel AND
						((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
						(@pShowSubLevel IN ('Y','G') AND wLvlAgentCodeIn = @pAgentCodeIn))
		END	
	END

	
	-- Get Return IOU List after the cutoffDate
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn,convert(decimal(18,4), sum(e.wAmount)) From eSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where Convert(date, e.wCheckOutDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR','TSR')
			And e.wType = @pType
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
    ---------------------------------------------------------------------
    IF @pShowLevel = 0 begin
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
			iou.wDate, iou.wCurDateTime, comp.wShortName AS wCName,	iou.wRefNo,	iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
			ag.wAgentCode as wAgentCode, ag.wAgentCode_Display as wAgentCode_Display, ag.wCName as wAgentCName, 
			ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp,
			mc.wCustCName as wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			iou.wCurrCode AS wCurrCode, 
			iou.wSettleCurrCode AS wSettleCurrCode, 
			convert(decimal(18,4), (iou.wAmount / 10000)) AS wAmount,        
			convert(decimal(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(datediff(day, CONVERT(date, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
			iou.wAgentCodeInRoll, m2.wAgentCode as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
			datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCurrentDate) + 1 as wPassDays, 
			convert(decimal(18,4), iou.wPenaltyRate) as wPenaltyRate, 
			usr.wCName as wUpdateUser,
			lk.wTitle as wSiteCName,
			iou.wType,iou.wSite, iou.wFxRate,iou.wInputDateTime,iou.wLoanDateTime,iou.wCheckOutDateTime,iou.wBetLocation, iou.wOperateRefNo, 
			(CASE WHEN @sOpNewDbFlow='Y' THEN CAST(NULL AS CHAR(1)) ELSE eo.wStatus END)AS wStatus,
			 iou.wForeignTourNo,
			convert(decimal(18,4), (iou.wAmountForeign / 10000)) AS wAmountForeign
		FROM
			eSpecialIOUTran iou	
			inner join mCompany comp on iou.wCompNo = comp.wCompNo 
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
			inner join mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			left join mLookup lk on lk.wCode=iou.wSite and lk.wType ='IOUSITE'
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			Left join mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
			LEFT JOIN mCustomer mc on iou.wCustomerRid=mc.RowID
			left join eOperateTran eo on eo.wRefNo = iou.wOperateRefNo
			
		WHERE
			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		And
			(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		AND
			(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
		AND
			(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
		AND
			(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
		AND
			(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
		AND
			Convert(date,iou.wLoanDateTime) <= @pDate
		AND
			((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
			or 
			ag.wLineGrp = @pLineGrp)
		AND	
			((datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) > 
			(case when @pShowOverDueOnly = 'N' then 
				((datediff(day, CONVERT(date,  isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) -1) 
			 else 0 end))
		AND 
			(@pOverDueDays is null or (datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
		--AND
		--	iou.wType=@pType
		AND
			((@pType = 'F' and lk.wType='IOUSite' and lk.wActive='Y' and iou.wType='F') or iou.wType=@pType)
		AND
			(@pFromDate is null OR iou.wCheckOutDateTime >= @pFromDate)
		AND
			(@pToDate is null OR iou.wCheckOutDateTime <= @pToDate)
	    AND 
			(@pShowNonSettle = 'N' OR iou.wCheckOutDateTime is null)
		AND 
			(ISNULL(@pOperateRefNo,'') = '' OR iou.wOperateRefNo = @pOperateRefNo)
		AND 
			(ISNULL(@pForeignTourNo,'') = '' OR iou.wForeignTourNo = @pForeignTourNo)
		ORDER BY
			ag.wSort1,ag.wSort2,ag.wSort3, dbo.fnIOUTranGroup(iou.wTranType), m2.wAgentCode, iou.wCurDateTime
	end
    ELSE BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    		iou.wDate, iou.wCurDateTime, comp.wShortName AS wCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) AS wAgentCode, 
			(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) AS wAgentCode_Display, 
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) AS wAgentCName, 
			ag.wAgentCode AS wDnAgentCode, ag.wAgentCode_Display AS wDnAgentCode_Display, ag.wCName AS wDnAgentCName, ag.wLineGrp,
			mc.wCustCName AS wBorrower, DATEADD(DAY, wCreditDay-1, CONVERT(DATE, wCheckOutDateTime)) AS wDueDate,
			iou.wCurrCode AS wCurrCode, 
			iou.wSettleCurrCode AS wSettleCurrCode, 
			CONVERT(DECIMAL(18,4), (iou.wAmount / 10000)) AS wAmount,        
		 	CONVERT(DECIMAL(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(DATEDIFF(DAY, CONVERT(DATE, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay AS wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) AS wTranGroup,
			iou.wAgentCodeInRoll, m2.wAgentCode AS wAgentRoll, m2.wCName AS wAgentRollCName, iou.wOrgDate, iou.wCreditDay,
			DATEDIFF(DAY, CONVERT(DATE, iou.wCheckOutDateTime), @sCurrentDate) + 1 AS wPassDays, 
			CONVERT(DECIMAL(18,4), iou.wPenaltyRate) AS wPenaltyRate, 
			usr.wCName AS wUpdateUser,
			lk.wTitle AS wSiteCName,
			iou.wType, iou.wFxRate,iou.wSite,iou.wInputDateTime,iou.wLoanDateTime,iou.wCheckOutDateTime,iou.wBetLocation, iou.wOperateRefNo,
			(CASE WHEN @sOpNewDbFlow='Y' THEN CAST(NULL AS CHAR(1)) ELSE eo.wStatus END)AS wStatus,
			  iou.wForeignTourNo ,
			CONVERT(DECIMAL(18,4), (iou.wAmountForeign / 10000)) AS wAmountForeign
		FROM
			
			eSpecialIOUTran iou		
			INNER JOIN mCompany comp ON iou.wCompNo = comp.wCompNo 
			INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn=iou.wAgentCodeIn 
			INNER JOIN mAgent ag ON ag.wAgentCodeIn = v.wAgentCodeIn
			LEFT JOIN mLookup lk ON lk.wCode=iou.wSite  AND lk.wType ='IOUSITE'
			LEFT JOIN mAgent ag2 ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			LEFT JOIN mUsr usr ON iou.wUpdBy = usr.RowID 
			LEFT JOIN #sAfterRtnList ir ON ir.wTranType=iou.wTranType AND ir.wRefNo=iou.wRefNo AND ir.wAgentCodeIn=iou.wAgentCodeIn
			LEFT JOIN mAgent m2 ON m2.wAgentCodeIn = iou.wAgentCodeInRoll AND iou.wAgentCodeIn <> iou.wAgentCodeInRoll
			LEFT JOIN mCustomer mc ON mc.RowID = iou.wCustomerRid
			LEFT JOIN eOperateTran eo ON eo.wRefNo = iou.wOperateRefNo
		WHERE
    		(@pAgentCodeIn = '' OR v.wLvlAgentCodeIn = @pAgentCodeIn)
		AND 
			(@pShowLineGrp='' OR ag2.wLineGrp=@pShowLineGrp)
		AND
			(iou.wTranType IN ('IO','CIO') OR  
				(iou.wTranType IN ('SO','TSO','CWO') AND ag2.wShareLevel = ag.wShareLevel) OR ag2.wShareLevel IS NULL)
		AND
			(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
		AND
			(ISNULL(@pCompNo,'') = '' OR iou.wCompNo IN (SELECT wCompNo FROM @sCompList))
		AND
    		(@pTranType = 'C' OR  (iou.wStatus = 'O' OR CONVERT(DATE, iou.wLastSettleDate) > @pDate))	
		AND
    		(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
		AND
			CONVERT(DATE,iou.wLoanDateTime) <= @pDate
		AND
			((@pLineGrp = '' AND NOT EXISTS (SELECT * FROM #TmpExcludeAgentLst tmp WHERE tmp.rAgentCodeIn = iou.wAgentCodeIn AND tmp.rCompNo=iou.wCompNo) )
			OR 
			ag.wLineGrp = @pLineGrp)
		AND	
			((DATEDIFF(DAY, CONVERT(DATE,  ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) > 
			(CASE WHEN @pShowOverDueOnly = 'N' THEN 
				((DATEDIFF(DAY, CONVERT(DATE,  ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) -1) 
			 ELSE 0 END))
		AND 
			(@pOverDueDays IS NULL OR (DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
		--AND
		--	iou.wType=@pType
		AND
			((@pType = 'F' AND lk.wType='IOUSite' AND lk.wActive='Y' AND iou.wType='F') OR iou.wType=@pType)
		AND
			(@pFromDate IS NULL OR iou.wCheckOutDateTime >= @pFromDate)
		AND
			(@pToDate IS NULL OR iou.wCheckOutDateTime <= @pToDate)
		AND 
			(@pShowNonSettle = 'N' OR iou.wCheckOutDateTime IS NULL)
		AND 
			(ISNULL(@pOperateRefNo,'') = '' OR iou.wOperateRefNo = @pOperateRefNo)
		AND 
			(ISNULL(@pForeignTourNo,'') = '' OR iou.wForeignTourNo = @pForeignTourNo)
		ORDER BY
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort1 ELSE ag.wSort1 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort2 ELSE ag.wSort2 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort3 ELSE ag.wSort3 END),     		
    		dbo.fnIOUTranGroup(iou.wTranType), ag.wSort1,ag.wSort2,ag.wSort3, iou.wCurDateTime
   END

 
 
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL 
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END


GO


