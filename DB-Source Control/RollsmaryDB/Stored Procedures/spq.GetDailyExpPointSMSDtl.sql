SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDailyExpPointSMSDtl]
	/*
		每日集團消費報表3.0 -"SMS_WELCOME_V3"
		EXEC [spq].[GetDailyExpPointSMSDtl] '1000010180','mac01','2019-10-01'

		2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle
	*/
	@pAgentCodeIn varchar(14),
	@pLocationGrp VARCHAR(15),
	@pDate DATETIME
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCodeIn varchar(14)
	DECLARE @sYear AS VARCHAR(4)
	DECLARE @sMonth AS VARCHAR(2)
	DECLARE @sYearMth AS VARCHAR(6)
	DECLARE @sSettleYearMth AS VARCHAR(6)
	Declare @sMthEndCount INT;
	DECLARE @sDate DATE = CAST(@pDate AS DATE);

	DECLARE @sRtnTable TABLE (
		wDate DateTime,
		wSettleYearMth VARCHAR(6),
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(40),
		wAccountType VARCHAR(10),

		-- 消費數
		wExpHKD_SUM NUMERIC(22, 4) not null,
		wExpHKD_STAY NUMERIC(22, 4) not null,
		wExpHKD_TRAVEL NUMERIC(22, 4) not null,
		wExpHKD_DINE NUMERIC(22, 4) not null,
		wExpHKD_ENTERTAINMENT NUMERIC(22, 4) not null,
		wExpHKD_SHOPPING NUMERIC(22, 4) not null,
		wExpHKD_OHTER NUMERIC(22, 4) not null,

		--前累欠費
		wBfExpHKD NUMERIC(22, 4) not null,
		wBfExpCardHKD NUMERIC(22, 4) not null,

		--積分結餘
		wPointHKD_Share NUMERIC(22, 4)  null,
		wPointHKD_NonShare NUMERIC(22, 4) null
	)
	--select * from @sRtnTable return

	CREATE TABLE #sAgentLst (
		wAgentCodeIn varchar(14)
		UNIQUE Clustered (wAgentCodeIn)
	)

	CREATE TABLE #sAgentSMSLst (
		wAgentCodeIn varchar(14)
		UNIQUE Clustered (wAgentCodeIn)
	)

	CREATE TABLE #sCurrList
    (
        wTableType VARCHAR(10) ,
        wCurr VARCHAR(3) ,
        wCName NVARCHAR(20) ,
        wEName NVARCHAR(20) ,
        wFxRate NUMERIC(12, 6) DEFAULT 0 ,
        wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
        wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
        wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0 ,
        wGlobalPointFxRate NUMERIC(12, 6) DEFAULT 0 ,
        wToCurr VARCHAR(3)
    );

	-- 參考sp:[spq].[GetAgentPointExp_V2]，積分的匯率要跟查數易那邊積分概況的平均匯率
	-- New Temp Table For #sCurrList
    CREATE TABLE #sSettleCurrList
    (
        wYearMth VARCHAR(6) ,
        wType VARCHAR(10) ,
        wCurrCode VARCHAR(3) ,
        wToCurrCode VARCHAR(3) ,
        wFxRate NUMERIC(12, 6) DEFAULT 0 ,
        wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
        wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
        wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0
    );

	--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
	--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
	DECLARE @sOtherLineGrp TABLE(
		wLineGrp NVARCHAR(10)
	)

	INSERT INTO @sOtherLineGrp
	(
		wLineGrp
	)
	SELECT wLineGrp
	FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine()

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM mCage WHERE wCompNo = @sDefaultMainCompNo and wCageCode ='001'

	IF (ISNULL(@pAgentCodeIn, '') = '') BEGIN
		-- Get Agent List without 外線
		--INSERT INTO #sAgentLst ( wAgentCodeIn )
		--SELECT 
		--	ma.wAgentCodeIn 	
		--FROM dbo.mAgent ma
		--LEFT JOIN dbo.mCompanyLineGrp mclg 
		--	ON mclg.wLineGrp = ma.wLineGrp 
		--	AND mclg.wExpireYearMth = ''
		--WHERE 
		--	mclg.RowID IS NULL
		--	AND ma.wType = 'AGENT'
		--	AND ma.wAgentLevel >= 3
		--	AND ma.wStatus = 'A'

		--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
		INSERT INTO #sAgentLst (wAgentCodeIn)
		SELECT ma.wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN @sOtherLineGrp solg ON (solg.wLineGrp = ma.wLineGrp OR solg.wLineGrp = ma.wShareGrp) AND ma.wShareGrp NOT IN('OJ')
		WHERE ma.wType = 'AGENT' AND
				ma.wAgentLevel >= 3 AND
				ma.wStatus = 'A' AND
				solg.wLineGrp IS NULL AND
				ma.wAgentCodeIn NOT IN('5000013343','9500026158') --特別Handle，不是人來的，算外線

		-- Get Today agent List
		Insert into #sAgentSMSLst ( wAgentCodeIn )
		--SELECT DISTINCT rtd.wAgentCodeIn
		--FROM eRollTranDtl rtd
		--INNER JOIN mCompany mc
		--	ON rtd.wCompNo = mc.wCompNo
		--INNER JOIN mCage cg
		--	ON rtd.wCageCodeIn = cg.wCageCodeIn
		--inner join #sAgentLst ml
		--	on ml.wAgentCodeIn = rtd.wAgentCodeIn
		--WHERE wDate = @sDate
		--UNION
		SELECT DISTINCT
			e.wAgentCodeIn
		FROM eExpTran e
		INNER JOIN mCompany mc
			ON e.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
			ON e.wCageCodeIn = cg.wCageCodeIn
		INNER JOIN #sAgentLst ml
			on ml.wAgentCodeIn = e.wAgentCodeIn
		WHERE wDate = @sDate
	END 
	ELSE
	BEGIN
		INSERT INTO #sAgentSMSLst ( wAgentCodeIn )
		SELECT @pAgentCodeIn
	END

	-- Get Month Period
	SELECT 
		@sYear = ms.wYear, 
		@sMonth = ms.wMonth,
		@sYearMth = ms.wYear + ms.wMonth
	FROM mSettlePeriod ms
	INNER JOIN mCompany c
		ON c.wCompNo = ms.wCompNo 
		AND c.wStatus = 'A'
	INNER JOIN mCage cg
		ON cg.wCageCodeIn = ms.wCageCodeIn
	INNER JOIN (
			select 
				max(wDate) as wDate, wCompNo , wCageCodeIn
			from eCompShift
			where 
				wComplete = 0
				and wCompNo = @sDefaultMainCompNo
				and wCageCodeIn = @sDefaultMainCageCodeIn
			group by wCompNo, wCageCodeIn) cs
		on c.wCompNo = cs.wCompNo AND cg.wCageCodeIn = cs.wCageCodeIn
	WHERE
		wStartDate <= cs.wDate
		AND wEndDate >= cs.wDate

	SET @sSettleYearMth = CASE WHEN CONVERT(INT,@sMonth) -1 < 1 THEN CAST(CONVERT(int,@sYear) - 1 AS VARCHAR(4)) ELSE @sYear END +
						  CASE WHEN CONVERT(INT,@sMonth) -1 < 1 THEN '12' ELSE RIGHT('00'+CAST(CONVERT(INT,@sMonth) -1 AS VARCHAR(2)),2) END

	--- Check if month end exist
	SELECT @sMthEndCount=COUNT(*)
			FROM eSettleTran s 
		WHERE s.wYearMth = @sSettleYearMth And s.wSettleLineGrp=''

	IF (@sMthEndCount > 0) BEGIN
		SET @sSettleYearMth = @sYearMth
	END

	INSERT  INTO #sSettleCurrList
	(   wYearMth ,
	    wType ,
	    wCurrCode ,
	    wToCurrCode ,
	    wFxRate ,
	    wFxRateDivide ,
	    wFxRateDaily ,
	    wFxRateDivideDaily
	)
	EXEC [spq].[GetMthEndCurrList] @sSettleYearMth;
	
	INSERT INTO #sCurrList
    ( wTableType ,
        wCurr ,
        wFxRate ,
        wFxRateDivide ,
        wFxRateDaily ,
        wFxRateDivideDaily ,
        wToCurr
    )
    SELECT  sscl.wType ,
            sscl.wCurrCode ,
            sscl.wFxRate ,
            sscl.wFxRateDivide ,
            sscl.wFxRateDaily ,
            sscl.wFxRateDivideDaily ,
            sscl.wToCurrCode
    FROM    #sSettleCurrList sscl
	
	--- Create FxRate which Same Currency of From/To		
	; WITH    cteCurr
                AS ( SELECT   wCurr AS wCurr ,
                            wCurr AS wToCurr
                    FROM     #sCurrList
                    GROUP BY wCurr
                    )
            INSERT  INTO #sCurrList
                    ( wTableType ,
                      wCurr ,
                      wFxRate ,
                      wFxRateDivide ,
                      wFxRateDaily ,
                      wFxRateDivideDaily ,
                      wToCurr
                    )
                    SELECT  '' AS wTableType ,
                            c.wCurr ,
                            1 ,
                            1 ,
                            1 ,
                            1 ,
                            c.wToCurr
                    FROM    cteCurr c
                            LEFT JOIN #sCurrList cu ON cu.wCurr = c.wCurr
                                                       AND cu.wToCurr = c.wToCurr
                    WHERE   cu.wCurr IS NULL;

	--- if RMB Use wFxRateDivide, others use wFxRate
    UPDATE  #sCurrList
    SET     wFxRate = ISNULL(wFxRate, 1) ,
            wFxRateDivide = ISNULL(wFxRateDivide, 1);

	;WITH cteBfExp AS (
		SELECT 
			estds.wAgentCodeIn,
			estds.wProcessType,
			SUM((CASE WHEN estds.wPoint = 0 THEN estds.wExpense 
						WHEN estds.wPoint < 0 THEN estds.wPoint * -1 
						ELSE 0 END) * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))) AS wBfExpHKD
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		INNER JOIN #sAgentSMSLst a
			ON a.wAgentCodeIn = esttr.wAgentCodeIn
		LEFT JOIN #sCurrList cl ON cl.wCurr = estds.wCurrCode AND cl.wToCurr = 'HKD'
		WHERE 
			esttr.wYearMth = @sSettleYearMth			
			AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn, estds.wProcessType
    ),cteSettlePeriod AS( --2018-03-02 OP#16132 戶口的消費額間隔性出錯
		SELECT sp.wYear, sp.wMonth,sp.wPeriodCodeIn
		FROM dbo.mSettlePeriod AS sp WITH (NOLOCK)
		WHERE sp.wYear = LEFT(@sSettleYearMth, 4)
			AND sp.wMonth = RIGHT(@sSettleYearMth, 2)
	),cteExpTran AS (
	   SELECT eet.wAgentCodeIn, 
	          wExpHKD_STAY = SUM((CASE WHEN eet.wExpCategory = 'STAY' THEN eet.wAmount ELSE 0 END) * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))), 
			  wExpHKD_TRAVEL = SUM((CASE WHEN eet.wExpCategory = 'TRAVEL' THEN eet.wAmount ELSE 0 END) * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))), 
			  wExpHKD_DINE = SUM((CASE WHEN eet.wExpCategory = 'DINE' THEN eet.wAmount ELSE 0 END) * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))), 
			  wExpHKD_ENTERTAINMENT = SUM((CASE WHEN eet.wExpCategory = 'ENTERTAINMENT' THEN eet.wAmount ELSE 0 END) * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))), 
			  wExpHKD_SHOPPING = SUM((CASE WHEN eet.wExpCategory = 'SHOPPING' THEN eet.wAmount ELSE 0 END) * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))), 
			  wExpHKD_OHTER = SUM((CASE WHEN ISNULL(eet.wExpCategory,'') NOT IN ('STAY','TRAVEL','DINE','ENTERTAINMENT','SHOPPING') THEN eet.wAmount ELSE 0 END) * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))),
              wExpHKD_SUM = SUM(eet.wAmount * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1)))
	   FROM cteSettlePeriod AS sp WITH (NOLOCK) 
	   INNER JOIN dbo.eExpTran AS eet WITH (NOLOCK) ON sp.wPeriodCodeIn = eet.wPeriodCodeIn 
	   INNER JOIN #sAgentSMSLst a ON a.wAgentCodeIn = eet.wAgentCodeIn
	   LEFT JOIN #sCurrList cl ON cl.wCurr = eet.wCurCode AND cl.wToCurr = 'HKD'
	   GROUP BY eet.wAgentCodeIn
	),cteBFTranLst AS (
		SELECT 
			sptr.wAgentCodeIn,
			CASE WHEN sptr.wLocationGrp <> 'aust01' THEN '' ELSE sptr.wLocationGrp END wLocationGrp,
			CASE WHEN sptr.wCurrCode = 'PHP' THEN '0' ELSE CONVERT(CHAR(1), sptr.wDrinkGrp) END AS wDrinkGrp,
			sptr.wCurrCode,
			wAmount = CASE WHEN (sptr.wDrinkGrp = 0) THEN
							sptr.wDrinkShare - sptr.wDrinkShareSettle
					  ELSE
						    sptr.wDrinkNonShare - sptr.wDrinkNonShareSettle
					  END,
			sptr.wExpirePeriod
		FROM eSettleTranPointSum_TryRun sptr
		INNER JOIN #sAgentSMSLst a
				on a.wAgentCodeIn = sptr.wAgentCodeIn
		WHERE 
			sptr.wSettleYearMth = @sSettleYearMth
			AND (sptr.wExpirePeriod >= @sSettleYearMth OR sptr.wExpirePeriod = '' )
	),cteBFTran AS (
		SELECT wAgentCodeIn,
			   wDrinkGrp,
	         --CASE WHEN ISNULL(wDrinkGrp,'') <> '1' THEN wDrinkGrp ELSE '0' END  AS wDrinkGrp, --正常應該看sp:GetDailyExpSMSPointBal,這個地方不知道參考哪裡，logic有問題，comment
		     SUM(wAmount * (ISNULL(cl.wFxRateDaily, 1) / ISNULL(cl.wFxRateDivideDaily, 1))) AS wAmount
		FROM cteBFTranLst bfl 
		LEFT JOIN #sCurrList cl ON cl.wCurr = bfl.wCurrCode AND cl.wToCurr = 'HKD'
		WHERE wAmount > 0
		GROUP BY wAgentCodeIn,wDrinkGrp --CASE WHEN ISNULL(wDrinkGrp,'') <> '1' THEN wDrinkGrp ELSE '0' END
	)
	SELECT @sDate as wDate,
		CASE WHEN @sSettleYearMth = @sYearMth THEN '' ELSE @sSettleYearMth END AS wSettleYearMth,
		a.wAgentCodeIn, 
		ma.wAgentCode,
		ma.wAccountType,
		wExpHKD_SUM = ISNULL(et.wExpHKD_SUM,0), 
		wExpHKD_STAY = ISNULL(et.wExpHKD_STAY,0),
		wExpHKD_TRAVEL = ISNULL(et.wExpHKD_TRAVEL,0),
		wExpHKD_DINE =ISNULL(et.wExpHKD_DINE,0),
		wExpHKD_ENTERTAINMENT = ISNULL(et.wExpHKD_ENTERTAINMENT,0),
		wExpHKD_SHOPPING = ISNULL(et.wExpHKD_SHOPPING,0), 
		wExpHKD_OHTER = ISNULL(et.wExpHKD_OHTER,0),	 
		wBfExpHKD = ISNULL(be.wBfExpHKD,0),
		wBfExpCardHKD = ISNULL(bec.wBfExpHKD,0),
		wPointHKD_Share = ISNULL(bt.wAmount,0),
		wPointHKD_NonShare = ISNULL(btn.wAmount,0)
	FROM #sAgentSMSLst a
	INNER JOIN dbo.mAgent ma ON a.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteExpTran et ON a.wAgentCodeIn = et.wAgentCodeIn
	LEFT JOIN cteBfExp be ON a.wAgentCodeIn = be.wAgentCodeIn AND be.wProcessType = 'BF_EXP'
	LEFT JOIN cteBfExp bec ON a.wAgentCodeIn = bec.wAgentCodeIn AND bec.wProcessType = 'BF_EXP_CARD'
	LEFT JOIN cteBFTran bt ON a.wAgentCodeIn = bt.wAgentCodeIn AND  bt.wDrinkGrp = '0'
	LEFT JOIN cteBFTran btn ON a.wAgentCodeIn = btn.wAgentCodeIn AND  btn.wDrinkGrp = '1'


	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst
    IF OBJECT_ID('tempdb..#sAgentSMSLst') IS NOT NULL
		DROP TABLE #sAgentSMSLst
    IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
		
END
GO
