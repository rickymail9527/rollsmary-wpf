SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMonthlyInterestWorkPartialPointList]
(
	/*
		版面: 月息派發管理 (Gen)

		Remark: 如YearMth 是 201608, 
		- 會Get 月息單 <= 2016/08/30, 同 LastSettleDate >= 2016/08/31
		- 計息日 由 08/01-08/31, 同 31日, 如月息單是 2016/08/30入單, 即2日息
		
		exec [spqGetMonthlyInterestWorkPartialPointList] 0, '2014-02-04 00:00:00','I',''				
		exec [spqGetMonthlyInterestWorkPartialPointList] 0, '2014-03-01 00:00:00','I',''	
		exec [spqGetMonthlyInterestWorkList] 0,'mac01',  '2014-02-09 00:00:00','I','V'	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0, 'mac01', '2014-11-21 00:00:00','I',''	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0,'mac01', '201503','I','Y',''	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0,'mac01', '201410','I',''	
		exec [spqGetMonthlyInterestWorkPartialPointList] 0,'mac01', '201512','S','Y',''	
		exec spq.GetMonthlyInterestWorkPartialPointList 0,'mac01', '201608','A','N','',630	
	*/
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pLocationGrp		VARCHAR(15),
	@pYearMth			VARCHAR(6),
	--@pShowInterestDay	NVARCHAR(1),--A= Show All Day 
	@pStatus			VARCHAR(1), --A = 尚未派息   S = 已派息	T = 只顯示取消派息 I =只顯示尚未派息及已派息
	@pAction			VARCHAR(1) = 'N', -- Y = ReGen Use 當時 Recode   N = Use MonthlyInterest Record
	@pLineGrp			NVARCHAR(10),
	@pAgentCodeIn		VARCHAR(14),
	@pPageSize			INT = 20,
	@pPageNum			INT = 1
)
AS

--DECLARE
--	@pCompNo			INT = 0,
--	@pCageCodeIn		VARCHAR(14) = '',
--	@pLocationGrp		VARCHAR(15) = '',
--	@pYearMth			VARCHAR(6) = '201904',
--	--@pShowInterestDay	NVARCHAR(1),--A= Show All Day 
--	@pStatus			VARCHAR(1) = 'A', --A = 尚未派息   S = 已派息	T = 只顯示取消派息 I =只顯示尚未派息及已派息
--	@pAction			VARCHAR(1) = 'Y', -- Y = ReGen Use 當時 Recode   N = Use MonthlyInterest Record
--	@pLineGrp			NVARCHAR(10) = '',
--	@pAgentCodeIn		VARCHAR(14),
--	@pPageSize			INT = 2000,
--	@pPageNum			INT = 1

BEGIN
	SET NOCOUNT ON;
	 --DECLARE @MonthlyInterestWorkList TABLE (
		-- RowID BIGINT,
		-- wCapitalTranRID BIGINT,
		-- wAgentCodeIn VARCHAR(18),
		-- wAgentCode NVARCHAR(20),
		-- wAgentCName NVARCHAR(30),
		-- wAgentCode_Display NVARCHAR(40),
		-- wCustomerRid BIGINT,
		-- wCurrCode NVARCHAR(5),
		-- wCustCName NVARCHAR(30),
		-- wCompNo INT,
		-- wCompName NVARCHAR(30),
		-- wCageCodeIn VARCHAR(14),
		-- wCageName NVARCHAR(30),
		-- wCounter VARCHAR(2),
		-- wRefNo NVARCHAR(15),
		-- wOrgDate DATETIME2, --存入日期
		-- wInterestDate DATETIME2, --派息日期
		-- wYearMth NVARCHAR(6),
		-- wCapitalAmount NUMERIC(18, 4), --本金
		-- wTtlCapitalAmount NUMERIC(18, 4), --總本金
		-- wTtlRolling NUMERIC(22, 4), --總轉碼
		-- wRate NUMERIC(7, 4), --息率
		-- wInterestAmount NUMERIC(18, 4), --派息
		-- wPoint NUMERIC(18, 4), --派積分
		-- wOrgPoint NUMERIC(18, 4), --派積分(原本貨幣)
		-- wOrgInterestAmount NUMERIC(18, 4), --原有息
		-- wTtlPenalty NUMERIC(18, 4), --罸息
		-- wChargePenalty NUMERIC(18, 4), --扣減罸息
		-- wOrgChargePenalty NUMERIC(18, 4), --扣減罸息(原本貨幣)
		-- wRealPenalty NUMERIC(18, 4), --尚餘罸息
		-- wRealInterestAmount NUMERIC(18, 4), --實出利息
		-- wConfrimInterestAmount NUMERIC(18, 4), --確認派息
		-- wConfrimPenalty NUMERIC(18, 4), --確認罸息
		-- wConfrimPoint NUMERIC(18, 4), --確認積分
		-- wPenaltyID BIGINT,
		-- wGuid VARCHAR(30),
		-- wRemark NVARCHAR(1000),
		-- wStatus NVARCHAR(1),
		-- wUpdByCName NVARCHAR(30),
		-- wUpdDt DATETIME2,
		-- wBFExpAmount NUMERIC(18, 4), --前累欠費,
		-- wChargeBFExpAmount NUMERIC(18, 4), --扣減前累欠費,
		-- wRealBFExpAmount NUMERIC(18, 4), -- 尚餘前累欠費,
		-- wConfirmBFExpAmount NUMERIC(18, 4), --確認前累欠費,
		-- wBFExpCardAmount NUMERIC(18, 4), --前累卡欠費,
		-- wChargeBFExpCardAmount NUMERIC(18, 4), --扣減前累卡欠費,
		-- wRealBFExpCardAmount NUMERIC(18, 4), -- 尚餘前累卡欠費,
		-- wConfirmBFExpCardAmount NUMERIC(18, 4), --確認前累卡欠費,
		-- wFxRate NUMERIC(7, 4)
		--);
	 --SELECT
		--*
	 --FROM
		--@MonthlyInterestWorkList;
	 --RETURN;
	-----------------------------------------------------------------------------------------------------	

	-----------------------------------------------------------------------------------------------------	
	CREATE TABLE #MonthlyInterestWorkList (
		RowID BIGINT,
		wCapitalTranRID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(40),
		wCustomerRid BIGINT,
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12, 6),
		wCustCName NVARCHAR(30),
		wCompNo INT,
		wCompName NVARCHAR(30),
		wCageCodeIn VARCHAR(14),
		wCageName NVARCHAR(30),
		wCounter VARCHAR(2),
		--wMonthlyInterestDay		NVARCHAR(1),	--是否派息日
		wRefNo VARCHAR(15),
		wOrgDate DATETIME2, --存入日期
		wInterestDate DATETIME2, --派息日期
		wYearMth VARCHAR(6),
		wCapitalAmount NUMERIC(18, 4), --本金
		wTtlCapitalAmount NUMERIC(18, 4), --總本金
		wTtlRolling NUMERIC(22, 4), --總轉碼
		wRate NUMERIC(7, 4), --息率
		wInterestAmount NUMERIC(18, 4), --派息
		wPoint NUMERIC(18, 4), --派積分
		wOrgPoint NUMERIC(18, 4), --派積分(原本貨幣)
		wOrgInterestAmount NUMERIC(18, 4), --原有息
		wTtlPenalty NUMERIC(18, 4), --罸息
		wChargePenalty NUMERIC(18, 4), --扣減罸息
		wOrgChargePenalty NUMERIC(18, 4), --扣減罸息(原本貨幣)
		wBFExpAmount			NUMERIC(18, 4),  --前累欠費
		wChargeBFExpAmount		NUMERIC(18, 4),  --扣減前累欠費
		wBFExpCardAmount		NUMERIC(18, 4),  --前累卡欠費
		wChargeBFExpCardAmount	NUMERIC(18, 4),  --扣減前累卡欠費
		wRealPenalty NUMERIC(18, 4), --尚餘罸息
		wRealInterestAmount NUMERIC(18, 4), --實出利息
		wRealBFExpAmount		NUMERIC(18, 4), -- 尚餘前累欠費
		wRealBFExpCardAmount	NUMERIC(18, 4), -- 尚餘前累卡欠費
		wConfrimInterestAmount NUMERIC(18, 4), --確認派息
		wConfrimPenalty NUMERIC(18, 4), --確認罸息
		wConfrimPoint NUMERIC(18, 4),
		wConfirmBFExpAmount		NUMERIC(18, 4),  --確認前累欠費
		wConfirmBFExpCardAmount	NUMERIC(18, 4),  --確認前累卡欠費
		wPenaltyID BIGINT,
		wRemark NVARCHAR(1000),
		wGuid VARCHAR(30),
		wIsPaidInterestOnly VARCHAR(1),  -- 全利息(not 9+1)
		wStatus VARCHAR(1),
		wUpdByCName NVARCHAR(30),
		wUpdDt DATETIME2
	);

	CREATE table #sTmpIOUPenaltyList (
		wAgentCodeIn varchar(14),
		wPenalty NUMERIC(18,4)
    );
	CREATE CLUSTERED INDEX idx_tmp_taAgentOverDue ON #sTmpIOUPenaltyList(wAgentCodeIn)	

	CREATE TABLE #sTmpBFExpList (
		wAgentCodeIn varchar(14),
		wBFExpAmount NUMERIC(18,4),
		wBFExpCardAmount NUMERIC(18,4)
	);

	CREATE table #sTmpAgentList_PaidInterestOnly (
		wAgentCodeIn varchar(14),
		wRate NUMERIC(18,4)
    );

	CREATE TABLE #sTmpAgentLvlList (
		wLvlAgentCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wAgentLevel  int
	)

	CREATE TABLE #sTmpAgentLvlList_lv (
		wUpLvlAgentCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wAgentLevel  INT,
		wShareLevel INT 
	)

	CREATE TABLE #sAgentLvlList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14)
	)
	
	--唔理二線股東 OP#30328
	SELECT wAgentCodeIn 
	INTO #sSpecialAgent
	FROM dbo.mAgent WHERE wAgentCode = 'RR1' AND wType = 'agent'
	
	DECLARE @sExcludeAgent VARCHAR(14) = ''
	SELECT @sExcludeAgent = ma.wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = 'RR1' AND ma.wType = 'AGENT'
	--------------------------------------------------------------
	-- 全利息Agent　LUIS 話ZOE 叫OFF 左先　2019-02-03
	-- ZOE 叫ON, 一次性　2019-02-04
	-- 2021-01-04 
	Insert into #sTmpAgentList_PaidInterestOnly ( wAgentCodeIn, wRate )
	VALUES 
	('16000000010119', 0.5), --AA2928
	('1000010528', 0.5),--TT77
	('1000017976', 0.5),--GG68B
	('1000033715', 0.5),--AA2928
	('1000010471', 0.5),--MM8
	('1000028298', 1),--力1
	('1000010378', 1),--GG68
	('2100040803', 1) --JW8
	--SELECT wAgentCodeIn
	--FROM dbo.mAgent
	--WHERE wType IN ('AGENT', 'STORE')
	--	AND (
	--		wAgentCode_Old IN (
	--				N'GG68B', N'AA2928', N'TT77', N'AAAAN2858', N'力1', 'GG68'
	--			)
	--		OR wAgentCode IN (
	--				N'GG68B', N'AA2928', N'TT77', N'AAAAN2858', N'力1', 'GG68'
	--			)
	--		)

	--------------------------------------------------------------
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sEmployeeAgentCodeIn  varchar(14) 
	select @sEmployeeAgentCodeIn = wAgentCodeIn from dbo.mAgent where wLineGrp='Z' And wShareGrp='ZZS' And wAgentCode_Old='ZZS1' And wType ='AGENT' AND wStatus = 'A'

	DECLARE @sMoneyRate AS NUMERIC(18,4)= 0.5
	DECLARE @sShareRate AS NUMERIC(18,4)= 0.1
	
	DECLARE @sDayInterestRate AS NUMERIC(12,6) 

	
	IF	(@pStatus IN ('I','A'))
	BEGIN
		EXEC util.RecalAgentBalRollingMonth
		@pAgentCodeIn = @pAgentCodeIn,
		@pFYearMth = @pYearMth,
		@pTYearMth = @pYearMth,
		@pPreview = 'N',
		@pUpdate = N'Y'
	END

	-- 
	IF @pCompNo = 0
	BEGIN
		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	END
	ELSE
	BEGIN
		SET @sDefaultMainCompNo = @pCompNo
	END

	DECLARE @sDate DATE
	DECLARE @sFirstDate DATE
	DECLARE @sNow DATE
	DECLARE @sCurrentYearMonth VARCHAR(6)
	DECLARE @sIsDeductBFExp VARCHAR(1)

	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');

	SET @sDate = DATEADD(DAY, - 1, DATEADD(MM,1,LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-01'))	-- if @yearMth = '201608', 2016-08-31
	SET @sFirstDate =  LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-01'
	
	SELECT @sDayInterestRate = MIN(mir.wInterestRate) / 365 * (DATEDIFF(DAY,@sFirstDate ,@sDate) + 1)
	FROM dbo.mInterestRate mir
	WHERE mir.wYear + mir.wMonth = @pYearMth

	SELECT @sNow = ecs.wDate FROM dbo.eCompShift ecs WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0
	SELECT @sCurrentYearMonth = CONCAT(LEFT(CAST(@sNow AS VARCHAR(10)), 4), SUBSTRING(CAST(@sNow AS VARCHAR(10)), 6, 2));

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCapitalTran VARCHAR(1);

	SET @sTable = 'eCapitalTran';
	SET @sDateTime = @sDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT;

	SELECT @sIsDeductBFExp = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_MONTHLYINTEREST_DEDUCTBFEXP'

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	exec spq.GetCurrList '', '', @pYearMth, ''

	--Get Month Currency Rate------------------------------------------------------
	CREATE TABLE #tmpMthCurrRate
	(	
		wYearMth			VARCHAR(6),
		wType				VARCHAR(10),
		wCurrCode			VARCHAR(3), 
		wToCurrCode			VARCHAR(3), 
		wFxRate				NUMERIC(12,6) default 0, 
		wFxRateDivide		NUMERIC(12,6) default 0, 
		wFxRateDaily		NUMERIC(12,6) default 0, 
		wFxRateDivideDaily	NUMERIC(12,6) default 0
	);

	INSERT INTO #tmpMthCurrRate        
	EXEC [spq].[GetMthEndCurrList] @pYearMth

	;With cteCurr as (
		Select wCurrCode, wCurrCode AS wToCurrCode from #tmpMthCurrRate Group by wCurrCode
	)
	INSERT INTO #tmpMthCurrRate
			( wYearMth, wType, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily )		
	Select cu.wYearMth, cu.wType, c.wCurrCode, c.wToCurrCode, 1, 1, 1, 1
	From cteCurr c
	Left Join #tmpMthCurrRate cu on cu.wCurrCode=c.wCurrCode And cu.wToCurrCode=c.wToCurrCode
	Where cu.wCurrCode is null
	--------------------------------------------------------------------------
	
	DECLARE @sToHKDFxRate NUMERIC(12,6) =0
	 SELECT @sToHKDFxRate = wFxRate FROM dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) WHERE wCurr = 'CNY' AND wToCurr = 'HKD'

	----
	IF (
			@pStatus = 'A'
			OR @pStatus = 'I'
			)
	BEGIN

		-- GET 尚餘罸息
		-- 以日RATE 計算
		;WITH cteAllIOUPenalty AS 
		(
			 SELECT RowID, wAgentCodeIn, wCurPenalty, wTotSettleAmt, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent, 
			 wStatus, wLastSettleDate, wMType, wCurPenaltyHKD, wTotSettleAmtHKD
			 FROM dbo.eIOUPenalty AS eip
			 UNION ALL
			 SELECT RowID, wAgentCodeIn, wCurPenalty, wTotSettleAmt, wCurrCode, wActionType, wDisable_Current, wDisable_Permanent, 
			 wStatus, wLastSettleDate, wMType, wCurPenaltyHKD, wTotSettleAmtHKD 
			 FROM arch.vwIOUPenalty AS vip
		)
		INSERT INTO #sTmpIOUPenaltyList
		SELECT ip.wAgentCodeIn,
			convert(NUMERIC(18, 4), isnull(sum(ip.wCurPenalty * cr.wFxRate), 0) - isnull(sum(ip.wTotSettleAmt * cr.wFxRate), 0)) AS wPenalty
		FROM cteAllIOUPenalty ip
		INNER JOIN dbo.mAgent ag
			ON ag.wAgentCodeIn = ip.wAgentCodeIn
		INNER JOIN #tmpCurrRate cr
			ON ip.wCurrCode = cr.wCurrCode AND cr.wToCurrCode = 'HKD'
		WHERE ip.wActionType = ''
			AND ip.wDisable_Current != 1
			AND ip.wDisable_Permanent != 1
			AND (
				ip.wStatus = 'O'
				OR ip.wLastSettleDate IS NULL
				OR ip.wLastSettleDate > @sDate
				)
			AND (ip.wMType = 'IOU')
			AND (
				@pLineGrp = ''
				OR ag.wLineGrp = @pLineGrp
				)
		GROUP BY ip.wAgentCodeIn
		HAVING (isnull(SUM(ip.wCurPenaltyHKD), 0) - isnull(SUM(ip.wTotSettleAmtHKD), 0)) <> 0
		
		--GET 欠前消費,欠前卡消費
		IF (@sIsDeductBFExp = 'Y')
		BEGIN
			;WITH cteBFExp AS
			(
				SELECT RowID, wAgentCodeIn, wExpGroup, wInAmt, wInAmtHKD, wTotSetAmt, wTotSetAmtHKD, wStatus, wLastSettleDate, wItemGrp, wActionType, wCurrCode FROM dbo.eBFTran
				UNION
				SELECT RowID, wAgentCodeIn, wExpGroup, wInAmt, wInAmtHKD, wTotSetAmt, wTotSetAmtHKD, wStatus, wLastSettleDate, wItemGrp, wActionType, wCurrCode FROM arch.vwBFTran
			)
			INSERT INTO #sTmpBFExpList
					( wAgentCodeIn ,
					  wBFExpAmount ,
					  wBFExpCardAmount
					)
			SELECT bf.wAgentCodeIn,
					SUM(CASE WHEN ISNULL(bf.wExpGroup,'') != 'UO' THEN (ISNULL(bf.wInAmt,0) - ISNULL(bf.wTotSetAmt,0)) / cr.wFxRateDivide ELSE 0 END) AS wBFExpAmt,
					SUM(CASE WHEN ISNULL(bf.wExpGroup,'') = 'UO' THEN (ISNULL(bf.wInAmt,0) - ISNULL(bf.wTotSetAmt,0)) / cr.wFxRateDivide ELSE 0 END) AS wBFExpCardAmt
			FROM
				cteBFExp bf
			INNER JOIN
				dbo.mAgent ma ON ma.wAgentCodeIn = bf.wAgentCodeIn
			INNER JOIN #tmpMthCurrRate cr
				ON bf.wCurrCode = cr.wCurrCode AND cr.wToCurrCode = 'HKD'
			WHERE 
				(bf.wStatus = 'O' or bf.wLastSettleDate is null or bf.wLastSettleDate > @sDate)
				and (bf.wItemGrp = 'BFEXP')
				and (@pLineGrp = '' or (ma.wLineGrp = @pLineGrp or ma.wViewGrp = @pLineGrp))
				AND (ISNULL(@pAgentCodeIn,'') = '' OR (bf.wAgentCodeIn = @pAgentCodeIn))
				AND bf.wActionType = ''
			GROUP BY 
				bf.wAgentCodeIn
			HAVING 
				(isnull(SUM(bf.wInAmt),0)- isnull(SUM(bf.wTotSetAmt),0))<>0
		END
		
		------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-- 有月息的Agent 戶口
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wType, wTranType, wStatus, wLastSettleDate, wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
			wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, wCounter, wAgentCodeIn
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wType, wTranType, wStatus, wLastSettleDate, wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
			wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, wCounter, wAgentCodeIn FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
		)
		SELECT 
			RowID, wType, wTranType, wStatus, wLastSettleDate, 
			wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
			wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, 
			wCounter, wAgentCodeIn 
		INTO #sTmpCapitalList
		FROM cteAllCapitalTran ect
		WHERE ect.wType = 'M'
			AND ect.wTranType = 'CS'
			AND (
				ect.wStatus = 'O'
				OR Convert(DATE, ect.wLastSettleDate) >= @sDate		-- if 31/08/2016 提走, 都有息
				)
			AND (
				Convert(DATE, ect.wOrgDate) <= DATEADD(DAY,-1,@sDate)		-- get 單 up to 30/08/2016
				)
			AND ect.wRefNo NOT IN (SELECT ect2.wRefNo 
									FROM cteAllCapitalTran ect2 WHERE 
										ect2.wType = 'M'
									AND 
										ect2.wTranType = 'CS'
									AND 
										(
										ect.wStatus = 'O'
										OR Convert(DATE, ect.wLastSettleDate) >= @sDate
									)
									AND
										Convert(DATE, ect2.wCurDateTime) >= @sDate
									AND 
										ISNULL(ect2.wLinkRefNo ,'')!=''
									)
			AND (ect.wCurrCode = 'HKD' OR ect.wCurrCode = 'CNY' ) -- only hkd, have cny later but rollex have not handle now 20150928

			AND (@pCompNo = 0 OR ect.wCompNo = @pCompNo)
			AND (@pCageCodeIn = '' OR ect.wCageCodeIn = @pCageCodeIn)
			AND ect.wAgentCodeIn <> @sExcludeAgent
	
		--------------------------------------------------------------
		;WITH cteCapital AS (
			SELECT stcl.wAgentCodeIn FROM #sTmpCapitalList stcl GROUP BY stcl.wAgentCodeIn
		)
		INSERT INTO #sTmpAgentLvlList_lv
		(
			wUpLvlAgentCodeIn,
			wAgentCodeIn,
			wAgentLevel,
			wShareLevel
		)
		SELECT
			DISTINCT -- 如果上下線都有月息..會出現重覆記錄
			ma.wUpLvlAgentCodeIn, 
			mal.wAgentCodeIn,
			ma.wAgentLevel,
			CASE WHEN cc.wagentCodeIn IN (SELECT cc.wAgentCodeIn FROM #sSpecialAgent) THEN 1 ELSE mal2.wShareLevel END AS wShareLevel
			--mal2.wShareLevel
		FROM dbo.mAgentLevel mal
		INNER JOIN dbo.mAgent ma
			ON mal.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN cteCapital cc
			ON mal.wLvlAgentCodeIn = cc.wAgentCodeIn 
		INNER JOIN dbo.mAgentLevel mal2
			ON mal.wAgentCodeIn = mal2.wAgentCodeIn
			AND mal.wAgentCodeIn = mal2.wLvlAgentCodeIn
			AND (
				mal2.wEffectYearMth <= @pYearMth
				AND (
					mal2.wExpireYearMth = ''
					OR mal2.wExpireYearMth >= @pYearMth
					)
				)
		WHERE (
				mal.wEffectYearMth <= @pYearMth
				AND (
					mal.wExpireYearMth = ''
					OR mal.wExpireYearMth >= @pYearMth
					)
				)
		-------------------------------------------------------------------------------------------
		;WITH cteCapital AS (
			SELECT stcl.wAgentCodeIn FROM #sTmpCapitalList stcl GROUP BY stcl.wAgentCodeIn
		)
		INSERT INTO #sTmpAgentLvlList
		(
			wLvlAgentCodeIn,
			wAgentCodeIn,
			wAgentLevel
		)
		SELECT
			mal.wLvlAgentCodeIn, 
			mal.wAgentCodeIn,
			mal.wAgentLevel
		FROM dbo.mAgentLevel mal
		INNER JOIN cteCapital cc
			ON mal.wLvlAgentCodeIn = cc.wAgentCodeIn 
		WHERE (
				mal.wEffectYearMth <= @pYearMth
				AND (
					mal.wExpireYearMth = ''
					OR mal.wExpireYearMth >= @pYearMth
					)
				)

		;WITH cteMaxLevelAgent AS (
			SELECT 
				stall.wAgentCodeIn,
				MAX(stall.wAgentLevel) AS wMaxAgentLevel
			FROM #sTmpAgentLvlList stall
			GROUP BY stall.wAgentCodeIn
		)
		INSERT INTO #sAgentLvlList
		(
			wAgentCodeIn,
			wLvlAgentCodeIn
		)
		SELECT stall.wAgentCodeIn,
			stall.wLvlAgentCodeIn 
		FROM #sTmpAgentLvlList stall
		LEFT JOIN cteMaxLevelAgent cmla
			ON cmla.wAgentCodeIn = stall.wAgentCodeIn
		WHERE stall.wAgentLevel = ISNULL(cmla.wMaxAgentLevel, stall.wAgentLevel)

		----個人化 - Get 月息戶口連結
		--INSERT INTO #sAgentLvlList
		--(
		--	wAgentCodeIn,
		--	wLvlAgentCodeIn
		--)
		--SELECT aprr.RelatedAgentCodeIn, 
		--	AgentCodeIn
		--FROM SUNERP.dbo.AgentProfileRollingRelated aprr
		--WHERE aprr.RecStatus = 'A'
		--	AND aprr.RollTypeCode = 'MI'
		
		------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-- OP#24509 Get Rolling Sum 月息計算業績方法:(澳門+韓國+澳洲+越南+柬埔寨+菲律賓)A數+(菲律賓)B數/2,全部以HKD結算
		-- OP#26186 月息及股東倍數新計法(19年4月起用)
		/*
			1. 如下線月息轉碼不達標, 月息只收0.5%的話, 該下線之轉碼歸上線;
			2. 如下線月息轉碼剛好1:1達標, 月息收1%的話, 該下線之轉碼不歸上線;
			3. 如下線月息轉碼大於1:1超標, 月息收1%的話, 該下線超出1:1 之轉碼歸上線.

			OP#32631 菲律賓西港新月息計劃
			1. 新月息需要在月息單上加FLAG 辨認出是新月息單 
			2. 新月息轉碼業績計算標準: 菲律賓&西港A 100% + 菲律賓&西港B 50% (本戶連下線 但需要減去下線達標月息及新月息轉碼數)回報%業績1倍 = 0.5%業績2倍 = 1.0%業績5倍 = 1.2%

			OP#33739 股本月息業績偷食處理
			偷食時需要 / 2 先向上推

			OP#37247 更改存款回贈/月息/股東業績計算公式
			轉碼不足月息本金1倍: 以存款回贈公式計算
			轉碼達到月息本金1倍: 回贈0.2%
			轉碼達到月息本金2倍: 回贈0.4%
			轉碼達到月息本金3倍: 回贈0.6%
			轉碼達到月息本金4倍: 回贈0.8%
			轉碼達到月息本金5倍: 回贈1%
		*/

		--SELECT stcl.wAgentCodeIn, SUM(wAmount) AS wMthIntAmt FROM #sTmpCapitalList stcl　 GROUP BY stcl.wAgentCodeIn

		;WITH cteCapital AS (
			SELECT stcl.wAgentCodeIn, SUM(wAmount * cr.wFxRate) AS wMthIntAmt 
			FROM #sTmpCapitalList stcl
			LEFT JOIN dbo.fnGetCurrList('','HKD',@sCurrentYearMonth,'','') cr 
			ON stcl.wCurrCode = cr.wCurr
			GROUP BY stcl.wAgentCodeIn
		), cteRolling AS (
			SELECT 
			sall.wShareLevel
			,sall.wUpLvlAgentCodeIn
			,sall.wAgentCodeIn
			,sall.wAgentLevel
			,ISNULL(cc.wMthIntAmt,0) AS wMthIntAmt
			,SUM(ISNULL(mabrm.wRollingAPlayHKD + CASE WHEN (mc.wLocationGrp = 'philip02' OR mabrm.wCompNo = 54) THEN mabrm.wRollingBPlayHKD / 2 ELSE 0 END,0)) AS wRolling
			,SUM(ISNULL(mabrm.wRollingSecretPlayHKD, 0)) AS wRollingSecretPlay
			,cast(0 as decimal(22,4)) AS wUpLvRolling -- 推上上線的ROLLING
			,cast(0 as decimal(22,4)) AS wDnLvRolling -- 下線推上黎的ROLLING
			,cast(0 as decimal(22,4)) AS wRealRolling -- 自己用左黎扣月息的ROLLING
			,cast(0 as decimal(22,4)) AS wDnLvGoalRolling -- 下線用左黎扣月息的ROLLING
			FROM #sTmpAgentLvlList_lv sall				
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm
				ON mabrm.wAgentCodeIn = sall.wAgentCodeIn
				AND mabrm.wYearMth = @pYearMth
			LEFT JOIN dbo.mCompany mc
				ON mc.wCompNo = mabrm.wCompNo
			LEFT JOIN cteCapital cc
				ON sall.wAgentCodeIn = cc.wAgentCodeIn
			GROUP BY sall.wShareLevel
			,sall.wUpLvlAgentCodeIn
			,sall.wAgentCodeIn
			,sall.wAgentLevel		
			,ISNULL(cc.wMthIntAmt,0)	
			
		)

		SELECT cr.wShareLevel,
			   cr.wUpLvlAgentCodeIn,
               cr.wAgentCodeIn,
               cr.wAgentLevel,
               cr.wMthIntAmt,
               cr.wRolling,
			   cr.wRollingSecretPlay,
               cr.wUpLvRolling,
			   cr.wDnLvRolling,
               cr.wRealRolling,
			   cr.wDnLvGoalRolling,
			   cast(0 as decimal(18,6)) AS wMthIntRate
		INTO #sAgentRolling
		FROM cteRolling cr
		ORDER BY cr.wAgentLevel DESC
				
		DECLARE @sLoopEND INT = 1, @sLoopStart INT = 10
		WHILE (@sLoopStart >= @sLoopEND)
		BEGIN
			IF (SELECT COUNT(1) FROM #sAgentRolling WHERE wAgentLevel = @sLoopStart) > 0
			BEGIN
				UPDATE ar SET
				ar.wRealRolling = IIF(wMthIntAmt > 0,
								  CASE WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 1 AND (wRolling + wDnLvRolling) / wMthIntAmt < 2 THEN CAST(wMthIntAmt as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 2 AND (wRolling + wDnLvRolling) / wMthIntAmt < 3 THEN CAST(wMthIntAmt * 2 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 3 AND (wRolling + wDnLvRolling) / wMthIntAmt < 4 THEN CAST(wMthIntAmt * 3 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 4 AND (wRolling + wDnLvRolling) / wMthIntAmt < 5 THEN CAST(wMthIntAmt * 4 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 5 THEN CAST(wMthIntAmt * 5 as decimal(18,4))
									   ELSE 0
								  END,
								  0)
				,ar.wUpLvRolling = (wRolling + wDnLvRolling) - 
								  IIF(wMthIntAmt > 0,
								  CASE WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 1 AND (wRolling + wDnLvRolling) / wMthIntAmt < 2 THEN CAST(wMthIntAmt as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 2 AND (wRolling + wDnLvRolling) / wMthIntAmt < 3 THEN CAST(wMthIntAmt * 2 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 3 AND (wRolling + wDnLvRolling) / wMthIntAmt < 4 THEN CAST(wMthIntAmt * 3 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 4 AND (wRolling + wDnLvRolling) / wMthIntAmt < 5 THEN CAST(wMthIntAmt * 4 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling) / wMthIntAmt >= 5 THEN CAST(wMthIntAmt * 5 as decimal(18,4))
									   ELSE 0
								  END,
								  0) - (wRollingSecretPlay / 2) --偷食轉碼 達唔達標都要減半
				-- 直接計算息率
				,ar.wMthIntRate = IIF(wMthIntAmt > 0,
								  CASE WHEN (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt >= 1 AND (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt < 2 THEN CAST(0.2 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt >= 2 AND (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt < 3 THEN CAST(0.4 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt >= 3 AND (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt < 4 THEN CAST(0.6 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt >= 4 AND (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt < 5 THEN CAST(0.8 as decimal(18,4))
									   WHEN (wRolling + wDnLvRolling - (wRollingSecretPlay / 2)) / wMthIntAmt >= 5 THEN CAST(1 as decimal(18,4))
									   ELSE (@sDayInterestRate * 100)
								  END,
								  0)
				FROM #sAgentRolling ar 
				WHERE wAgentLevel = @sLoopStart

				IF (SELECT COUNT(1) FROM #sAgentRolling ar WHERE ar.wAgentLevel = @sLoopStart - 1) > 0
				BEGIN
					
					;WITH cteUp AS (
						SELECT * FROM #sAgentRolling ar WHERE ar.wAgentLevel = @sLoopStart - 1	
					), cteDown AS (
						SELECT * FROM #sAgentRolling ar WHERE ar.wAgentLevel = @sLoopStart AND ar.wUpLvRolling <> 0 --因為偷食需要推上去負佢轉碼
					), cteDownGroup AS (
						SELECT up.wAgentCodeIn
						, SUM(dn.wUpLvRolling) AS wUpLvRolling
						, SUM(dn.wRealRolling + dn.wDnLvGoalRolling) AS wUpLvGoalRolling
						FROM cteUp up
						INNER JOIN cteDown dn
						ON up.wAgentCodeIn = dn.wUpLvlAgentCodeIn
						AND dn.wShareLevel = up.wShareLevel
						GROUP BY up.wAgentCodeIn
					)

					UPDATE up 
					SET up.wDnLvRolling = dn.wUpLvRolling 
					, up.wDnLvGoalRolling = dn.wUpLvGoalRolling
					FROM #sAgentRolling up
					INNER JOIN cteDownGroup dn
					ON up.wAgentCodeIn = dn.wAgentCodeIn

				END
			END
			SET @sLoopStart = @sLoopStart - 1
		END


		--SELECT *
		--FROM #sAgentRolling 
		--WHERE wRealRolling > 0
		--ORDER BY wAgentCodeIn

		SELECT wAgentCodeIn AS wAgentCodeIn
		,wRolling + wDnLvRolling AS wRolling
		,wMthIntRate AS wMthIntRate
		INTO #sTmpRollSum
		FROM #sAgentRolling 
		WHERE wRolling + wDnLvRolling > 0 

		--;WITH cteCapital AS (
		--	SELECT stcl.wAgentCodeIn FROM #sTmpCapitalList stcl GROUP BY stcl.wAgentCodeIn
		--)
		--SELECT 
		--	cc.wAgentCodeIn,
		--	SUM(mabrm.wRollingAPlayHKD + CASE WHEN (mc.wLocationGrp = 'philip02') THEN mabrm.wRollingBPlayHKD / 2 ELSE 0 END) AS wRolling
		--INTO #sTmpRollSum
		--FROM cteCapital cc
		--INNER JOIN #sAgentLvlList sall
		--	ON sall.wLvlAgentCodeIn = cc.wAgentCodeIn
		--INNER JOIN dbo.mAgentBalRollingMonth mabrm
		--	ON mabrm.wAgentCodeIn = sall.wAgentCodeIn
		--INNER JOIN dbo.mCompany mc
		--	ON mc.wCompNo = mabrm.wCompNo
		--WHERE mabrm.wYearMth = @pYearMth
		--GROUP BY cc.wAgentCodeIn

		--SELECT * FROM #sTmpAgentLvlList_lv 
		--SELECT * FROM #sAgentRolling
		--SELECT * FROM #sTmpRollSum 
		------------------------------------------------------------------------------------------------------------------------------------------------------------------
		--GET 尚未派月息記錄
		INSERT INTO #MonthlyInterestWorkList
		(
			RowID ,
			wCapitalTranRID ,
			wAgentCodeIn ,
			wAgentCode ,
			wAgentCName,
			wAgentCode_Display,
			wCustomerRID ,
			wCurrCode,
			wFxRate,
			wCustCName ,
			wCompNo,
			wCompName,
			wCageCodeIn,
			wCageName,
			wCounter,
			--wMonthlyInterestDay		NVARCHAR(1),	--是否派息日
			wRefNo,
			wOrgDate,
			wInterestDate, --派息日期
			wYearMth,
			wCapitalAmount,
			wTtlCapitalAmount,
			wTtlRolling,
			wRate,
			wInterestAmount,
			wOrgInterestAmount,
			wTtlPenalty,
			wChargePenalty,
			wBFExpAmount,
			wChargeBFExpAmount,
			wBFExpCardAmount,
			wChargeBFExpCardAmount,
			wRealPenalty,
			wRealInterestAmount,
			wRealBFExpAmount,
			wRealBFExpCardAmount,
			wConfrimInterestAmount,
			wConfrimPenalty,
			wConfrimPoint,
			wConfirmBFExpAmount,
			wConfirmBFExpCardAmount,
			wPenaltyID,
			wRemark,
			wGuid,
			wIsPaidInterestOnly,
			wStatus,
			wUpdByCName,
			wUpdDt
		)
		SELECT isnull(emi.RowID, - 1) AS RowID,
			ect.RowID AS wCapitalTranRID,
			ag.wAgentCodeIn,
			ag.wAgentCode,
			ag.wAgentCode_Display,
			ag.wCName AS wAgentCName,
			ect.wCustomerRid,
			ect.wCurrCode,
			CASE WHEN ect.wCurrCode = 'HKD' THEN 1 ELSE @sToHKDFxRate END,
			mc.wCustCName,
			ect.wCompNo,
			wCompName =mcp.wCName,
			ect.wCageCodeIn,
			wCageName = mc2.wCName,
			ect.wCounter,
			ect.wRefNo,
			ect.wOrgDate,
			wInterestDate =
			CASE WHEN
				--IF @sDate = 1 號 ,就拿番大過上一個月最後一天的月息單出來 example: 月息單日期是 31/1 二月份的月息 會於 1/3 顯示
				DAY(@sDate)=1 and DAY(ect.wOrgDate)>DAY(DATEADD(DD,-1,@sDate)) and DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),DATEADD(DD,-1,@sDate)), Convert(Date,ect.wOrgDate)) = DATEADD(DD,-1,@sDate)  
			THEN
				CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))-1),DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))),101)
			WHEN 
				--If 該月只有28號, 就不顯示存款日期是29 以後的單出來 只顯示到28號
				DAY(ect.wOrgDate)>DAY(@sDate)
			THEN	
				DATEADD(DD,1,DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate)))
			ELSE
				DATEADD (MM ,DATEDIFF(MONTH,Convert(Date,ect.wOrgDate),@sDate), Convert(Date,ect.wOrgDate))
			END 
			 ,
			wYearMth = @pYearMth,
			wCapitalAmount = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), ect.wAmount) ELSE emi.wCapitalAmount END,
			wTtlCapitalAmount = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN   ttlect.wTtlCapital ELSE emi.wTtlCapitalAmount END ,
			wTtlRolling = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN  ISNULL(strs.wRolling,0) ELSE emi.wTtlRolling END,
			IIF(pio.wAgentCodeIn IS NULL, ISNULL(strs.wMthIntRate, (@sDayInterestRate * 100)), pio.wRate),
			--Convert(NUMERIC(18,4),isnull(ect.wAmount,0) * (isnull(ect.wRate,0)/100)) as wInterestAmount,
			wInterestAmount = 
			CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
				CASE WHEN CAST(YEAR(ect.wOrgDate) as NVARCHAR(4)) + RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, ect.wOrgDate)),2 ) = @pYearMth THEN
					ect.wAmount * (IIF(pio.wAgentCodeIn IS NULL, ISNULL(strs.wMthIntRate, (@sDayInterestRate * 100)), pio.wRate) /100) / (DATEDIFF(DAY,@sFirstDate ,@sDate) + 1)  * (DATEDIFF(DAY,CONVERT(DATE,ect.wOrgDate),@sDate) + 1)  
				ELSE 
					ect.wAmount * (IIF(pio.wAgentCodeIn IS NULL, ISNULL(strs.wMthIntRate, (@sDayInterestRate * 100)), pio.wRate) /100 )
				END
			ELSE emi.wInterestAmount END ,
			wOrgInterestAmount = 
			CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
				CASE WHEN CAST(YEAR(ect.wOrgDate) as NVARCHAR(4)) + RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, ect.wOrgDate)),2 ) = @pYearMth THEN
					ect.wAmount * (IIF(pio.wAgentCodeIn IS NULL, ISNULL(strs.wMthIntRate, (@sDayInterestRate * 100)), pio.wRate) /100) / (DATEDIFF(DAY,@sFirstDate ,@sDate) + 1)  * (DATEDIFF(DAY,CONVERT(DATE,ect.wOrgDate),@sDate) + 1)  
				ELSE 
					ect.wAmount * (IIF(pio.wAgentCodeIn IS NULL, ISNULL(strs.wMthIntRate, (@sDayInterestRate * 100)), pio.wRate) /100 )
				END
			ELSE emi.wOrgInterestAmount END ,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), isnull(tioupl.wPenalty, 0)) ELSE emi.wTtlPenalty END  AS wTtlPenalty,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y'  THEN Convert(NUMERIC(18, 4), 0) ELSE emi.wChargePenalty END AS wChargePenalty,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), isnull(tbel.wBFExpAmount, 0)) ELSE emi.wBFExpAmount END  AS wTtlBFExpAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y'  THEN Convert(NUMERIC(18, 4), 0) ELSE emi.wChargeBFExpAmount END AS wChargeBFExpAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), isnull(tbel.wBFExpCardAmount, 0)) ELSE emi.wBFExpCardAmount END  AS wTtlBFExpCardAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y'  THEN Convert(NUMERIC(18, 4), 0) ELSE emi.wChargeBFExpCardAmount END AS wChargeBFExpCardAmount,
			Convert(NUMERIC(18, 4), 0) AS wRealPenalty,
			Convert(NUMERIC(18, 4), 0) AS wRealInterestAmount,
			CONVERT(NUMERIC(18, 4), 0) AS wRealBFExpAmount,
			Convert(NUMERIC(18, 4), 0) AS wRealBFExpCardAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN  Convert(NUMERIC(18, 4), 0) ELSE emi.wConfrimInterestAmount  END AS wConfrimInterestAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), 0)  ELSE emi.wConfrimPenalty END AS wConfrimPenalty,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), 0)  ELSE emi.wConfrimPoint END AS wConfrimPoint,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), 0)  ELSE emi.wConfrimBFExpAmount END AS wConfrimBFExpAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN Convert(NUMERIC(18, 4), 0)  ELSE emi.wConfrimBFExpCardAmount END AS wConfrimBFExpCardAmount,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN 0 ELSE  emi.wPenaltyID  END AS wPenaltyID,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN '' ELSE emi.wRemark END AS wRemark,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN '' ELSE emi.wGuid END AS wGuid,
			(CASE WHEN pio.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END) AS wIsPaidInterestOnly,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN 'N' ELSE emi.wStatus END AS wStatus,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN NULL ELSE uu.wCName END AS wUpdByCName,
			CASE WHEN emi.RowID IS null OR @pAction = 'Y' THEN NULL ELSE emi.wUpdDt END AS wUpdDt
		FROM #sTmpCapitalList ect
		LEFT JOIN dbo.mCustomer mc
			ON ect.wCustomerRid = mc.RowID
		LEFT JOIN dbo.mCompany mcp
			ON ect.wCompNo = mcp.wCompNo
		INNER JOIN dbo.mAgent ag
			ON ag.wAgentCodeIn = ect.wAgentCodeIn
		LEFT JOIN #sTmpAgentList_PaidInterestOnly pio
			ON pio.wAgentCodeIn = ect.wAgentCodeIn
		LEFT JOIN #sTmpIOUPenaltyList tioupl
			ON ect.wAgentCodeIn = tioupl.wAgentCodeIn
		LEFT JOIN (
			SELECT ect.wAgentCodeIn,
				SUM(ect.wAmount * cr.wFxRate_Mth) AS wTtlCapital
			FROM #sTmpCapitalList ect
			INNER JOIN #tmpCurrRate cr
				ON ect.wCurrCode = cr.wCurrCode AND cr.wToCurrCode = 'HKD'
			GROUP BY ect.wAgentCodeIn
			) ttlect
			ON ect.wAgentCodeIn = ttlect.wAgentCodeIn
		LEFT JOIN #sTmpRollSum strs
			ON  ect.wAgentCodeIn = strs.wAgentCodeIn
		INNER JOIN dbo.mCompanyLineGrp AS mclg
			ON mclg.wCompNo = ect.wCompNo
				AND mclg.wCageCodeIn = ect.wCageCodeIn
				AND mclg.wLineGrp = @pLineGrp
				AND mclg.wHaveCounter = 1
		INNER JOIN dbo.mCompanyLineGrp AS mclgt
			ON mclgt.wCompNo = ect.wCompNo
				AND mclgt.wCageCodeIn = ect.wCageCodeIn
				AND mclgt.wLineGrp = ''
				AND mclgt.wHaveCounter = 1
		LEFT JOIN dbo.eMonthlyInterest AS emi
			ON ect.RowID = emi.wCapitalTranRid
				AND emi.wYearMth = @pYearMth
				AND (emi.wStatus = 'A' OR emi.wStatus = 'P')
		LEFT OUTER JOIN dbo.mUsr AS uu
			ON emi.wUpdBy = uu.RowID
		LEFT JOIN dbo.mCage AS mc2
			ON mc2.wCageCodeIn = ect.wCageCodeIn
		LEFT JOIN #sTmpBFExpList tbel
			ON tbel.wAgentCodeIn = ect.wAgentCodeIn
		WHERE ect.RowID NOT IN (
				SELECT wCapitalTranRID
				FROM dbo.eMonthlyInterest
				WHERE wStatus = 'S'
					AND wYearMth = @pYearMth
				)
			--AND Convert(DATE, DateAdd(MM, 1, ect.wOrgDate)) <= @sDate
			AND ag.wAgentCodeIn != @sEmployeeAgentCodeIn
			AND (
				mclg.wEffectYearMth <= @pYearMth
				AND (
					mclg.wExpireYearMth = ''
					OR mclg.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				mclgt.wEffectYearMth <= @pYearMth
				AND (
					mclgt.wExpireYearMth = ''
					OR mclgt.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				(
					@pLineGrp = ''
					AND CONCAT(',',ISNULL(mclg.wCounterExcludeLineGrp, ''),',') NOT LIKE '%,' + ISNULL(ag.wLineGrp, 'X') + ',%'
					AND CONCAT(',',ISNULL(mclg.wCounterExcludeLineGrp, ''),',') NOT LIKE '%,' + ISNULL(ag.wViewGrp, 'X') + ',%'
					--and 
					--	mclg.wLineGrp=''
					)
				OR (
					@pLineGrp != ''
					AND
					--Exclude Mix Counter LineGrp
					(ISNULL(mclgt.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wLineGrp, 'X') + '%'
						Or ISNULL(mclgt.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wViewGrp, 'X') + '%'
					)
					--and 
					--	mclg.wLineGrp=@pLineGrp
					)
				)
			AND (
				@pLineGrp = ''
				OR (ag.wLineGrp = @pLineGrp Or ag.wViewGrp = @pLineGrp)
				)
			AND (
				@pLocationGrp = ''
				OR mcp.wLocationGrp = @pLocationGrp
				)
			AND (ISNULL(@pAgentCodeIn,'') = ''
				OR ect.wAgentCodeIn = @pAgentCodeIn)

		--SELECT * FROM #MonthlyInterestWorkList ORDER BY wRefNo
		--DELETE
		--FROM #MonthlyInterestWorkList
		--WHERE CAST(YEAR(wInterestDate) as NVARCHAR(4)) +  RIGHT ('0'+convert(NVARCHAR(2), DATEPART(mm, wInterestDate)),2 ) != @pYearMth
		
		/* 2020-01-04 handle partial 
		UPDATE tmi
		SET 
		    tmi.wInterestDate = @sDate,
			tmi.wRate = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
									0.5
								ELSE 									
									tmi.wRate
								END,
			tmi.wInterestAmount = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
									tmi.wCapitalAmount * 0.5 / 100
								ELSE 
									
									emi.wInterestAmount
								END
		FROM #MonthlyInterestWorkList tmi
		LEFT JOIN dbo.eMonthlyInterest AS emi
			ON tmi.RowID = emi.wCapitalTranRid
		WHERE tmi.wAgentCodeIn IN ('1000010528','1000017976','1000033715', '1000010471')

		
		UPDATE tmi
		SET 
		    tmi.wInterestDate = @sDate,
			tmi.wRate = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
									1
								ELSE 									
									tmi.wRate
								END,
			tmi.wInterestAmount = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
									tmi.wCapitalAmount / 100
								ELSE 
									
									emi.wInterestAmount
								END
		FROM #MonthlyInterestWorkList tmi
		LEFT JOIN dbo.eMonthlyInterest AS emi
			ON tmi.RowID = emi.wCapitalTranRid
		WHERE tmi.wAgentCodeIn IN ('1000028298', '1000010378')
		*/
		/*
			UPDATE tmi
		SET
		    tmi.wInterestDate = @sDate,
			tmi.wRate = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 									
									CASE WHEN (tmi.wTtlCapitalAmount > ISNULL(tmi.wTtlRolling,0) And tmi.wIsPaidInterestOnly='N') THEN 
										@sMoneyRate
									ELSE 
										tmi.wRate
									END
								ELSE 									
									tmi.wRate
								END,
			tmi.wInterestAmount = CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
							
									--CASE WHEN CONVERT(DATE, tmi.wOrgDate) <= '2015-01-31' THEN
									--	tmi.wOrgInterestAmount
									--ELSE
											CASE WHEN (tmi.wTtlCapitalAmount > ISNULL(tmi.wTtlRolling,0) And tmi.wIsPaidInterestOnly='N') THEN 
												tmi.wOrgInterestAmount * @sMoneyRate
											ELSE 
												tmi.wOrgInterestAmount
											END
									--END
								ELSE 
									
									emi.wInterestAmount
								END,
			tmi.wOrgPoint = 0,
							--CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
							
							--		CASE WHEN CONVERT(DATE, tmi.wOrgDate) <= '2015-01-31' THEN
							--			0
							--		ELSE
							--				CASE WHEN (tmi.wTtlCapitalAmount > ISNULL(tmi.wTtlRolling,0) And tmi.wIsPaidInterestOnly='N') THEN
							--					tmi.wOrgInterestAmount * @sShareRate
							--				ELSE 
							--					0
							--				END
							--		END
							--	ELSE 
									
							--		emi.wOrgPoint
							--	END,
			tmi.wPoint = 0
							--CASE WHEN emi.RowID IS NULL OR @pAction = 'Y' THEN 
							
							--		CASE WHEN CONVERT(DATE, tmi.wOrgDate) <= '2015-01-31' THEN
							--			0
							--		ELSE
							--				CASE WHEN (tmi.wTtlCapitalAmount > ISNULL(tmi.wTtlRolling,0) And tmi.wIsPaidInterestOnly='N') THEN
							--					tmi.wOrgInterestAmount * @sShareRate-- * tmi.wFxRate --Remark by mark OP#14297
							--				ELSE 
							--					0
							--				END
							--		END
							--	ELSE 
									
							--		emi.wPoint
							--	END

		FROM #MonthlyInterestWorkList tmi
		LEFT JOIN dbo.eMonthlyInterest AS emi
			ON tmi.RowID = emi.wCapitalTranRid
		*/

		--計萛每張月息單的實出月息及所扣罸息
		DECLARE @stmpPenalty AS NUMERIC(18, 4),
			@stmpBFExp AS NUMERIC(18, 4),
			@stmpBFExpCard AS NUMERIC(18, 4),
			@sCapitalTranRID AS BIGINT,
			@sAgentCodeIn AS varchar(18),
			@sInterestAmount AS NUMERIC(18, 4),
			@sPoint AS NUMERIC(18, 4),
			@sFxRate AS NUMERIC(12, 6),
			--@sMonthlyInterestDay	as NVARCHAR(1),
			--Update Field
			@sRealInterestAmount AS NUMERIC(18, 4),
			@sRealPoint		AS NUMERIC(18, 4),
			@sChargePenalty AS NUMERIC(18, 4),
			@sRealPenalty AS NUMERIC(18, 4),
			@sChargeBFExp AS NUMERIC(18, 4),
			@sRealBFExp AS NUMERIC(18, 4),
			@sChargeBFExpCard AS NUMERIC(18, 4),
			@sRealBFExpCard AS NUMERIC(18, 4)

		DECLARE cuCapitalTran CURSOR FORWARD_ONLY
		FOR
		SELECT wCapitalTranRID,
			wAgentCodeIn,
			wInterestAmount,
			wPoint,
			wFxRate
		FROM #MonthlyInterestWorkList
		ORDER BY wAgentCodeIn,
			wOrgDate

		OPEN cuCapitalTran

		FETCH NEXT
		FROM cuCapitalTran
		INTO @sCapitalTranRID,
			@sAgentCodeIn,
			@sInterestAmount,
			@sPoint,
			@sFxRate

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			SET @stmpPenalty = 0
			SET @stmpBFExp = 0
			SET @stmpBFExpCard = 0
			SET @sRealBFExp = 0
			SET @sRealBFExpCard = 0

			-- 罰息HKD
			SELECT @stmpPenalty = ISNULL(wPenalty,0)
			FROM #sTmpIOUPenaltyList
			WHERE wAgentCodeIn = @sAgentCodeIn
			
			-- 前累消費，卡消費
			SELECT 
				@stmpBFExp = ISNULL(wBFExpAmount,0), 
				@stmpBFExpCard = ISNULL(wBFExpCardAmount,0), 
				@sRealBFExp = ISNULL(wBFExpAmount,0), 
				@sRealBFExpCard = ISNULL(wBFExpCardAmount,0)
			FROM #sTmpBFExpList
			WHERE wAgentCodeIn = @sAgentCodeIn

			--OP#14550 月息 先扣積分
			SET @sRealPoint = @sPoint * @sFxRate * 0.8 - @stmpBFExpCard

			IF @sRealPoint <= 0
			BEGIN
				SET @sChargeBFExpCard = @sPoint * @sFxRate * 0.8
				SET @sRealBFExpCard = @sRealPoint * -1
				SET @sRealPoint = 0
			END
			ELSE
			BEGIN
				--Settle 前累消費卡(以8折結算)
				SET @sChargeBFExpCard = @stmpBFExpCard
				SET @sRealBFExpCard = 0
				SET @sRealPoint = @sRealPoint / 0.8

				--如積分扣完前累消費卡還有餘數，會再扣埋前累消費
				BEGIN
					SET @sRealPoint = @sRealPoint - @stmpBFExp
					IF @sRealPoint <= 0
					BEGIN
						SET @sChargeBFExp = (ISNULL(@sRealPoint, 0) + ISNULL(@stmpBFExp, 0))
						SET @sRealBFExp = @sRealPoint * -1
						SET @sRealPoint = 0
					END
					ELSE
					BEGIN
						SET @sChargeBFExp = ISNULL(@stmpBFExp, 0)
						SET @sRealBFExp = 0
						SET @sRealPoint = @sRealPoint / @sFxRate
					END
				END
			END

			--轉換成HKD 對扣			
			SET @sRealInterestAmount = @sInterestAmount * @sFxRate  - @stmpPenalty
			
			IF @sRealInterestAmount <= 0
			BEGIN
				SET @sChargePenalty = @sInterestAmount * @sFxRate
				SET @sRealPenalty = @sRealInterestAmount * - 1
				SET @sRealInterestAmount = 0
			END
			ELSE
			BEGIN
				--Settle 罰息
				SET @sChargePenalty = @stmpPenalty
				SET @sRealPenalty = 0

				--如利息扣完罰息還有餘數，會先扣前累卡消費，再扣前累消數(不用以8折結算)
				SET @sRealInterestAmount = @sRealInterestAmount - @sRealBFExpCard

				IF @sRealInterestAmount <= 0
				BEGIN
					SET @sChargeBFExpCard = ISNULL(@sChargeBFExpCard,0) + @sRealInterestAmount + @sRealBFExpCard
					SET @sRealBFExpCard = @sRealInterestAmount * - 1
					SET @sRealInterestAmount = 0
				END
				ELSE
				--Settle 前累卡消費
				SET @sChargeBFExpCard = ISNULL(@sChargeBFExpCard,0) + @sRealBFExpCard
				SET @sRealBFExpCard = 0

				--扣前累消費
				SET @sRealInterestAmount = @sRealInterestAmount - @sRealBFExp

				IF @sRealInterestAmount <= 0
				BEGIN
					--SET @sChargeBFExp = ISNULL(@sChargeBFExp,0) + @sRealInterestAmount + @sRealBFExp
					SET @sChargeBFExp = @sRealInterestAmount + @sRealBFExp
					SET @sRealBFExp = @sRealInterestAmount * - 1
					SET @sRealInterestAmount = 0
				END
				ELSE
				BEGIN
					--SET @sChargeBFExp = ISNULL(@sChargeBFExp,0) + @sRealBFExp
					SET @sChargeBFExp = @sRealBFExp
					SET @sRealBFExp = 0
					SET @sRealInterestAmount = @sRealInterestAmount /@sFxRate
				END
			END 

			UPDATE #sTmpIOUPenaltyList
			SET wPenalty = @sRealPenalty
			WHERE wAgentCodeIn = @sAgentCodeIn

			UPDATE #sTmpBFExpList
			SET wBFExpAmount = ISNULL(@sRealBFExp,0), wBFExpCardAmount = ISNULL(@sRealBFExpCard,0)
			WHERE wAgentCodeIn = @sAgentCodeIn

			UPDATE #MonthlyInterestWorkList
			SET wChargePenalty = @sChargePenalty,
				wRealPenalty = @sRealPenalty,
				wRealInterestAmount = @sRealInterestAmount,
				wConfrimPoint = @sRealPoint,
				wChargeBFExpAmount = ISNULL(@sChargeBFExp,0),
				wChargeBFExpCardAmount = ISNULL(@sChargeBFExpCard,0),
				wRealBFExpAmount = ISNULL(@sRealBFExp,0),
				wRealBFExpCardAmount = ISNULL(@sRealBFExpCard,0)
			WHERE wCapitalTranRID = @sCapitalTranRID

			FETCH NEXT
			FROM cuCapitalTran
			INTO @sCapitalTranRID,
				@sAgentCodeIn,
				@sInterestAmount,
				@sPoint,
				@sFxRate
		END

		CLOSE cuCapitalTran

		DEALLOCATE cuCapitalTran

		--Update 實際罸息及實際月息 到		
		UPDATE #MonthlyInterestWorkList
		SET wConfrimInterestAmount = wRealInterestAmount,
			wConfrimPenalty = wChargePenalty / wFxRate,
			wOrgChargePenalty = wChargePenalty / wFxRate ,
			wStatus = 'A',
			wConfirmBFExpAmount = wChargeBFExpAmount,
			wConfirmBFExpCardAmount = wChargeBFExpCardAmount
		WHERE wStatus = 'N'
	END

	IF @pStatus != 'A'
	BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCounter, ect.wCustomerRid FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCounter, vct.wCustomerRid  FROM arch.vwCapitalTran AS vct WITH (nolock) 
		)
		INSERT #MonthlyInterestWorkList
		        ( RowID ,
		          wCapitalTranRID ,
		          wAgentCodeIn ,
		          wAgentCode ,
		          wAgentCName ,
		          wAgentCode_Display ,
		          wCustomerRid ,
		          wCurrCode ,
		          wFxRate ,
		          wCustCName ,
		          wCompNo ,
		          wCompName ,
		          wCageCodeIn ,
		          wCageName ,
		          wCounter ,
		          wRefNo ,
		          wOrgDate ,
		          wInterestDate ,
		          wYearMth ,
		          wCapitalAmount ,
		          wTtlCapitalAmount ,
		          wTtlRolling ,
		          wRate ,
		          wInterestAmount ,
		          wPoint ,
		          wOrgPoint ,
		          wOrgInterestAmount ,
		          wTtlPenalty ,
		          wChargePenalty ,
		          wOrgChargePenalty ,
		          wBFExpAmount ,
		          wChargeBFExpAmount ,
		          wBFExpCardAmount ,
		          wChargeBFExpCardAmount ,
		          wRealPenalty ,
		          wRealInterestAmount ,
		          wRealBFExpAmount ,
		          wRealBFExpCardAmount ,
		          wConfrimInterestAmount ,
		          wConfrimPenalty ,
		          wConfrimPoint ,
		          wConfirmBFExpAmount ,
		          wConfirmBFExpCardAmount ,
		          wPenaltyID ,
		          wRemark ,
		          wGuid ,
		          wIsPaidInterestOnly ,
		          wStatus ,
		          wUpdByCName ,
		          wUpdDt
		        )
		SELECT RowID = emi.RowID,
			wCapitalTranRID = emi.wCapitalTranRid,
			wAgentCodeIn = emi.wAgentCodeIn,
			wAgentCode = ag.wAgentCode,
			wAgentCName =ag.wCName,
			wAgentCode_Display =ag.wAgentCode_Display,
			wCustomerRid = emi.wCustomerRid,
			wCurrCode =emi.wCurrCode,
			wFxRate = emi.wFxRate,
			wCustCName = mc.wCustCName,
			wCompNo =ect.wCompNo,
			wCompName = mcp.wCName,
			ect.wCageCodeIn,
			wCageName = mc2.wCName,
			ect.wCounter,
			wRefNo = emi.wRefNo,
			wOrgDate = emi.wDepositDateTime,
			wInterestDate = emi.wInterestDate,
			wYearMth = emi.wYearMth,
			wCapitalAmount = emi.wCapitalAmount,
			wTtlCapitalAmount = emi.wTtlCapitalAmount,
			wTtlRolling = emi.wTtlRolling,
			wRate = emi.wRate,
			wInterestAmount = emi.wInterestAmount,
			wPoint = emi.wPoint,
			wOrgPoint = emi.wOrgPoint,
			wOrgInterestAmount = emi.wOrgInterestAmount,
			wTtlPenalty = emi.wTtlPenalty,
			wChargePenalty = emi.wChargePenalty,
			wOrgChargePenalty = emi.wOrgChargePenalty,
			wTtlBFExpAmount = emi.wBFExpAmount,
			wChargeBFExpAmount = emi.wChargeBFExpAmount,
			wTtlBFExpCardAmount = emi.wBFExpCardAmount,
			wChargeBFExpCardAmount = emi.wChargeBFExpCardAmount,
			wRealPenalty = emi.wRealPenalty,
			wRealInterestAmount = emi.wRealInterestAmount,
			wRealBFExpAmount = emi.wRealBFExpAmount,
			wRealBFExpCardAmount = emi.wRealBFExpCardAmount,
			wConfrimInterestAmount = emi.wConfrimInterestAmount,
			wConfrimPenalty = emi.wConfrimPenalty,
			wConfrimPoint = emi.wConfrimPoint,
			wConfirmBFExpAmount = emi.wConfrimBFExpAmount,
			wConfirmBFExpCardAmount = emi.wConfrimBFExpCardAmount,
			wPenaltyID = emi.wPenaltyID,
			wRemark = emi.wRemark,
			wGuid = emi.wGuid,
			wIsPaidInterestOnly = 'N',
			wStatus = emi.wStatus,
			wUpdByCName = uu.wCName,
			wUpdDt = emi.wUpdDt
		FROM dbo.eMonthlyInterest AS emi
		INNER JOIN cteAllCapitalTran AS ect
			ON emi.wCapitalTranRid = ect.RowID
		LEFT JOIN dbo.mCompany mcp
			ON ect.wCompNo = mcp.wCompNo
		INNER JOIN dbo.mAgent ag
			ON ag.wAgentCodeIn = emi.wAgentCodeIn
		LEFT JOIN dbo.mCustomer mc
			ON ect.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mUsr AS uu
			ON emi.wUpdBy = uu.RowID
		INNER JOIN dbo.mCompanyLineGrp AS mclg
			ON mclg.wCompNo = ect.wCompNo
				AND mclg.wCageCodeIn = ect.wCageCodeIn
				AND mclg.wLineGrp = @pLineGrp
				AND mclg.wHaveCounter = 1
		INNER JOIN dbo.mCompanyLineGrp AS mclgt
			ON mclgt.wCompNo = ect.wCompNo
				AND mclgt.wCageCodeIn = ect.wCageCodeIn
				AND mclgt.wLineGrp = ''
				AND mclgt.wHaveCounter = 1
		LEFT JOIN dbo.mCage AS mc2
			ON mc2.wCageCodeIn = ect.wCageCodeIn
		WHERE  emi.wYearMth = @pYearMth
			AND (
				emi.wStatus = @pStatus
				OR (
					@pStatus = 'I'
					AND emi.wStatus = 'S'
					)
				)
			AND ag.wAgentCodeIn != @sEmployeeAgentCodeIn
			AND (
				@pCompNo = 0
				OR ect.wCompNo = @pCompNo
				)
			AND (
				mclg.wEffectYearMth <= @pYearMth
				AND (
					mclg.wExpireYearMth = ''
					OR mclg.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				mclgt.wEffectYearMth <= @pYearMth
				AND (
					mclgt.wExpireYearMth = ''
					OR mclgt.wExpireYearMth >= @pYearMth
					)
				)
			AND (
				(
					@pLineGrp = ''
					AND CONCAT(',',ISNULL(mclg.wCounterExcludeLineGrp, ''),',') NOT LIKE '%,' + ISNULL(ag.wLineGrp, 'X') + ',%'
					AND CONCAT(',',ISNULL(mclg.wCounterExcludeLineGrp, ''),',') NOT LIKE '%,' + ISNULL(ag.wViewGrp, 'X') + ',%'
					--and 
					--	mclg.wLineGrp=''
					)
				OR (
					@pLineGrp != ''
					AND
					--Exclude Mix Counter LineGrp
					(ISNULL(mclg.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wLineGrp, 'X') + '%'
						Or ISNULL(mclg.wCounterExcludeLineGrp, '') LIKE '%' + ISNULL(ag.wViewGrp, 'X') + '%'
					)
					--and 
					--	mclg.wLineGrp=@pLineGrp
					)
				)
			AND (
				@pLineGrp = ''
				OR (ag.wLineGrp = @pLineGrp Or ag.wViewGrp = @pLineGrp)
				)
			AND (
				@pLocationGrp = ''
				OR mcp.wLocationGrp = @pLocationGrp
				)
			AND (ISNULL(@pAgentCodeIn,'') = ''
				OR emi.wAgentCodeIn = @pAgentCodeIn)
			AND (
				@pCageCodeIn = '' 
				OR ect.wCageCodeIn = @pCageCodeIn
				)
	END
	IF (@pYearMth < '201502') BEGIN 
		DELETE #MonthlyInterestWorkList
	END
	
	--Special Handle Queue processing
	IF	((SELECT COUNT(*) FROM (
		SELECT emi.wRefNo,emi.wYearMth,COUNT(*) wCnt
		FROM #MonthlyInterestWorkList emi
		GROUP BY emi.wRefNo,emi.wYearMth
		HAVING COUNT(*) > 1) AS Cnt) > 0)
	BEGIN
		;WITH cteDelRefNo AS (
			SELECT emi.wRefNo,emi.wYearMth FROM #MonthlyInterestWorkList emi
				GROUP BY emi.wRefNo,emi.wYearMth
			HAVING COUNT(*) > 1
		)
		
		DELETE emi FROM #MonthlyInterestWorkList emi
		INNER JOIN cteDelRefNo dr ON emi.wRefNo = dr.wRefNo
		AND emi.wYearMth = dr.wYearMth
		AND emi.wStatus = 'P'
	END

	--Checking
	--SELECT 
	--ar.wUpLvlAgentCodeIn 
	--, uma.wAgentCode AS wUpLvAgentCode
	--, uma.wCName AS wUpLvCName
	--, uma.wAgentCode_Display AS wUpLvAgentCode_Display
	--, ar.wAgentCodeIn AS wAgentCodeIn
	--, ma.wAgentCode
	--, ma.wCName
	--, ma.wAgentCode_Display
	--, ar.wRolling + ar.wDnLvRolling AS wTtlRolling
	--, ar.wRolling
	--, ar.wDnLvRolling
	--, ar.wDnLvGoalRolling
	--, ar.wMthIntAmt
	--, CASE WHEN ar.wRolling + ar.wDnLvRolling > ar.wMthIntAmt THEN 'Y' ELSE 'N' END AS wGoal
	--, ar.wShareLevel
	--, ar.wAgentLevel
	--FROM #sAgentRolling ar
	--INNER JOIN dbo.mAgent uma
	--ON uma.wAgentCodeIn = ar.wUpLvlAgentCodeIn
	--INNER JOIN dbo.mAgent ma
	--ON ar.wAgentCodeIn = ma.wAgentCodeIn
	--WHERE ar.wMthIntAmt > 0
	--ORDER BY uma.wAgentCode, ar.wAgentLevel, ma.wAgentCode


	--SELECT 
 --          miwl.wAgentCodeIn,
 --          miwl.wAgentCode,
 --          miwl.wAgentCode_Display,
 --          miwl.wAgentCName,
 --          miwl.wCustCName,
 --          miwl.wCageName,
 --          miwl.wRefNo,
 --          miwl.wOrgDate,
 --          miwl.wYearMth,
 --          miwl.wCapitalAmount,
 --          miwl.wTtlCapitalAmount,
 --          miwl.wTtlRolling,
 --          miwl.wRate,
 --          miwl.wInterestAmount
	--FROM #MonthlyInterestWorkList miwl
	---------------------------------------------------------------------------------------------------

	;WITH tResult AS (
		SELECT tct.RowID,
			tct.wCapitalTranRID,
			tct.wAgentCodeIn,
			tct.wAgentCode,
			tct.wAgentCode_Display,
			tct.wAgentCName,
			tct.wCustomerRid,
			tct.wCompNo,
			tct.wCurrCode,
			tct.wFxRate,
			tct.wCustCName,
			tct.wCompName,
			tct.wCageCodeIn,
			tct.wCageName,
			tct.wCounter,
			tct.wRefNo,
			tct.wOrgDate,
			tct.wInterestDate,
			tct.wYearMth,
			tct.wCapitalAmount,
			tct.wRate,
			tct.wInterestAmount,
			tct.wOrgPoint,
			tct.wPoint,
			tct.wOrgInterestAmount,
			tct.wTtlRolling,
			tct.wTtlCapitalAmount,
			tct.wTtlPenalty,
			wOrgChargePenalty = CASE WHEN tct.wStatus = 'A' THEN CEILING(tct.wChargePenalty / tct.wFxRate) ELSE tct.wOrgChargePenalty END ,
			tct.wChargePenalty,
			tct.wRealPenalty,
			wRealInterestAmount = FLOOR(tct.wRealInterestAmount) ,
			wConfrimInterestAmount = FLOOR(tct.wConfrimInterestAmount),
			wConfrimPenalty = CEILING(tct.wConfrimPenalty),
			tct.wConfrimPoint,
			tct.wPenaltyID,
			tct.wGuid,
			tct.wRemark,
			tct.wStatus,
			tct.wUpdByCName,
			tct.wUpdDt,
			tct.wBFExpAmount,
			tct.wChargeBFExpAmount,
			tct.wRealBFExpAmount,
			tct.wConfirmBFExpAmount,
			tct.wBFExpCardAmount,
			tct.wChargeBFExpCardAmount,
			tct.wRealBFExpCardAmount,
			tct.wConfirmBFExpCardAmount
		FROM #MonthlyInterestWorkList tct
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, tCount.wRecordCount
	--INTO #temp
		FROM tResult,tCount
		  ORDER BY tResult.wRefNo
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;

--	WHERE tct.wAgentCodeIn='1000010226'
	--EXEC tempdb.dbo.sp_help N'#temp';
	--drop table #temp
		IF OBJECT_ID('tempdb..#MonthlyInterestWorkList') IS NOT NULL
			DROP TABLE #MonthlyInterestWorkList
		IF OBJECT_ID('tempdb..#sTmpIOUPenaltyList') IS NOT NULL
			DROP TABLE #sTmpIOUPenaltyList
		IF OBJECT_ID('tempdb..#sTmpAgentList_PaidInterestOnly') IS NOT NULL
			DROP TABLE #sTmpAgentList_PaidInterestOnly
		IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate
		IF OBJECT_ID('tempdb..#sTmpBFExpList') IS NOT NULL
			DROP TABLE #sTmpBFExpList
		IF OBJECT_ID('tempdb..#tmpMthCurrRate') IS NOT NULL
			DROP TABLE #tmpMthCurrRate
		IF OBJECT_ID('tempdb..#sTmpAgentLvlList') IS NOT NULL
			DROP TABLE #sTmpAgentLvlList
		IF OBJECT_ID('tempdb..#sAgentLvlList') IS NOT NULL
			DROP TABLE #sAgentLvlList
		IF OBJECT_ID('tempdb..#sTmpCapitalList') IS NOT NULL
			DROP TABLE #sTmpCapitalList
		IF OBJECT_ID('tempdb..#sTmpRollSum') IS NOT NULL
			DROP TABLE #sTmpRollSum
		IF OBJECT_ID('tempdb..#sAgentRolling') IS NOT NULL
			DROP TABLE #sAgentRolling
		IF OBJECT_ID('tempdb..#sTmpAgentLvlList_lv') IS NOT NULL
			DROP TABLE #sTmpAgentLvlList_lv
		IF OBJECT_ID('tempdb..#sSpecialAgent') IS NOT NULL
			DROP TABLE #sSpecialAgent
END
GO
