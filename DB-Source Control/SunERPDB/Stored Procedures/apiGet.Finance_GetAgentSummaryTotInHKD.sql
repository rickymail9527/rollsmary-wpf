SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[Finance_GetAgentSummaryTotInHKD]
(
    @pAgentCodeIn VARCHAR(14),
	@pAppType VARCHAR(20) = 'MACAU'
	/*
		Finance App
		2.4 Get Agent Summary Total in HKD 戶口概況(概覽)

		EXEC [apiGet].[Finance_GetAgentSummaryTotInHKD] '1000010859','MACAU'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	  ( 
		TotalIOUHKD            NUMERIC(18, 4)  NOT NULL,--總貸款
		TotalStoreCashChipHKD  NUMERIC(18, 4)  NOT NULL--總存款
	);

	--FOR DBML 
	
	--Select * from @sRtnLst
	--RETURN

	DECLARE @sTotalIOUHKD            NUMERIC(18, 4) = 0,--總貸款
		    @sTotalStoreCashChipHKD  NUMERIC(18, 4) = 0--總存款

	--匯率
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
	CREATE TABLE #tmpCurrRate_Chip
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
	----------CREATE TABLE END --------------
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau')

	DECLARE @sAgentCodeIn varchar(14),
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE());

	SET @sAgentCodeIn = @pAgentCodeIn;

	-- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime
		AND msp.wCompNo = 95

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END

	--授權人找回代理
	DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10);

	SELECT  @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	IF (@sType != 'AGENT') 
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK)  
		WHERE ma.wAgentCode = @sAgentCode 
			AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	END

	---------------------------------------------------------------------------------------------------------------------
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')

	INSERT INTO #tmpCurrRate_Chip
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')
	-------------------------------------------------------------------------------
	--總貸款	
	/* 不用唱M, 拎全線 */

	SELECT *
    INTO #subAgentCodeIn
    FROM Rollsmary.dbo.mAgentLevel
    WHERE wLvlAgentCodeIn = @sAgentCodeIn
		AND ((   wExpireYearMth >= @sYearMth
			    AND wEffectYearMth <= @sYearMth
			)
			OR ISNULL(wExpireYearMth, '') = ''
		    );
	/*
	SELECT
	   IOU.wAgentCodeIn,
	   IOU.wCurrCode,
	   IOU.wIOU,
	   IOU.wIOUOverdue
    INTO #sIOU
    FROM
    (   SELECT
		  e.wAgentCodeIn AS wAgentCodeIn,
		  e.wCurrCode AS wCurrCode,
		  ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0) AS wIOU,
		  (CASE
			   WHEN DATEADD(d, e.wCreditDay - 1, CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0)
			   ELSE 0
		   END
		  ) AS wIOUOverdue
	   FROM Rollsmary.dbo.eIOUTran e WITH (NOLOCK)
	   INNER JOIN #subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
	   WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'PO')
		    --AND
		    --	e.wStatus = 'O'
		    AND CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		    AND ((   e.wStatus = 'O'
				   OR CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate
			    )
			   )
	   --and isnull(e.wBadDebt, 'N') = 'N'
	   -- Special IOU
	   UNION ALL
	   SELECT
		  e.wAgentCodeIn AS wAgentCodeIn,
		  e.wCurrCode AS wCurrCode,
		  ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0) AS wIOU,
		  (CASE
			   WHEN DATEADD(d, e.wCreditDay - 1, CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0)
			   ELSE 0
		   END
		  ) AS wIOUOverdue
	   FROM Rollsmary.dbo.eSpecialIOUTran e WITH (NOLOCK)
	   INNER JOIN #subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
	   WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'PO')
		    --e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
		    AND e.wType IN ('Y', 'F')
		    --AND
		    --	wCheckOutDateTime IS NOT NULL
		    --AND
		    --	e.wStatus = 'O'
		    AND CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		    AND ((   e.wStatus = 'O'
				   OR CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate
			    )
			   )
    ) AS IOU


	;WITH cteIOU AS
    (
	    -- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	   SELECT
		  rn.wAgentCodeIn,
		  rn.wCurrCode,
		  SUM(rn.wIOU) AS wIOU,
		  SUM(rn.wIOUOverdue) AS wIOUOverdue
	   FROM
	   #sIOU AS rn
	   WHERE rn.wAgentCodeIn = @sAgentCodeIn
	   GROUP BY rn.wAgentCodeIn,
			  rn.wCurrCode
    ), cteIOUDnLvl AS
    (
	    -- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	   SELECT
		  rn.wAgentCodeIn,
		  rn.wCurrCode,
		  SUM(rn.wIOU) AS wIOU,
		  SUM(rn.wIOUOverdue) AS wIOUOverdue
	   FROM #sIOU AS rn
	   WHERE rn.wAgentCodeIn <> @sAgentCodeIn
	   GROUP BY rn.wAgentCodeIn,
			  rn.wCurrCode
    ), -- Header
	    cteIOUDnLvlHdr AS
    (
	   SELECT
		  @sAgentCodeIn AS wAgentCodeIn,
		  cteIOUDnLvl.wCurrCode,
		  SUM(cteIOUDnLvl.wIOU) AS wIOU,
		  SUM(cteIOUDnLvl.wIOUOverdue) AS wIOUOverdue
	   FROM cteIOUDnLvl
	   GROUP BY cteIOUDnLvl.wCurrCode
    )
	SELECT @sTotalIOUHKD = SUM((cl.wIOU * (1 / curr.wFxRate)) + (id.wIOU * (1 / curr.wFxRate)))
	FROM cteIOU cl
		LEFT JOIN cteIOUDnLvlHdr AS id ON cl.wAgentCodeIn = id.wAgentCodeIn AND cl.wCurrCode = id.wCurrCode
		Left JOIN #tmpCurrRate curr ON curr.wToCurrCode = cl.wCurrCode
	*/

	SELECT @sTotalIOUHKD = SUM((mai.wAmount - mai.wFreezeAmt - mai.wTotSetAmt) * (1 / curr.wFxRate))
	FROM RollsMary.dbo.mAgentIOU mai
	INNER JOIN #subAgentCodeIn saci
		ON saci.wAgentCodeIn = mai.wAgentCodeIn
	INNER JOIN @sCompList scl
		ON scl.wCompNo = mai.wCompNo
	Inner JOIN #tmpCurrRate curr 
		ON mai.wCurrCode = curr.wToCurrCode

	-------------------------------------------------------------------------------		
	--總存款 = 卡錢 + 股本 + 月息 + 存單
	SELECT @sTotalStoreCashChipHKD = ISNULL(SUM((ISNULL(ab.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0) + ISNULL(ab.wStoreChip, 0)
									+ ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wForeignCapitalAmt, 0)) * (curr.wFxRate)),0)  
	FROM Rollsmary.dbo.mAgentBal ab
	INNER JOIN @sCompList scl
		ON scl.wCompNo = ab.wCompNo
	Inner JOIN #tmpCurrRate_Chip curr 
		ON ab.wCurrCode = curr.wCurrCode
	WHERE ab.wAgentCodeIn = @sAgentCodeIn
	-------------------------------------------------------------------------------

	INSERT INTO @sRtnLst
	 (
		TotalIOUHKD,
		TotalStoreCashChipHKD
	) 
	SELECT ISNULL(@sTotalIOUHKD,0),
	       ISNULL(@sTotalStoreCashChipHKD,0)

	SELECT * FROM @sRtnLst

	
	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn
	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

END

GO
