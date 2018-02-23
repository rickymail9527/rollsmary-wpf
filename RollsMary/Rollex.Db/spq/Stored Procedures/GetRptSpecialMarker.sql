/*
	借貸現況表(營運/海外)
*/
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


		exec [spq].[GetRptSpecialMarker] '', 'N', 'O', 'N', 'N', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95', '', '09/17/2015', '1', '0',
											'', 'N', null, '', 'Y', null, null, 'N', '', ''

		---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		 EXEC spq.GetRptSpecialMarker 
			@pAgentCodeIn = '', -- varchar(14)
			@pIOUType = 'N', -- varchar(10)
			@pTranType = 'O', -- varchar(10)
			@pShowSubLevel = 'N', -- varchar(1)
			@pShowOverDueOnly = 'N', -- varchar(1)
			@pCompNo = '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95', -- varchar(200)
			@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1800000001,1900000001,2100000001,2200000001,2300000001,2400000001,2500000001,2600000001,2700000001,2800000001,2900000001,4000000001,5000000001,6000000001,6100000001,6200000001,7000000001,8000000001,8500000001,8600000001,9000000001,9500000001', -- varchar(2000)
			@pRefNo = '', -- varchar(15)
			@pDate = '09/17/2015', -- datetime
			@pShift = '1', -- varchar(1)
			@pShowLevel = '0', -- varchar(2)
			@pShowLineGrp = N'', -- nvarchar(10)
			@pIncludeOthLineGrp = 'N', -- varchar(1)
			@pOverDueDays = null, -- int
			@pLineGrp = N'', -- nvarchar(10)
			@pType = 'Y', -- varchar(5)
			@pFromDate = NULL,
			@pToDate = NULL,
			@pShowNonSettle	= 'N',
			@pOperateRefNo = '',
			@pForeignTourNo	= '',
			@pLang = 'en-GB' -- varchar(10)
	*/
	@pAgentCodeIn			AS VARCHAR(14) = NULL,
	@pIOUType				AS VARCHAR(10) = NULL, -- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType				AS VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel			AS VARCHAR(1) = NULL,  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly		AS VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCompNo				AS VARCHAR(200) = NULL,
	@pCageCodeIn			AS VARCHAR(2000) = NULL,
	@pRefNo					AS VARCHAR(15) = NULL,
	@pDate					AS DATETIME = NULL,
	@pShift					AS VARCHAR(1) ,
	@pShowLevel				AS VARCHAR(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp			AS NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		AS VARCHAR(1),			-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays			AS INT,				--  (-5) 5 日後到期
	@pLineGrp				AS NVARCHAR(10),
	@pType					AS VARCHAR(1), --Y is 營運,F 海外, C 現金借貸
	@pFromDate				AS DATETIME = NULL,
	@pToDate				AS DATETIME = NULL,
	@pShowNonSettle			AS VARCHAR(1),
	@pOperateRefNo			AS VARCHAR(20) = NULL,
	@pForeignTourNo			AS VARCHAR(20) = NULL,   -- 海外團號
	@pLang					AS VARCHAR(10)
)
AS
BEGIN

	SET NOCOUNT ON	
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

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

	--For DBML/EDMX
	/*
	Declare @SpecialMarkerReport table(
		RowID BIGINT,
		wDate DATE,
		wCurDateTime DATETIME2,
		wCName NVARCHAR(10) , 
		wCName_LANG NVARCHAR(100),
		wCompCName NVARCHAR(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wRefNo VARCHAR(50) , 
		wTranType VARCHAR(50) , 
		wIOUType VARCHAR(50) , 
		wAgentCodeIn VARCHAR(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCName NVARCHAR(30) ,
		wAgentCode_Display NVARCHAR(40) ,  
		wDnAgentCode NVARCHAR(20) , 		
		wDnAgentCName NVARCHAR(30) ,
		wDnAgentCode_Display NVARCHAR(40) , 
		wLineGrp NVARCHAR(10) , 
		wBorrower NVARCHAR(100) , 
		wDueDate DATE,
		wCurrCode VARCHAR(3) , 
		wCurrCode_LANG NVARCHAR(100),
		wSettleCurrCode VARCHAR(3),
		wSettleCurrCode_LANG NVARCHAR(100),
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay INT,
		wRemark NVARCHAR(500), 
		wTranGroup NVARCHAR(5), 
		wAgentCodeInRoll VARCHAR(14) , 
		wAgentRoll NVARCHAR(20) , 
		wAgentRollCName NVARCHAR(30) , 
		wOrgDate DATETIME2,
		wCreditDay INT,
		wPassDays INT,
		wPenaltyRate NUMERIC(18,4),
		wUpdateUser NVARCHAR(30),
		wUsrId NVARCHAR(15),
		wSiteCName NVARCHAR(30),
		wType VARCHAR(50),
		wSite VARCHAR(30),
		wFxRate NUMERIC(12,6),
		wInputDateTime DATETIME2,
		wLoanDateTime DATETIME2,
		wCheckOutDateTime DATETIME2,
		wBetLocation NVARCHAR(30),
		wOperateRefNo VARCHAR(20),
		wStatus VARCHAR(1),
		wForeignTourNo VARCHAR(20),
		AmountForeign NUMERIC(18,4)
	);
	  Select * from @SpecialMarkerReport;
	return;
	--*/

	CREATE TABLE #SpecialMarkertmp(
		RowID BIGINT,
		wDate DATE,
		wCurDateTime DATETIME2,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCName NVARCHAR(10) , 
		--wCName_LANG NVARCHAR(100),
		wCompCName NVARCHAR(30),
		--wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		--wCageCName_TT NVARCHAR(100),
		wRefNo VARCHAR(50) , 
		wTranType VARCHAR(50) , 
		wIOUType VARCHAR(50) , 
		wAgentCodeIn VARCHAR(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCName NVARCHAR(30) ,
		wAgentCode_Display NVARCHAR(40) ,  
		wDnAgentCode NVARCHAR(20) , 		
		wDnAgentCName NVARCHAR(30) ,
		wDnAgentCode_Display NVARCHAR(40) , 
		wLineGrp NVARCHAR(10) , 
		wBorrower NVARCHAR(100) , 
		wDueDate DATE,
		wCurrCode VARCHAR(3) , 
		--wCurrCode_LANG NVARCHAR(100),
		wSettleCurrCode VARCHAR(3),
		--wSettleCurrCode_LANG NVARCHAR(100),
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay INT,
		wRemark NVARCHAR(500), 
		wTranGroup NVARCHAR(5), 
		wAgentCodeInRoll VARCHAR(14) , 
		wAgentRoll NVARCHAR(20) , 
		wAgentRollCName NVARCHAR(30) , 
		wOrgDate DATETIME2,
		wCreditDay INT,
		wPassDays INT,
		wPenaltyRate NUMERIC(18,4),
		wUpdateUser NVARCHAR(30),
		wUsrId NVARCHAR(15),
		wSiteCName NVARCHAR(30),
		wType VARCHAR(50),
		wSite VARCHAR(30),
		wFxRate NUMERIC(12,6),
		wInputDateTime DATETIME2,
		wLoanDateTime DATETIME2,
		wCheckOutDateTime DATETIME2,
		wBetLocation NVARCHAR(30),
		wOperateRefNo VARCHAR(20),
		wStatus VARCHAR(1),
		wForeignTourNo VARCHAR(20),
		AmountForeign NUMERIC(18,4)
	);

    -------------------------------------------------------------------------------
	Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null
    -------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaultMainCompNo INT
	Declare @sDefaultMainCageCodeIn VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	--
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))	
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'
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
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn AND wComplete=0)
		SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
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
		Where e.wDate > @pDate --Convert(date, e.wCheckOutDateTime) > @pDate --Change by mark OP#2960 
			And e.wTranType IN ('SR','IR','CIR','TSR')
			And e.wType = @pType
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
    ---------------------------------------------------------------------


    if @pShowLevel = 0 BEGIN
		INSERT INTO #SpecialMarkertmp
				( RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wCName, wCompCName, wCageCName, wRefNo, wTranType, wIOUType,
					wAgentCodeIn, wAgentCode, wAgentCName, wAgentCode_Display, wDnAgentCode, wDnAgentCName, wDnAgentCode_Display,
					wLineGrp, wBorrower, wDueDate, wCurrCode, wSettleCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark,
					wTranGroup, wAgentCodeInRoll, wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wPenaltyRate,
					wUpdateUser, wUsrId, wSiteCName, wType, wSite, wFxRate, wInputDateTime, wLoanDateTime, wCheckOutDateTime,
					wBetLocation, wOperateRefNo, wStatus, wForeignTourNo, AmountForeign )
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
			iou.wDate, 
			iou.wCurDateTime, 
			iou.wCompNo,
			iou.wCageCodeIn,
			mca.wShortName AS wCName,
			comp.wCName AS wCompCName,
			mca.wCName AS wCageCName,
			iou.wRefNo,	
			iou.wTranType, 
			iou.wIOUType, 
			iou.wAgentCodeIn, 
			ag.wAgentCode as wAgentCode, 
			ag.wCName as wAgentCName, 
			ag.wAgentCode_Display as wAgentCode_Display, 
			ag.wAgentCode as wDnAgentCode, 
			ag.wCName as wDnAgentCName,
			ag.wAgentCode_Display as wDnAgentCode_Display,
			ag.wLineGrp,
			mc.wCustCName as wBorrower, 
			DATEADD(DAY, wCreditDay-1, CONVERT(date, wCheckOutDateTime)) AS wDueDate,
			iou.wCurrCode AS wCurrCode, 
			iou.wSettleCurrCode AS wSettleCurrCode, 
			convert(decimal(18,4), (iou.wAmount / 10000)) AS wAmount,        
			convert(decimal(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(datediff(day, CONVERT(date, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay as wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
			iou.wAgentCodeInRoll, 
			m2.wAgentCode as wAgentRoll, 
			m2.wCName as wAgentRollCName, 
			iou.wOrgDate, 
			iou.wCreditDay, 
			datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCurrentDate) + 1 as wPassDays, 
			convert(decimal(18,4), iou.wPenaltyRate) as wPenaltyRate, 
			usr.wCName as wUpdateUser,
			usr.wUsrId,
			lk.wTitle as wSiteCName,
			iou.wType,
			iou.wSite, 
			iou.wFxRate,
			iou.wInputDateTime,
			iou.wLoanDateTime,
			iou.wCheckOutDateTime,
			iou.wBetLocation, 
			iou.wOperateRefNo, 
			(CASE WHEN @sOpNewDbFlow='Y' THEN CAST(NULL AS CHAR(1)) ELSE eo.wStatus END)AS wStatus,
			 iou.wForeignTourNo,
			convert(decimal(18,4), (iou.wAmountForeign / 10000)) AS wAmountForeign		
		FROM
			eSpecialIOUTran iou
		INNER JOIN mCompany comp
			ON iou.wCompNo = comp.wCompNo
		INNER JOIN dbo.mCage mca 
			ON iou.wCageCodeIn = mca.wCageCodeIn
		INNER JOIN #sTmpLevelList v
			ON v.wAgentCodeIn = iou.wAgentCodeIn
		INNER JOIN mAgent ag
			ON ag.wAgentCodeIn = v.wAgentCodeIn
		INNER JOIN mAgent ag2
			ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		LEFT JOIN mLookUp lk
			ON lk.wCode = iou.wSite
			AND lk.wType IN ( 'IOUSITE', 'F_GAMESITE' )
		LEFT JOIN mUsr usr
			ON iou.wUpdBy = usr.RowID
		LEFT JOIN #sAfterRtnList ir
			ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN mAgent m2
			ON m2.wAgentCodeIn = iou.wAgentCodeInRoll
			AND iou.wAgentCodeIn <> iou.wAgentCodeInRoll
		LEFT JOIN mCustomer mc
			ON mc.RowID = iou.wCustomerRid
		LEFT JOIN eOperateTran eo
			ON eo.wRefNo = iou.wOperateRefNo		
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
				ag.wLineGrp = @pLineGrp 
				OR ag.wViewGrp = @pLineGrp --20170505  R#30577 加上wLineGrp處理
				)
			AND	
				((datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date,  isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND
				((@pType = 'F' and lk.wType IN ('IOUSITE','F_GAMESITE') and lk.wActive='Y' and iou.wType='F') or iou.wType=@pType)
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
			ag.wSort1,
			ag.wSort2,
			ag.wSort3, 
			dbo.fnIOUTranGroup(iou.wTranType), 
			m2.wAgentCode, 
			iou.wCurDateTime
	end
    ELSE BEGIN
		INSERT INTO #SpecialMarkertmp
				( RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wCName, wCompCName, wCageCName, wRefNo, wTranType, wIOUType,
					wAgentCodeIn, wAgentCode, wAgentCName, wAgentCode_Display, wDnAgentCode, wDnAgentCName, wDnAgentCode_Display,
					wLineGrp, wBorrower, wDueDate, wCurrCode, wSettleCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark,
					wTranGroup, wAgentCodeInRoll, wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wPenaltyRate,
					wUpdateUser, wUsrId, wSiteCName, wType, wSite, wFxRate, wInputDateTime, wLoanDateTime, wCheckOutDateTime,
					wBetLocation, wOperateRefNo, wStatus, wForeignTourNo, AmountForeign )
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    		iou.wDate, 
			iou.wCurDateTime, 
			iou.wCompNo,
			iou.wCageCodeIn,
			mca.wShortName AS wCName, 
			comp.wCName AS wCompCName,
			mca.wCName AS wCageCName,
			iou.wRefNo, 
			iou.wTranType, 
			iou.wIOUType, 
			iou.wAgentCodeIn,
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) AS wAgentCode, 
			(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) AS wAgentCode_Display, 
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) AS wAgentCName, 
			ag.wAgentCode AS wDnAgentCode, 
			ag.wAgentCode_Display AS wDnAgentCode_Display, 
			ag.wCName AS wDnAgentCName, 
			ag.wLineGrp,
			mc.wCustCName AS wBorrower, 
			DATEADD(DAY, wCreditDay-1, CONVERT(DATE, wCheckOutDateTime)) AS wDueDate,
			iou.wCurrCode AS wCurrCode, 
			iou.wSettleCurrCode AS wSettleCurrCode, 
			CONVERT(DECIMAL(18,4), (iou.wAmount / 10000)) AS wAmount,        
		 	CONVERT(DECIMAL(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(DATEDIFF(DAY, CONVERT(DATE, wCheckOutDateTime), @sCutOffDate)) + 1-wCreditDay AS wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) AS wTranGroup,
			iou.wAgentCodeInRoll, 
			m2.wAgentCode AS wAgentRoll, 
			m2.wCName AS wAgentRollCName, 
			iou.wOrgDate, 
			iou.wCreditDay,
			DATEDIFF(DAY, CONVERT(DATE, iou.wCheckOutDateTime), @sCurrentDate) + 1 AS wPassDays, 
			CONVERT(DECIMAL(18,4), iou.wPenaltyRate) AS wPenaltyRate, 
			usr.wCName AS wUpdateUser,
			usr.wUsrId,
			lk.wTitle AS wSiteCName,
			iou.wType,
			iou.wSite, 
			iou.wFxRate,
			iou.wInputDateTime,
			iou.wLoanDateTime,
			iou.wCheckOutDateTime,
			iou.wBetLocation, 
			iou.wOperateRefNo,
			(CASE WHEN @sOpNewDbFlow='Y' THEN CAST(NULL AS CHAR(1)) ELSE eo.wStatus END)AS wStatus,
			iou.wForeignTourNo ,
			CONVERT(DECIMAL(18,4), (iou.wAmountForeign / 10000)) AS wAmountForeign
		FROM			
			eSpecialIOUTran iou		
		INNER JOIN mCompany comp
			ON iou.wCompNo = comp.wCompNo
		INNER JOIN dbo.mCage mca 
			ON iou.wCageCodeIn = mca.wCageCodeIn
		INNER JOIN #sTmpLevelList v
			ON v.wAgentCodeIn = iou.wAgentCodeIn
		INNER JOIN mAgent ag
			ON ag.wAgentCodeIn = v.wAgentCodeIn
		LEFT JOIN mAgent ag2
			ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		LEFT JOIN mLookUp lk
			ON lk.wCode = iou.wSite
			AND lk.wType IN ( 'IOUSITE', 'F_GAMESITE' )
		LEFT JOIN mUsr usr
			ON iou.wUpdBy = usr.RowID
		LEFT JOIN #sAfterRtnList ir
			ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN mAgent m2
			ON m2.wAgentCodeIn = iou.wAgentCodeInRoll
			AND iou.wAgentCodeIn <> iou.wAgentCodeInRoll
		LEFT JOIN mCustomer mc
			ON mc.RowID = iou.wCustomerRid
		LEFT JOIN eOperateTran eo
			ON eo.wRefNo = iou.wOperateRefNo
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
				ag.wLineGrp = @pLineGrp
				OR ag.wViewGrp = @pLineGrp --20170505  R#30577 加上wLineGrp處理
				)
			AND	
				((DATEDIFF(DAY, CONVERT(DATE,  ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) > 
				(CASE WHEN @pShowOverDueOnly = 'N' THEN 
					((DATEDIFF(DAY, CONVERT(DATE,  ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 ELSE 0 END))
			AND 
				(@pOverDueDays IS NULL OR (DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND
				((@pType = 'F' AND lk.wType IN ('IOUSITE','F_GAMESITE') AND lk.wActive='Y' AND iou.wType='F') OR iou.wType=@pType)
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
    		dbo.fnIOUTranGroup(iou.wTranType), 
			ag.wSort1,
			ag.wSort2,
			ag.wSort3, 
			iou.wCurDateTime
   END

	SELECT 
		rpt.RowID, 
		rpt.wDate, 
		rpt.wCurDateTime, 
		rpt.wCName,
		short.wTitle AS wCName_LANG, 
		rpt.wCompCName, 
		comp.wTitle AS wCompCName_TT,
		rpt.wCageCName, 
		cage.wTitle AS wCageCName_TT,
		rpt.wRefNo, 
		rpt.wTranType,
		rpt.wIOUType, 
		rpt.wAgentCodeIn, 
		rpt.wAgentCode, 
		rpt.wAgentCName, 
		rpt.wAgentCode_Display, 
		rpt.wDnAgentCode,
		rpt.wDnAgentCName, 
		rpt.wDnAgentCode_Display, 
		rpt.wLineGrp, 
		rpt.wBorrower, 
		rpt.wDueDate, 
		rpt.wCurrCode,
		curr.wTitle AS wCurrCode_LANG,
		rpt.wSettleCurrCode, 
		curr2.wTitle AS wSettleCurrCode_LANG,
		rpt.wAmount, 
		rpt.wOutstanding, 
		rpt.wOverdueDay, 
		rpt.wRemark, 
		rpt.wTranGroup,
		rpt.wAgentCodeInRoll, 
		rpt.wAgentRoll, 
		rpt.wAgentRollCName, 
		rpt.wOrgDate, 
		rpt.wCreditDay, 
		rpt.wPassDays,
		rpt.wPenaltyRate, 
		rpt.wUpdateUser, 
		rpt.wUsrId, 
		rpt.wSiteCName, 
		rpt.wType, 
		rpt.wSite, 
		rpt.wFxRate,
		rpt.wInputDateTime, 
		rpt.wLoanDateTime, 
		rpt.wCheckOutDateTime, 
		rpt.wBetLocation, 
		rpt.wOperateRefNo, 
		rpt.wStatus,
		rpt.wForeignTourNo, 
		rpt.AmountForeign 
	FROM 
		#SpecialMarkertmp rpt
	LEFT JOIN mLookUpLang curr ON curr.wType = 'TT_CURRENCY' AND curr.wCode = rpt.wCurrCode AND curr.wLang = @pLang
	LEFT JOIN mLookUpLang curr2 ON curr2.wType = 'TT_CURRENCY' AND curr2.wCode = rpt.wSettleCurrCode AND curr2.wLang = @pLang
	LEFT JOIN mLookUpLang short ON short.wType = 'TT_COMP' AND short.wCode = rpt.wCompNo AND short.wLang = @pLang 
	LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = rpt.wCompNo AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = rpt.wCageCodeIn AND cage.wLang = @pLang
 
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL 
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END