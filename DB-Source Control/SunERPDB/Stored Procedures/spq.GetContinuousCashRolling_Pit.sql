SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetContinuousCashRolling_Pit]
(
    -- OP#44245, 加入連續3場現金下水Marker
	-- OP#44688, 改為場面離場日
    @pAgentCodeIn AS   VARCHAR(14),
    @pPitTranRID	   BIGINT,
	@pCheckOut		   CHAR(1) = 'N',
    @pNumOfCashDate AS INT         = 3,
    @pIsReturnResult   CHAR(1)     = 'Y',
    @pIsValid          BIT OUTPUT
)
AS
--DECLARE @pAgentCodeIn    AS VARCHAR(14) = '8000019368',
--        @pPitTranRID	   BIGINT	      = 16000000223312,
--		@pCheckOut		   CHAR(1) = 'N',
--        @pNumOfCashDate  AS INT         = 3,
--        @pIsReturnResult CHAR(1)        = 'Y',
--        @pIsValid        BIT;
BEGIN
    /*
		Trigger 當日Rolling會計算在內, 但不會 Select 出黎
	*/
    SET NOCOUNT ON;

    DECLARE @sStartDate    DATETIME2(7) = '2019-01-01', -- 在2019年1月1日 00:00開始
            @sCurrRollDate DATE,
            @sMinRollDate  DATE;

    SET @pIsValid = 0;

    DECLARE @Result TABLE
    (
        RollDate		DATE,
		CurrCode		VARCHAR(3),
        Rolling			DECIMAL(18, 4),
        RollingKey		DECIMAL(18, 4),
        WinLoss			DECIMAL(18, 4)
    );
    --SELECT * FROM @Result AS r;
    --RETURN;

    CREATE TABLE #sTmpLatestRollDate
    (
		RunID INT IDENTITY(0,1),
        RollDate DATE,
		AgentCodeIn VARCHAR(14),
        IOURefNo VARCHAR(1000)
    );


    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    INTO #sTmpCurrList
    FROM Rollsmary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    -- Trigger 場面入場 既 Checkin DT
    SELECT @sCurrRollDate = CAST(pt.CheckInDT AS DATE)
    FROM dbo.PitTran pt 
    WHERE pt.RowID = @pPitTranRID;


    -- Get Latest N 個入場日
    ;WITH cteData AS
    (
        SELECT DISTINCT
               CAST(pt.CheckOutDT AS DATE) AS RollDate,
               ISNULL(ertdi.wIOURefNo, '') AS IOURefNo
        FROM SUNERP.dbo.PitTran pt
		INNER JOIN Rollsmary.dbo.eRollTran AS ert
			ON pt.RollTranNo = ert.wTranNo
        LEFT JOIN Rollsmary.dbo.eRollTranDtlIOU AS ertdi
            ON ertdi.wTranNo = ert.wTranNo
        WHERE pt.RecStatus = 'T'
              AND pt.CheckOutDT >= @sStartDate
			  AND pt.AgentCodeIn = @pAgentCodeIn
			  AND ISNULL(ert.wSettleInstantTranNo, '') = ''
			  AND pt.PlayType IN ('','LIVE')
    ), cteLatestRollDate AS
    (
        SELECT TOP (@pNumOfCashDate)
               d.RollDate,
			   @pAgentCodeIn AS AgentCodeIn,
               STRING_AGG(CAST(d.IOURefNo AS VARCHAR(1000)), '|') AS IOURefNo
        FROM cteData AS d
        WHERE d.RollDate < @sCurrRollDate -- 不包括 Trigger 當日
        GROUP BY d.RollDate
        ORDER BY d.RollDate DESC
    )
    INSERT INTO #sTmpLatestRollDate
    SELECT d.RollDate,
		   d.AgentCodeIn,
           d.IOURefNo
    FROM cteLatestRollDate AS d;

    -- Debug
    --SELECT *
    --FROM #sTmpLatestRollDate AS stlrd
    --ORDER BY stlrd.RollDate;

    -- Check 所有離場既 Rolling 係咪 Cash only
    SELECT @pIsValid     = 1,
           @sMinRollDate = MIN(cld.RollDate)
    FROM #sTmpLatestRollDate AS cld
    WHERE cld.IOURefNo = ''
    HAVING COUNT(1) = @pNumOfCashDate;

    -- Debug
    --SELECT @sMinRollDate AS MinRollDate;

    -- Check 最細 valid RollDate 後既入場(包括在場/離場) 有冇非Cash Rolling
    IF (@pIsValid = 1 AND @pCheckOut = 'N')
    BEGIN
        SELECT @pIsValid = 0
        FROM SUNERP.dbo.PitTran pt
		LEFT JOIN Rollsmary.dbo.eRollTran AS ert
			ON pt.RollTranNo = ert.wTranNo
        LEFT JOIN Rollsmary.dbo.eRollTranDtlIOU AS ertdi
            ON ertdi.wTranNo = ert.wTranNo
        WHERE pt.RecStatus IN ('A','T')
			  AND pt.AgentCodeIn = @pAgentCodeIn
			  AND pt.CheckInDT >= @sMinRollDate
			  AND ISNULL(ertdi.wIOURefNo, '') <> ''
              AND ISNULL(ert.wSettleInstantTranNo, '') = ''
			  AND pt.PlayType IN ('','LIVE')
              
    END;

    -- Debug
 --   SELECT @pIsValid;
	--SELECT * FROM #sTmpLatestRollDate

    IF (@pIsValid = 1)
    BEGIN;

		--日期以場面離場計算
		--轉碼JOIN埋GROUP 入離場日

		--winloss
		;WITH cteWinLoss AS (		    
			SELECT rd.RollDate,
				   pt.CurrCode,
				   SUM(ptc.Amt) AS Capital,
				   SUM(ptc.Amt * stcl.wFxRate) AS CapitalHKD,
				   SUM(IIF(ptc.RecType = 'LEAVE', 1, -1) * ptc.Amt) AS WinLoss,
				   SUM(IIF(ptc.RecType = 'LEAVE', 1, -1) * ptc.Amt * stcl.wFxRate) AS WinLossHKD,
				   COUNT(DISTINCT pt.RowID) AS PitCnt
			FROM #sTmpLatestRollDate rd
			INNER JOIN dbo.PitTran pt
				ON rd.RollDate = CAST(pt.CheckOutDT AS DATE)
				AND pt.AgentCodeIn = rd.AgentCodeIn
				AND pt.PlayType IN ('','LIVE')
			INNER JOIN SUNERP.dbo.PitTranCapital ptc
                ON ptc.PitTranRID = pt.RowID
            INNER JOIN #sTmpCurrList stcl
                ON stcl.wCurrCode = pt.CurrCode
			GROUP BY rd.RollDate,
				   pt.CurrCode
		), cteRollingDate AS (
			SELECT DISTINCT
				   ISNULL(rds.RollDate,@sStartDate) AS RollStartDate,
				   rd.RollDate,
				   pt.CurrCode,
				   pt.RollTranNo
			FROM #sTmpLatestRollDate rd
			LEFT JOIN #sTmpLatestRollDate rds
				ON rd.RollDate > rds.RollDate
			INNER JOIN dbo.PitTran pt
				ON rd.RollDate = CAST(pt.CheckOutDT AS DATE)
				AND pt.AgentCodeIn = rd.AgentCodeIn
				AND pt.PlayType IN ('','LIVE')
		), cteRolling AS (
			SELECT rd.RollDate,
                   rd.CurrCode,
				   SUM(ertd.wRolling) AS Rolling,
				   SUM(ertd.wRolling * stcl.wFxRate) AS RollingHKD
			FROM cteRollingDate rd
			INNER JOIN RollsMary.dbo.eRollTranDtl ertd
				ON rd.RollTranNo = ertd.wTranNo
				AND CAST(ertd.wRollDateTime AS DATE)  > rd.RollStartDate 
				AND CAST(ertd.wRollDateTime AS DATE)  <= rd.RollDate
			INNER JOIN #sTmpCurrList stcl
                ON stcl.wCurrCode = rd.CurrCode
			GROUP BY rd.RollDate,
                   rd.CurrCode
		)

		SELECT wl.RollDate,
               wl.CurrCode,
               isnull(wl.Capital,0) / wl.PitCnt AS Capital,
               isnull(wl.CapitalHKD,0) / wl.PitCnt AS CapitalHKD,
               isnull(wl.WinLoss,0) AS WinLoss,
               isnull(wl.WinLossHKD,0) AS WinLossHKD,
			   isnull(cr.Rolling,0) AS Rolling,
			   isnull(cr.RollingHKD,0) AS RollingHKD
		INTO #sTmpResult
		FROM cteWinLoss wl
		LEFT JOIN cteRolling cr
		ON wl.RollDate = cr.RollDate
		AND cr.CurrCode = wl.CurrCode
		ORDER BY wl.RollDate desc

		--SELECT * FROM #sTmpResult

		DECLARE @sIdx INT = 0, @sIdxDate DATE

		WHILE (@sIdx < @pNumOfCashDate)
		BEGIN
			
			SELECT @sIdxDate = RollDate FROM #sTmpLatestRollDate stlrd WHERE stlrd.RunID = @sIdx

			--如果多於一種貨幣..就出HKD
			IF (SELECT COUNT(1) FROM #sTmpResult tr WHERE tr.RollDate = @sIdxDate) > 1
			BEGIN
				INSERT INTO @Result
				(
				    RollDate,
				    CurrCode,
				    Rolling,
				    RollingKey,
				    WinLoss
				)
				SELECT tr.RollDate,
                       'HKD' AS CurrCode,
                       SUM(tr.RollingHKD) AS RollingHKD,
					   SUM(tr.CapitalHKD) AS CapitalHKD,
					   SUM(tr.WinLossHKD) AS WinLossHKD
				FROM #sTmpResult tr
				WHERE tr.RollDate = @sIdxDate
				GROUP BY tr.RollDate
			END
			ELSE
			BEGIN
				INSERT INTO @Result
				(
				    RollDate,
				    CurrCode,
				    Rolling,
				    RollingKey,
				    WinLoss
				)
				SELECT tr.RollDate,
                       tr.CurrCode,
                       tr.Rolling,
					   tr.Capital,
					   tr.WinLoss
				FROM #sTmpResult tr
				WHERE tr.RollDate = @sIdxDate
			END

			SET @sIdx = @sIdx + 1
		END
		

        IF @pIsReturnResult = 'Y'
        BEGIN
            SELECT r.RollDate,
				   r.CurrCode,
                   r.Rolling,
                   r.RollingKey,
                   r.WinLoss
            FROM @Result AS r
            ORDER BY r.RollDate desc;
        END;

    END;


    DROP TABLE IF EXISTS #sTmpLatestRollDate;
    DROP TABLE IF EXISTS #sTmpResult;
    DROP TABLE IF EXISTS #sTmpCurrList;
END;

GO
