SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [test].[GetRptCreditControlV3] (

		--@pType					VARCHAR(10) = 'ALL',		-- ALL/NEW/FOLLOW/BLACKLIST/BOOKMARK
		@pAgentCodeIn			VARCHAR(14) = '',
		@pShowSubsidiary		CHAR(1) = 'Y',				-- N = 單一 / Y = 包括下線 (顯示下線名) / D = 直接信貸 (單一 但數字包括下線)		
		--@pTeam					VARCHAR(1) = '',
		@pLabel					VARCHAR(1000) = '',
	
		@pOnlyOverdue			CHAR(1) = 'N',				-- 只計算過期單 (顥示必為全部單...只用作 Filter 無還款天數時用)
															-- 對應欄位 wOverdueDayPassed | wOverdueHKD
		@pIsBookmark			CHAR(1) = 'N',				-- 關注戶口
		@pNotShowHoldComm		CHAR(1) = 'N',				-- 不顯示HOLD 佣
		@pFailFm				INT	= -1,					-- 不逹標次數	Fm 
		@pFailTo				INT	= -1,					-- 不逹標次數	To
		@pDisConnectFm			INT	= -1,					-- 失聯次數		Fm 
		@pDisConnectTo			INT	= -1,					-- 失聯次數		To
		@pAppointmentFm			INT	= -1,					-- 約見次數		Fm (只計算已過去之日期)
		@pAppointmentTo			INT	= -1,					-- 約見次數		To
		@pDayPassedFm			INT = 0,					-- 過期天數		FM
		@pDayPassedTo			INT	= 0,					-- 過期天數		To
		@pNoReturnFm			INT = 0,					-- 無還款天數	FM
		@pNoReturnTo			INT	= 0,					-- 無還款天數	To
		@pOutStandingPenaltyFm	INT	= 0,					-- 倘欠利息		FM
		@pOutStandingPenaltyTo	INT	= 0,					-- 倘欠利息		To
		@pOverdueFm				NUMERIC(18,4) = 0,			-- 過期數		FM
		@pOverdueTo				NUMERIC(18,4) = 0,			-- 過期數		To
		@pOverdueOrderPc		NUMERIC(18,4) = 0,			-- 過期單比例
		@pOverdueAmtPc			NUMERIC(18,4) = 0,			-- 過期數比例
		@pCreditExpDay			INT = 0,					-- 批額過期日數	(預算幾多天內批額會過期)
		@pAppointmentDateFm		DATE = NULL,				-- 約見日期		Fm
		@pAppointmentDateTo		DATE = NULL,				-- 約見日期		To
		@pFollowDateFm			DATE = NULL,				-- 跟進日期		Fm
		@pFollowDateTo			DATE = NULL,				-- 跟進日期		To
		@pSolutionExpDateFm		DATE = NULL,				-- 方案到期日	Fm
		@pSolutionExpDateTo		DATE = NULL,				-- 方案到期日	To
		@pBadDebtOnly			CHAR(1) = 'N',				-- 只顯示壞帳
		@pFreezeOnly			CHAR(1) = 'N',				-- 只顯示凍結
		@pShowALL				CHAR(1) = 'N'				-- 顯示所有
)AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	/*
DECLARE @RtnTable TABLE(
		wAgentSort BIGINT,
		wSort1 NVARCHAR(20),
		wUpAgentLstOverDueDay INT,	
		wAgentCodeIn varchar(18),
		wStdOutstandingExpire NUMERIC(18, 4),
		wStdNonOutstandingExpire NUMERIC(18, 4),
		wOperationOutstandingExpire NUMERIC(18, 4),
		wOperationNonOutstandingExpire NUMERIC(18, 4),
		wForeignnOutstandingExpire NUMERIC(18, 4),
		wForeignNonOutstandingExpire NUMERIC(18, 4),
		wForeignDetailOutstandingExpire NUMERIC(18, 4),
		wForeignDetailOutstandingNonExpire NUMERIC(18, 4),
		wTotCreditAmt NUMERIC(18, 4),
		wFreezeAmt NUMERIC(18, 6),
		wPenalty NUMERIC(18, 4),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(40),
		wUpAgentCodeIn varchar(18),
		wUpAgentCode NVARCHAR(20),
		wUpAgentCName NVARCHAR(30),
		wUpAgentCode_Display NVARCHAR(40),
		wGrpAgentCodeIn varchar(18),
		wGrpAgentCode NVARCHAR(20),
		wGrpAgentCName NVARCHAR(30),
		wGrpAgentCode_Display NVARCHAR(40),
		wCreateDate DATETIME,
		wResponse NVARCHAR(20),
		wRemark NVARCHAR(1000),
		wPaymentMethod NVARCHAR(1000),
		wPaymentRemark NVARCHAR(1000),
		wRemind NVARCHAR(1000),
		wStatus NVARCHAR(20),
		wDelayCount INT,
		wLstIOUDateTime DATETIME,
		wLstOverDueDay INT,
		wFollowDate DATETIME,
		wSite NVARCHAR(50),
		wIsBookmark varchar(1),
		wAppointmentCount int,
		wFailCount int,
		wDisConnectCount int,
		wDayPassed int,
		wLastSettleDay int,
		wPenalty numeric(18,4),
		wOverdueHKD numeric(18,4),
		wFirstAppointmentDt datetime2(7),
		wFirstFollowDt datetime2(7),
		wFirstSolutionExpDt date,
		wHoldCommCount int,
		wOverdueOrderPc numeric(12,6),
		wOverdueAmtPc numeric(12,6),
		wCreditExpDay int		
	)
	SELECT * FROM @RtnTable
		RETURN*/

CREATE TABLE #RtnTable (
		wAgentSort								BIGINT,
		wSort1									NVARCHAR(20),
		wUpAgentLstOverDueDay					INT,	
		wAgentCodeIn							varchar(18),
		wStdOutstandingExpire					NUMERIC(18, 4),
		wStdNonOutstandingExpire				NUMERIC(18, 4),
		wOperationOutstandingExpire				NUMERIC(18, 4),
		wOperationNonOutstandingExpire			NUMERIC(18, 4),
		wForeignnOutstandingExpire				NUMERIC(18, 4),
		wForeignNonOutstandingExpire			NUMERIC(18, 4),
		wForeignDetailOutstandingExpire			NUMERIC(18, 4),
		wForeignDetailOutstandingNonExpire		NUMERIC(18, 4),
		wTotCreditAmt							NUMERIC(18, 4),
		wFreezeAmt								NUMERIC(18, 6),
		wPenalty								NUMERIC(18, 4),
		wAgentCode								NVARCHAR(20),
		wAgentCName								NVARCHAR(30),
		wAgentCode_Display						NVARCHAR(40),
		wUpAgentCodeIn							varchar(18),
		wUpAgentCode							NVARCHAR(20),
		wUpAgentCName							NVARCHAR(30),
		wUpAgentCode_Display					NVARCHAR(40),
		wGrpAgentCodeIn							varchar(18),
		wGrpAgentCode							NVARCHAR(20),
		wGrpAgentCName							NVARCHAR(30),
		wGrpAgentCode_Display					NVARCHAR(40),
		wCreateDate								DATETIME,
		wResponse								NVARCHAR(20),
		wRemark									NVARCHAR(1000),
		wPaymentMethod							NVARCHAR(1000),
		wPaymentRemark							NVARCHAR(1000),
		wRemind									NVARCHAR(1000),
		wStatus									NVARCHAR(20),
		wDelayCount								INT,
		wLstIOUDateTime							DATETIME,
		wLstOverDueDay							INT,
		wFollowDate								DATETIME,
		wSite									NVARCHAR(50),
		wIsBookmark								varchar(1),
		wAppointmentCount						int,
		wFailCount								int,
		wDisConnectCount						int,
		wDayPassed								int,
		wLastSettleDay							int,
		wOverdueHKD								numeric(18,4),
		wFirstAppointmentDt						datetime2(7),
		wFirstFollowDt							datetime2(7),
		wFirstSolutionExpDt						date,
		wHoldCommCount							int,
		wOverdueOrderPc							numeric(12,6),
		wOverdueAmtPc							numeric(12,6),
		wCreditExpDay							int	
	)

 
 DECLARE 
    	@sNow				DATETIME2,
	    @sSort1				int = 1,
		@sGrpAgentCodeIn	VARCHAR(14)
        
    SET @sNow = dbo.fnUTC8Now()
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'')

    ----------------------------------------------------------------------------
    -- Exclude LineGrp
    ----------------------------------------------------------------------------
	DECLARE @sExcludeLineGrp AS TABLE (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )
    
    INSERT INTO @sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM mCompanyLineGrp clg WHERE wLineGrp != '' AND clg.wExpireYearMth = '' AND wHaveCounter = 1 GROUP BY wLineGrp
    ----------------------------------------------------------------------------
    -- For Agent Grouping & Agent Scope
    ----------------------------------------------------------------------------
    CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14),
		wGrpAgentCodeIn		VARCHAR(14)	NOT NULL,
		wAgentLevel			INT
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn)
    
    CREATE TABLE #sAgentFilter (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
    )

	-- Temp use, for filter out 直接授信 & LineGrp
    INSERT INTO 
    	#sAgentFilter(wAgentCodeIn) 
    SELECT 
    	wAgentCodeIn 
    FROM 
    	mAgent a
    LEFT JOIN
    	@sExcludeLineGrp filLineGrp ON a.wLineGrp = filLineGrp.wLineGrp
    WHERE 
    	(@pShowSubsidiary != 'D' OR wIsDirectCreditAcc = 'Y') -- WHEN 'D', only takes wIsDirectCreditAcc
    AND
    	filLineGrp.wLineGrp IS NULL
    
    IF @pShowSubsidiary IN ('N','D') BEGIN
		INSERT INTO
			#sAgentGrouping (wAgentCodeIn, wGrpAgentCodeIn)
		SELECT
			al.wAgentCodeIn, al.wLvlAgentCodeIn
		FROM
			mAgentLevel al
		LEFT JOIN
			#sAgentFilter filDirectCredit ON al.wLvlAgentCodeIn = filDirectCredit.wAgentCodeIn
		WHERE
			al.wExpireYearMth = ''
		AND 
			(@pAgentCodeIn = '' OR al.wLvlAgentCodeIn = @pAgentCodeIn)
		AND
			(@pShowSubsidiary IN ('Y','D') OR al.wAgentCodeIn = al.wLvlAgentCodeIn) -- When 'N', dun group sub agent
		AND
			(@pShowSubsidiary != 'D' OR filDirectCredit.wAgentCodeIn IS NOT NULL) -- WHEN 'D', only takes wIsDirectCreditAcc
		GROUP BY
			al.wAgentCodeIn, al.wLvlAgentCodeIn
		ORDER BY
			al.wAgentCodeIn, al.wLvlAgentCodeIn

    END
    ELSE BEGIN -- When 'Y', @pAgentCodeIn Exists => mAgentLevel, else => All Agent
    	IF @pAgentCodeIn = '' BEGIN
			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wGrpAgentCodeIn)
			SELECT
				a.wAgentCodeIn, a.wAgentCodeIn
			FROM
				mAgent a
			INNER JOIN
				#sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn
			WHERE
				ISNULL(a.wIsShareGrp, 'N') != 'Y' AND a.wAgentLevel > 2 AND wType = 'AGENT' AND a.wStatus = 'A'

		END
        ELSE BEGIN    					   
			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wGrpAgentCodeIn)
			SELECT
				al.wAgentCodeIn, al.wAgentCodeIn
			FROM
				mAgentLevel al
			LEFT JOIN
				#sAgentFilter filDirectCredit ON al.wLvlAgentCodeIn = filDirectCredit.wAgentCodeIn
			WHERE
				al.wExpireYearMth = '' AND ISNULL(al.wIsShareGrp, 'N') != 'Y'
				--AND al.wAgentLevel > 2
            AND
            	al.wLvlAgentCodeIn = @pAgentCodeIn
            GROUP BY
            	al.wAgentCodeIn
        END
    END    
    
	UPDATE grp SET
	wAgentLevel = ag.wAgentLevel,
	wLvlAgentCodeIn = al.wLvlAgentCodeIn
	FROM #sAgentGrouping grp
	INNER JOIN mAgent ag 
	ON grp.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mAgentLevel al
	ON al.wAgentCodeIn = grp.wAgentCodeIn
	AND al.wAgentLevel = ag.wAgentLevel - 1




    TRUNCATE TABLE #sAgentFilter
   	INSERT 
    	#sAgentFilter (wAgentCodeIn)
    SELECT wAgentCodeIn FROM #sAgentGrouping GROUP BY wAgentCodeIn ORDER BY wAgentCodeIn
    


    ----------------------------------------------------------------------------
	--SELECT ecc.*,
	--	ma.wCName AS wAgentName,
	--	ma.wAgentCode_Display
	--INTO #stmpCreditControl
	--FROM eCreditControl AS ecc
	--INNER JOIN mAgent AS ma
	--INNER JOIN
	--	#sAgentFilter fil ON ecc.wAgentCodeIn = fil.wAgentCodeIn
	--ON ecc.wAgentCodeIn = ma.wAgentCodeIn
	--WHERE ecc.wCurDateTime = (
	--	SELECT max(wCurDateTime)
	--	FROM eCreditControl AS ect
	--	WHERE ect.wAgentCodeIn = ecc.wAgentCodeIn
	--		AND CONVERT(DATE, ect.wCurDateTime) <= @sNow
	--	GROUP BY ect.wAgentCodeIn
	--	);

	-- for filter out agent
    ;WITH  cteAgent AS(	
		SELECT 
			fil.wAgentCodeIn,	
			fil.wLvlAgentCodeIn
		FROM 
			mAgentIOU miou
		INNER JOIN
			#sAgentGrouping fil ON miou.wAgentCodeIn = fil.wAgentCodeIn 
		WHERE 
			(miou.wCheckOutDateTime IS NOT NULL)
		AND
			(miou.wOverdue = 'Y' OR (DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 3
						AND DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) + 1 < ISNULL(miou.wCreditDay, 0)))
		AND 
			(@pShowALL = 'Y' OR 
				(miou.wBadDebt = ISNULL(@pBadDebtOnly,'N') AND CASE WHEN miou.wFreezeAmt > 0 THEN 'Y' ELSE 'N' END = ISNULL(@pFreezeOnly,'N')) )
		GROUP BY 
			fil.wAgentCodeIn,
			fil.wLvlAgentCodeIn
	),cteIOUALL AS (
		SELECT 
			wAgentCodeIn = fil.wAgentCodeIn
			,wTitle
			,wAmountHKD = SUM(miou.wOutstandingHKD)
			,wOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' THEN wOutstandingHKD ELSE 0 END)
			,wIOUOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' AND wMType NOT IN ('Y','F') THEN wOutstandingHKD ELSE 0 END)
			,wFOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' AND wMType IN ('F') THEN wOutstandingHKD ELSE 0 END)
			,wYOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' AND wMType IN ('Y') THEN wOutstandingHKD ELSE 0 END) 
			,wNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' THEN wOutstandingHKD ELSE 0 END)
			,wIOUNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' AND wMType NOT IN ('Y','F') THEN wOutstandingHKD ELSE 0 END)
			,wFNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' AND wMType IN ('F') THEN wOutstandingHKD ELSE 0 END)
			,wYNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' AND wMType IN ('Y') THEN wOutstandingHKD ELSE 0 END) 
			,wAlmostDueHKD = 
					SUM(CASE WHEN DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) + 1 < ISNULL(miou.wCreditDay, 0) THEN miou.wAmount - miou.wTotSetAmt ELSE 0 END)
			,wDayPassed = MAX(
			CASE WHEN miou.wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END
			)
			,wIOUCount = COUNT(*) 
			,wOverdueCount = COUNT(case when miou.wOverdue = 'Y' then 1 else null end)
			,wLstIOUDateTime = MAX(miou.wCurDateTime)
			,wLstOverDueDay = MAX(DATEDIFF(DAY, CONVERT(DATE, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime)), @sNow) + 1 - miou.wCreditDay)
		FROM 
			mAgentIOU miou
		INNER JOIN
			cteAgent fil ON miou.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN 
			eSpecialIOUTran sp ON sp.RowID = miou.wRefRID
		LEFT JOIN 
			mLookUp ml ON sp.wSite = ml.wCode AND ml.wType = 'IOUSITE'
		WHERE 
			(miou.wCheckOutDateTime IS NOT NULL)
		GROUP BY  
			fil.wAgentCodeIn
			, wTitle
	), cteIOU AS (
		SELECT TOP 1000000 
			wAgentCodeIn,
			wAmountHKD = SUM(wAmountHKD),

			wOverdueHKD = SUM(wOverdueHKD),
			wIOUOverdueHKD = SUM(wIOUOverdueHKD),
			wFOverdueHKD = SUM(wFOverdueHKD),
			wYOverdueHKD = SUM(wYOverdueHKD),

			wNonOverdueHKD = SUM(wNonOverdueHKD),
			wIOUNonOverdueHKD = SUM(wIOUNonOverdueHKD),
			wFNonOverdueHKD = SUM(wFNonOverdueHKD),
			wYNonOverdueHKD = SUM(wYNonOverdueHKD),

			wAlmostDueHKD = SUM(wAlmostDueHKD),
			wDayPassed = MAX(wDayPassed),
			wIOUCount = SUM(wIOUCount),
			wOverdueCount = SUM(wOverdueCount),
			wLstIOUDateTime = MAX(wLstIOUDateTime),
			wLstOverDueDay = MAX(wLstOverDueDay)
		FROM cteIOUALL ioua
		GROUP BY wAgentCodeIn
		--, wSite
		ORDER BY wAgentCodeIn
	), cteSite AS (
		SELECT 
			wAgentCodeIn,
			wSite = (SELECT '[' + (SUBSTRING(wTitle,1,1) + N']過' + CONVERT(nvarchar, CAST(((wFOverdueHKD + wYOverdueHKD + wFNonOverdueHKD + wYNonOverdueHKD)/10000) as real))) + ' '
			FROM cteIOUALL tioua 
			WHERE tioua.wAgentCodeIn = ioua.wAgentCodeIn
			FOR XML PATH(''))
		FROM cteIOUALL ioua
		GROUP BY wAgentCodeIn
	), cteIOUPenaltyALL AS (
		SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	eIOUPenalty (nolock) ip 
		INNER JOIN
			cteAgent fil ON ip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	fil.wLvlAgentCodeIn
    ), cteIOUPenalty AS (
		SELECT TOP 1000000 
			wAgentCodeIn,
			SUM(wIOUPenalty) AS wIOUPenalty,
			SUM(wIOUPenaltyHKD) AS wIOUPenaltyHKD
		FROM 
			cteIOUPenaltyALL 
		GROUP BY 
			wAgentCodeIn	
		ORDER BY 
			wAgentCodeIn

	-- 轉換LABEL 用作 FILTER
	), cteLabel AS(
		SELECT * FROM dbo.fnSplit(ISNULL(@pLabel,''),',')
	), cteContactDtl AS (
		SELECT 
			dtla.wRefNo,
			wFailCount = SUM(CASE WHEN dtla.wLabel = 'FAILSOLUTION' THEN wCount ELSE 0 END),
			wDisConnectCount = SUM(CASE WHEN dtla.wLabel = 'DISCONNECT' THEN wCount ELSE 0 END)
		FROM 
			eCreditControlContactDtl (nolock) dtla
		INNER JOIN 
			(SELECT wLabel,wRefNo,MAX(wUpdDt) AS wUpdDt
		FROM eCreditControlContactDtl
		GROUP BY wLabel	,wRefNo) dtlb
		ON dtla.wLabel = dtlb.wLabel
			AND dtla.wRefNo = dtlb.wRefNo
			AND dtla.wUpdDt = dtlb.wUpdDt
		GROUP BY dtla.wRefNo
		
	), cteContact AS (
		SELECT 
			ccc.wAgentCodeIn, cc.wLatestContactDT, cc.wLatestReminderDt, wFirstFollowDt,wFirstAppointmentDt,wFirstSolutionExpDt,
			wLabelCount = (SELECT COUNT(*) FROM eCreditControlContactDtl (nolock) cccd INNER JOIN cteLabel cl ON cccd.wLabel = cl.item WHERE cccd.wContactRID = ccc.RowID),
			wAppointmentCount = (SELECT COUNT(*) FROM eCreditControlContact (nolock) Subccc WHERE Subccc.wRefNo = ccc.wRefNo AND wAppointmentDate <= @sNow),
			wFailCount = dtl.wFailCount,
			wDisConnectCount = dtl.wDisConnectCount,
			wHoldCommCount = (SELECT COUNT(*) FROM eCreditControlContactDtl (nolock) cccd WHERE cccd.wContactRID = ccc.RowID AND cccd.wLabel = 'HOLDCOMM'),
			wCurDateTime, wResponse, wRemark, wFollowDateTime,wStatus, wSolution, 
			wLabel = SUBSTRING((SELECT ',' + wTitle 
						FROM eCreditControlContactDtl cccd
						INNER JOIN dbo.mLookUp mlu ON mlu.wCode = cccd.wLabel AND mlu.wType = 'CCCONTACTLABEL' 
						WHERE cccd.wContactRID = ccc.RowID
						ORDER BY cccd.wSeqNo
						FOR XML PATH('')),2,1000)
		FROM 
			eCreditControlContact (nolock) ccc
		INNER JOIN
			#sAgentFilter fil ON ccc.wAgentCodeIn = fil.wAgentCodeIn
		INNER JOIN 
    	(SELECT
        	ccc.wAgentCodeIn, 
			wLatestContactDT = MAX(ccc.wCurDateTime), 
			wLatestReminderDt = MAX(ccc.wFollowDateTime),
			-- 拎最近一次
			wFirstFollowDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wFollowDateTime) >= 0 THEN ccc.wFollowDateTime ELSE NULL END),	
			wFirstAppointmentDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wAppointmentDate) >= 0 THEN ccc.wAppointmentDate ELSE NULL END),		
			wFirstSolutionExpDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wSolutionExpDate) >= 0 THEN ccc.wSolutionExpDate ELSE NULL END)
        FROM
        	eCreditControlContact (nolock) ccc
		INNER JOIN 
			eCreditControlCase (nolock) cCase
		ON 
			ccc.wRefNo = cCase.wRefNo
        WHERE
        	ccc.wStatus = 'A'
		AND
			cCase.wStatus = 'A'
        GROUP BY
        	ccc.wAgentCodeIn) cc
		ON 
			ccc.wAgentCodeIn = cc.wAgentCodeIn 
		AND 
			ccc.wCurDateTime = cc.wLatestContactDT	
		LEFT JOIN 
			cteContactDtl dtl
		ON
			ccc.wRefNo = dtl.wRefNo		
    ), cteAgentBal AS (
    	SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wHoldChipAmtHKD = SUM(ab.wHoldChipAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END),
            wStoreCashChipHKD = SUM(ab.wStoreCashChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END),
            wStoreChipHKD = SUM(ab.wStoreChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END)
        FROM
        	mAgentBal (nolock) ab
		INNER JOIN
			#sAgentGrouping fil ON ab.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ab.wCurrCode = cur.wCurr
        GROUP BY
        	fil.wLvlAgentCodeIn
	), cteCredit AS (
    	SELECT
        	ct.wAgentCodeIn,
            wCapitalAmt = SUM(ISNULL(wCapitalAmt, 0) * cur.wFxRate), 
            wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * cur.wFxRate), 
            wMthInterestAmt = SUM(ISNULL(wMthInterestAmt, 0) * cur.wFxRate), 
            wCreditCapitalAmt = SUM(ISNULL(wCreditCapitalAmt, 0) * cur.wFxRate), 
            wMasterCasinoCreditAmt = SUM(ISNULL(wMasterCasinoCreditAmt, 0) * cur.wFxRate),
			wCreditExpDay = MAX(DATEDIFF(DAY,@sNow,DATEADD(DAY,ct.wCreditDay,ct.wCreateDate)))
        FROM
        	eCreditTran (nolock) ct
		INNER JOIN
			#sAgentFilter fil ON ct.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ct.wCurrCode = cur.wCurr
        WHERE
        	ct.wStatus = 'O'
        GROUP BY
        	ct.wAgentCodeIn
    ), cteCommALL AS (
		SELECT
			wAgentCodeIn = fil.wLvlAgentCodeIn,
			wOutStandingCommAmt = SUM(ISNULL(wCommissionCutoff,0) * cur.wFxRate)
		FROM
			eSettleTran (nolock) st
		INNER JOIN
			#sAgentGrouping fil ON st.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON st.wCurrCode = cur.wCurr
		WHERE
			wStatus = 'O'
		AND
			wCurDateTime > DATEADD(MONTH ,-6, @sNow)
		GROUP BY
			fil.wLvlAgentCodeIn
    ), cteComm AS (
		SELECT TOP 1000000
			wAgentCodeIn, 
			wOutStandingCommAmt = SUM(wOutStandingCommAmt) 
		FROM 
			cteCommALL 
		GROUP BY 
			wAgentCodeIn
		ORDER BY wAgentCodeIn
	), cteAgentExt AS (
		SELECT TOP 1000000
			ae.wAgentCodeIn
			,wOutsideCreditRemark
			,wIntroducerCredit
			,wUpdBy
			,wUpdDt
			,wStopM
			,wStopSettleTran
			,wCreditBlackList
			,wLastSettleDt
			,wLastOverdueSettleDt
			,CASE WHEN ISNULL(@pOnlyOverdue,'N') = 'N' THEN DATEDIFF(DAY,wLastSettleDt,@sNow) ELSE DATEDIFF(DAY,wLastOverdueSettleDt,@sNow) END AS wLastSettleDay
		FROM
			mAgentExt ae
		INNER JOIN
			#sAgentFilter fil ON ae.wAgentCodeIn = fil.wAgentCodeIn
		ORDER BY 
        	ae.wAgentCodeIn
	),	cteFreeze AS (
		SELECT wIOUAgentCodeIn AS wAgentCodeIn,
			SUM(wFreezeAmt - wSettleAmt) AS wFreezeAmt
		FROM eCapitalTranFreezeDtl ctf
		INNER JOIN
			#sAgentFilter fil ON ctf.wAgentCodeIn = fil.wAgentCodeIn
		WHERE 
			wFreezeAmt - wSettleAmt > 0
		GROUP BY 
			wIOUAgentCodeIn
		)


	
	INSERT INTO #RtnTable (
		wAgentSort
		,wSort1 								
		,wUpAgentLstOverDueDay 				
		,wAgentCodeIn 						
		,wStdOutstandingExpire 				
		,wStdNonOutstandingExpire 			
		,wOperationOutstandingExpire 		
		,wOperationNonOutstandingExpire 		
		,wForeignnOutstandingExpire 			
		,wForeignNonOutstandingExpire 	
			
		,wForeignDetailOutstandingExpire 	
		,wForeignDetailOutstandingNonExpire 
			
		,wTotCreditAmt
		,wFreezeAmt 							
		,wPenalty 		
							
		,wAgentCode 							
		,wAgentCName 						
		,wAgentCode_Display					
		,wUpAgentCodeIn 						
		,wUpAgentCode 						
		,wUpAgentCName 						
		,wUpAgentCode_Display 				
		,wGrpAgentCodeIn 					
		,wGrpAgentCode 						
		,wGrpAgentCName 						
		,wGrpAgentCode_Display 				
		,wCreateDate 						
		,wResponse 							
		,wRemark 							
		,wPaymentMethod 						
		,wPaymentRemark 						
		,wRemind 							
		,wStatus 							
		,wDelayCount 						
		,wLstIOUDateTime 					
		,wLstOverDueDay 						
		,wFollowDate									
		,wSite
		,wIsBookmark
		,wAppointmentCount
		,wFailCount
		,wDisConnectCount
		,wDayPassed
		,wLastSettleDay
		,wOverdueHKD
		,wFirstAppointmentDt
		,wFirstFollowDt
		,wFirstSolutionExpDt
		,wHoldCommCount
		,wOverdueOrderPc
		,wOverdueAmtPc
		,wCreditExpDay )
    SELECT
		0 
		,0
		,0
		,iou.wAgentCodeIn

		,wStdOutstandingExpire = iou.wIOUOverdueHKD 			
		,wStdNonOutstandingExpire = iou.wIOUNonOverdueHKD			
		,wOperationOutstandingExpire = iou.wYOverdueHKD		
		,wOperationNonOutstandingExpire = iou.wYNonOverdueHKD		
		,wForeignnOutstandingExpire = iou.wFOverdueHKD		
		,wForeignNonOutstandingExpire = iou.wFNonOverdueHKD
				
		,wForeignDetailOutstandingExpire = iou.wYOverdueHKD	 + iou.wFOverdueHKD	
		,wForeignDetailOutstandingNonExpire = iou.wYNonOverdueHKD + iou.wFNonOverdueHKD

		,wTotCreditAmt = ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wMthInterestAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)
		,wFreezeAmt = f.wFreezeAmt
		,wPenalty = ISNULL(ioup.wIOUPenaltyHKD, 0)

		,wAgentCode = a.wAgentCode							
		,wAgentCName = a.wCName 						
		,wAgentCode_Display = a.wAgentCode_DisPlay					
		,wUpAgentCodeIn = lvA.wAgentCodeIn						
		,wUpAgentCode = lvA.wAgentCode						
		,wUpAgentCName = lvA.wCName						
		,wUpAgentCode_Display = lvA.wAgentCode_DisPlay				
		,wGrpAgentCodeIn = GrpA.wAgentCodeIn					
		,wGrpAgentCode = GrpA.wAgentCode						
		,wGrpAgentCName = GrpA.wCName						
		,wGrpAgentCode_Display = GrpA.wAgentCode_DisPlay				
		,wCreateDate = c.wCurDateTime						
		,wResponse = c.wResponse				
		,wRemark = c.wRemark							
		,wPaymentMethod = c.wSolution					
		,wPaymentRemark = c.wLabel						
		,wRemind = NULL 							
		,wStatus = c.wStatus  							
		,wDelayCount = NULL 						
		,wLstIOUDateTime = iou.wLstIOUDateTime 					
		,wLstOverDueDay = iou.wLstOverDueDay 						
		,wFollowDate = c.wFollowDateTime	
		,wSite = wSite								
		--,wSite = ml.wTitle 

		,wIsBookmark = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END
		,c.wAppointmentCount	
		,c.wFailCount
		,c.wDisConnectCount
		,wDayPassed
		,wLastSettleDay
		,wOverdueHKD
		,wFirstAppointmentDt
		,wFirstFollowDt
		,wFirstSolutionExpDt
		,wHoldCommCount
		,wOverdueAmtPc = CASE WHEN iou.wAmountHKD = 0 THEN 0 ELSE (iou.wOverdueHKD / CAST(iou.wAmountHKD AS FLOAT)) * 100 END 
		,wOverdueOrderPc = CASE WHEN iou.wIOUCount = 0 THEN 0 ELSE (iou.wOverdueCount / CAST(iou.wIOUCount AS FLOAT)) * 100 END
		,wCreditExpDay
    FROM
    	cteIOU iou
    INNER JOIN
    	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		#sAgentGrouping Grp ON iou.wAgentCodeIn = Grp.wAgentCodeIn  
	INNER JOIN
		mAgent lvA ON Grp.wLvlAgentCodeIn = lvA.wAgentCodeIn  
	INNER JOIN
		mAgent GrpA ON Grp.wGrpAgentCodeIn = GrpA.wAgentCodeIn
    LEFT JOIN
    	cteAgentExt ae ON iou.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN
    	cteComm comm ON iou.wAgentCodeIn = comm.wAgentCodeIn
    LEFT JOIN
    	cteCredit ct ON iou.wAgentCodeIn = ct.wAgentCodeIn
    LEFT JOIN
    	eCreditControlBookmark bk ON bk.wAgentCodeIn = iou.wAgentCodeIn AND bk.wType = 'AGENT' AND bk.wActive = 'A'
    LEFT JOIN
    	cteContact c ON c.wAgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN
    	cteIOUPenalty ioup ON iou.wAgentCodeIn = ioup.wAgentCodeIn
    LEFT JOIN
    	cteAgentBal ab ON ab.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN
		cteFreeze f on f.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN 
		cteSite s ON s.wAgentCodeIn = iou.wAgentCodeIn
    WHERE			
	---- Filter Label
		(wLabelCount = (SELECT COUNT(*) FROM dbo.fnSplit(@pLabel,',')) OR ISNULL(@pLabel,'') = '')
	ORDER BY
    	CASE WHEN 
			DATEDIFF(DAY,@sNow,c.wFirstFollowDt) > -1
		OR DATEDIFF(DAY,@sNow,c.wFirstAppointmentDt) > -1
		OR DATEDIFF(DAY,@sNow,c.wFirstSolutionExpDt) > -1
		THEN 'T' ELSE 'A' END,
		wAgentCode_Display 

	------------------------------------------- Final Filter ---------------------------------------------------

	SELECT *
	 --   wAgentSort							
		--,wSort1								
		--,wUpAgentLstOverDueDay				
		--,wAgentCodeIn						
		--,CONVERT(NUMERIC(18, 0), Sum(wStdOutstandingExpire)) AS wStdOutstandingExpire
		--,CONVERT(NUMERIC(18, 0), Sum(wStdNonOutstandingExpire)) AS wStdNonOutstandingExpire
		--,CONVERT(NUMERIC(18, 0), Sum(wOperationOutstandingExpire)) AS wOperationOutstandingExpire
		--,CONVERT(NUMERIC(18, 0), Sum(wOperationNonOutstandingExpire)) AS wOperationNonOutstandingExpire
		--,CONVERT(NUMERIC(18, 0), Sum(wForeignnOutstandingExpire)) AS wForeignnOutstandingExpire
		--,CONVERT(NUMERIC(18, 0), Sum(wForeignNonOutstandingExpire)) AS wForeignNonOutstandingExpire
		--,CONVERT(NUMERIC(18, 0), isnull(wFreezeAmt / 10000, 0)) AS wFreezeAmt
		--,CONVERT(NUMERIC(18, 1), isnull(wPenalty / 10000, 0)) AS wPenalty
		--,CONVERT(NUMERIC(18, 0), wForeignDetailOutstandingExpire) AS wForeignDetailOutstandingExpire
		--,CONVERT(NUMERIC(18, 0), wForeignDetailOutstandingNonExpire) AS wForeignDetailOutstandingNonExpire
		--,CONVERT(NUMERIC(18, 0), isnull(wTotCreditAmt / 10000, 0)) AS wTotCreditAmt						
		--,wAgentCode							
		--,wAgentCName							
		--,wAgentCode_Display					
		--,wUpAgentCodeIn						
		--,wUpAgentCode						
		--,wUpAgentCName						
		--,wUpAgentCode_Display				
		--,wGrpAgentCodeIn						
		--,wGrpAgentCode						
		--,wGrpAgentCName						
		--,wGrpAgentCode_Display				
		--,wCreateDate							
		--,wResponse							
		--,wRemark								
		--,wPaymentMethod						
		--,wPaymentRemark						
		--,wRemind								
		--,wStatus								
		--,wDelayCount							
		--,wLstIOUDateTime						
		--,wLstOverDueDay						
		--,wFollowDate							
		--,wSite								
	FROM 
    	#RtnTable rtn
	WHERE 
		-- Bookmark
		(ISNULL(@pIsBookmark,'N') = 'N' OR ISNULL(@pIsBookmark,'N') = wIsBookmark)
	AND -- 不逹標次數
		((ISNULL(@pFailFm,-1) <= ISNULL(wFailCount,0) AND ISNULL(@pFailTo,-1) >= ISNULL(wFailCount,0)) OR (ISNULL(@pFailFm,-1) = -1 AND ISNULL(@pFailTo,-1) = -1))
		
	AND -- 失聯次數
		((ISNULL(@pDisConnectFm,-1) <= ISNULL(wDisConnectCount,0) AND ISNULL(@pDisConnectTo,-1) >= ISNULL(wDisConnectCount,0)) OR (ISNULL(@pDisConnectFm,-1) = -1 AND ISNULL(@pDisConnectTo,-1) = -1))		
		
	AND -- 約見次數
		((ISNULL(@pAppointmentFm,-1) <= ISNULL(wAppointmentCount,0) AND ISNULL(@pAppointmentTo,-1) >= ISNULL(wAppointmentCount,0)) OR (ISNULL(@pAppointmentFm,-1) = -1 AND ISNULL(@pAppointmentTo,-1) = -1))	
		
	AND -- 過期天數
		((ISNULL(@pDayPassedFm,0) <= wDayPassed AND ISNULL(@pDayPassedTo,0) >= wDayPassed) OR (ISNULL(@pDayPassedFm,0) = 0 AND ISNULL(@pDayPassedTo,0) = 0))

	AND -- 無還款天數 
		((ISNULL(@pNoReturnFm,0) <= ISNULL(wLastSettleDay,wDayPassed) AND ISNULL(@pNoReturnTo,0) >= ISNULL(wLastSettleDay,wDayPassed)) 
			OR (ISNULL(@pNoReturnFm,0) = 0 AND ISNULL(@pNoReturnTo,0) = 0))
					
	AND -- 倘欠利息
		((ISNULL(@pOutStandingPenaltyFm,0) <= ISNULL(wPenalty,0) AND ISNULL(@pOutStandingPenaltyTo,0) >= ISNULL(wPenalty,0)) OR (ISNULL(@pOutStandingPenaltyFm,0) = 0 AND ISNULL(@pOutStandingPenaltyTo,0) = 0))
				
	AND -- 過期數
		(((ISNULL(@pOverdueFm,0) <= ISNULL(wOverdueHKD,0) AND ISNULL(@pOverdueTo,0) >= ISNULL(wOverdueHKD,0)) OR (ISNULL(@pOverdueFm,0) = 0 AND ISNULL(@pOverdueTo,0) = 0)))
	
	AND -- 約見日期
		((@pAppointmentDateFm <= wFirstAppointmentDt AND @pAppointmentDateTo >= wFirstAppointmentDt) OR (@pAppointmentDateFm is null AND @pAppointmentDateTo is null))
	
	AND -- 跟進日期
		((@pFollowDateFm <= wFirstFollowDt AND @pFollowDateTo >= wFirstFollowDt) OR (@pFollowDateFm is null AND @pFollowDateTo is null))
	
	AND -- 方案到期日
		((@pSolutionExpDateFm <= wFirstSolutionExpDt AND @pSolutionExpDateTo >= wFirstSolutionExpDt) OR (@pSolutionExpDateFm is null AND @pSolutionExpDateTo is null))

	AND -- 不顯示HOLD 佣
		(@pNotShowHoldComm = 'N' OR wHoldCommCount = 0)

	AND -- 過期單比例
		(@pOverdueOrderPc = 0 OR wOverdueOrderPc >= @pOverdueOrderPc )

	AND -- 過期數比例
		(@pOverdueAmtPc = 0 OR wOverdueAmtPc >= @pOverdueAmtPc )

	AND -- 批額過期日數	(預算幾多天內批額會過期)
		(@pCreditExpDay	= 0 OR (wCreditExpDay > 0 AND @pCreditExpDay >= wCreditExpDay))
	--GROUP BY 
	--	wAgentCodeIn,
	--	wUpAgentLstOverDueDay,
	--	wForeignDetailOutstandingExpire,
	--	wForeignDetailOutstandingNonExpire,
	--	wFreezeAmt,
	--	wPenalty,
	--	wTotCreditAmt,
	--	wAgentCode,
	--	wAgentCName,
	--	wAgentCode_Display,
	--	wUpAgentCodeIn,
	--	wUpAgentCode,
	--	wUpAgentCName,
	--	wUpAgentCode_Display,
	--	wGrpAgentCodeIn,
	--	wGrpAgentCode,
	--	wGrpAgentCName,
	--	wGrpAgentCode_Display,
	--	wCreateDate,
	--	wPaymentMethod,
	--	wPaymentRemark,
	--	wRemind,
	--	wRemark,
	--	wStatus,
	--	wDelayCount,
	--	wResponse,
	--	wFollowDate,
	--	wLstIOUDateTime,
	--	wLstOverDueDay,
	--	wSite,
	--	wSort1
	--	,wAgentSort	
	IF OBJECT_ID('tempdb..#RtnTable') IS NOT NULL
		DROP TABLE #RtnTable


	DROP TABLE #sAgentGrouping,#sAgentFilter
END
GO
