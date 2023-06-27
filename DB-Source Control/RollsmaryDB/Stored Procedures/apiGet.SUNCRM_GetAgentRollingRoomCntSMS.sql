SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetAgentRollingRoomCntSMS]
    @pXMLFilter XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

--DECLARE
--    @pXMLFilter XML =  N'<Filter pLunarCalendar="Y" pFirstStartDate="2017-09-20T00:00:00Z" pFirstEndDate="2017-09-30T00:00:00Z" pSecondStartDate="2017-10-01T00:00:00Z" pSecondEndDate="2017-10-11T00:00:00Z"></Filter>',
--    @pErrCode   INT ,
--    @pErrMsg    NVARCHAR(200) 
    
	 
        -- dbml
        -----------------------------------------------------------
        --DECLARE @vResult TABLE (wValue NVARCHAR(MAX));

        --SELECT * FROM @vResult;
        -----------------------------------------------------------
        SET @pErrCode = 0;
        SET @pErrMsg = '';
        
        DECLARE @sResult NVARCHAR(MAX),
                @sToday  DATE = CONVERT(DATE, dbo.fnUTC8Now());

        DECLARE @pLunarCalendar     CHAR(1),
                @pFirstStartDate    DATE,
                @pFirstEndDate      DATE,
                @pSecondStartDate   DATE,
                @pSecondEndDate     DATE,
                @pRegion            VARCHAR(32),
                @pLocation          VARCHAR(32),
                @pLangCd            VARCHAR(10);

        SELECT  @pLunarCalendar     = IIF(T.tmp.value('@pLunarCalendar',        'CHAR(1)') = 'Y', 'Y', 'N'),
                @pFirstStartDate    = NULLIF(T.tmp.value('@pFirstStartDate',    'VARCHAR(10)'), ''),
                @pFirstEndDate      = NULLIF(T.tmp.value('@pFirstEndDate',      'VARCHAR(10)'), ''),
                @pSecondStartDate   = NULLIF(T.tmp.value('@pSecondStartDate',   'VARCHAR(10)'), ''),
                @pSecondEndDate     = NULLIF(T.tmp.value('@pSecondEndDate',     'VARCHAR(10)'), ''),
                @pRegion            = ISNULL(NULLIF(T.tmp.value('@pLocation',   'VARCHAR(32)'), ''), 'MFM'),
                @pLocation          = ISNULL(NULLIF(T.tmp.value('@pLocation',   'VARCHAR(32)'), ''), 'macau'),
                @pLangCd            = ISNULL(NULLIF(T.tmp.value('@pLangCd',     'VARCHAR(10)'), ''), 'zh-TW')
        FROM @pXMLFilter.nodes('Filter') T(tmp);

        IF @pErrMsg = '' AND @pFirstStartDate IS NULL
            SET @pErrMsg = N'FirstStartDate is invalid';

        IF @pErrMsg = '' AND @pFirstEndDate IS NULL
            SET @pErrMsg = N'FirstEndDate is invalid';

        IF @pErrMsg = '' AND @pSecondStartDate IS NULL
            SET @pErrMsg = N'SecondStartDate is invalid';

        IF @pErrMsg = '' AND @pSecondEndDate IS NULL
            SET @pErrMsg = N'SecondEndDate is invalid';

        IF @pErrMsg = '' AND @pFirstStartDate > @pFirstEndDate
            SET @pErrMsg = N'FirstStartDate should be less than or equal FirstEndDate';

        IF @pErrMsg = '' AND @pSecondStartDate > @pSecondEndDate
            SET @pErrMsg = N'SecondStartDate should be less than or equals SecondEndDate';

        IF @pErrMsg = '' AND DATEDIFF(DAY, @pFirstStartDate, @pFirstEndDate) <> DATEDIFF(DAY, @pSecondStartDate, @pSecondEndDate)
            SET @pErrMsg = N'FirstDate interval should be equal EndDate interval';

        IF @pErrMsg <> ''
        BEGIN
            SET @pErrCode = 50001;
            RETURN;
        END
		
        CREATE TABLE #vDateRange(wDate DATE PRIMARY KEY);
        CREATE TABLE #vFirstDateRange(wDate DATE, RowNum INT, wAgentCnt INT, wRoomCnt INT, wRollingHKD NUMERIC(18, 4), wBkRoomAgentCnt INT);
        CREATE TABLE #vSecondDateRange(wDate DATE, RowNum INT, wAgentCnt INT, wRoomCnt INT, wRollingHKD NUMERIC(18, 4), wBkRoomAgentCnt INT);
        CREATE TABLE #vCompany(wCompNo INT PRIMARY KEY);
        CREATE TABLE #vRollingResult(wAgentCodeIn VARCHAR(14), wDate DATE, wRollingHKD NUMERIC(18, 4), PRIMARY KEY(wAgentCodeIn, wDate));
        CREATE TABLE #vRollingCntResult(wDate DATE, wRollingHKD NUMERIC(18, 4), PRIMARY KEY (wDate));
        CREATE TABLE #vRollingAgentCntResult(wDate DATE, wAgentCnt INT, PRIMARY KEY(wDate));
        CREATE TABLE #vDeptReqRoomByDate(wDate DATE, wBookedQty INT, PRIMARY KEY (wDate));
		CREATE TABLE #vDeptReqRoomByAgentCodeIn(wDate DATE, wBookedAgentQty INT, PRIMARY KEY (wDate));
		CREATE TABLE #vDeptReqRoom(wDate DATE, wReqAgentCodeIn VARCHAR(14));

        -- 把時間段轉成每一日（計算每一日轉碼數）
        -----------------------------------------------------------
        INSERT INTO #vFirstDateRange ( wDate, RowNum )
        SELECT  wDate = DATEADD(DAY, number, @pFirstStartDate),
                RowNum = ROW_NUMBER() OVER (ORDER BY number)
        FROM master.dbo.spt_values
        WHERE [type] = 'P' 
            AND DATEADD(DAY, number, @pFirstStartDate) <= @pFirstEndDate ;

        INSERT INTO #vSecondDateRange ( wDate, RowNum )
        SELECT  wDate = DATEADD(DAY, number, @pSecondStartDate),
                RowNum = ROW_NUMBER() OVER (ORDER BY number)
        FROM master.dbo.spt_values
        WHERE [type] = 'P'
            AND DATEADD(DAY, number, @pSecondStartDate) <= @pSecondEndDate;

        INSERT INTO #vDateRange(wDate)
        SELECT wDate FROM #vFirstDateRange
        UNION
        SELECT wDate FROM #vSecondDateRange;
        -----------------------------------------------------------
        
        -- 轉碼場館
        -----------------------------------------------------------
        INSERT INTO #vCompany(wCompNo)
        SELECT wCompNo FROM dbo.mCompany
        WHERE wLocation = @pLocation
        GROUP BY wCompNo;
        -----------------------------------------------------------

        -- 戶口每日澳門區轉碼數
        -----------------------------------------------------------
        ;WITH cteRollingResult AS (
            Select rtd.wAgentCodeIn, dr.wDate, wRollingHKD = wRolling * wFxRate * wFxRateChip
            FROM arch.vwRollTranDtl rtd WITH(NOLOCK) 
            INNER JOIN #vCompany c ON c.wCompNo = rtd.wCompNo
            INNER JOIN #vDateRange dr ON dr.wDate = rtd.wDate
            UNION ALL
            Select rtd.wAgentCodeIn, dr.wDate, wRollingHKD = wRolling * wFxRate * wFxRateChip
            from dbo.eRollTranDtl rtd WITH (NOLOCK)
            INNER JOIN #vCompany c ON c.wCompNo = rtd.wCompNo
            INNER JOIN #vDateRange dr ON dr.wDate = rtd.wDate
        )
        
        INSERT INTO #vRollingResult (
            wAgentCodeIn,
            wDate,
            wRollingHKD
        )
        SELECT  wAgentCodeIn, 
                wDate,
                wRollingHKD = SUM(wRollingHKD)
        FROM cteRollingResult
        GROUP BY wAgentCodeIn, wDate;
        -----------------------------------------------------------

        -- 每日轉碼總數
        -----------------------------------------------------------
        INSERT INTO #vRollingCntResult (
            wDate,
            wRollingHKD
        )
        SELECT  wDate,
                wRollingHKD = SUM(wRollingHKD)
        FROM #vRollingResult
        GROUP BY wDate;
        -----------------------------------------------------------

        -- 每日有轉過碼戶口數量
        -----------------------------------------------------------
        INSERT INTO #vRollingAgentCntResult (
            wDate,
            wAgentCnt
        )
        SELECT  wDate,
                wAgentCnt = COUNT(1)    
        FROM #vRollingResult
        -- WHERE wRollingHKD <> 0 -- 唔理會呢個Value，全部Summary埋一齊
        GROUP BY wDate;
        -----------------------------------------------------------

        -- 每日訂房數量, 訂房戶口
        -----------------------------------------------------------
        INSERT INTO #vDeptReqRoom
        (
            wDate,
            wReqAgentCodeIn
        )
        SELECT  dr.wDate,
                eb.wReqAgentCodeIn
        FROM #vDateRange dr
        INNER JOIN CRM.dbo.eHotelCheckIn ci WITH (NOLOCK) ON ci.wBookingDate = dr.wDate AND ci.wStatus = 'A'
        INNER JOIN CRM.dbo.eBookingRoom br WITH (NOLOCK) ON br.RowID = ci.wRoomBookingRid AND br.wStatus = 'A'
        INNER JOIN CRM.dbo.eBooking eb WITH (NOLOCK) ON eb.RowID = br.wBookingRid
        INNER JOIN CRM.dbo.mHotel h WITH (NOLOCK) ON h.RowID = br.wHotelRid AND h.wRegion = @pRegion
        WHERE br.wPaymentMethod <> 'OS' -- 唔包海外點
            AND br.wBookingStatus IN ( 'C', 'CI', 'CO' ) /*C = Completed, CI = Check In, CO = Check Out*/
            AND eb.wDebitAgentCodeIn <> '9500026289' -- 唔包 “公司房”
    
		INSERT INTO #vDeptReqRoomByDate
		(
		    wDate,
		    wBookedQty
		)
		SELECT  vdrr.wDate,
        wBookedQty = COUNT(1)
        FROM #vDeptReqRoom vdrr
        GROUP BY vdrr.wDate;
		
		--訂房戶口
		;WITH cteDistinctDeptReqRoom AS (
		SELECT DISTINCT vdrr.wDate, vdrr.wReqAgentCodeIn
		FROM #vDeptReqRoom AS vdrr
		)
		INSERT INTO #vDeptReqRoomByAgentCodeIn
		(
		    wDate,
		    wBookedAgentQty
		)
		SELECT DISTINCT cddrr.wDate,
        wBookedAgentQty = COUNT(1)
        FROM cteDistinctDeptReqRoom cddrr
        GROUP BY cddrr.wDate
		
        -----------------------------------------------------------
        
        -- First: 當日轉碼戶口、轉碼數、房數
        -----------------------------------------------------------
        UPDATE fdr
        SET wAgentCnt   = ISNULL(racr.wAgentCnt, 0),
            wRollingHKD = ISNULL(rcr.wRollingHKD, 0),
            wRoomCnt    = ISNULL(drr.wBookedQty, 0),
			wBkRoomAgentCnt = ISNULL(vdrrbaci.wBookedAgentQty, 0)
        FROM #vFirstDateRange fdr
        LEFT JOIN #vRollingAgentCntResult racr ON racr.wDate = fdr.wDate
        LEFT JOIN #vRollingCntResult rcr ON rcr.wDate = fdr.wDate
        LEFT JOIN #vDeptReqRoomByDate drr ON drr.wDate = fdr.wDate
		LEFT JOIN #vDeptReqRoomByAgentCodeIn AS vdrrbaci ON vdrrbaci.wDate = fdr.wDate;
        -----------------------------------------------------------

        -- First: 當日轉碼戶口、轉碼數、房數
        -----------------------------------------------------------
        UPDATE sdr
        SET wAgentCnt   = ISNULL(racr.wAgentCnt, 0),
            wRollingHKD = ISNULL(rcr.wRollingHKD, 0),
            wRoomCnt    = ISNULL(drr.wBookedQty, 0),
			wBkRoomAgentCnt = ISNULL(vdrrbaci.wBookedAgentQty, 0)
        FROM #vSecondDateRange sdr
        LEFT JOIN #vRollingAgentCntResult racr ON racr.wDate = sdr.wDate
        LEFT JOIN #vRollingCntResult rcr ON rcr.wDate = sdr.wDate
        LEFT JOIN #vDeptReqRoomByDate drr ON drr.wDate = sdr.wDate
		LEFT JOIN #vDeptReqRoomByAgentCodeIn AS vdrrbaci ON vdrrbaci.wDate = sdr.wDate;
        -----------------------------------------------------------

        SELECT  wFirstDate			 = fdr.wDate,
                wFirstAgentCnt		 = fdr.wAgentCnt,
                wFirstRollingHKD	 = fdr.wRollingHKD / 100000000,
                wFirstRoomCnt		 = fdr.wRoomCnt,
				wFirstBkRoomAgentCnt = fdr.wBkRoomAgentCnt,
                wSecondDate			 = sdr.wDate,
                wSecondAgentCnt		 = sdr.wAgentCnt,
                wSecondRollingHKD	 = sdr.wRollingHKD / 100000000,
                wSecondRoomCnt		 = sdr.wRoomCnt,
				wSecondBkRoomAgentCnt    = sdr.wBkRoomAgentCnt
        INTO #vResult
        FROM #vFirstDateRange fdr
        INNER JOIN #vSecondDateRange sdr ON sdr.RowNum = fdr.RowNum;

        IF @pLangCd = 'zh-TW'
        BEGIN
            SET @sResult = STUFF((
                SELECT CONCAT(
                            CHAR(10), 
                            CHAR(10),
                           --FORMAT(wFirstDate, 'yyyy/M/d'), IIF(@pLunarCalendar = 'Y', FORMAT(wFirstDate, ' yyyy-MM-dd'), ''),
							FORMAT(wFirstDate, 'yyyy/M/d'),
                            ' vs ',
                            --FORMAT(wSecondDate, 'yyyy/M/d'), IIF(@pLunarCalendar = 'Y', FORMAT(wSecondDate, ' yyyy-MM-dd'), ''),
							FORMAT(wSecondDate, 'yyyy/M/d'), IIF(@pLunarCalendar = 'Y', ' ' + right(dbo.fn_GetLunar(wFirstDate), charindex(N'月', reverse(dbo.fn_GetLunar(wFirstDate))) - 1), ''), --OP 42827  xxxx/xx/xx vs yyyy/yy/yy 的後面加上 firstDate 的初幾
                            CHAR(10),
                            N'戶口：', IIF(wFirstDate > @sToday, N'未定', CONCAT('[', FORMAT(wFirstAgentCnt, '#,##0'), ']', '(css://text?sp_text_color=', IIF(wFirstAgentCnt >= wSecondAgentCnt, '#89BF76', '#E59393'), ')')), ' ', '(', FORMAT(wSecondAgentCnt, '#,##0'), ')',
                            CHAR(10),
                            N'轉碼：', IIF(wFirstDate > @sToday, N'未定', CONCAT('[', FORMAT(wFirstRollingHKD, N'#,##0.##億'), ']', '(css://text?sp_text_color=', IIF(wFirstRollingHKD >= wSecondRollingHKD, '#89BF76', '#E59393'), ')')), ' ', '(', FORMAT(wSecondRollingHKD, N'#,##0.##億'), ')',
							 CHAR(10),
                            N'訂房戶口：', '[', FORMAT(wFirstBkRoomAgentCnt, '#,##0'), ']', '(css://text?sp_text_color=', IIF(wFirstBkRoomAgentCnt >= wSecondBkRoomAgentCnt, '#89BF76', '#E59393'), ')', ' ',  '(', FORMAT(wSecondBkRoomAgentCnt, '#,##0'), ')',
                            CHAR(10),
                            N'房數：', '[', FORMAT(wFirstRoomCnt, '#,##0'), ']', '(css://text?sp_text_color=', IIF(wFirstRoomCnt >= wSecondRoomCnt, '#89BF76', '#E59393'), ')', ' ',  '(', FORMAT(wSecondRoomCnt, '#,##0'), ')'
                        ) 
                FROM #vResult 
                ORDER BY wFirstDate 
                FOR XML PATH('')
            ), 1, 2, N'')

            SELECT wValue = CONCAT(N'澳門區同期數據比對：', CHAR(10), CHAR(10), @sResult);
        END
        
	
        IF OBJECT_ID('tempdb..#vDateRange') IS NOT NULL
            DROP TABLE #vDateRange;

        IF OBJECT_ID('tempdb..#vFirstDateRange') IS NOT NULL
            DROP TABLE #vFirstDateRange;

        IF OBJECT_ID('tempdb..#vSecondDateRange') IS NOT NULL
            DROP TABLE #vSecondDateRange;

        IF OBJECT_ID('tempdb..#vCompany') IS NOT NULL
            DROP TABLE #vCompany;

        IF OBJECT_ID('tempdb..#vRollingResult') IS NOT NULL
            DROP TABLE #vRollingResult;

        IF OBJECT_ID('tempdb..#vRollingCntResult') IS NOT NULL
            DROP TABLE #vRollingCntResult;

        IF OBJECT_ID('tempdb..#vRollingAgentCntResult') IS NOT NULL
            DROP TABLE #vRollingAgentCntResult;

        IF OBJECT_ID('tempdb..#vDeptReqRoom') IS NOT NULL
            DROP TABLE #vDeptReqRoom;

        IF OBJECT_ID('tempdb..#vDeptReqRoomByDate') IS NOT NULL
            DROP TABLE #vDeptReqRoomByDate;

        IF OBJECT_ID('tempdb..#vDeptReqRoomByAgentCodeIn') IS NOT NULL
            DROP TABLE #vDeptReqRoomByAgentCodeIn;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
