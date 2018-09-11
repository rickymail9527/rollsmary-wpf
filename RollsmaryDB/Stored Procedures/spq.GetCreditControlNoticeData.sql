SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlNoticeData]
(
    /*
        版面: 信貸監控-通報機制			

        EXEC  [spq].[GetCreditControlNoticeData] '1600010270'
    */
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;

    --SET FMTONLY OFF;
	/*
	DECLARE @Rtn TABLE(
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wTel NVARCHAR(150),
		wProvince NVARCHAR(50),
		wIOUOutStanding NUMERIC(18,4),
		wIOUOutStandingExpire NUMERIC(18,4),
		wLastExpireDay INT,
		wPenalty NUMERIC(18,4),
		wResponse NVARCHAR(1000),
		wSolution  NVARCHAR(1000),
		wLastNoticeDate DATE ,
		wLastReturnDate DATE,
		wLastReturnAmt NUMERIC(18,4),
		wCreditAmt NUMERIC(18,4),
	  wCreditDate DATE
	);

	SELECT * FROM @Rtn RETURN
	--*/

    DECLARE
        @wTel NVARCHAR(150),
        @wIOUOutStanding NUMERIC(18, 4),
        @wIOUOutStandingExpire NUMERIC(18, 4),
        @wLastExpireDay INT,
        @wPenalty NUMERIC(18, 4),
        @wResponse NVARCHAR(1000),
        @wSolution NVARCHAR(1000),
        @wLastNoticeDate DATE,
        @wLastReturnDate DATE,
        @wLastReturnAmt NUMERIC(18, 4),
        @wCapitalAmt NUMERIC(18, 4) = 0,
        @wCreditAmt NUMERIC(18, 4) = 0,
        @wCreditDate DATE = dbo.fnUTC8Now();


    SELECT
        wCurr AS wCurrCode,
        wToCurr AS wToCurrCode,
        wFxRate,
        'D' AS wRateType
    INTO
        #sCurrRate
    FROM
        dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now());


    SELECT
        @wTel = wTel
    FROM
        dbo.mAgent
    WHERE
        wAgentCodeIn = @pAgentCodeIn;



    SELECT
        @wIOUOutStanding = SUM(( wAmount - wTotSetAmt ) * cr.wFxRate),
        @wIOUOutStandingExpire = SUM(( wAmount - wTotSetAmt ) * cr.wFxRate * CASE WHEN wOverdue = 'Y' THEN 1
                                                                                    ELSE 0
                                                                                END),
        @wLastExpireDay = MAX(DATEDIFF(DAY, ( DATEADD(DAY, wCreditDay, CAST(wCheckOutDateTime AS DATE)) ),
                                        dbo.fnUTC8Now()))
    FROM
        dbo.mAgentIOU miou
        LEFT JOIN #sCurrRate cr ON miou.wCurrCode = cr.wCurrCode
    WHERE
        wAgentCodeIn = @pAgentCodeIn;



    ;WITH cteAllCreditControlContact AS (
        SELECT RowID, wResponse, wSolution, wAgentCodeIn, wCurDateTime FROM dbo.eCreditControlContact AS eccc WITH (nolock)
        UNION ALL
        SELECT RowID, wResponse, wSolution, wAgentCodeIn, wCurDateTime FROM arch.vwCreditControlContact AS vccc WITH (nolock)
    )
    SELECT TOP 1
        @wResponse = wResponse,
        @wSolution = wSolution
    FROM
        cteAllCreditControlContact
    WHERE
        wAgentCodeIn = @pAgentCodeIn
    ORDER BY
        wCurDateTime DESC;



    WITH    cteAllIOUTran AS (
            SELECT RowID, wCurDateTime, wDate, wAmount, wCurrCode, wTranType, wAgentCodeIn, wIsVoid, wReturnType FROM dbo.eIOUTran AS eit
            UNION ALL
            SELECT RowID, wCurDateTime, wDate, wAmount, wCurrCode, wTranType, wAgentCodeIn, wIsVoid, wReturnType FROM arch.vwIOUTran AS vit
        ),
        cteAllSpecialIOUTran AS (
            SELECT RowID, wCurDateTime, wDate, wAmount, wCurrCode, wTranType, wAgentCodeIn, wIsVoid, wReturnType FROM dbo.eSpecialIOUTran AS esit
            UNION ALL
            SELECT RowID, wCurDateTime, wDate, wAmount, wCurrCode, wTranType, wAgentCodeIn, wIsVoid, wReturnType FROM arch.vwSpecialIOUTran AS vsit
        ),
        cteIOU
                AS (
                    SELECT
                    wCurDateTime,
                    wDate,
                    wAmount * cr.wFxRate AS wAmount
                    FROM
                    cteAllIOUTran miou
                    LEFT JOIN #sCurrRate cr ON miou.wCurrCode = cr.wCurrCode
                    WHERE
                    RIGHT(wTranType, 1) = 'R' AND
                    wAgentCodeIn = @pAgentCodeIn AND
                    ISNULL(wIsVoid, 'N') != 'Y' AND
                    wAmount > 0 AND
                    wReturnType = 'C'
                    UNION ALL
                    SELECT
                    wCurDateTime,
                    wDate,
                    wAmount * cr.wFxRate AS wAmount
                    FROM
                    cteAllSpecialIOUTran AS esit
                    LEFT JOIN #sCurrRate cr ON esit.wCurrCode = cr.wCurrCode
                    WHERE
                    RIGHT(wTranType, 1) = 'R' AND
                    wAgentCodeIn = @pAgentCodeIn AND
                    ISNULL(wIsVoid, 'N') != 'Y' AND
                    wAmount > 0 AND
                    wReturnType = 'C'
                    )
    SELECT TOP 1
        @wLastReturnDate = wDate,
        @wLastReturnAmt = SUM(wAmount)
    FROM
        cteIOU
    GROUP BY
        cteIOU.wDate
    ORDER BY
        cteIOU.wDate DESC;




    ;WITH cteAllCreditControlNotice AS (
        SELECT RowID, wAgentCodeIn, wDate FROM dbo.eCreditControlNotice AS eccn WITH (nolock)
        UNION ALL
        SELECT RowID, wAgentCodeIn, wDate FROM arch.vwCreditControlNotice AS vccn WITH (nolock)
    )
    SELECT
        @wLastNoticeDate = MAX(wDate)
    FROM
        cteAllCreditControlNotice AS eccn
    WHERE
        eccn.wAgentCodeIn = @pAgentCodeIn;




    WITH cteAllIOUPenalty AS 
            (
            SELECT RowID, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn 
            FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
            -- UNION ALL
            -- SELECT RowID, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn  
            -- FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
            )
    SELECT
        @wPenalty = SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0))
    FROM
        cteAllIOUPenalty ip
    WHERE
        ip.wActionType = '' AND
        ip.wDisable_Current != 1 AND
        ip.wDisable_Permanent != 1 AND
        ip.wStatus = 'O' AND
        wAgentCodeIn = @pAgentCodeIn;
    



    ;WITH cteAllCreditTran AS (
        SELECT RowID, wCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt, wCreditAmt, wCreditAmtForeign, wCreditCapitalAmt,
        wUpdBy, wCurrCode, wStatus, wUpdDt, wAgentCodeIn
        FROM dbo.eCreditTran AS ect WITH (nolock)
        -- UNION ALL
        -- SELECT RowID, wCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt, wCreditAmt, wCreditAmtForeign, wCreditCapitalAmt,
        -- wUpdBy, wCurrCode, wStatus, wUpdDt, wAgentCodeIn 
        -- FROM arch.vwCreditTran AS vct WITH (nolock)
    )
    SELECT
        @wCapitalAmt = SUM(wCapitalAmt * cr.wFxRate),
        @wCreditAmt = SUM(( wCapitalAmt + wMthInterestAmt + wMasterCasinoCreditAmt + wCreditAmt + wCreditAmtForeign +
                            wCreditCapitalAmt ) * cr.wFxRate),
        @wCreditDate = MAX(ec.wUpdDt)
    FROM
        cteAllCreditTran ec
        LEFT JOIN #sCurrRate cr ON ec.wCurrCode = cr.wCurrCode
    WHERE
        wStatus = 'O' AND
        wAgentCodeIn = @pAgentCodeIn;




    SELECT
        m.wAgentCode,
    --(CASE WHEN m.wLineGrp = 'V' THEN m.wAgentCode_Old ELSE m.wAgentCode END) AS wAgentCode,
        m.wCName AS wAgentCName,
        @wTel AS wTel,
        mcd.wCName + mcd.wCSuffix AS wProvince,
        @wIOUOutStanding AS wIOUOutStanding,
        @wIOUOutStandingExpire AS wIOUOutStandingExpire,
        @wLastExpireDay AS wLastExpireDay,
        ISNULL(@wPenalty, 0) AS wPenalty,
        @wResponse AS wResponse,
        @wSolution AS wSolution,
        @wLastNoticeDate AS wLastNoticeDate,
        @wLastReturnDate AS wLastReturnDate,
        @wLastReturnAmt AS wLastReturnAmt,
        @wCreditAmt AS wCreditAmt,
        @wCreditDate AS wCreditDate,
        @wCapitalAmt AS wCapitalAmt
    FROM
        dbo.mAgent m
        INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = m.wAgentCodeIn
        LEFT JOIN dbo.mCountryDtl mcd ON mae.wProvinceCode = mcd.wCountryDtlCode
    WHERE
        m.wAgentCodeIn = @pAgentCodeIn;

    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;

END;
GO
