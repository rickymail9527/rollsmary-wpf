SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptSplitIOUPenaltyStatus]
(
	/*
		exec spq.GetRptIOUPenaltyStatus '', '2017', '01', '', '', 'IOU', 'N','N'
		OP#36164,系統拆息及天期差額收益報表修改
		Remark:參考sp：spq.GetRptIOUPenaltyStatus

		計算天數(解凍日期)和天數(截數日期)的計算法方法
		起始日定義：
		如果罰息日期<週期開始日期 = 週期開始日期
		如果罰息日期>週期開始日期 = 罰息日期

		-----------------------------------------------------------

		解凍日期的起始日定義：
		如果起始日<凍結日期 = 凍結日期
		如果起始日>凍結日期 = 起始日


		解凍日期的結束日定義:
		如果解凍日期<週期結束日期 = 解凍日期
		如果解凍日期>週期結束日期 = 週期結束日期


		天數(解凍日期) ： 
		如果解凍日期是NULL,直接顯示0
		解凍日期的結束日 - 解凍日期的起始日 （最大31）

		-----------------------------------------------------------

		截數日期的起始日定義：跟 解凍日期的起始日定義 一樣
		如果起始日<凍結日期 = 凍結日期
		如果起始日>凍結日期 = 起始日

		截數日期的結束日定義:
		如果截數日期<週期結束日期 = 截數日期
		如果截數日期>週期結束日期 = 週期結束日期

		天數(截數日期) ： 截數日期的結束日 - 截數日期的起始日 （最大31）
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4), 
	@pMonth VARCHAR(2),
	@pFromDate DATE,
	@pToDate DATE,
	@pCutOffDate DATE, --截數日期(預視功能)
	@pShowPenaltyOpt VARCHAR(10),		-- ALL(累計罰息記錄)/BFMTH(前欠罰息記錄)/CURMTH(本月罰息記錄)
	@pLineGrp NVARCHAR(10),         -- 線組
	@pShowLineGrp NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pMType VARCHAR(10),			-- IOU =Month End IOU, F=海外, Y=營運
	@pShowSubLevel VARCHAR(1),		-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pIsShowRtn VARCHAR(1),		--Y/N 顯示歸還資料
	@pIncludeInactiveAccount VARCHAR(1), --連不活躍戶口
	@pPreviewSettle VARCHAR(1) --Y/N 預視月結
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- use for generate class mode at wcf    
	 /*  
	 DECLARE @sPenalty Table
     (
		wRecType VARCHAR(1), --記錄類型H/D
		wDetailType VARCHAR(10), --LVLAGENT(戶口)/SETTLEINFO(歸還資料)/FREEZE(凍結折算明細)
		wPenaltyRID BIGINT,
		--wAgentCodeIn VARCHAR(14),
		--wRollSource VARCHAR(15),
		--wLocationGrp VARCHAR(15),

		wCompLocation VARCHAR(50), --地區
		wCurrCode VARCHAR(3), --貨幣
		
		wShareGrp NVARCHAR(20), --線組
		wAgentCode_Display NVARCHAR(30), --戶口
		wAgentCName NVARCHAR(50), --戶口姓名
		wRefNo VARCHAR(15), --單號碼
		wCreateDate DATE, --開單日期
		wCreditDays INT, --天期
		wPenaltyRate NUMERIC(18,4), --息率
		wIOUAmount10k NUMERIC(18,4), --金額(萬)
		wPenaltyStartDate DATE, --罰息日期
		wLvlPenaltyEndDateNextDate DATE, --起始日(扣除天期差日期)
		wRemainAmt10k NUMERIC(18,4), --剩餘金額(萬)
		wPenaltyDays INT, --計息日數

		wTotPenalty NUMERIC(18,4), --總利息
		wLvlAgentCode_Old NVARCHAR(20), --上線應收戶口 （屬於wRecType='D',wDetailType='LVLAGENT'）
		wLvlPenalty NUMERIC(18,4), --上線應收罰息  （屬於wRecType='D',wDetailType='LVLAGENT'）
		wCompanyPenalty NUMERIC(18,4), --公司應收罰息
		wRtnPenalty NUMERIC(18,4), --已還罰息
		wCurMthRtnPenalty NUMERIC(18,4), --本月已還罰息
		wRemainPenalty NUMERIC(18,4), --未還罰息
		wYearMth VARCHAR(6), --罰息期
		--wYearMthStartDate DATE, --罰息月份的賬房開始日期
		--wYearMthEndDate DATE, --罰息月份的賬房結束日期

		wSettleRID BIGINT, --只用於歸還資料排序 （屬於wRecType='D',wDetailType='SETTLEINFO'）
		wSettleDate DATE, --歸還資料的日期 （屬於wRecType='D',wDetailType='SETTLEINFO'）
		wSettleAmt NUMERIC(18,4), --歸還資料的金額 （屬於wRecType='D',wDetailType='SETTLEINFO'）
		wRemark NVARCHAR(1000), --歸還資料的備註 （屬於wRecType='D',wDetailType='SETTLEINFO'）

		--個人化天期折算明細(其實就是直接授信的信息)
		--wDirectCredit_AgentCodeIn VARCHAR(14), --直接授信戶口
		--wDirectCredit_AgentCode_Old NVARCHAR(20), --直接授信戶口編號
		wDirectCredit_DiffPenaltyDay INT, --天期相差
		wDirectCredit_Penalty  NUMERIC(18,4), --天期收益
		wDirectCredit_AgentCode_Display NVARCHAR(30), --收益戶口
		wDirectCredit_CreditDays INT, --收益戶口簽碼天期

		--（屬於wRecType='D',wDetailType='FREEZE'）
		--wFreezeAgentCodeIn VARCHAR(14),--凍結戶口
		wFreezeAgentCode_Display NVARCHAR(30),--凍結戶口  
		wFreezeAgentCName NVARCHAR(50), --凍結戶口姓名 
		wFreezeStartDate DATE, --凍結日期
		wFreezeAmt10k NUMERIC(18,6), --原凍結金額
		wFreezeSettleAmt10k NUMERIC(18,6), --歸還金額
		wFreezeRemainAmt10k NUMERIC(18,6), ----剩餘凍結金額
		wFreezeAgentPenaltyAmt NUMERIC(18,6), --當月利息歸凍結戶口
		wFreezeEndDate DATE, --解凍日期
		wFreezeCutOffDate DATE, --截數日期(當月最後一日)
		wUnFreezeDays INT, --天期(解凍日期)
		wFreezeCutOffDays INT --天期(截數日期)
    );
    SELECT * FROM @sPenalty   
	RETURN
	--*/

	DECLARE @sRecIndex INT = 1, 
			@sRecCount INT = 0,  
			@sLocation VARCHAR(50),
			@sLocationGrp VARCHAR(15);

	CREATE TABLE #sPenalty
    (
		wRecType VARCHAR(1), --記錄類型H/D
		wDetailType VARCHAR(10), --LVLAGENT(戶口)/SETTLEINFO(歸還資料)/FREEZE(凍結折算明細)
		wPenaltyRID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wRollSource VARCHAR(15),
		wLocationGrp VARCHAR(15),

		wCompLocation VARCHAR(50), --地區
		wCurrCode VARCHAR(3), --貨幣
		
		wShareGrp NVARCHAR(20), --線組
		wAgentCode_Display NVARCHAR(30), --戶口
		wAgentCName NVARCHAR(50), --戶口姓名
		wRefNo VARCHAR(15), --單號碼
		wCreateDate DATE, --開單日期
		wCreditDays INT, --天期
		wPenaltyRate NUMERIC(18,4), --息率
		wIOUAmount10k NUMERIC(18,4), --金額(萬)
		wPenaltyStartDate DATE, --罰息日期
		wLvlPenaltyEndDateNextDate DATE, --起始日(扣除天期差日期)
		wRemainAmt10k NUMERIC(18,4), --剩餘金額(萬)
		wPenaltyDays INT, --計息日數

		wTotPenalty NUMERIC(18,4), --總利息
		wLvlAgentCode_Old NVARCHAR(20), --上線應收戶口 （屬於wRecType='D',wDetailType='LVLAGENT'）
		wLvlPenalty NUMERIC(18,4), --上線應收罰息  （屬於wRecType='D',wDetailType='LVLAGENT'）
		wCompanyPenalty NUMERIC(18,4), --公司應收罰息
		wRtnPenalty NUMERIC(18,4), --已還罰息
		wCurMthRtnPenalty NUMERIC(18,4), --本月已還罰息
		wRemainPenalty NUMERIC(18,4), --未還罰息
		wYearMth VARCHAR(6), --罰息期
		wYearMthStartDate DATE, --罰息月份的賬房開始日期
		wYearMthEndDate DATE, --罰息月份的賬房結束日期

		wSettleRID BIGINT, --只用於歸還資料排序 （屬於wRecType='D',wDetailType='SETTLEINFO'）
		wSettleDate DATE, --歸還資料的日期 （屬於wRecType='D',wDetailType='SETTLEINFO'）
		wSettleAmt NUMERIC(18,4), --歸還資料的金額 （屬於wRecType='D',wDetailType='SETTLEINFO'）
		wRemark NVARCHAR(1000), --歸還資料的備註 （屬於wRecType='D',wDetailType='SETTLEINFO'）

		--個人化天期折算明細(其實就是直接授信的信息)
		wDirectCredit_AgentCodeIn VARCHAR(14), --直接授信戶口
		wDirectCredit_AgentCode_Old NVARCHAR(20), --直接授信戶口編號
		wDirectCredit_DiffPenaltyDay INT, --天期相差
		wDirectCredit_Penalty  NUMERIC(18,4), --天期收益
		wDirectCredit_AgentCode_Display NVARCHAR(30), --收益戶口
		wDirectCredit_CreditDays INT, --收益戶口簽碼天期

		--（屬於wRecType='D',wDetailType='FREEZE'）
		wFreezeAgentCodeIn VARCHAR(14),--凍結戶口
		wFreezeAgentCode_Display NVARCHAR(30),--凍結戶口  
		wFreezeAgentCName NVARCHAR(50), --凍結戶口姓名 
		wFreezeStartDate DATE, --凍結日期
		wFreezeAmt10k NUMERIC(18,6), --原凍結金額
		wFreezeSettleAmt10k NUMERIC(18,6), --歸還金額
		wFreezeRemainAmt10k NUMERIC(18,6), ----剩餘凍結金額
		wFreezeAgentPenaltyAmt NUMERIC(18,6), --當月利息歸凍結戶口
		wFreezeEndDate DATE, --解凍日期
		wFreezeCutOffDate DATE, --截數日期(當月最後一日)
		wUnFreezeDays INT, --天期(解凍日期)
		wFreezeCutOffDays INT --天期(截數日期)
    );
	CREATE INDEX index_key ON #sPenalty(wPenaltyRID,wRecType,wDetailType)

	CREATE TABLE #sIOUPenaltyDtl(
		wPenaltyRID			BIGINT,
		wPenaltyDtlRID		BIGINT,
		wPenaltyStartDate   DATE,
		wPenaltyRate	    NUMERIC(18,4),
		wAgentCodeIn		VARCHAR(14),
		wShareGrp			NVARCHAR(20),
		wAgentCode_Display	NVARCHAR(60),
		wAgentName			NVARCHAR(60),
		wYearMthStartDate	DATE, --罰息月份的賬房開始日期
		wYearMthEndDate     DATE  --罰息月份的賬房結束日期
	)
	CREATE INDEX index_all ON #sIOUPenaltyDtl(wPenaltyRID,wPenaltyDtlRID)

	CREATE TABLE #sFreezePenalty(
		wPenaltyRID BIGINT,
		wFreezeAgentCodeIn VARCHAR(14),
		wFreezeAgentCode_Old NVARCHAR(20),
		wFreezeAgentCode_Display NVARCHAR(30),--凍結戶口 
		wFreezeAgentCName NVARCHAR(50), --凍結戶口姓名 
		wFreezeStartDate DATE, --凍結日期
		wFreezeAmt10k NUMERIC(18,6), --原凍結金額
		wFreezeSettleAmt10k NUMERIC(18,6), --歸還金額
		wFreezeRemainAmt10k NUMERIC(18,6), ----剩餘凍結金額
		wFreezeAgentPenaltyAmt NUMERIC(18,6), --當月利息歸凍結戶口
		wFreezeEndDate DATE, --解凍日期
		wFreezeCutOffDate DATE, --截數日期(當月最後一日)
		wUnFreezeDays INT, --天期(解凍日期)
		wFreezeCutOffDays INT --天期(截數日期)
	)

	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp NVARCHAR(10)
    );

	CREATE TABLE #sExcludeLineGrp (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	INSERT INTO #sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM [SUNERP].[dbo].[fnAgentCreditControlUpDownOtherLineList]()

	CREATE TABLE #sIOUPenaltyList (
		wPenaltyRID			BIGINT,
		wAgentCodeIn		VARCHAR(14),
		wShareGrp			NVARCHAR(20),
		wAgentCode_Display	NVARCHAR(60),
		wAgentName			NVARCHAR(60),
		wCurPenalty			NUMERIC(30, 4),
		wSettleAmt			NUMERIC(30, 4),
		wCurMthSettleAmt	NUMERIC(30, 4),
		wYearMthStartDate   DATE, --罰息月份賬房的開始日期
		wYearMthEndDate		DATE  --罰息月份賬房的結束日期
	)
    
	CREATE TABLE #sDirectCreditAccAgentList(
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX index_AgentCodeIn ON #sDirectCreditAccAgentList(wAgentCodeIn)

	CREATE TABLE #sAllDirectCreditAccList(
		wAgentCodeIn VARCHAR(14),
		wAgentType VARCHAR(20) --用於跟mCreditDaySet mapping
	)
	CREATE INDEX index_AgentCodeIn ON #sAllDirectCreditAccList(wAgentCodeIn)

	CREATE TABLE #sDirectCreditIOUPenaltySet(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3),
		wRollSource VARCHAR(15),
		wCreditDay INT
	)

	CREATE TABLE #sLocationGrpList(
		wRowNum INT IDENTITY(1,1),
		wLocation VARCHAR(50),
		wLocationGrp VARCHAR(15)
	)

	CREATE TABLE #sIOUPenaltySet_Global(
		wLocation VARCHAR(50),
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3),
		wRollSource VARCHAR(15)
	)
	CREATE INDEX index_all ON #sIOUPenaltySet_Global(wLocation,wLocationGrp,wCurrCode,wRollSource)

	CREATE TABLE #sIOUPenaltySet(
		wCompNo INT,
		wCurDateTime DATETIME2(7),
		wAgentCodeIn_Group VARCHAR(14),
		wAgentCodeIn_Share VARCHAR(14),
		wCreditDay_Share INT,
		wAgentCodeIn VARCHAR(14),
		wCreditDay INT,
		wType CHAR(1),
		wCurrCode VARCHAR(3),
		wRollSource VARCHAR(15),
		wLocationGrp VARCHAR(15)
	)
	CREATE INDEX index_all ON #sIOUPenaltySet(wLocationGrp,wCurrCode,wRollSource)

	DECLARE @sRollSource TABLE(
		wRollSource VARCHAR(15)
	)
    
	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	DECLARE @sInclude SMALLINT, 
	        @sYearMth VARCHAR(6),
	        @sCutOffDate DATETIME, 
			@sBase INT

	IF @pYear <> '' AND @pMonth <> ''
	BEGIN
		SET @sYearMth = @pYear + @pMonth;
	END
	ELSE
	BEGIN
		---------------------------------------------------------------------------------------------------	
		--參考：[spq].[GetRptMarkerTran]
		-- Get AgentLevel List
		DECLARE @sDefaultMainCompNo INT,
			    @sDefaultMainCage VARCHAR(14),
		        @sCompShiftDate DATETIME

		SET @sDefaultMainCompNo = 95
		SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
		Select @sYearMth = wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
		if (@sYearMth IS NULL) begin
			SET @sCompShiftDate = (Select max(wDate) from dbo.eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And wComplete=0)
			SELECT @sYearMth=wYear+wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
		END
	END
	
	----

	SET @sCutOffDate = ISNULL(@pCutOffDate,CONVERT(DATE, GETDATE()));
	SET @sBase = 10000;
	--------------------------------------------------------------------------------------
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '') WHERE wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
	--------------------------------------------------------------------------------------

	------- SHR_MODE ---------------------------------------------------------------------
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
    
	--參考[spq].[GetRptMarkerTran] 單一/下線
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		Insert into #sTmpLevelList
			SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
			FROM dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'N', '', @pAgentCodeIn, '0', 'Y') vs 
				LEFT JOIN dbo.mAgent ag ON ag.wAgentCodeIn=vs.wAgentCodeIn
			WHERE
				((@pShowSubLevel = 'N' AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn AND vs.wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') AND vs.wLvlAgentCodeIn = @pAgentCodeIn))
	END
	ELSE
	BEGIN
		--INSERT INTO #sTmpLevelList SELECT @pAgentCodeIn as wAgentCodeIn, @pAgentCodeIn as wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
		IF (@pAgentCodeIn = '') 
		BEGIN
			Insert #sTmpLevelList 
				SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel FROM dbo.mAgentLevel vs
				WHERE (vs.wEffectYearMth <= @sYearMth AND (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) AND
						((@pShowSubLevel = 'N' AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		END
		ELSE 
		BEGIN
			Insert into #sTmpLevelList
			SELECT wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
			FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
			WHERE
				((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') AND wLvlAgentCodeIn = @pAgentCodeIn))
		END
	END

	IF ISNULL(@pYear,'') <> '' AND ISNULL(@pMonth,'') <> ''
	BEGIN
		;WITH cteAllIOUPenalty AS(
			SELECT RowID, wMType, wPeriodCodeIn, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wCurPenalty, wStatus, wIOURid, wCurDateTime, wCompNo FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wMType, wPeriodCodeIn, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wCurPenalty, wStatus, wIOURid, wCurDateTime, wCompNo FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		),cteAllIOUPenaltySettle AS(
			SELECT wPenaltyRID, wAmount, wSettleRID, wMType FROM dbo.eIOUPenaltySettle AS eips
			UNION ALL
			SELECT wPenaltyRID, wAmount, wSettleRID, wMType FROM arch.vwIOUPenaltySettle AS vips
		),cteTmpIOUSettleList AS(
			SELECT bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt, SUM(IIF(p.wYear = @pYear AND p.wMonth = @pMonth,bs.wAmount,0)) AS wCurMthTotSetAmt 
			FROM cteAllIOUPenaltySettle bs 
			INNER JOIN cteAllIOUPenalty m ON bs.wSettleRID = m.RowID AND m.wMType = @pMType 
			INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = m.wPeriodCodeIn 					
			WHERE (p.wYear < @pYear Or (p.wYear = @pYear AND p.wMonth <=@pMonth))				
				AND (@pAgentCodeIn = '' or m.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) ) 
				AND bs.wMType = @pMType 
			GROUP BY bs.wPenaltyRID
		),cteAllSpecialIOUTran AS (
			SELECT RowID, wCustomerRid, wSite FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCustomerRid, wSite  FROM arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO #sIOUPenaltyList (wPenaltyRID, wAgentCodeIn, wShareGrp, wAgentCode_Display, wAgentName, wCurPenalty, wSettleAmt, wCurMthSettleAmt, wYearMthStartDate, wYearMthEndDate)		
		SELECT caip.RowID as wPenaltyRID, caip.wAgentCodeIn, IIF(ag.wShareGrp IS NULL,'',CONCAT('(',ag.wShareGrp,')')), ag.wAgentCode_Display, ISNULL(ag.wCName,'') AS wAgentName, caip.wCurPenalty, ISNULL(s.wTotSetAmt,0), ISNULL(s.wCurMthTotSetAmt,0), p.wStartDate, p.wEndDate
		FROM dbo.mSettlePeriod p 
		INNER JOIN cteAllIOUPenalty caip ON caip.wPeriodCodeIn = p.wPeriodCodeIn 				
		INNER JOIN dbo.mAgent ag ON ag.wAgentCodeIn = caip.wAgentCodeIn
		LEFT JOIN @sLineGrpLst g ON g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
		LEFT JOIN #sExcludeLineGrp filLineGrp ON ag.wLineGrp = filLineGrp.wLineGrp --參考sp:spq.GetCreditControlAgentListV4,OP#35278
		LEFT JOIN cteTmpIOUSettleList s ON s.wPenaltyRID = caip.RowID
		LEFT JOIN cteAllSpecialIOUTran spec ON spec.RowID = caip.wIOURid	
		LEFT JOIN dbo.mLookUp lk ON spec.wSite = lk.wCode
		WHERE caip.wActionType = '' AND 
				caip.wDisable_Current <> 1 AND 
				caip.wDisable_Permanent <> 1 AND
				(@pAgentCodeIn = '' or ag.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList)) AND
				(
					((p.wYear < @pYear OR (p.wYear = @pYear AND p.wMonth <= @pMonth)) AND @pShowPenaltyOpt = 'ALL') OR
                    ((p.wYear < @pYear OR (p.wYear = @pYear AND p.wMonth < @pMonth)) AND @pShowPenaltyOpt = 'BFMTH') OR
					(p.wYear = @pYear AND p.wMonth = @pMonth AND @pShowPenaltyOpt = 'CURMTH')
				) AND
				ISNULL(caip.wCurPenalty,0) <> 0 AND
				((@sInclude=0 AND g.wLineGrp is null) or (@sInclude=1 AND g.wLineGrp is not null)) AND
				(@pShowLineGrp='' or ag.wLineGrp = @pShowLineGrp) AND-- filter Show LineGrp 
				caip.wMType = @pMType AND	
				(ag.wStatus='A' OR @pIncludeInactiveAccount='Y') AND
                ((ISNULL(caip.wCurPenalty,0) - ISNULL(s.wTotSetAmt,0)) <> 0 OR (p.wYear = @pYear AND p.wMonth = @pMonth) OR s.wCurMthTotSetAmt > 0) AND--本月要顯示已經歸還的罰息  和 本月有歸還罰息對應的罰息也需要顯示
				(ISNULL(spec.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE')) AND
				( --參考sp:spq.GetCreditControlAgentListV4,OP#35278
				  (ag.wLineGrp = 'Q' AND caip.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)) OR 
				  (ag.wLineGrp = 'R' AND caip.wCompNo != 29) OR
				  (filLineGrp.wLineGrp IS NULL And ag.wLineGrp NOT IN ('Q','R'))
				)
		GROUP BY caip.RowID, caip.wAgentCodeIn, IIF(ag.wShareGrp IS NULL,'',CONCAT('(',ag.wShareGrp,')')), ag.wAgentCode_Display, ag.wCName, caip.wCurPenalty, s.wTotSetAmt, s.wCurMthTotSetAmt, p.wStartDate, p.wEndDate

		;WITH cteAllIOUPenalty AS (
			SELECT wRefNo, wYearMth, RowID, wCreateDate, wAmount, wPenaltyStartDate, wRemainAmt, wCreditDays, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurrCode FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			UNION ALL
			SELECT wRefNo, wYearMth, RowID, wCreateDate, wAmount, wPenaltyStartDate, wRemainAmt, wCreditDays, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurrCode FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		)
		INSERT INTO #sPenalty
		(
			wRecType,
			wDetailType,
			wPenaltyRID,
			wAgentCodeIn,
			wRollSource,
			wLocationGrp,
			wCompLocation,
			wCurrCode,
			wShareGrp,
			wAgentCode_Display,
			wAgentCName,
			wRefNo,
			wCreateDate,
			wCreditDays,
			wPenaltyRate,
			wIOUAmount10k,
			wPenaltyStartDate,
			wLvlPenaltyEndDateNextDate,
			wRemainAmt10k,
			wPenaltyDays,
			wTotPenalty,
			wLvlAgentCode_Old,
			wLvlPenalty,
			wCompanyPenalty,
			wRtnPenalty,
			wCurMthRtnPenalty,
			wRemainPenalty,
			wYearMth,
			wYearMthStartDate,
			wYearMthEndDate,
			wSettleRID,
			wSettleDate,
			wSettleAmt,
			wRemark,
			wDirectCredit_AgentCodeIn,
			wDirectCredit_AgentCode_Old,
			wDirectCredit_DiffPenaltyDay,
			wDirectCredit_Penalty,
			wDirectCredit_AgentCode_Display,
			wDirectCredit_CreditDays,

			wFreezeAgentCodeIn,
			wFreezeAgentCode_Display,
			wFreezeAgentCName, 
			wFreezeStartDate,
			wFreezeAmt10k,
			wFreezeSettleAmt10k,
			wFreezeRemainAmt10k,
			wFreezeAgentPenaltyAmt, 
			wFreezeEndDate,
			wFreezeCutOffDate,
			wUnFreezeDays,
			wFreezeCutOffDays
		)
		SELECT 'H',
				'',
				s.RowID,
				i.wAgentCodeIn,
				'',
				'',		
				'',
				s.wCurrCode,
				i.wShareGrp, 
				ISNULL(i.wAgentCode_Display,'') as wAgentCode_Display, 
				ISNULL(i.wAgentName,'') as wAgentName, 
				s.wRefNo, 
				s.wCreateDate,
				s.wCreditDays,
				s.wPenaltyRate * 10,
				s.wAmount/@sBase,
				s.wPenaltyStartDate,
				NULL,
				(s.wRemainAmt/@sBase) as wRemainAmt,
				s.wPenaltyDays,
				s.wCurPenalty,
				NULL,
				0,
				0,
				ISNULL(i.wSettleAmt,0),
				ISNULL(i.wCurMthSettleAmt,0),
				(s.wCurPenalty - ISNULL(i.wSettleAmt,0)),
				s.wYearMth,
				i.wYearMthStartDate,
				i.wYearMthEndDate,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				0,
				0,
				NULL,
				0,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL
		FROM #sIOUPenaltyList i 
		INNER JOIN cteAllIOUPenalty s ON s.RowID = i.wPenaltyRID

		IF @pIsShowRtn = 'Y'
		BEGIN
			--顯示歸還資料(只Show pass入來的wYearMth對應的月份)
			;WITH cteAllIOUPenalty AS(
				SELECT RowID, wCurDateTime, wRemark, wPeriodCodeIn, wActionType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
				UNION ALL
				SELECT RowID, wCurDateTime, wRemark, wPeriodCodeIn, wActionType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
			),cteAllIOUPenaltySettle AS(
				SELECT wPenaltyRID, wSettleRID, wAmount, wCurrCode FROM dbo.eIOUPenaltySettle AS eips WITH (NOLOCK)
				UNION ALL
				SELECT wPenaltyRID, wSettleRID, wAmount, wCurrCode FROM arch.vwIOUPenaltySettle AS vips WITH (NOLOCK)
			)
			INSERT INTO #sPenalty
			(
				wRecType,
				wDetailType,
				wPenaltyRID,
				wAgentCodeIn,
				wRollSource,
				wLocationGrp,
				wCompLocation,
				wCurrCode,
				wShareGrp,
				wAgentCode_Display,
				wAgentCName,
				wRefNo,
				wCreateDate,
				wCreditDays,
				wPenaltyRate,
				wIOUAmount10k,
				wPenaltyStartDate,
				wLvlPenaltyEndDateNextDate,
				wRemainAmt10k,
				wPenaltyDays,
				wTotPenalty,
				wLvlAgentCode_Old,
				wLvlPenalty,
				wCompanyPenalty,
				wRtnPenalty,
				wCurMthRtnPenalty,
				wRemainPenalty,
				wYearMth,
				wYearMthStartDate,
				wYearMthEndDate,
				wSettleRID,
				wSettleDate,
				wSettleAmt,
				wRemark,
				wDirectCredit_DiffPenaltyDay,
				wDirectCredit_Penalty,
				wDirectCredit_AgentCode_Display,
				wDirectCredit_CreditDays,

				wFreezeAgentCodeIn,
				wFreezeAgentCode_Display,
				wFreezeAgentCName, 
				wFreezeStartDate,
				wFreezeAmt10k,
				wFreezeSettleAmt10k,
				wFreezeRemainAmt10k,
				wFreezeAgentPenaltyAmt, 
				wFreezeEndDate,
				wFreezeCutOffDate,
				wUnFreezeDays,
				wFreezeCutOffDays
			)
			SELECT 'D',
					'SETTLEINFO',
					bs.wPenaltyRID,
					NULL, 
					NULL,
					NULL,
					NULL, 
					NULL, 
					NULL, 
					NULL,
					NULL, 
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					bs.wSettleRID,
					CONVERT(DATE,s.wCurDateTime),
					bs.wAmount * -1,
					s.wRemark,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL,
					NULL
			FROM cteAllIOUPenalty s
			INNER JOIN cteAllIOUPenaltySettle bs ON bs.wSettleRID = s.RowID 
			INNER JOIN #sIOUPenaltyList sipl ON sipl.wPenaltyRID = bs.wPenaltyRID
			LEFT JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = s.wPeriodCodeIn
			WHERE s.wActionType <> '' AND 
				  msp.wYear = @pYear AND --只Show pass入來的wYearMth對應的月份
				  msp.wMonth = @pMonth
		END
	END
	ELSE 
	BEGIN
		;WITH cteAllIOUPenalty AS (
			SELECT RowID, wDisable_Permanent, wDisable_Current, wRefNo, wYearMth, wCreateDate, wPenaltyStartDate, wCreditDays, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurrCode, wIOURid, wMType, wActionType,wAgentCodeIn,wStatus,wDate,wPeriodCodeIn,wCurDateTime,wCompNo FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wDisable_Permanent, wDisable_Current, wRefNo, wYearMth, wCreateDate, wPenaltyStartDate, wCreditDays, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurrCode, wIOURid, wMType, wActionType,wAgentCodeIn,wStatus,wDate,wPeriodCodeIn,wCurDateTime,wCompNo FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		),cteAllIOUPenaltyDtl AS (
			SELECT eipd.RowID, eipd.wPenaltyRID, eipd.wDate, eipd.wPenaltyDays, eipd.wCurPenalty, eipd.wStatus, eipd.wType FROM dbo.eIOUPenaltyDtl eipd
			UNION ALL
			SELECT vipd.RowID, vipd.wPenaltyRID, vipd.wDate, vipd.wPenaltyDays, vipd.wCurPenalty, vipd.wStatus, vipd.wType FROM arch.vwIOUPenaltyDtl vipd 
		),cteAllIOUPenaltyAgentDtlTran AS(
			SELECT eipadt.RowID, eipadt.wPenaltyDtlRID, eipadt.wPenaltySettleRID, eipadt.wFreezeDtlRID, eipadt.wAmount, eipadt.wType FROM dbo.eIOUPenaltyAgentDtlTran eipadt
			UNION ALL
			SELECT vipadt.RowID, vipadt.wPenaltyDtlRID, vipadt.wPenaltySettleRID, vipadt.wFreezeDtlRID, vipadt.wAmount,vipadt.wType FROM arch.vwIOUPenaltyAgentDtlTran  vipadt
		),cteAllSpecialIOUTran AS (
			SELECT RowID, wCustomerRid, wSite FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCustomerRid, wSite  FROM arch.vwSpecialIOUTran AS vsit
		),cteDateRangePenaltyRtnlist AS(
			--時間範圍之內的歸還記錄對應的罰息記錄都要show
			SELECT caipad.wPenaltyDtlRID
			FROM cteAllIOUPenaltyAgentDtlTran caipad
			INNER JOIN cteAllIOUPenalty caip ON caip.RowID = caipad.wPenaltySettleRID
			WHERE caipad.wType = 'ADJ' AND
				 (@pFromDate IS NULL OR caip.wDate >= @pFromDate) AND
				 (@pToDate IS NULL OR caip.wDate <= @pToDate)
			GROUP BY caipad.wPenaltyDtlRID
		)
		INSERT INTO #sIOUPenaltyDtl
		(
		    wPenaltyRID,
		    wPenaltyDtlRID,
		    wPenaltyStartDate,
		    wPenaltyRate,
		    wAgentCodeIn,
		    wShareGrp,
		    wAgentCode_Display,
		    wAgentName,
			wYearMthStartDate,
			wYearMthEndDate
		)
		SELECT caip.RowID, 
			   caipd.RowID,
			   caip.wPenaltyStartDate,
			   caip.wPenaltyRate,
			   caip.wAgentCodeIn,
			   IIF(ag.wShareGrp IS NULL,'',CONCAT('(',ag.wShareGrp,')')),
			   ag.wAgentCode_Display, 
			   ISNULL(ag.wCName,'') as wAgentName,
			   msp.wStartDate,
			   msp.wEndDate
		FROM cteAllIOUPenalty caip
		INNER JOIN cteAllIOUPenaltyDtl caipd ON caipd.wPenaltyRID = caip.RowID AND caipd.wStatus = 'A' AND caipd.wPenaltyDays > 0 AND caipd.wCurPenalty > 0 AND caipd.wType = 'D'
		INNER JOIN dbo.mAgent ag ON ag.wAgentCodeIn = caip.wAgentCodeIn
		LEFT JOIN cteAllSpecialIOUTran spec ON spec.RowID = caip.wIOURid	
		LEFT JOIN dbo.mLookUp lk ON spec.wSite = lk.wCode
		LEFT JOIN @sLineGrpLst g ON g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
		LEFT JOIN #sExcludeLineGrp filLineGrp ON ag.wLineGrp = filLineGrp.wLineGrp --參考sp:spq.GetCreditControlAgentListV4,OP#35278	
		LEFT JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = caip.wPeriodCodeIn
		LEFT JOIN cteDateRangePenaltyRtnlist cdrprl ON cdrprl.wPenaltyDtlRID = caipd.RowID
		WHERE caip.wActionType = '' AND
			  caip.wDisable_Current <> 1 AND 
			  caip.wDisable_Permanent <> 1 AND
			  (@pAgentCodeIn = '' or ag.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList)) AND
			  (
				  (
					(@pFromDate IS NULL OR caipd.wDate >= @pFromDate) AND
					(@pToDate IS NULL OR caipd.wDate <= @pToDate)
				  ) OR
				  cdrprl.wPenaltyDtlRID IS NOT NULL
			  ) AND
			  --(caip.wStatus = 'O' OR caip.wLastSettleDate IS NULL OR caip.wLastSettleDate > @pToDate) AND
			  ((@sInclude=0 AND g.wLineGrp is null) or (@sInclude=1 AND g.wLineGrp is not null)) AND
			  (@pShowLineGrp='' or ag.wLineGrp = @pShowLineGrp) AND-- filter Show LineGrp 
			  caip.wMType = @pMType AND	
			  (ag.wStatus='A' OR @pIncludeInactiveAccount='Y') AND
              (ISNULL(spec.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE')) AND
			  ( --參考sp:spq.GetCreditControlAgentListV4,OP#35278
				  (ag.wLineGrp = 'Q' AND caip.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)) OR 
				  (ag.wLineGrp = 'R' AND caip.wCompNo != 29) OR
				  (filLineGrp.wLineGrp IS NULL And ag.wLineGrp NOT IN ('Q','R'))
				)
		GROUP BY caip.RowID, caipd.RowID, caip.wPenaltyStartDate, caip.wPenaltyRate, caip.wAgentCodeIn, ag.wShareGrp, ag.wAgentCode_Display, ag.wCName, msp.wStartDate, msp.wEndDate

		;WITH cteIOUPenalty AS(
			SELECT spd.wPenaltyRID, spd.wAgentCodeIn, spd.wShareGrp, spd.wAgentCode_Display, spd.wAgentName, spd.wYearMthStartDate, spd.wYearMthEndDate
			FROM #sIOUPenaltyDtl spd
			GROUP BY spd.wPenaltyRID, spd.wAgentCodeIn, spd.wShareGrp, spd.wAgentCode_Display, spd.wAgentName, spd.wYearMthStartDate, spd.wYearMthEndDate
		),cteAllIOUPenalty AS (
			SELECT RowID, wRefNo, wYearMth, wCreateDate, wAmount, wPenaltyStartDate, wRemainAmt, wCreditDays, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurrCode, wIOURid, wMType, wPeriodCodeIn FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wRefNo, wYearMth, wCreateDate, wAmount, wPenaltyStartDate, wRemainAmt, wCreditDays, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurrCode, wIOURid, wMType, wPeriodCodeIn FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		)
		INSERT INTO #sPenalty
		(
			wRecType,
			wDetailType,
			wPenaltyRID,
			wAgentCodeIn,
			wRollSource,
			wLocationGrp,
			wCompLocation,
			wCurrCode,
			wShareGrp,
			wAgentCode_Display,
			wAgentCName,
			wRefNo,
			wCreateDate,
			wCreditDays,
			wPenaltyRate,
			wIOUAmount10k,
			wPenaltyStartDate,
			wLvlPenaltyEndDateNextDate,
			wRemainAmt10k,
			wPenaltyDays,
			wTotPenalty,
			wLvlAgentCode_Old,
			wLvlPenalty,
			wCompanyPenalty,
			wRtnPenalty,
			wCurMthRtnPenalty,
			wRemainPenalty,
			wYearMth,
			wYearMthStartDate,
			wYearMthEndDate,
			wSettleRID,
			wSettleDate,
			wSettleAmt,
			wRemark,
			wDirectCredit_AgentCodeIn,
			wDirectCredit_AgentCode_Old,
			wDirectCredit_DiffPenaltyDay,
			wDirectCredit_Penalty,
			wDirectCredit_AgentCode_Display,
			wDirectCredit_CreditDays,

			wFreezeAgentCodeIn,
			wFreezeAgentCode_Display,
			wFreezeAgentCName, 
			wFreezeStartDate,
			wFreezeAmt10k,
			wFreezeSettleAmt10k,
			wFreezeRemainAmt10k,
			wFreezeAgentPenaltyAmt, 
			wFreezeEndDate,
			wFreezeCutOffDate,
			wUnFreezeDays,
			wFreezeCutOffDays
		)
		SELECT 'H',
				'',
				caip.RowID,
				cip.wAgentCodeIn,
				'',
				'',		
				'',
				caip.wCurrCode,
				cip.wShareGrp, 
				ISNULL(cip.wAgentCode_Display,'') as wAgentCode_Display, 
				ISNULL(cip.wAgentName,'') as wAgentName, 
				caip.wRefNo, 
				caip.wCreateDate,
				caip.wCreditDays,
				caip.wPenaltyRate * 10,
				caip.wAmount/@sBase,
				caip.wPenaltyStartDate,
				NULL,
				(caip.wRemainAmt/@sBase) as wRemainAmt,
				0,
				0,
				NULL,
				0,
				0,
				0,
				NULL, --Date Range不需要顯示本月已還罰息，為NULL
				0,
				caip.wYearMth,
				cip.wYearMthStartDate,
				cip.wYearMthEndDate,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				0,
				0,
				NULL,
				0,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL,
				NULL
		FROM cteIOUPenalty cip 
		INNER JOIN cteAllIOUPenalty caip ON caip.RowID = cip.wPenaltyRID
	END

	--------------------------------------------------------------------------------------
	--更新wCompLocation
	;WITH cteAllIOUTran AS (
		SELECT wRefNo, wCompNo, wRollSource  FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT wRefNo, wCompNo, wRollSource FROM arch.vwIOUTran AS vit
	)
	UPDATE tmp 
	SET tmp.wCompLocation = ISNULL(mc.wLocation,''),
		tmp.wRollSource = ISNULL(iou.wRollSource,''), --發現live有些wRollSource為NULL
		tmp.wLocationGrp = ISNULL(mc.wLocationGrp,'')
	FROM #sPenalty tmp 
	INNER JOIN cteAllIOUTran iou ON tmp.wRefNo =iou.wRefNo
	LEFT JOIN dbo.mCompany mc ON mc.wCompNo =iou.wCompNo
	WHERE tmp.wRecType = 'H'

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wCompNo, wRollSource FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wCompNo, wRollSource FROM arch.vwSpecialIOUTran AS vsit
	)
	UPDATE tmp 
	SET tmp.wCompLocation = ISNULL(mc.wLocation,''),
		tmp.wRollSource = ISNULL(iou.wRollSource,''),  --發現live有些wRollSource為NULL
		tmp.wLocationGrp = ISNULL(mc.wLocationGrp,'')
	FROM #sPenalty tmp 
	INNER JOIN cteAllSpecialIOUTran iou ON tmp.wRefNo = iou.wRefNo
	LEFT JOIN dbo.mCompany mc ON mc.wCompNo = iou.wCompNo
	WHERE tmp.wRecType = 'H'

	;WITH cteAllIOUPenalty AS 
	(
		SELECT RowID, wCompNo FROM dbo.eIOUPenalty AS eip
		UNION ALL
		SELECT RowID, wCompNo FROM arch.vwIOUPenalty AS vip
	)
	UPDATE tmp 
	SET tmp.wCompLocation = ISNULL(mc.wLocation,''),
		tmp.wRollSource = '',
		tmp.wLocationGrp = ISNULL(mc.wLocationGrp,'')
	FROM #sPenalty tmp 
	INNER JOIN cteAllIOUPenalty caip ON tmp.wPenaltyRID = caip.RowID
	LEFT JOIN dbo.mCompany mc ON mc.wCompNo = caip.wCompNo
	WHERE ISNULL(tmp.wRefNo,'') = '' AND
		  tmp.wRecType = 'H'

	--------------------------------------------------------------------------------------
	--拆息
	INSERT INTO @sRollSource
	(
		wRollSource
	)
	VALUES
	(''), --空白，因為看到eIOUTran有wRollSource為NULL的情況
	('CAPITAL'), --股本
	('CAPITAL_M'), --股本M
	('MTHINT'), --月息
	('MTHINT_M'), --月息M
	('MASTER'), --娛樂場額
	('CREDIT'), --批額
	('POKER'), --POKER
	('CIO'), -- 公司U
	('IOU'), --IOU
	('HOLD_STORE'), --凍咭
	('HOLD_COMM'), --HOLD佣出M
	('TIMELY') --及時M

	INSERT INTO #sLocationGrpList
	(	
		wLocation,
		wLocationGrp
	)
	SELECT mc.wLocation,mc.wLocationGrp
	FROM RollsMary.dbo.mCompany mc
	WHERE mc.wStatus = 'A'
	GROUP BY mc.wLocation,mc.wLocationGrp

	SELECT @sRecCount = COUNT(1) FROM #sLocationGrpList

	WHILE(@sRecIndex <= @sRecCount)
	BEGIN
		SELECT @sLocation = slgl.wLocation, @sLocationGrp = slgl.wLocationGrp 
		FROM #sLocationGrpList slgl 
		WHERE slgl.wRowNum = @sRecIndex

		;WITH cteCurrList AS(
			SELECT item AS wCurrCode
			FROM dbo.fnSplit((--2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
						SELECT ',' + mc.wCurrCodeAvailable
						FROM RollsMary.dbo.mCompany mc 
						WHERE mc.wLocationGrp = @sLocationGrp
						FOR XML PATH('')
						), ',')
			WHERE item != ''
			GROUP BY item
		)
		INSERT INTO #sIOUPenaltySet_Global
		(
			wLocation,
			wLocationGrp,
			wCurrCode,
			wRollSource
		)
		SELECT @sLocation, @sLocationGrp, ccl.wCurrCode, srs.wRollSource
		FROM cteCurrList ccl
		INNER JOIN @sRollSource srs ON 1 = 1

		SET @sRecIndex =  @sRecIndex + 1
	END

	--參考[RollsMary].[dbo].[fnGetDirectCreditAccAgentList]
	--獲取戶口的直接授信戶口，如果沒有的話，wAgentLevel = 1, wLvlAgentCodeIn = null
	;WITH cteAgentList AS(
		SELECT sp.wAgentCodeIn
		FROM #sPenalty sp
		GROUP BY sp.wAgentCodeIn
	),cteDirectLevel AS (
		SELECT mal.wAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
		FROM dbo.mAgentLevel mal
		INNER JOIN cteAgentList cal ON cal.wAgentCodeIn = mal.wAgentCodeIn
		INNER JOIN dbo.mAgentLevel mal2 ON mal.wAgentCodeIn = mal2.wAgentCodeIn AND mal2.wAgentCodeIn <> mal2.wLvlAgentCodeIn AND (mal2.wEffectYearMth <= @sYearMth AND (mal2.wExpireYearMth = '' OR mal2.wExpireYearMth >= @sYearMth))
		INNER JOIN dbo.mAgent ma2 ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1) --如果沒有直接授信的話就用第3層
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth))
		GROUP BY mal.wAgentCodeIn
	)	
	INSERT INTO #sDirectCreditAccAgentList
	(
		wAgentCodeIn,
		wLvlAgentCodeIn
	)
	SELECT cdl.wAgentCodeIn, IIF(cdl.wDirectLevel = 1, NULL, mal.wLvlAgentCodeIn)
	FROM cteDirectLevel cdl
	INNER JOIN dbo.mAgentLevel mal ON cdl.wAgentCodeIn = mal.wAgentCodeIn AND (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND mal.wAgentLevel = cdl.wDirectLevel 

	--獲取所有的直接授信戶口
	;WITH cteAllDirectCreditAccList AS(
		SELECT wLvlAgentCodeIn AS wAgentCodeIn
		FROM #sDirectCreditAccAgentList
		GROUP BY wLvlAgentCodeIn
	),cteAgentBal AS(
		SELECT mab.wAgentCodeIn
		FROM dbo.mAgentBal mab
		GROUP BY mab.wAgentCodeIn
		HAVING SUM(mab.wCapitalAmt + mab.wForeignCapitalAmt) > 0
	)
	INSERT INTO #sAllDirectCreditAccList
	(
		wAgentCodeIn,
		wAgentType
	)
	SELECT cadcal.wAgentCodeIn, IIF(cab.wAgentCodeIn IS NOT NULL,'PARTICIPANT','AGENT')
	FROM cteAllDirectCreditAccList cadcal
	LEFT JOIN cteAgentBal cab ON cab.wAgentCodeIn = cadcal.wAgentCodeIn

	--獲取罰息設定
	INSERT INTO #sIOUPenaltySet
	(
		wCompNo,
		wCurDateTime,
		wAgentCodeIn_Group,
		wAgentCodeIn_Share,
		wCreditDay_Share,
		wAgentCodeIn,
		wCreditDay,
		wType,
		wCurrCode,
		wRollSource,
		wLocationGrp
	)
	SELECT eips.wCompNo,
		   eips.wCurDateTime,
		   eips.wAgentCodeIn_Group,
		   eips.wAgentCodeIn_Share,
		   eips.wCreditDay_Share,
		   eips.wAgentCodeIn,
		   eips.wCreditDay,
		   eips.wType,
		   eips.wCurrCode,
		   eips.wRollSource,
		   mc.wLocationGrp
	FROM dbo.eIOUPenaltySet eips
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = eips.wCompNo
	WHERE eips.wStatus = 'O'

	--獲取所有直接授信的免息天期
	;WITH cteIOUPenaltySet_I AS( --獨立戶口
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, eips.wCreditDay, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY eips.wCurrCode DESC,eips.wRollSource DESC,eips.wCurDateTime DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN #sIOUPenaltySet eips ON eips.wAgentCodeIn = sadcal.wAgentCodeIn AND eips.wLocationGrp = cipsg.wLocationGrp AND (eips.wCurrCode = cipsg.wCurrCode OR eips.wCurrCode = '') AND (eips.wRollSource = cipsg.wRollSource OR eips.wRollSource = '')
		WHERE eips.wType = 'I'
	),cteIOUPenaltySet_DS AS( --股東
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, eips.wCreditDay_Share, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY eips.wCurrCode DESC,eips.wRollSource DESC, mal.wAgentLevel, eips.wCurDateTime DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = sadcal.wAgentCodeIn
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN #sIOUPenaltySet eips ON eips.wAgentCodeIn_Share = mal.wLvlAgentCodeIn AND eips.wLocationGrp = cipsg.wLocationGrp AND (eips.wCurrCode = cipsg.wCurrCode OR eips.wCurrCode = '') AND (eips.wRollSource = cipsg.wRollSource OR eips.wRollSource = '')
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  eips.wType = 'D' AND
			  ma.wShareLevel = mal.wShareLevel
	),cteIOUPenaltySet_DG AS( --股東組
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, eips.wCreditDay_Share, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY eips.wCurrCode DESC, eips.wRollSource DESC, mal.wAgentLevel, eips.wCurDateTime DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = sadcal.wAgentCodeIn
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN #sIOUPenaltySet eips ON eips.wAgentCodeIn_Group = mal.wLvlAgentCodeIn AND eips.wLocationGrp = cipsg.wLocationGrp AND (eips.wCurrCode = cipsg.wCurrCode OR eips.wCurrCode = '') AND (eips.wRollSource = cipsg.wRollSource OR eips.wRollSource = '')
		WHERE (mal.wEffectYearMth <= @sYearMth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)) AND
			  eips.wType = 'D' AND
			  mal.wIsShareGrp = 'Y'
	),cteCreditDaySetDefaultN AS( --如果eIOUPenaltySet找不到組合，用mCreditDaySet wIsDefault = 'N'
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, mcds.wCreditDay, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY mcds.wCurrCode DESC,mcds.wRollSource DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN dbo.mCreditDaySet mcds ON mcds.wLocation = cipsg.wLocation AND mcds.wAgentType = sadcal.wAgentType AND (mcds.wCurrCode = cipsg.wCurrCode OR mcds.wCurrCode = '') AND (mcds.wRollSource = cipsg.wRollSource OR mcds.wRollSource = '')
		WHERE mcds.wIsDefault = 'N'
	),cteCreditDaySetDefaultY AS( --如果mCreditDaySet wIsDefault = 'N',找不到組合，用mCreditDaySet wIsDefault = 'Y'
		SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, mcds.wCreditDay, ROW_NUMBER() OVER(PARTITION BY sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource ORDER BY mcds.wCurrCode DESC,mcds.wRollSource DESC) AS wRowNum
		FROM #sAllDirectCreditAccList sadcal
		INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
		INNER JOIN dbo.mCreditDaySet mcds ON mcds.wLocation = cipsg.wLocation AND mcds.wAgentType = sadcal.wAgentType AND (mcds.wCurrCode = cipsg.wCurrCode OR mcds.wCurrCode = '') AND (mcds.wRollSource = cipsg.wRollSource OR mcds.wRollSource = '')
		WHERE mcds.wIsDefault = 'Y'
	)
	INSERT INTO #sDirectCreditIOUPenaltySet
	(
		wAgentCodeIn,
		wLocationGrp,
		wCurrCode,
		wRollSource,
		wCreditDay
	)
	SELECT sadcal.wAgentCodeIn, cipsg.wLocationGrp, cipsg.wCurrCode, cipsg.wRollSource, COALESCE(cipsi.wCreditDay,cipsds.wCreditDay_Share,cipsdg.wCreditDay_Share,ccdsdn.wCreditDay,ccdsdy.wCreditDay,15) AS wCreditDay
	FROM #sAllDirectCreditAccList sadcal
	INNER JOIN #sIOUPenaltySet_Global cipsg ON 1 = 1
	LEFT JOIN cteIOUPenaltySet_I cipsi ON cipsi.wAgentCodeIn = sadcal.wAgentCodeIn AND cipsi.wLocationGrp = cipsg.wLocationGrp AND cipsi.wCurrCode = cipsg.wCurrCode AND cipsi.wRollSource = cipsg.wRollSource AND cipsi.wRowNum = 1
	LEFT JOIN cteIOUPenaltySet_DS cipsds ON cipsds.wAgentCodeIn = sadcal.wAgentCodeIn AND cipsds.wLocationGrp = cipsg.wLocationGrp AND cipsds.wCurrCode = cipsg.wCurrCode AND cipsds.wRollSource = cipsg.wRollSource AND cipsds.wRowNum = 1
	LEFT JOIN cteIOUPenaltySet_DG cipsdg ON cipsdg.wAgentCodeIn = sadcal.wAgentCodeIn AND cipsdg.wLocationGrp = cipsg.wLocationGrp AND cipsdg.wCurrCode = cipsg.wCurrCode AND cipsdg.wRollSource = cipsg.wRollSource AND cipsdg.wRowNum = 1
	LEFT JOIN cteCreditDaySetDefaultN ccdsdn ON ccdsdn.wAgentCodeIn = sadcal.wAgentCodeIn AND ccdsdn.wLocationGrp = cipsg.wLocationGrp AND ccdsdn.wCurrCode = cipsg.wCurrCode AND ccdsdn.wRollSource = cipsg.wRollSource AND ccdsdn.wRowNum = 1
	LEFT JOIN cteCreditDaySetDefaultY ccdsdy ON ccdsdy.wAgentCodeIn = sadcal.wAgentCodeIn AND ccdsdy.wLocationGrp = cipsg.wLocationGrp AND ccdsdy.wCurrCode = cipsg.wCurrCode AND ccdsdy.wRollSource = cipsg.wRollSource AND ccdsdy.wRowNum = 1


	IF ISNULL(@pYear,'') <> '' AND ISNULL(@pMonth,'') <> ''
	BEGIN
		--------------------------------------------------------------------------------------------------------------------------------------------------------
		--凍結折算明細
		;WITH cteAllIOUPenaltyDtl AS (
			SELECT eipd.RowID, eipd.wPenaltyRID, eipd.wDate, eipd.wPenaltyDays, eipd.wCurPenalty, eipd.wStatus, eipd.wType FROM dbo.eIOUPenaltyDtl eipd
			UNION ALL
			SELECT vipd.RowID, vipd.wPenaltyRID, vipd.wDate, vipd.wPenaltyDays, vipd.wCurPenalty, vipd.wStatus, vipd.wType FROM arch.vwIOUPenaltyDtl vipd 
		),cteAllIOUPenaltyAgentDtlTran AS(
			SELECT eipadt.RowID, eipadt.wPenaltyDtlRID, eipadt.wFreezeDtlRID, eipadt.wAmount, eipadt.wType FROM dbo.eIOUPenaltyAgentDtlTran eipadt
			UNION ALL
			SELECT vipadt.RowID, vipadt.wPenaltyDtlRID, vipadt.wFreezeDtlRID, vipadt.wAmount, vipadt.wType FROM arch.vwIOUPenaltyAgentDtlTran  vipadt
		),cteAllCapitalTranFreezeDtl AS(
			SELECT ectfd.RowID, ectfd.wIOURefNo, ectfd.wAgentCodeIn, ectfd.wStartDate, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wEndDate FROM dbo.eCapitalTranFreezeDtl ectfd
			UNION ALL
			SELECT vctfd.RowID, vctfd.wIOURefNo, vctfd.wAgentCodeIn, vctfd.wStartDate, vctfd.wFreezeAmt, vctfd.wSettleAmt, vctfd.wEndDate FROM arch.vwCapitalTranFreezeDtl vctfd
		)
		INSERT INTO #sFreezePenalty
		(
			wPenaltyRID,
			wFreezeAgentCodeIn,
			wFreezeAgentCode_Old,
			wFreezeAgentCode_Display,
			wFreezeAgentCName,
			wFreezeStartDate,
			wFreezeAmt10k,
			wFreezeSettleAmt10k,
			wFreezeRemainAmt10k,
			wFreezeAgentPenaltyAmt,
			wFreezeEndDate,
			wFreezeCutOffDate,
			wUnFreezeDays,
			wFreezeCutOffDays
		)
		SELECT cip.wPenaltyRID, 
			   cactfd.wAgentCodeIn,
			   ma.wAgentCode_Old,
			   ma.wAgentCode_Display,
			   ma.wCName, 
			   cactfd.wStartDate,
			   SUM(cactfd.wFreezeAmt)/@sBase,
			   SUM(cactfd.wSettleAmt)/@sBase,
			   SUM(cactfd.wFreezeAmt - cactfd.wSettleAmt)/@sBase,
			   SUM(caipadt.wAmount),
			   cactfd.wEndDate,
			   IIF(@sCutOffDate BETWEEN cip.wYearMthStartDate AND cip.wYearMthEndDate, @sCutOffDate, cip.wYearMthEndDate), --凍結明細內截數日期要先根據該M單罰息週期判斷, 如是罰息週期是當月即按列印日期, 如非當月則按該月最後一日顯示
			   IIF(cactfd.wEndDate IS NULL,0,DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate),cactfd.wStartDate,IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate)), IIF(cactfd.wEndDate BETWEEN cip.wYearMthStartDate AND cip.wYearMthEndDate, cactfd.wEndDate, cip.wYearMthEndDate))), 
			   DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate),cactfd.wStartDate,IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate)), IIF(@sCutOffDate BETWEEN cip.wYearMthStartDate AND cip.wYearMthEndDate, @sCutOffDate, cip.wYearMthEndDate)) + 1 --截數日期要算到截數那日，所以要+1
		FROM #sPenalty cip
		INNER JOIN cteAllIOUPenaltyDtl caipd ON caipd.wPenaltyRID = cip.wPenaltyRID AND caipd.wStatus = 'A' AND caipd.wPenaltyDays > 0 AND caipd.wCurPenalty > 0 AND caipd.wType = 'D'
		INNER JOIN cteAllIOUPenaltyAgentDtlTran caipadt ON caipadt.wPenaltyDtlRID = caipd.RowID AND caipadt.wType = '' AND ISNULL(caipadt.wFreezeDtlRID,0) <> 0
		INNER JOIN cteAllCapitalTranFreezeDtl cactfd ON cactfd.RowID = caipadt.wFreezeDtlRID
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cactfd.wAgentCodeIn
		WHERE cip.wRecType = 'H'
		GROUP BY cip.wPenaltyRID, 
				 cactfd.wAgentCodeIn,
				 ma.wAgentCode_Old,
				 ma.wAgentCode_Display,
				 ma.wCName, 
				 cactfd.wStartDate,
				 cactfd.wEndDate,
				 IIF(@sCutOffDate BETWEEN cip.wYearMthStartDate AND cip.wYearMthEndDate, @sCutOffDate, cip.wYearMthEndDate),
				 cip.wPenaltyRate,
				 IIF(cactfd.wEndDate IS NULL,0,DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate),cactfd.wStartDate,IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate)), IIF(cactfd.wEndDate BETWEEN cip.wYearMthStartDate AND cip.wYearMthEndDate, cactfd.wEndDate, cip.wYearMthEndDate))), 
				 DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate),cactfd.wStartDate,IIF(cip.wPenaltyStartDate >= cip.wYearMthStartDate, cip.wPenaltyStartDate, cip.wYearMthStartDate)), IIF(@sCutOffDate BETWEEN cip.wYearMthStartDate AND cip.wYearMthEndDate, @sCutOffDate, cip.wYearMthEndDate))

		INSERT INTO #sPenalty
		(
			wRecType,
			wDetailType,
			wPenaltyRID,
			wAgentCodeIn,
			wRollSource,
			wLocationGrp,
			wCompLocation,
			wCurrCode,
			wShareGrp,
			wAgentCode_Display,
			wAgentCName,
			wRefNo,
			wCreateDate,
			wCreditDays,
			wPenaltyRate,
			wIOUAmount10k,
			wPenaltyStartDate,
			wLvlPenaltyEndDateNextDate,
			wRemainAmt10k,
			wPenaltyDays,
			wTotPenalty,
			wLvlAgentCode_Old,
			wLvlPenalty,
			wCompanyPenalty,
			wRtnPenalty,
			wCurMthRtnPenalty,
			wRemainPenalty,
			wYearMth,
			wYearMthStartDate,
			wYearMthEndDate,
			wSettleRID,
			wSettleDate,
			wSettleAmt,
			wRemark,
			wDirectCredit_AgentCodeIn,
			wDirectCredit_AgentCode_Old,
			wDirectCredit_DiffPenaltyDay,
			wDirectCredit_Penalty,
			wDirectCredit_AgentCode_Display,
			wDirectCredit_CreditDays,
			wFreezeAgentCodeIn,
			wFreezeAgentCode_Display,
			wFreezeAgentCName,
			wFreezeStartDate,
			wFreezeAmt10k,
			wFreezeSettleAmt10k,
			wFreezeRemainAmt10k,
			wFreezeAgentPenaltyAmt,
			wFreezeEndDate,
			wFreezeCutOffDate,
			wUnFreezeDays,
			wFreezeCutOffDays
		)
		SELECT 'D',
			   'FREEZE',
			   sfp.wPenaltyRID,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   sfp.wFreezeAgentCodeIn,
			   sfp.wFreezeAgentCode_Display,
			   sfp.wFreezeAgentCName,
			   sfp.wFreezeStartDate,
			   sfp.wFreezeAmt10k,
			   sfp.wFreezeSettleAmt10k,
			   sfp.wFreezeRemainAmt10k,
			   sfp.wFreezeAgentPenaltyAmt,
			   sfp.wFreezeEndDate,
			   sfp.wFreezeCutOffDate,
			   sfp.wUnFreezeDays,
			   sfp.wFreezeCutOffDays
		FROM #sFreezePenalty sfp

		--------------------------------------------------------------------------------------------------------------------------------------------------------
		--總數
		;WITH cteIOUPenalty AS(
			SELECT sp.wPenaltyRID, sp.wLocationGrp, sp.wRollSource, sp.wCurrCode, sp.wPenaltyStartDate, sp.wYearMth, sdcaa.wLvlAgentCodeIn, DATEADD(DAY,ISNULL(sdcips.wCreditDay,0)-1,sp.wCreateDate) AS wDirectCredit_PenaltyEndDate, ISNULL(sdcips.wCreditDay,0) AS wDirectCredit_CreditDays
			FROM #sPenalty sp
			INNER JOIN #sDirectCreditAccAgentList sdcaa ON sdcaa.wAgentCodeIn = sp.wAgentCodeIn
			LEFT JOIN #sDirectCreditIOUPenaltySet sdcips ON sdcips.wAgentCodeIn = sdcaa.wLvlAgentCodeIn AND sdcips.wLocationGrp = sp.wLocationGrp AND sdcips.wRollSource = sp.wRollSource AND sdcips.wCurrCode = sp.wCurrCode
			WHERE sp.wRecType = 'H'
		),cteAllIOUPenaltyDtl AS (
			SELECT eipd.RowID, eipd.wPenaltyRID, eipd.wDate, eipd.wPenaltyDays, eipd.wCurPenalty, eipd.wStatus, eipd.wType FROM dbo.eIOUPenaltyDtl eipd
			UNION ALL
			SELECT vipd.RowID, vipd.wPenaltyRID, vipd.wDate, vipd.wPenaltyDays, vipd.wCurPenalty, vipd.wStatus, vipd.wType FROM arch.vwIOUPenaltyDtl vipd 
		),cteAllIOUPenaltyAgentDtlTran AS(
			SELECT eipadt.RowID, eipadt.wPenaltyDtlRID, eipadt.wFreezeDtlRID, eipadt.wAmount, eipadt.wType FROM dbo.eIOUPenaltyAgentDtlTran eipadt
			UNION ALL
			SELECT vipadt.RowID, vipadt.wPenaltyDtlRID, vipadt.wFreezeDtlRID, vipadt.wAmount, vipadt.wType FROM arch.vwIOUPenaltyAgentDtlTran  vipadt
		),cteAllFreezePenalty AS(
			SELECT caipadt.wPenaltyDtlRID, SUM(caipadt.wAmount) AS wFreezePenalty
			FROM cteIOUPenalty cip
			INNER JOIN cteAllIOUPenaltyDtl caipd ON caipd.wPenaltyRID = cip.wPenaltyRID AND caipd.wStatus = 'A' AND caipd.wPenaltyDays > 0 AND caipd.wCurPenalty > 0 AND caipd.wType = 'D'
			INNER JOIN cteAllIOUPenaltyAgentDtlTran caipadt ON caipadt.wPenaltyDtlRID = caipd.RowID AND caipadt.wType = '' AND ISNULL(caipadt.wFreezeDtlRID,0) <> 0
			GROUP BY caipadt.wPenaltyDtlRID
		),cteAllPenalty AS(
			SELECT cip.wPenaltyRID,
				   cip.wLvlAgentCodeIn AS wDirectCredit_AgentCodeIn,
				   ma.wAgentCode_Old AS wDirectCredit_AgentCode_Old,
				   ma.wAgentCode_Display AS wDirectCredit_AgentCode_Display,
				   cip.wDirectCredit_CreditDays,
				   cip.wDirectCredit_PenaltyEndDate,
				   MIN(caipd.wDate) AS wMinPenaltyeDate,
				   MAX(caipd.wDate) AS wMaxPenaltyeDate,
				   SUM(caipd.wCurPenalty) AS wTotPenalty,
				   SUM(ISNULL(cafp.wFreezePenalty,0)) AS wFreezePenalty,
				   SUM(IIF(cip.wYearMth = @sYearMth AND cip.wDirectCredit_CreditDays > 0 AND caipd.wDate <= cip.wDirectCredit_PenaltyEndDate,caipd.wCurPenalty - ISNULL(cafp.wFreezePenalty,0),0)) AS wDirectCredit_Penalty --個人化收益只有本月才需要拆
			FROM cteIOUPenalty cip
			INNER JOIN cteAllIOUPenaltyDtl caipd ON caipd.wPenaltyRID = cip.wPenaltyRID AND caipd.wStatus = 'A' AND caipd.wPenaltyDays > 0 AND caipd.wCurPenalty > 0 AND caipd.wType = 'D' 
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cip.wLvlAgentCodeIn
			LEFT JOIN cteAllFreezePenalty cafp ON cafp.wPenaltyDtlRID = caipd.RowID
			GROUP BY cip.wPenaltyRID, cip.wLvlAgentCodeIn, ma.wAgentCode_Old, ma.wAgentCode_Display, cip.wDirectCredit_CreditDays, cip.wDirectCredit_PenaltyEndDate
		)
		UPDATE sp
		SET sp.wLvlPenaltyEndDateNextDate = IIF(cap.wDirectCredit_AgentCodeIn IS NULL,NULL,DATEADD(DAY,1,cap.wDirectCredit_PenaltyEndDate)),
			sp.wPenaltyDays = DATEDIFF(DAY,cap.wMinPenaltyeDate,cap.wMaxPenaltyeDate) + 1,
			sp.wTotPenalty = cap.wTotPenalty,
			sp.wCompanyPenalty = cap.wTotPenalty - ISNULL(cap.wFreezePenalty,0) - ISNULL(cap.wDirectCredit_Penalty,0),
			sp.wDirectCredit_DiffPenaltyDay = IIF(sp.wYearMth = @sYearMth AND cap.wMinPenaltyeDate <= cap.wDirectCredit_PenaltyEndDate,DATEDIFF(DAY,cap.wMinPenaltyeDate,IIF(cap.wDirectCredit_PenaltyEndDate>cap.wMaxPenaltyeDate,cap.wMaxPenaltyeDate,cap.wDirectCredit_PenaltyEndDate)) + 1,0),
			sp.wDirectCredit_AgentCodeIn = cap.wDirectCredit_AgentCodeIn,
			sp.wDirectCredit_AgentCode_Old = cap.wDirectCredit_AgentCode_Old,
			sp.wDirectCredit_Penalty = ISNULL(cap.wDirectCredit_Penalty,0),
			sp.wDirectCredit_AgentCode_Display = cap.wDirectCredit_AgentCode_Display,
			sp.wDirectCredit_CreditDays = cap.wDirectCredit_CreditDays
		FROM #sPenalty sp
		INNER JOIN cteAllPenalty cap ON cap.wPenaltyRID = sp.wPenaltyRID
		WHERE sp.wRecType = 'H'
	END
	ELSE
	BEGIN
		--------------------------------------------------------------------------------------------------------------------------------------------------------
		--凍結折算明細
		;WITH cteAllIOUPenaltyDtl AS (
			SELECT eipd.RowID, eipd.wPenaltyRID, eipd.wDate, eipd.wPenaltyDays, eipd.wCurPenalty, eipd.wStatus, eipd.wType FROM dbo.eIOUPenaltyDtl eipd
			UNION ALL
			SELECT vipd.RowID, vipd.wPenaltyRID, vipd.wDate, vipd.wPenaltyDays, vipd.wCurPenalty, vipd.wStatus, vipd.wType FROM arch.vwIOUPenaltyDtl vipd 
		),cteAllIOUPenaltyAgentDtlTran AS(
			SELECT eipadt.RowID, eipadt.wPenaltyDtlRID, eipadt.wFreezeDtlRID, eipadt.wAmount, eipadt.wType FROM dbo.eIOUPenaltyAgentDtlTran eipadt
			UNION ALL
			SELECT vipadt.RowID, vipadt.wPenaltyDtlRID, vipadt.wFreezeDtlRID, vipadt.wAmount,vipadt.wType FROM arch.vwIOUPenaltyAgentDtlTran  vipadt
		),cteAllCapitalTranFreezeDtl AS(
			SELECT ectfd.RowID, ectfd.wIOURefNo, ectfd.wAgentCodeIn, ectfd.wStartDate, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wEndDate FROM dbo.eCapitalTranFreezeDtl ectfd
			UNION ALL
			SELECT vctfd.RowID, vctfd.wIOURefNo, vctfd.wAgentCodeIn, vctfd.wStartDate, vctfd.wFreezeAmt, vctfd.wSettleAmt, vctfd.wEndDate FROM arch.vwCapitalTranFreezeDtl vctfd
		)
		INSERT INTO #sFreezePenalty
		(
			wPenaltyRID,
			wFreezeAgentCodeIn,
			wFreezeAgentCode_Old,
			wFreezeAgentCode_Display,
			wFreezeAgentCName,
			wFreezeStartDate,
			wFreezeAmt10k,
			wFreezeSettleAmt10k,
			wFreezeRemainAmt10k,
			wFreezeAgentPenaltyAmt,
			wFreezeEndDate,
			wFreezeCutOffDate,
			wUnFreezeDays,
			wFreezeCutOffDays
		)
		SELECT sipd.wPenaltyRID, 
			   cactfd.wAgentCodeIn,
			   ma.wAgentCode_Old,
			   ma.wAgentCode_Display,
			   ma.wCName, 
			   cactfd.wStartDate,
			   SUM(cactfd.wFreezeAmt)/@sBase,
			   SUM(cactfd.wSettleAmt)/@sBase,
			   SUM(cactfd.wFreezeAmt - cactfd.wSettleAmt)/@sBase,
			   SUM(caipadt.wAmount),
			   cactfd.wEndDate,
			   IIF(@sCutOffDate BETWEEN sipd.wYearMthStartDate AND sipd.wYearMthEndDate, @sCutOffDate, sipd.wYearMthEndDate), --凍結明細內截數日期要先根據該M單罰息週期判斷, 如是罰息週期是當月即按列印日期, 如非當月則按該月最後一日顯示
			   IIF(cactfd.wEndDate IS NULL,0,DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate),cactfd.wStartDate,IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate)), IIF(cactfd.wEndDate BETWEEN sipd.wYearMthStartDate AND sipd.wYearMthEndDate, cactfd.wEndDate, sipd.wYearMthEndDate))), 
			   DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate),cactfd.wStartDate,IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate)), IIF(@sCutOffDate BETWEEN sipd.wYearMthStartDate AND sipd.wYearMthEndDate, @sCutOffDate, sipd.wYearMthEndDate)) + 1 --截數日期要算到截數那日，所以要+1
		FROM #sIOUPenaltyDtl sipd
		INNER JOIN cteAllIOUPenaltyDtl caipd ON caipd.RowID = sipd.wPenaltyDtlRID AND caipd.wStatus = 'A' AND caipd.wPenaltyDays > 0 AND caipd.wCurPenalty > 0 AND caipd.wType = 'D'
		INNER JOIN cteAllIOUPenaltyAgentDtlTran caipadt ON caipadt.wPenaltyDtlRID = caipd.RowID AND caipadt.wType = '' AND ISNULL(caipadt.wFreezeDtlRID,0) <> 0
		INNER JOIN cteAllCapitalTranFreezeDtl cactfd ON cactfd.RowID = caipadt.wFreezeDtlRID
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cactfd.wAgentCodeIn
		GROUP BY sipd.wPenaltyRID, 
				 cactfd.wAgentCodeIn,
				 ma.wAgentCode_Old,
				 ma.wAgentCode_Display,
				 ma.wCName, 
				 cactfd.wStartDate,
				 cactfd.wEndDate,
				 IIF(@sCutOffDate BETWEEN sipd.wYearMthStartDate AND sipd.wYearMthEndDate, @sCutOffDate, sipd.wYearMthEndDate),
				 sipd.wPenaltyRate,
				 IIF(cactfd.wEndDate IS NULL,0,DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate),cactfd.wStartDate,IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate)), IIF(cactfd.wEndDate BETWEEN sipd.wYearMthStartDate AND sipd.wYearMthEndDate, cactfd.wEndDate, sipd.wYearMthEndDate))), 
				 DATEDIFF(DAY, IIF(cactfd.wStartDate >= IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate),cactfd.wStartDate,IIF(sipd.wPenaltyStartDate >= sipd.wYearMthStartDate, sipd.wPenaltyStartDate, sipd.wYearMthStartDate)), IIF(@sCutOffDate BETWEEN sipd.wYearMthStartDate AND sipd.wYearMthEndDate, @sCutOffDate, sipd.wYearMthEndDate))

		INSERT INTO #sPenalty
		(
			wRecType,
			wDetailType,
			wPenaltyRID,
			wAgentCodeIn,
			wRollSource,
			wLocationGrp,
			wCompLocation,
			wCurrCode,
			wShareGrp,
			wAgentCode_Display,
			wAgentCName,
			wRefNo,
			wCreateDate,
			wCreditDays,
			wPenaltyRate,
			wIOUAmount10k,
			wPenaltyStartDate,
			wLvlPenaltyEndDateNextDate,
			wRemainAmt10k,
			wPenaltyDays,
			wTotPenalty,
			wLvlAgentCode_Old,
			wLvlPenalty,
			wCompanyPenalty,
			wRtnPenalty,
			wCurMthRtnPenalty,
			wRemainPenalty,
			wYearMth,
			wYearMthStartDate,
			wYearMthEndDate,
			wSettleRID,
			wSettleDate,
			wSettleAmt,
			wRemark,
			wDirectCredit_AgentCodeIn,
			wDirectCredit_AgentCode_Old,
			wDirectCredit_DiffPenaltyDay,
			wDirectCredit_Penalty,
			wDirectCredit_AgentCode_Display,
			wDirectCredit_CreditDays,
			wFreezeAgentCodeIn,
			wFreezeAgentCode_Display,
			wFreezeAgentCName,
			wFreezeStartDate,
			wFreezeAmt10k,
			wFreezeSettleAmt10k,
			wFreezeRemainAmt10k,
			wFreezeAgentPenaltyAmt,
			wFreezeEndDate,
			wFreezeCutOffDate,
			wUnFreezeDays,
			wFreezeCutOffDays
		)
		SELECT 'D',
			   'FREEZE',
			   sfp.wPenaltyRID,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   NULL,
			   sfp.wFreezeAgentCodeIn,
			   sfp.wFreezeAgentCode_Display,
			   sfp.wFreezeAgentCName,
			   sfp.wFreezeStartDate,
			   sfp.wFreezeAmt10k,
			   sfp.wFreezeSettleAmt10k,
			   sfp.wFreezeRemainAmt10k,
			   sfp.wFreezeAgentPenaltyAmt,
			   sfp.wFreezeEndDate,
			   sfp.wFreezeCutOffDate,
			   sfp.wUnFreezeDays,
			   sfp.wFreezeCutOffDays
		FROM #sFreezePenalty sfp

		--總數
		;WITH cteIOUPenalty AS(
			SELECT sp.wPenaltyRID, sp.wLocationGrp, sp.wRollSource, sp.wCurrCode, sp.wPenaltyStartDate, sdcaa.wLvlAgentCodeIn, DATEADD(DAY,ISNULL(sdcips.wCreditDay,0)-1,sp.wCreateDate) AS wDirectCredit_PenaltyEndDate, ISNULL(sdcips.wCreditDay,0) AS wDirectCredit_CreditDays
			FROM #sPenalty sp
			INNER JOIN #sDirectCreditAccAgentList sdcaa ON sdcaa.wAgentCodeIn = sp.wAgentCodeIn
			LEFT JOIN #sDirectCreditIOUPenaltySet sdcips ON sdcips.wAgentCodeIn = sdcaa.wLvlAgentCodeIn AND sdcips.wLocationGrp = sp.wLocationGrp AND sdcips.wRollSource = sp.wRollSource AND sdcips.wCurrCode = sp.wCurrCode
			WHERE sp.wRecType = 'H'
		),cteAllIOUPenalty AS (
			SELECT eip.RowID, eip.wDate FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			UNION ALL
			SELECT vip.RowID, vip.wDate FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		),cteAllIOUPenaltyDtl AS (
			SELECT eipd.RowID, eipd.wPenaltyRID, eipd.wDate, eipd.wPenaltyDays, eipd.wCurPenalty, eipd.wStatus, eipd.wType FROM dbo.eIOUPenaltyDtl eipd
			UNION ALL
			SELECT vipd.RowID, vipd.wPenaltyRID, vipd.wDate, vipd.wPenaltyDays, vipd.wCurPenalty, vipd.wStatus, vipd.wType FROM arch.vwIOUPenaltyDtl vipd 
		),cteAllIOUPenaltyAgentDtlTran AS(
			SELECT eipadt.RowID, eipadt.wPenaltyDtlRID, eipadt.wPenaltySettleRID, eipadt.wFreezeDtlRID, eipadt.wAmount, eipadt.wTotSettleAmt, eipadt.wType FROM dbo.eIOUPenaltyAgentDtlTran eipadt
			UNION ALL
			SELECT vipadt.RowID, vipadt.wPenaltyDtlRID, vipadt.wPenaltySettleRID, vipadt.wFreezeDtlRID, vipadt.wAmount, vipadt.wTotSettleAmt, vipadt.wType FROM arch.vwIOUPenaltyAgentDtlTran  vipadt
		),cteAllFreezePenalty AS(
			SELECT caipadt.wPenaltyDtlRID, SUM(caipadt.wAmount) AS wFreezePenalty
			FROM cteIOUPenalty cip
			INNER JOIN cteAllIOUPenaltyDtl caipd ON caipd.wPenaltyRID = cip.wPenaltyRID AND caipd.wStatus = 'A' AND caipd.wPenaltyDays > 0 AND caipd.wCurPenalty > 0 AND caipd.wType = 'D'
			INNER JOIN cteAllIOUPenaltyAgentDtlTran caipadt ON caipadt.wPenaltyDtlRID = caipd.RowID AND caipadt.wType = '' AND ISNULL(caipadt.wFreezeDtlRID,0) <> 0
			GROUP BY caipadt.wPenaltyDtlRID
		),ctePenaltyAmt AS(
			SELECT sipd.wPenaltyRID, SUM(caipadt.wAmount - caipadt.wTotSettleAmt) AS wRemainPenalty
			FROM #sIOUPenaltyDtl sipd
			INNER JOIN cteAllIOUPenaltyAgentDtlTran caipadt ON caipadt.wPenaltyDtlRID = sipd.wPenaltyDtlRID AND caipadt.wType = ''
			INNER JOIN cteAllIOUPenalty caip ON caip.RowID = caipadt.wPenaltySettleRID
			WHERE (@pToDate IS NULL OR caip.wDate <= @pToDate)
			GROUP BY sipd.wPenaltyRID
		),cteAllPenalty AS(
			SELECT cip.wPenaltyRID,
				   cip.wLvlAgentCodeIn AS wDirectCredit_AgentCodeIn,
				   ma.wAgentCode_Old AS wDirectCredit_AgentCode_Old,
				   ma.wAgentCode_Display AS wDirectCredit_AgentCode_Display,
				   cip.wDirectCredit_CreditDays,
				   cip.wDirectCredit_PenaltyEndDate,
				   MIN(caipd.wDate) AS wMinPenaltyeDate,
				   MAX(caipd.wDate) AS wMaxPenaltyeDate,
				   SUM(caipd.wCurPenalty) AS wTotPenalty,
				   cpa.wRemainPenalty,
				   SUM(ISNULL(cafp.wFreezePenalty,0)) AS wFreezePenalty,
				   SUM(IIF(cip.wDirectCredit_CreditDays > 0 AND caipd.wDate <= cip.wDirectCredit_PenaltyEndDate,caipd.wCurPenalty - ISNULL(cafp.wFreezePenalty,0),0)) AS wDirectCredit_Penalty
			FROM cteIOUPenalty cip
			INNER JOIN #sIOUPenaltyDtl sipd ON sipd.wPenaltyRID = cip.wPenaltyRID
			INNER JOIN cteAllIOUPenaltyDtl caipd ON caipd.RowID = sipd.wPenaltyDtlRID AND caipd.wStatus = 'A' AND caipd.wPenaltyDays > 0 AND caipd.wCurPenalty > 0 AND caipd.wType = 'D'
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cip.wLvlAgentCodeIn
			LEFT JOIN cteAllFreezePenalty cafp ON cafp.wPenaltyDtlRID = caipd.RowID
			LEFT JOIN ctePenaltyAmt cpa ON cpa.wPenaltyRID = cip.wPenaltyRID
			GROUP BY cip.wPenaltyRID, cip.wLvlAgentCodeIn, ma.wAgentCode_Old, ma.wAgentCode_Display, cip.wDirectCredit_CreditDays, cip.wDirectCredit_PenaltyEndDate, cpa.wRemainPenalty
		)
		UPDATE sp
		SET sp.wLvlPenaltyEndDateNextDate = IIF(cap.wDirectCredit_AgentCodeIn IS NULL,NULL,DATEADD(DAY,1,cap.wDirectCredit_PenaltyEndDate)),
			sp.wPenaltyDays = DATEDIFF(DAY,cap.wMinPenaltyeDate,cap.wMaxPenaltyeDate) + 1,
			sp.wTotPenalty = cap.wTotPenalty,
			sp.wCompanyPenalty = cap.wTotPenalty - ISNULL(cap.wFreezePenalty,0) - ISNULL(cap.wDirectCredit_Penalty,0),
			sp.wRtnPenalty = cap.wTotPenalty - ISNULL(cap.wRemainPenalty,0),
			sp.wRemainPenalty = ISNULL(cap.wRemainPenalty,0),
			sp.wDirectCredit_DiffPenaltyDay = IIF(cap.wMinPenaltyeDate <= cap.wDirectCredit_PenaltyEndDate,DATEDIFF(DAY,cap.wMinPenaltyeDate,IIF(cap.wDirectCredit_PenaltyEndDate>cap.wMaxPenaltyeDate,cap.wMaxPenaltyeDate,cap.wDirectCredit_PenaltyEndDate)) + 1,0),
			sp.wDirectCredit_AgentCodeIn = cap.wDirectCredit_AgentCodeIn,
			sp.wDirectCredit_AgentCode_Old = cap.wDirectCredit_AgentCode_Old,
			sp.wDirectCredit_Penalty = ISNULL(cap.wDirectCredit_Penalty,0),
			sp.wDirectCredit_AgentCode_Display = cap.wDirectCredit_AgentCode_Display,
			sp.wDirectCredit_CreditDays = cap.wDirectCredit_CreditDays
		FROM #sPenalty sp
		INNER JOIN cteAllPenalty cap ON cap.wPenaltyRID = sp.wPenaltyRID
		WHERE sp.wRecType = 'H'

		IF @pIsShowRtn = 'Y'
		BEGIN
			;WITH cteAllIOUPenalty AS (
				SELECT RowID, wDate, wCurDateTime, wRemark FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
				UNION ALL
				SELECT RowID, wDate, wCurDateTime, wRemark FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
			),cteAllIOUPenaltyAgentDtlTran AS(
				SELECT eipadt.RowID, eipadt.wPenaltyDtlRID, eipadt.wPenaltySettleRID, eipadt.wAmount, eipadt.wTotSettleAmt, eipadt.wType FROM dbo.eIOUPenaltyAgentDtlTran eipadt
				UNION ALL
				SELECT vipadt.RowID, vipadt.wPenaltyDtlRID, vipadt.wPenaltySettleRID, vipadt.wAmount, vipadt.wTotSettleAmt, vipadt.wType FROM arch.vwIOUPenaltyAgentDtlTran  vipadt
			),ctePenaltyRtnlist AS(
				SELECT sipd.wPenaltyRID, caip.RowID AS wSettleRID, CONVERT(DATE,caip.wCurDateTime) AS wSettleDate, caip.wRemark, SUM(caipad.wAmount) AS wSettleAmt
				FROM #sIOUPenaltyDtl sipd
				INNER JOIN cteAllIOUPenaltyAgentDtlTran caipad ON caipad.wPenaltyDtlRID = sipd.wPenaltyDtlRID AND caipad.wType = 'ADJ'
				INNER JOIN cteAllIOUPenalty caip ON caip.RowID = caipad.wPenaltySettleRID
				WHERE (@pFromDate IS NULL OR caip.wDate >= @pFromDate) AND --只顯示時間範圍之內的歸還記錄
				      (@pToDate IS NULL OR caip.wDate <= @pToDate)
				GROUP BY sipd.wPenaltyRID, caip.RowID, caip.wCurDateTime, caip.wRemark
			)
			INSERT INTO #sPenalty
			(
				wRecType,
				wDetailType,
				wPenaltyRID,
				wAgentCodeIn,
				wRollSource,
				wLocationGrp,
				wCompLocation,
				wCurrCode,
				wShareGrp,
				wAgentCode_Display,
				wAgentCName,
				wRefNo,
				wCreateDate,
				wCreditDays,
				wPenaltyRate,
				wIOUAmount10k,
				wPenaltyStartDate,
				wLvlPenaltyEndDateNextDate,
				wRemainAmt10k,
				wPenaltyDays,
				wTotPenalty,
				wLvlAgentCode_Old,
				wLvlPenalty,
				wCompanyPenalty,
				wRtnPenalty,
				wCurMthRtnPenalty,
				wRemainPenalty,
				wYearMth,
				wYearMthStartDate,
				wYearMthEndDate,
				wSettleRID,
				wSettleDate,
				wSettleAmt,
				wRemark,
				wDirectCredit_AgentCodeIn,
				wDirectCredit_AgentCode_Old,
				wDirectCredit_DiffPenaltyDay,
				wDirectCredit_Penalty,
				wDirectCredit_AgentCode_Display,
				wDirectCredit_CreditDays,

				wFreezeAgentCodeIn,
				wFreezeAgentCode_Display,
				wFreezeAgentCName, 
				wFreezeStartDate,
				wFreezeAmt10k,
				wFreezeSettleAmt10k,
				wFreezeRemainAmt10k,
				wFreezeAgentPenaltyAmt, 
				wFreezeEndDate,
				wFreezeCutOffDate,
				wUnFreezeDays,
				wFreezeCutOffDays
			)
			SELECT 'D',
				   'SETTLEINFO',
				   cprl.wPenaltyRID ,
				   NULL, 
				   NULL,
				   NULL,
				   NULL, 
				   NULL, 
				   NULL, 
				   NULL,
				   NULL,
				   NULL, 
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL, 
				   NULL,
				   NULL,
				   NULL, 
				   NULL, 
				   NULL,
				   NULL,
				   NULL, 
				   NULL,
				   NULL, 
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   cprl.wSettleRID,
				   cprl.wSettleDate,
				   cprl.wSettleAmt * -1,
				   cprl.wRemark,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL,
				   NULL, 
				   NULL,
				   NULL,
				   NULL, 
				   NULL, 
				   NULL, 
				   NULL
			FROM ctePenaltyRtnlist cprl

		END
	END
	--------------------------------------------------------------------------------------
	--上線應收戶口和上線應收罰息
	;WITH cteLvlAgentPenalty AS(
		SELECT sfp.wPenaltyRID, sfp.wFreezeAgentCode_Old AS wAgentCode_Old, SUM(sfp.wFreezeAgentPenaltyAmt) AS wLvlPenalty
		FROM #sFreezePenalty sfp
		GROUP BY sfp.wPenaltyRID, sfp.wFreezeAgentCode_Old

		UNION ALL

		SELECT sp.wPenaltyRID, sp.wDirectCredit_AgentCode_Old AS wAgentCode_Old, sp.wDirectCredit_Penalty
		FROM #sPenalty sp
		WHERE sp.wRecType = 'H' AND 
			  sp.wDirectCredit_AgentCode_Old IS NOT NULL AND 
			  sp.wDirectCredit_AgentCode_Old <> '' AND
              sp.wDirectCredit_Penalty > 0
	)
	INSERT INTO #sPenalty
	(
	    wRecType,
	    wDetailType,
	    wPenaltyRID,
	    wAgentCodeIn,
	    wRollSource,
	    wLocationGrp,
	    wCompLocation,
	    wCurrCode,
	    wShareGrp,
	    wAgentCode_Display,
	    wAgentCName,
	    wRefNo,
	    wCreateDate,
	    wCreditDays,
		wPenaltyRate,
	    wIOUAmount10k,
	    wPenaltyStartDate,
	    wLvlPenaltyEndDateNextDate,
	    wRemainAmt10k,
	    wPenaltyDays,
	    wTotPenalty,
	    wLvlAgentCode_Old,
	    wLvlPenalty,
	    wCompanyPenalty,
	    wRtnPenalty,
		wCurMthRtnPenalty,
	    wRemainPenalty,
	    wYearMth,
		wYearMthStartDate,
		wYearMthEndDate,
	    wSettleRID,
	    wSettleDate,
	    wSettleAmt,
	    wRemark,
	    wDirectCredit_AgentCodeIn,
	    wDirectCredit_DiffPenaltyDay,
	    wDirectCredit_Penalty,
	    wDirectCredit_AgentCode_Display,
	    wDirectCredit_CreditDays,
	    wFreezeAgentCodeIn,
		wFreezeAgentCode_Display,
	    wFreezeAgentCName,
	    wFreezeStartDate,
	    wFreezeAmt10k,
	    wFreezeSettleAmt10k,
	    wFreezeRemainAmt10k,
	    wFreezeAgentPenaltyAmt,
	    wFreezeEndDate,
	    wFreezeCutOffDate,
	    wUnFreezeDays,
	    wFreezeCutOffDays
	)
	SELECT 'D',
		   'LVLAGENT',
		   clap.wPenaltyRID,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   clap.wAgentCode_Old,
		   SUM(clap.wLvlPenalty),
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   NULL
	FROM cteLvlAgentPenalty clap
	GROUP BY clap.wPenaltyRID, clap.wAgentCode_Old

	--------------------------------------------------------------------------------------
	--更新wCompLocation和wCurrCode，方便wcf端處理數據
	;WITH ctePenaltyHeader AS(
		SELECT sp.wPenaltyRID, sp.wCompLocation, sp.wCurrCode, sp.wShareGrp, sp.wAgentCode_Display, sp.wAgentCName, sp.wRefNo, sp.wYearMth
		FROM #sPenalty sp
		WHERE sp.wRecType = 'H'
	)
	UPDATE sp
	SET sp.wCompLocation = cph.wCompLocation, 
		sp.wCurrCode = cph.wCurrCode, 
		sp.wShareGrp = cph.wShareGrp,
		sp.wAgentCode_Display = cph.wAgentCode_Display,
		sp.wAgentCName = cph.wAgentCName,
		sp.wRefNo = cph.wRefNo,
		sp.wYearMth = cph.wYearMth --排序用到
    FROM #sPenalty sp
	INNER JOIN ctePenaltyHeader cph ON cph.wPenaltyRID = sp.wPenaltyRID

	--------------------------------------------------------------------------------------
	SELECT wRecType,
		   wDetailType,
		   wPenaltyRID,
		   --wAgentCodeIn,
		   --wRollSource,
		   --wLocationGrp,
		   wCompLocation,
		   wCurrCode,
		   wShareGrp,
		   wAgentCode_Display,
		   wAgentCName,
		   wRefNo,
		   wCreateDate,
		   wCreditDays,
		   wPenaltyRate,
		   wIOUAmount10k,
		   wPenaltyStartDate,
		   wLvlPenaltyEndDateNextDate,
		   wRemainAmt10k,
		   wPenaltyDays,
		   wTotPenalty,
		   wLvlAgentCode_Old,
		   wLvlPenalty,
		   wCompanyPenalty,
		   wRtnPenalty,
		   wCurMthRtnPenalty,
		   wRemainPenalty,
		   wYearMth,
		   --wYearMthStartDate,
		   --wYearMthEndDate,
		   wSettleRID,
		   wSettleDate,
		   wSettleAmt,
		   wRemark,
		   --wDirectCredit_AgentCodeIn,
		   --wDirectCredit_AgentCode_Old,
		   wDirectCredit_DiffPenaltyDay,
		   wDirectCredit_Penalty,
		   wDirectCredit_AgentCode_Display,
		   wDirectCredit_CreditDays,
		   
		   --wFreezeAgentCodeIn,
		   wFreezeAgentCode_Display,
		   wFreezeAgentCName, 
		   wFreezeStartDate,
		   wFreezeAmt10k,
		   wFreezeSettleAmt10k,
		   wFreezeRemainAmt10k,
		   wFreezeAgentPenaltyAmt, 
		   wFreezeEndDate,
		   wFreezeCutOffDate,
		   wUnFreezeDays,
		   wFreezeCutOffDays 
	FROM #sPenalty
	ORDER BY wAgentCode_Display, wRefNo, wYearMth, wPenaltyRID, wRecType DESC, wDetailType

	IF OBJECT_ID('tempdb..#sPenalty') IS NOT NULL
		DROP TABLE #sPenalty

	IF OBJECT_ID('tempdb..#sIOUPenaltyDtl') IS NOT NULL
		DROP TABLE #sIOUPenaltyDtl

	IF OBJECT_ID('tempdb..#sFreezePenalty') IS NOT NULL
		DROP TABLE #sFreezePenalty

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
		DROP TABLE #sExcludeLineGrp

	IF OBJECT_ID('tempdb..#sIOUPenaltyList') IS NOT NULL
		DROP TABLE #sIOUPenaltyList

	IF OBJECT_ID('tempdb..#sLocationGrpList') IS NOT NULL
		DROP TABLE #sLocationGrpList

	IF OBJECT_ID('tempdb..#sIOUPenaltySet_Global') IS NOT NULL
		DROP TABLE #sIOUPenaltySet_Global

	IF OBJECT_ID('tempdb..#sDirectCreditAccAgentList') IS NOT NULL
		DROP TABLE #sDirectCreditAccAgentList

	IF OBJECT_ID('tempdb..#sAllDirectCreditAccList') IS NOT NULL
		DROP TABLE #sAllDirectCreditAccList

	IF OBJECT_ID('tempdb..#sDirectCreditIOUPenaltySet') IS NOT NULL
		DROP TABLE #sDirectCreditIOUPenaltySet

	IF OBJECT_ID('tempdb..#sIOUPenaltySet') IS NOT NULL
		DROP TABLE #sIOUPenaltySet	
END




GO
