SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRollingWinLossForDeptRoom]
    @pAgentCodeIn       VARCHAR(14),
    @pDeptReqRoomRid    BIGINT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------------------------------
        --DECLARE @vResult TABLE (wResult XML, wLatestCheckInDT DATE, wLatestCheckinAmtHKD NUMERIC(18, 4));
        --SELECT * FROM @vResult
        -----------------------------------------------------------------------

        DECLARE @sNow                   DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
                @sCompNo                INT, -- 場館
                @sLatestCheckInDT       DATE, -- 最近入場日期
                @sLatestCheckinAmtHKD   NUMERIC(18, 4); -- 最後入場金額

        DECLARE @vXML XML,
                @vResultXML XML;

        SET @sCompNo = (
            SELECT TOP(1) sc.wRollexCompNo 
            FROM dbo.eDeptReqRoom req 
            INNER JOIN dbo.mHotel h ON h.RowID = req.wHotelRid 
            LEFT JOIN dbo.mServiceCounter sc ON sc.RowID = h.wDebitServiceCounter
            WHERE req.RowID = @pDeptReqRoomRid
        );

        --獲取最近3個月
        --DECLARE @sPastThreeYearMonth VARCHAR(6); --當前時間往前數第3個月
        --SET @sPastThreeYearMonth = CONCAT(LEFT(CAST(DATEADD(MONTH, -2,@sNow) AS VARCHAR(10)), 4), SUBSTRING(CAST(DATEADD(MONTH, -2,@sNow) AS VARCHAR(10)), 6, 2));
        --SET @vXML = (
        --    SELECT  wAgentCodeIn = @pAgentCodeIn,
        --            wCompNo      = @sCompNo,
        --            wYearMonth   = CONCAT(wYear, wMonth)
        --    FROM RollsMary.dbo.mSettlePeriod
        --    WHERE wCompNo = 95
        --        AND (wYear + wMonth) >= @sPastThreeYearMonth
        --        AND wStartDate <= @sNow
        --    FOR XML RAW('Record'), ROOT('DataSet')
        --);

        SET @vXML = (
            SELECT  wAgentCodeIn = @pAgentCodeIn,
                    wCompNo      = @sCompNo,
                    wYearMonth   = FORMAT(tmp.wYearMonth, 'yyyyMM')
            FROM (
                SELECT  wYearMonth   = @sNow
                UNION
                SELECT  wYearMonth   = DATEADD(MONTH, -1, @sNow)
                UNION
                SELECT  wYearMonth   = DATEADD(MONTH, -2, @sNow)
            ) tmp
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        -- SET @vXML = '<DataSet><Record wAgentCodeIn="1000010180" wYearMonth="201911"/></DataSet>'
        
        -- 集團、場館轉碼
        EXEC util.GetRollingAndWinLoss @pXML = @vXML, @pResultXML = @vResultXML OUTPUT;

        -- 消費積分

        -- 最近入場日期
        --SET @sLatestCheckIn = (
        --    SELECT MAX(pt.CheckInDT)
        --    FROM RollsMary.dbo.eRollTran rt WITH (NOLOCK)
        --    INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = rt.wTranNo AND pt.RecStatus <>'D'
        --    LEFT JOIN RollsMary.dbo.eTelebetTran ett WITH(NOLOCK) ON ett.wSessionID = rt.wTelbSessionID
        --    WHERE rt.wAgentCodeIn = @pAgentCodeIn
        --        AND ett.wSessionID IS NULL
        --);

        DECLARE @tmpResult TABLE (
            wAgentCodeIn                VARCHAR(14),
            wLastTranDt                 DATETIME2(7),
            wLastTranAction_Title       NVARCHAR(10),
            wLastTranAction_TextColor   VARCHAR(20),
            wLastTranAction_BGColor     VARCHAR(20),
            wLastCheckinDt              DATETIME2(7),
            wLastCheckinDays            INT,
            wLastCheckinAmtHKD          NUMERIC(18, 4),
            wLastCheckinWinLossHKD      NUMERIC(18, 4),
            wLastCheckinRollingHKD      NUMERIC(18, 4),
            wCRMCompTimes               INT,
            wCRMCompAmtHKD              NUMERIC(18, 4),
            wDWTimesLastYear            INT,
            wCheckinTimesLastYear       INT,
            wCheckinTimesAll            INT,
            wRollingHKDLastYear         NUMERIC(22, 4),
            wRollingHKDAll              NUMERIC(22, 4),
            wWinLossHKDLastYear         NUMERIC(22, 4),
            wWinLossHKDAll              NUMERIC(22, 4)
        );

        INSERT INTO @tmpResult
        EXEC SUNERP.apiGet.SUNCRM_GetAgentLastActivity @pAgentCodeIn;
        
        SELECT  @sLatestCheckInDT       = CONVERT(DATE, wLastCheckinDt),
                @sLatestCheckinAmtHKD   = wLastCheckinAmtHKD
        FROM @tmpResult;

        SELECT wResult = @vResultXML, wLatestCheckInDT = @sLatestCheckInDT, wLatestCheckinAmtHKD = @sLatestCheckinAmtHKD;
    END
GO
