SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetComplaintRequestLst]
    @pXML       XML,
    @pSort      VARCHAR(100),
    @pLangCd    VARCHAR(10) = 'zh-TW',
    @pPageSize  INT = 20,
    @pPageNum   INT = 1,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        --------------------------------------------------------
        --DECLARE @vResult TABLE ( wValue XML );

        --SELECT * FROM @vResult;
        --------------------------------------------------------

        DECLARE @sRecCount  INT,
                @sNow       DATETIME2(7) = dbo.fnUTC8Now();

        -- 餅圖： 
        --      pType = Complaint/Advice/Request  
        --      pDayType = 30/all
        --      pStatus = todo1/doing1/done1
        --      pDayRange = null
        -- 條形圖：
        --      pType = Complaint/Advice/Request  
        --      pDayType = 30/all
        --      pStatus = doing2/done2
        --      pDayRange = 30/60/other

        DECLARE @pType      VARCHAR(10),  -- 投訴/意見/需求 (Complaint/Advice/Request)
                @pDayType   VARCHAR(10),  -- 30/all
                @pStatus    VARCHAR(10),  -- todo/doing/done 
                @pDayRange  VARCHAR(10);  -- 30/60/other/null 

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        SELECT  @pType      = NULLIF(T.tmp.value('@Type',      'VARCHAR(10)'), ''),
                @pDayType   = NULLIF(T.tmp.value('@DayType',   'VARCHAR(10)'), ''),
                @pStatus    = NULLIF(T.tmp.value('@Status',    'VARCHAR(10)'), ''),
                @pDayRange  = NULLIF(T.tmp.value('@DayRange',  'VARCHAR(10)'), '')
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        SET @pPageSize  = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 999);
        SET @pPageNum   = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);
        
        IF @pErrMsg = '' AND @pType IS NULL OR @pType NOT IN ('Complaint', 'Advice', 'Request')
            SET @pErrMsg = N'type is invalid';

        IF @pErrMsg = '' AND @pDayType IS NULL OR @pDayType NOT IN ('30', 'all')
            SET @pErrMsg = N'dayType is invalid';

        IF @pErrMsg = '' AND @pStatus IS NOT NULL AND @pStatus NOT IN ('todo1', 'doing1', 'done1', 'doing2', 'done2')
            SET @pErrMsg = N'status is invalid';

        IF @pErrMsg = '' AND @pDayRange IS NOT NULL AND @pDayRange NOT IN ('30', '60', 'other')
            SET @pErrMsg = N'dayRange is invalid';

        IF @pErrMsg <> ''
            SET @pErrCode = 50001;

        -- 投訴
        -------------------------------------------------------------
        IF @pErrMsg = '' AND @pType = 'Complaint'
        BEGIN
            -- 投訴來源
            -------------------------------------------------------------
            DECLARE @vComplaintSource TABLE (
                wCode VARCHAR(50),
                wTitle NVARCHAR(50)
            );
            INSERT INTO @vComplaintSource (
                wCode,
                wTitle
            )
            SELECT  wCode,
                    wTitle
            FROM dbo.mLookUp WITH(NOLOCK)
            WHERE wType = 'COMPLAINT_FROM' 
                AND wLangCd = 'zh-TW';

            -- 投訴類型
            -------------------------------------------------------------
            DECLARE @vComplaintType TABLE (
                wCode VARCHAR(50),
                wTitle NVARCHAR(50)
            );
            INSERT INTO @vComplaintType (
                wCode,
                wTitle
            )
            SELECT  wCode,
                    wTitle
            FROM dbo.mLookUp WITH(NOLOCK)
            WHERE wType = 'COMPLAINT_CATEGORY'
                AND wLangCd = 'zh-TW';

            -- 投訴狀態
            -------------------------------------------------------------
            DECLARE @vComplaintStatus TABLE (
                wCode VARCHAR(50),
                wTitle NVARCHAR(50)
            );
            INSERT INTO @vComplaintStatus (
                wCode,
                wTitle
            )
            SELECT  wCode,
                    wTitle
            FROM dbo.mLookUp WITH(NOLOCK)
            WHERE wType = 'OTHER_COMPLAINT'
                AND wLangCd = 'zh-TW';

            -- 投訴部門
            -------------------------------------------------------------
            DECLARE @vComplaintDept TABLE (
                wCode VARCHAR(50),
                wName NVARCHAR(50)
            );
            INSERT INTO @vComplaintDept (
                wCode,
                wName
            )
            SELECT  wCode,
                    wCName
            FROM RollsMary.dbo.mDepartment
            WHERE wUserLineGrp = ''
                AND wIsRealDept = 'Y';

            -------------------------------------------------------------
            ;WITH cteComplaintDoneResult AS (
                SELECT  wComplaintRid,
                        wUpdDt = MIN(wUpdDt)
                FROM dbo.eComplaintActionLog WITH(NOLOCK)
                WHERE wStatus = 'A'
                    AND wComplaintStatus IN ('CANCEL', 'RESOLVED')
                GROUP BY wComplaintRid
            )

            SELECT tmp.RowID 
            INTO #tmpComplaintResult
            FROM (
                SELECT  c.RowID,
                        c.wComplaintStatus,
                        wDateRange = DATEDIFF(DAY, c.wCrtDt, ISNULL(cdr.wUpdDt, c.wUpdDt))
                FROM dbo.eComplaint c WITH(NOLOCK)
                LEFT JOIN cteComplaintDoneResult cdr ON cdr.wComplaintRid = c.RowID
                WHERE c.wStatus = 'A'
                    AND (@pDayType = 'all' OR (@pDayType = '30' AND DATEDIFF(DAY, c.wUpdDt, @sNow) <= 30))
            ) tmp 
            WHERE ( @pStatus IS NULL 
                OR (@pStatus = 'todo1' AND tmp.wComplaintStatus = 'UNTREATED')
                OR (@pStatus = 'doing1' AND tmp.wComplaintStatus = 'PROGRESS')
                OR (@pStatus = 'done1' AND tmp.wComplaintStatus IN ('CANCEL', 'RESOLVED'))
                OR (@pStatus = 'doing2' AND tmp.wComplaintStatus IN ('UNTREATED', 'PROGRESS')
                OR (@pStatus = 'done2' AND tmp.wComplaintStatus IN ('CANCEL', 'RESOLVED')))
            )
            AND (@pDayRange IS NULL
                OR (@pDayRange = '30' AND tmp.wDateRange <= 30)
                OR (@pDayRange = '60' AND tmp.wDateRange > 30 AND tmp.wDateRange <= 60)
                OR (@pDayRange = 'other' AND tmp.wDateRange > 60)
            );
            
            SET @sRecCount = (SELECT COUNT(1) FROM #tmpComplaintResult);

            SELECT  RowNum = ROW_NUMBER() OVER (ORDER BY @sNow),
                    c.RowID,
                    ma.wAgentCodeIn,
                    wAgentCodeDisplay = ma.wAgentCode_Display, -- 戶口
                    wComplaintBy = c.wComplainantName, -- 投訴人
                    wTranDt = FORMAT(c.wTranDt, 'yyyy-MM-dd'), -- 日期
                    wTitle = c.wIntroduction, -- 主題
                    c.wContent, -- 內容
                    wSource = ISNULL(cs.wTitle, ''), -- 來源
                    wCategory = ISNULL(ct.wTitle, ''), -- 種類
                    wReceivedDept = ISNULL(rd.wName, ''), -- 接收部門
                    c.wReceivedLocation, -- 接收地點
                    wReceivedBy = ISNULL(ru.wCName, ''), -- 接收職員
                    wComplaintDept = ISNULL(cd.wName, ''), -- 投訴部門
                    wComplaintCompany = ISNULL(mc.wCName, ''), -- 投訴場館
                    wComplaintStatus = ISNULL(s.wTitle, ''), -- 處理狀態
                    wComplaintStatusColor = CASE s.wCode WHEN 'UNTREATED'   THEN '#ec9494'
                                                         WHEN 'PROGRESS'    THEN '#fece7f'
                                                         WHEN 'RESOLVED'    THEN '#bee496'
                                                         WHEN 'CANCEL'      THEN '#bee496'
                                                         ELSE '' END,
                    wRecordCount = @sRecCount
            INTO #vComplaintResult
            FROM #tmpComplaintResult cr
            INNER JOIN dbo.eComplaint c WITH(NOLOCK) ON c.RowID = cr.RowID
            INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = c.wAgentCodeIn
            LEFT JOIN RollsMary.dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = c.wComplainCompNo
            LEFT JOIN RollsMary.dbo.mUsr ru WITH(NOLOCK) ON ru.RowID = c.wReceivedBy
            LEFT JOIN @vComplaintSource cs ON cs.wCode = c.wChannel
            LEFT JOIN @vComplaintType ct ON ct.wCode = c.wType
            LEFT JOIN @vComplaintDept rd ON rd.wCode = c.wReceivedDeptCd
            LEFT JOIN @vComplaintDept cd ON cd.wCode = c.wComplainDeptCd
            LEFT JOIN @vComplaintStatus s ON s.wCode = c.wComplaintStatus
            ORDER BY c.wTranDt DESC
            OFFSET @pPageSize * (@pPageNum - 1) ROWS
            FETCH NEXT @pPageSize ROWS ONLY;

            SELECT wValue = (SELECT * FROM #vComplaintResult r WHERE r.RowNum = vr.RowNum FOR XML RAW('Record')) FROM #vComplaintResult vr;

            IF OBJECT_ID('tempdb..#tmpComplaintResult') IS NOT NULL
                DROP TABLE #tmpComplaintResult;

            IF OBJECT_ID('tempdb..#vComplaintResult') IS NOT NULL
                DROP TABLE #vComplaintResult;
        END
        -------------------------------------------------------------

        -- 意見/需求
        -------------------------------------------------------------
        IF @pErrMsg = '' AND @pType IN ('Advice', 'Request')
        BEGIN
            -- 類型
            -------------------------------------------------------------
            DECLARE @vAdviceType TABLE (
                wCode VARCHAR(50),
                wTitle NVARCHAR(50)
            );
            INSERT INTO @vAdviceType (
                wCode,
                wTitle
            )
            SELECT  wCode,
                    wTitle
            FROM dbo.mLookUp WITH(NOLOCK) 
            WHERE wType = 'ADVICE_TYPE' 
                AND wLangCd = 'zh-TW';

            -- 副類型
            -------------------------------------------------------------
            DECLARE @vAdviceSubType TABLE (
                wCode VARCHAR(50),
                wTitle NVARCHAR(50)
            );
            INSERT INTO @vAdviceSubType (
                wCode,
                wTitle
            )
            SELECT  wCode,
                    wTitle
            FROM dbo.mLookUp WITH(NOLOCK) 
            WHERE wType = 'ADVICE_SUB_TYPE' 
                AND wLangCd = 'zh-TW';

            -- 意見/需求狀態
            -------------------------------------------------------------
            DECLARE @vAdviceStatus TABLE (
                wCode VARCHAR(50),
                wTitle NVARCHAR(50)
            );
            INSERT INTO @vAdviceStatus (
                wCode,
                wTitle
            )
            SELECT  wCode,
                    wTitle
            FROM dbo.mLookUp WITH(NOLOCK) 
            WHERE wType = 'ADVICE_STATUS' 
                AND wLangCd = 'zh-TW';

            -- 收集部門
            -------------------------------------------------------------
            DECLARE @vAdviceDept TABLE (
                wCode VARCHAR(50),
                wName NVARCHAR(50)
            );
            INSERT INTO @vAdviceDept (
                wCode,
                wName
            )
            SELECT  wCode,
                    wCName
            FROM RollsMary.dbo.mDepartment
            WHERE wUserLineGrp = ''
                AND wIsRealDept = 'Y';

            -------------------------------------------------------------
            ;WITH cteAdviceDoneResult AS (
                SELECT  wAdviceRid,
                        wUpdDt = MIN(wUpdDt)
                FROM dbo.eAdviceActionLog WITH(NOLOCK)
                WHERE wStatus = 'A'
                    AND (( @pType = 'Advice' AND wType = '01') OR (@pType = 'Request' AND wType = '02'))
                    AND wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT')
                GROUP BY wAdviceRid
            )

            SELECT tmp.RowID 
            INTO #tmpAdviceResult
            FROM (
                SELECT  a.RowID,
                        a.wAdviceStatus,
                        wDateRange = DATEDIFF(DAY, a.wCrtDt, ISNULL(adr.wUpdDt, a.wUpdDt))
                FROM dbo.eAdvice a WITH(NOLOCK)
                LEFT JOIN cteAdviceDoneResult adr ON adr.wAdviceRid = a.RowID
                WHERE a.wStatus = 'A'
                    AND (( @pType = 'Advice' AND wType = '01') OR (@pType = 'Request' AND wType = '02'))
                    AND (@pDayType = 'all' OR (@pDayType = '30' AND DATEDIFF(DAY, a.wUpdDt, @sNow) <= 30))
            ) tmp 
            WHERE ( @pStatus IS NULL 
                OR (@pStatus = 'todo1' AND tmp.wAdviceStatus = 'OPEN')
                OR (@pStatus = 'doing1' AND tmp.wAdviceStatus = 'INPROGRESS')
                OR (@pStatus = 'done1' AND tmp.wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT'))
                OR (@pStatus = 'doing2' AND tmp.wAdviceStatus IN ('OPEN', 'INPROGRESS')
                OR (@pStatus = 'done2' AND tmp.wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT')))
            )
            AND (@pDayRange IS NULL
                OR (@pDayRange = '30' AND tmp.wDateRange <= 30)
                OR (@pDayRange = '60' AND tmp.wDateRange > 30 AND tmp.wDateRange <= 60)
                OR (@pDayRange = 'other' AND tmp.wDateRange > 60)
            );
            
            SET @sRecCount = (SELECT COUNT(1) FROM #tmpAdviceResult);

            SELECT  RowNum = ROW_NUMBER() OVER (ORDER BY @sNow),
                    a.RowID,
                    ma.wAgentCodeIn,
                    wAgentCodeDisplay = ma.wAgentCode_Display, -- 戶口
                    wTranDt = FORMAT(a.wDate, 'yyyy-MM-dd'), -- 時間
                    wTitle = a.wAim, -- 主旨
                    a.wContent, -- 內容
                    wCategory = ISNULL(vat.wTitle, ''), -- 類型
                    wSubCategory = ISNULL(vast.wTitle, ''), -- 副類型
                    wReceivedDept = ISNULL(vad.wName, ''), -- 收集部門
                    wReceivedBy = ISNULL(mu.wCName, ''), -- 收集員工
                    wAdviceStatus = ISNULL(vas.wTitle, ''), -- 狀態
                    wAdviceStatusColor = CASE vas.wCode WHEN 'OPEN'         THEN '#ec9494'
                                                        WHEN 'INPROGRESS'   THEN '#fece7f'
                                                        WHEN 'CLOSE'        THEN '#bee496'
                                                        WHEN 'REJECT'       THEN '#bee496'
                                                        WHEN 'CANCEL'       THEN '#bee496'
                                                        ELSE '' END,
                    wRecordCount = @sRecCount
            INTO #vAdviceResult
            FROM #tmpAdviceResult ar
            INNER JOIN dbo.eAdvice a WITH(NOLOCK) ON a.RowID = ar.RowID
            INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = a.wAgentCodeIn
            LEFT JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = a.wReceivedBy
            LEFT JOIN @vAdviceType vat ON vat.wCode = a.wType
            LEFT JOIN @vAdviceSubType vast ON vast.wCode = a.wSubType
            LEFT JOIN @vAdviceDept vad ON vad.wCode = a.wReceivedDeptCd
            LEFT JOIN @vAdviceStatus vas ON vas.wCode = a.wAdviceStatus
            ORDER BY a.wDate DESC
            OFFSET @pPageSize * (@pPageNum - 1) ROWS
            FETCH NEXT @pPageSize ROWS ONLY;

            SELECT wValue = (SELECT * FROM #vAdviceResult r WHERE r.RowNum = vr.RowNum FOR XML RAW('Record')) FROM #vAdviceResult vr;

            IF OBJECT_ID('tempdb..#tmpAdviceResult') IS NOT NULL
                DROP TABLE #tmpAdviceResult;

            IF OBJECT_ID('tempdb..#vAdviceResult') IS NOT NULL
                DROP TABLE #vAdviceResult;
        END
        -------------------------------------------------------------
    END
GO
