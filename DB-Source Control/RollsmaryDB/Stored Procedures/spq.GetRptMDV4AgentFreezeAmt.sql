SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDV4AgentFreezeAmt]
(@pAgentCodeIn AS VARCHAR(14))


AS

BEGIN

    SET NOCOUNT ON;
	
    
	/*DECLARE @sRtn TABLE
	(
	    wAgentCodeIn              VARCHAR(14),
		wFreezedAmtHKD            NUMERIC(22, 4),
		wFreezedAmtHKDUPlvl       NUMERIC(22, 4),
		wFreezedAmtHKDSelf        NUMERIC(22, 4),
		wFreezedAmtHKDDownlvl     NUMERIC(22, 4),
		wDayPassedUPlvl           INT,
		wDayPassedSelf            INT,
		wDayPassedDownlvl         INT,
		wURemark                  VARCHAR(20),
	    wURemark_CreateDate      DATE
	);
	SELECT *
	FROM @sRtn AS sr;
	RETURN;*/
	
	

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now(),
           @sUpAgentCodeIn VARCHAR(14), 
		   @sTopAgentLevel VARCHAR(14), 
		   @pIsUpAgent CHAR(1) = 'A'

    CREATE TABLE #sRtn
    (
		wAgentCodeIn              VARCHAR(14),
		wFreezedAmtHKD            NUMERIC(22, 4),
		wFreezedAmtHKDUPlvl       NUMERIC(22, 4),
		wFreezedAmtHKDSelf        NUMERIC(22, 4),
		wFreezedAmtHKDDownlvl     NUMERIC(22, 4),
		wDayPassedUPlvl           INT,
		wDayPassedSelf            INT,
		wDayPassedDownlvl         INT
    );

	CREATE TABLE #DayPassed(
		wDayPass int,
		wlevel VARCHAR(5),
		wAgentCodeInGroup VARCHAR(14)
	);

	CREATE TABLE #URemark(
	   wAgentCodeIn VARCHAR(14),
	   wURemark VARCHAR(20),
	   wURemark_CreateDate DATE
	)
	INSERT INTO #URemark
	SELECT TOP(1)ect.wAgentCodeIn,wURemark,wCreateDate
	FROM dbo.eCreditTran AS ect
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
	AND ect.wStatus = 'O'
	AND ect.wURemark LIKE '%PAUSE%'

	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wIsDirectCreditAcc CHAR(1)	
		,wAgentCode Nvarchar(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName	nvarchar(60),
		PRIMARY KEY (wAgentCodeIn, wAgentLevel)
	)
	CREATE NONCLUSTERED INDEX tmpAgentLvl_idx2 ON #tmpAgentLvl(wUpLvlAgentCodeIn ASC)

	INSERT INTO #tmpAgentLvl
	SELECT lv.wAgentCodeIn, 
	       ag.wAgentLevel, ag.wUpLvlAgentCodeIn, 
		   ISNULL(ag.wIsDirectCreditAcc,'N'),
		   ag.wAgentCode,
		   ag.wAgentCode_Display,
		   ag.wCName
	FROM dbo.mAgentLevel lv WITH (NOLOCK)
	INNER JOIN dbo.mAgent ag WITH (NOLOCK)
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn
	AND lv.wExpireYearMth = ''

    SELECT mal.wAgentCodeIn,
           @pAgentCodeIn AS wLvlAgentCodeIn
    INTO #sLvAgentLst
    FROM #tmpAgentLvl mal 
	WHERE mal.wIsDirectCreditAcc = 'N' 
	OR (mal.wAgentCodeIn = @pAgentCodeIn)

	SELECT
	mal.wAgentCodeIn,
	mal.wLvlAgentCodeIn
	INTO #sUpLvAgentLst
	FROM dbo.mAgentLevel AS mal
	WHERE mal.wAgentCodeIn = @pAgentCodeIn
	AND mal.wExpireYearMth =''
	AND  mal.wAgentCodeIn != mal.wLvlAgentCodeIn

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	     
		 INSERT INTO #sRtn 
		 SELECT
        	al.wLvlAgentCodeIn,
            SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END ELSE 0 END), 
			SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn AND ectd.wAgentCodeIn <> al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END ELSE 0 END), 
            SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn AND ectd.wAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END ELSE 0 END),
			SUM(CASE WHEN ectd.wIOUAgentCodeIn <> al.wLvlAgentCodeIn AND ectd.wAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END ELSE 0 END),
			0,
			0,
			0
		FROM RollsMary.dbo.eCapitalTranFreezeDtl ectd WITH (NOLOCK)
        INNER JOIN RollsMary.dbo.mAgentLevel al 
			ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eIOUTran iou WITH (NOLOCK)
			ON ectd.wIOURefNo = iou.wRefNo 
			AND ectd.wIOURid = iou.RowID 
		LEFT JOIN RollsMary.dbo.eSpecialIOUTran spiou  WITH (NOLOCK)
			ON ectd.wIOURefNo = spiou.wRefNo 
			AND ectd.wIOURid = spiou.RowID 
		LEFT JOIN #sCurrRate_IOU curr 
			ON curr.CurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate_IOU spcurr 
			ON spcurr.CurrCode = spiou.wCurrCode 
		LEFT JOIN #sCurrRate_IOU currSrc 
			ON currSrc.CurrCode = iou.wSourceCurrCode
	    LEFT JOIN #sCurrRate_IOU spcurrSrc 
			ON spcurrSrc.CurrCode = spiou.wSourceCurrCode 
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sLvAgentLst  GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 

	   ;WITH cteAgentGroup AS (
	       SELECT 
		   slal.wAgentCodeIn AS wAgentDayPassed,
		   CASE WHEN slal.wAgentCodeIn = slal.wLvlAgentCodeIn THEN 'SELF' ELSE 'DOWN' END AS wlevel,
		   slal.wLvlAgentCodeIn AS wAgentCodeInGroup
		   FROM #sLvAgentLst AS slal
		   UNION all
		   SELECT 
		   sulal.wLvlAgentCodeIn AS wAgentDayPassed,
		   'UP' AS wlevel,
		   sulal.wAgentCodeIn AS wAgentCodeInGroup
		   FROM #sUpLvAgentLst AS sulal
	   ),
	    cteDayPassed AS (
        SELECT 
			MAX(CASE WHEN miou.wMType IN ('Y','F')
						  THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  END) AS wDayPass,slal.wlevel,slal.wAgentCodeInGroup
		FROM RollsMary.dbo.mAgent ma
		INNER JOIN RollsMary.dbo.mAgentIOU miou ON miou.wAgentCodeIn = ma.wAgentCodeIn
        INNER JOIN cteAgentGroup AS slal ON miou.wAgentCodeIn = slal.wAgentDayPassed
		WHERE 
			miou.wCheckOutDateTime IS NOT NULL
			AND
				(
					(
					ma.wLineGrp = 'Q'
					AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
				OR (
					ma.wLineGrp = 'R'
					AND miou.wCompNo != 29)
				OR (ma.wLineGrp Not In ('Q','R')))
			AND miou.wMType <> 'CH'
		GROUP BY slal.wlevel,wAgentCodeInGroup
		)
		INSERT INTO #DayPassed
		SELECT 
		cdp.wDayPass,
		cdp.wlevel,
		cdp.wAgentCodeInGroup
		FROM cteDayPassed cdp
		WHERE cdp.wAgentCodeInGroup=@pAgentCodeIn

		DECLARE @sDayPassedUPlvl AS INT = (SELECT wDayPass FROM #DayPassed WHERE wlevel ='UP');
		DECLARE @sDayPassedSelf AS INT = (SELECT wDayPass FROM #DayPassed WHERE wlevel ='SELF');
		DECLARE @sDayPassedDownlvl  AS INT = (SELECT wDayPass FROM #DayPassed WHERE wlevel ='DOWN');
	
		UPDATE #sRtn  SET 
		wDayPassedUPlvl = @sDayPassedUPlvl,
		wDayPassedSelf = @sDayPassedSelf,   
	    wDayPassedDownlvl = @sDayPassedDownlvl
		WHERE wAgentCodeIn = @pAgentCodeIn
	
	    SELECT 
		sr.wAgentCodeIn,
		ISNULL(sr.wFreezedAmtHKD,0) AS wFreezedAmtHKD,
		ISNULL(sr.wFreezedAmtHKDUPlvl,0) AS wFreezedAmtHKDUPlvl,
		ISNULL(sr.wFreezedAmtHKDSelf,0) AS wFreezedAmtHKDSelf,
		ISNULL(sr.wFreezedAmtHKDDownlvl,0) AS wFreezedAmtHKDDownlvl,
		ISNULL(sr.wDayPassedUPlvl,0) AS wDayPassedUPlvl,
		ISNULL(sr.wDayPassedSelf,0) AS wDayPassedSelf,
		ISNULL(sr.wDayPassedDownlvl,0) AS wDayPassedDownlvl,
		ISNULL(ur.wURemark,'') AS wURemark,
		ur.wURemark_CreateDate
        FROM #sRtn AS sr
		LEFT JOIN #URemark ur ON sr.wAgentCodeIn = ur.wAgentCodeIn
		;

    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;

    IF OBJECT_ID('tempdb..#DayPassed') IS NOT NULL
        DROP TABLE #DayPassed;

    IF OBJECT_ID('tempdb..#tmpAgentLvl') IS NOT NULL
        DROP TABLE #tmpAgentLvl;

    IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
        DROP TABLE #sCurrRate_IOU;

	IF OBJECT_ID('tempdb..#sLvAgentLst') IS NOT NULL
        DROP TABLE #sLvAgentLst;
    
	IF OBJECT_ID('tempdb..#sUpLvAgentLst') IS NOT NULL
        DROP TABLE #sUpLvAgentLst;

	IF OBJECT_ID('tempdb..#URemark') IS NOT NULL
        DROP TABLE #URemark;
END;

GO
