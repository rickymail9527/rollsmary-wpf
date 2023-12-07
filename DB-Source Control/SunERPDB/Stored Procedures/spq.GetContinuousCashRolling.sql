SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetContinuousCashRolling]
(
    -- OP#44245, 加入連續3場現金下水Marker
    @pAgentCodeIn AS   VARCHAR(14),
    @pRollTranNo       VARCHAR(14) = '',
    @pNumOfCashDate AS INT         = 3,
    @pIsReturnResult   CHAR(1)     = 'Y',
    @pIsValid          BIT OUTPUT
)
AS
--DECLARE @pAgentCodeIn    AS VARCHAR(14) = '2800024973',
--        @pRollTranNo     VARCHAR(14)    = '70000000115010',
--        @pNumOfCashDate  AS INT         = 3,
--        @pIsReturnResult CHAR(1)        = 'Y',
--        @pIsValid        BIT;
BEGIN
    /*
		Trigger 當日Rolling會計算在內, 但不會 Select 出黎
	*/
    SET NOCOUNT ON;

    DECLARE @sStartDate    DATETIME2(7) = '2019-01-01', -- 在2019年1月1日 00:00開始
			@sRollTranStatus CHAR(1),
            @sCurrRollDate DATE,
            @sMinRollDate  DATE;

    SET @pIsValid = 0;

    DECLARE @Result TABLE
    (
        RollDate      DATE,
        RollingHKD    DECIMAL(18, 4),
        RollingKeyHKD DECIMAL(18, 4),
        WinLossHKD    DECIMAL(18, 4)
    );
    --SELECT * FROM @Result AS r;
    --RETURN;

    CREATE TABLE #sTmpLatestRollDate
    (
        RollDate DATE,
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

    -- Trigger Rolling 既 Checkin DT
    SELECT @sCurrRollDate = CAST(ert.wInDateTime AS DATE)
	, @sRollTranStatus = ert.wStatus
    FROM Rollsmary.dbo.eRollTran AS ert
    WHERE ert.wTranNo = @pRollTranNo;

    -- Get Latest N 個入場日
    WITH cteData AS
    (
        SELECT DISTINCT
               CAST(ert.wOutDateTime AS DATE) AS RollDate,
               ISNULL(ertdi.wIOURefNo, '')    AS IOURefNo
        FROM Rollsmary.dbo.eRollTran            AS ert
        LEFT JOIN Rollsmary.dbo.eRollTranDtlIOU AS ertdi
            ON ertdi.wTranNo = ert.wTranNo
        WHERE ert.wStatus = 'C'
              AND ISNULL(ert.wSettleInstantTranNo, '') = ''
              AND ert.wOutDateTime >= @sStartDate
              AND ert.wAgentCodeIn = @pAgentCodeIn
    ),
         cteLatestRollDate AS
    (
        SELECT TOP (@pNumOfCashDate)
               d.RollDate,
               STRING_AGG(CAST(d.IOURefNo AS VARCHAR(1000)), '|') AS IOURefNo
        FROM cteData AS d
        WHERE d.RollDate < @sCurrRollDate -- 不包括 Trigger 當日
        GROUP BY d.RollDate
        ORDER BY d.RollDate DESC
    )
    INSERT INTO #sTmpLatestRollDate
    SELECT d.RollDate,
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
    IF (@pIsValid = 1 AND @sRollTranStatus = 'O')
    BEGIN
        SELECT @pIsValid = 0
        FROM Rollsmary.dbo.eRollTran            AS ert
        LEFT JOIN Rollsmary.dbo.eRollTranDtlIOU AS ertdi
            ON ertdi.wTranNo = ert.wTranNo
        WHERE ISNULL(ertdi.wIOURefNo, '') <> ''
              AND ISNULL(ert.wSettleInstantTranNo, '') = ''
              AND ert.wAgentCodeIn = @pAgentCodeIn
              AND ert.wInDateTime >= @sMinRollDate;
    END;

    -- Debug
    --SELECT @pIsValid;

    IF (@pIsValid = 1)
    BEGIN;
        -- Get related Rolling

        WITH cteRelatedRolling AS
        (
            SELECT ert.RowID,
                   ert.wTranNo,
                   ert.wRolling,
                   ert.wRollingKey,
                   ert.wCurrCode,
                   stlrd.RollDate
            FROM Rollsmary.dbo.eRollTran   AS ert
            INNER JOIN #sTmpLatestRollDate AS stlrd
                ON CAST(ert.wOutDateTime AS DATE) = stlrd.RollDate
            WHERE ert.wAgentCodeIn = @pAgentCodeIn
                  AND ISNULL(ert.wSettleInstantTranNo, '') = ''
        )
        SELECT ert.RowID,
               ert.wTranNo,
               ert.wRolling,
               ert.wRollingKey,
               ert.wCurrCode,
               ert.RollDate
        INTO #sTmpLastestRollTran
        FROM cteRelatedRolling AS ert;

        -- Debug
        --SELECT *
        --FROM #sTmpLastestRollTran AS stlrt;

        -- 本金, 轉碼, 上下數
        WITH cteRolling AS
        (
            SELECT SUM(stlrt.wRolling * stcl.wFxRate)    AS RollingHKD,
                   SUM(stlrt.wRollingKey * stcl.wFxRate) AS RollingKeyHKD,
                   stlrt.RollDate
            FROM #sTmpLastestRollTran AS stlrt
            INNER JOIN #sTmpCurrList  AS stcl
                ON stcl.wCurrCode = stlrt.wCurrCode
            GROUP BY stlrt.RollDate
        ),
             cteWinLoss AS
        (
            SELECT stlrt.RollDate,
                   SUM(IIF(ptc.RecType = 'LEAVE', 1, -1) * ptc.Amt * stcl.wFxRate) AS WinLossHKD
            FROM #sTmpLastestRollTran            AS stlrt
            INNER JOIN SUNERP.dbo.PitTran        AS pt
                ON pt.RollTranNo = stlrt.wTranNo
            INNER JOIN SUNERP.dbo.PitTranCapital AS ptc
                ON ptc.PitTranRID = pt.RowID
            INNER JOIN #sTmpCurrList             AS stcl
                ON stcl.wCurrCode = stlrt.wCurrCode
            WHERE pt.RecStatus = 'T'
                  AND ptc.RecStatus = 'A'
            GROUP BY stlrt.RollDate
        )
        INSERT INTO @Result
        SELECT stlrd.RollDate,
               ISNULL(cr.RollingHKD, 0),
               ISNULL(cr.RollingKeyHKD, 0),
               ISNULL(cwl.WinLossHKD, 0)
        FROM #sTmpLatestRollDate AS stlrd
        LEFT JOIN cteRolling     AS cr
            ON cr.RollDate = stlrd.RollDate
        LEFT JOIN cteWinLoss     AS cwl
            ON cwl.RollDate = stlrd.RollDate
        ORDER BY stlrd.RollDate;

        IF @pIsReturnResult = 'Y'
        BEGIN
            SELECT r.RollDate,
                   r.RollingHKD,
                   r.RollingKeyHKD,
                   r.WinLossHKD
            FROM @Result AS r
            ORDER BY r.RollDate;
        END;

    --FOR JSON PATH;
    END;


    DROP TABLE IF EXISTS #sTmpLatestRollDate;
    DROP TABLE IF EXISTS #sTmpLastestRollTran;
    DROP TABLE IF EXISTS #sTmpCurrList;
END;

GO
