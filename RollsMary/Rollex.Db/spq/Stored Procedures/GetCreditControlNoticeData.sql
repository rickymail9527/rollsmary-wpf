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
    
	
        SELECT TOP 1
            @wResponse = wResponse,
            @wSolution = wSolution
        FROM
            dbo.eCreditControlContact
        WHERE
            wAgentCodeIn = @pAgentCodeIn
        ORDER BY
            wCurDateTime DESC;
            WITH    cteIOU
                      AS (
                           SELECT
                            wCurDateTime,
                            wDate,
                            wAmount * cr.wFxRate AS wAmount
                           FROM
                            dbo.eIOUTran miou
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
                            dbo.eSpecialIOUTran AS esit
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

        SELECT
            @wLastNoticeDate = MAX(wDate)
        FROM
            dbo.eCreditControlNotice AS eccn
        WHERE
            eccn.wAgentCodeIn = @pAgentCodeIn;

        SELECT
            @wPenalty = SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0))
        FROM
            eIOUPenalty (NOLOCK) ip
        WHERE
            ip.wActionType = '' AND
            ip.wDisable_Current != 1 AND
            ip.wDisable_Permanent != 1 AND
            ip.wStatus = 'O' AND
            wAgentCodeIn = @pAgentCodeIn;
		
        SELECT
		  @wCapitalAmt = SUM(wCapitalAmt * cr.wFxRate),
            @wCreditAmt = SUM(( wCapitalAmt + wMthInterestAmt + wMasterCasinoCreditAmt + wCreditAmt + wCreditAmtForeign +
                                wCreditCapitalAmt ) * cr.wFxRate),
		  @wCreditDate = MAX(ec.wUpdDt)
        FROM
            dbo.eCreditTran ec
            LEFT JOIN #sCurrRate cr ON ec.wCurrCode = cr.wCurrCode
        WHERE
            wStatus = 'O' AND
            wAgentCodeIn = @pAgentCodeIn;

        SELECT
            m.wAgentCode,
		--(CASE WHEN m.wLineGrp = 'V' THEN m.wAgentCode_Old ELSE m.wAgentCode END) AS wAgentCode,
            m.wCName AS wAgentCName,
            @wTel AS wTel,
            lu.wTitle AS wProvince,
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
            LEFT JOIN mLookUp lu ON m.wProvince = lu.wCode AND
                                    lu.wType = 'PROVI' AND
                                    lu.wActive = 'Y'
        WHERE
            m.wAgentCodeIn = @pAgentCodeIn;
	
        IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
            DROP TABLE #sCurrRate;

    END;