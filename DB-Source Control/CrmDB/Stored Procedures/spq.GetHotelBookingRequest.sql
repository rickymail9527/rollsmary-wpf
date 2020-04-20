SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelBookingRequest]
    @pCrtDt             DATETIME2(7),
    @pReqCounterRidXML  XML ,
    @pReqAgentCodeIn    VARCHAR(14) ,
    @pRegion            VARCHAR(3) ,
    @pIsRejected        CHAR(1) ,
    @pHotelRequest      VARCHAR(20) ,
    @pHotelRequestRid   BIGINT,
    @pNumberOfRoom      INT ,
    @pStartDate         DATETIME2(7),
    @pFromStartDate     DATETIME2(7),
    @pToStartDate       DATETIME2(7),
    @pCounterRid        BIGINT ,
    @pIsAgentHotel      CHAR(1) ,
    @pStatusXML         XML ,
    @pSort              VARCHAR(200) ,
    @pPageSize          INT ,
    @pTaskType          VARCHAR(10) ,
    @pPageNum           INT = 1 ,
    @pLangCd            VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
       
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @vFromCrtDt         DATETIME2 = '0001-01-01' ,
                @vToCrtDt           DATETIME2 = '9999-12-31' ,
                @vCompNo            INT ,
                @vYearMth           VARCHAR(6) ,
                @vReqCounterCount   INT ,
                @vStatusCount       INT,
                @vNow               DATETIME2(7) = dbo.fnUTC8Now();

        CREATE TABLE #vFilter_ReqCounter ( RowID BIGINT PRIMARY KEY );
        CREATE TABLE #vFilter_Status ( wStatus VARCHAR(5) PRIMARY KEY );
        CREATE TABLE #vMAHotelRequest ( RowID BIGINT PRIMARY KEY);
        CREATE TABLE #vHotelRequestDtl ( 
            wHotelRequestRid BIGINT PRIMARY KEY, 
            wTotalProvideRoomQty_Summary INT, 
            wThisCounterAllReject VARCHAR(1), 
            wRelatedThisCounter VARCHAR(1) 
        );

        INSERT INTO #vFilter_ReqCounter ( RowID )
        SELECT tmp.RowID 
        FROM (
            SELECT RowID = T.tmp.value('@SelectionItem', 'BIGINT')
            FROM   @pReqCounterRidXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID IS NOT NULL AND tmp.RowID > 0 GROUP BY tmp.RowID;

        INSERT INTO #vFilter_Status ( wStatus )
        SELECT tmp.wStatus FROM (
            SELECT wStatus = T.tmp.value('@SelectionItem', 'VARCHAR(5)')
            FROM   @pStatusXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.wStatus IS NOT NULL AND tmp.wStatus <> '' GROUP BY tmp.wStatus;
        

        SET @vReqCounterCount = ( SELECT COUNT(1) FROM #vFilter_ReqCounter );
        SET @vStatusCount     = ( SELECT COUNT(1) FROM #vFilter_Status );
        
        SET @pReqAgentCodeIn= NULLIF(@pReqAgentCodeIn, '');
        SET @pRegion        = NULLIF(@pRegion, '');
        SET @pIsRejected    = NULLIF(@pIsRejected, ' ');
        SET @pHotelRequest  = NULLIF(@pHotelRequest, '');
        SET @pNumberOfRoom  = ISNULL(@pNumberOfRoom, 0);
        SET @pCounterRid    = ISNULL(@pCounterRid, 0);
        SET @pIsAgentHotel  = NULLIF(@pIsAgentHotel, '');
        SET @pSort          = ISNULL(NULLIF(@pSort, ''), '||');
        SET @pLangCd        = ISNULL(NULLIF(@pLangCd, ''), 'en-GB');
        SET @pPageSize      = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 100);
        SET @pPageNum       = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);
        SET @pTaskType      = NULLIF(@pTaskType, '');
        SET @pFromStartDate = ISNULL(@pFromStartDate, '0001-01-01');
        SET @pToStartDate   = ISNULL(@pToStartDate, '9999-12-31');

        IF @pCrtDt IS NOT NULL
        BEGIN
            SET @vFromCrtDt = CONVERT(DATE, @pCrtDt);
            SET @vToCrtDt   = DATEADD(DAY, 1, @vFromCrtDt);
        END;

        IF @pStartDate IS NOT NULL
        BEGIN
            SET @pFromStartDate = CONVERT(DATE, @pStartDate);
            SET @pToStartDate   = DATEADD(DAY, 1, @pFromStartDate);
        END;

        SET @vCompNo = ISNULL(( SELECT TOP(1) wRollexCompNo FROM CRM.dbo.mServiceCounter WITH(NOLOCK) WHERE RowID = @pCounterRid ), 10);
        SET @vYearMth = ( SELECT TOP(1) CONCAT(wYear, wMonth) FROM RollsMary.dbo.mSettlePeriod WITH(NOLOCK) WHERE wCompNo = @vCompNo AND @vNow BETWEEN wStartDateTime AND wEndDateTime );
        
        IF @pTaskType = 'MA'
        BEGIN
            ;WITH tHotelLst AS ( 
                SELECT  A.wHotelRequestRid, 
                        wHotelCd = B.wValue
                FROM (
                    SELECT  wHotelRequestRid = RowID, 
                            wValue = CONVERT(xml, CONCAT('<DataSet><Record>', REPLACE(REPLACE(wHotelCodeSCV,'&', '&amp;'), ',', '</Record><Record>'), '</Record></DataSet>'))
                    FROM dbo.eHotelRequest WITH(NOLOCK)
                ) A
                OUTER APPLY(
                    SELECT  wValue = T.tmp.value('.', 'varchar(100)')
                    FROM A.wValue.nodes('DataSet/Record') T(tmp)
                ) B
                WHERE B.wValue IS NOT NULL AND B.wValue <> ''
            )

            INSERT INTO #vMAHotelRequest
            SELECT hl.wHotelRequestRid
            FROM dbo.mAllotmentGroupDtl agd WITH(NOLOCK)
            INNER JOIN dbo.mAllotmentGroup ag WITH(NOLOCK) ON agd.wAllotmentGroupRid = ag.RowID
            INNER JOIN dbo.eAllotmentHotelDtl ahd WITH(NOLOCK) ON ag.RowID = ahd.wAllotmentGroupRid
            INNER JOIN dbo.eAllotmentHotel ah WITH(NOLOCK) ON ahd.wAllotmentHotelRid= ah.RowID
            INNER JOIN	dbo.mHotel h WITH(NOLOCK) ON h.RowID = ah.wHotelRid
            INNER JOIN tHotelLst hl ON hl.wHotelCd = h.wCode
            WHERE agd.wCounterRid = @pCounterRid
            GROUP BY hl.wHotelRequestRid
            OPTION(RECOMPILE);
        END
        
        INSERT INTO #vHotelRequestDtl (
            wHotelRequestRid,
            wTotalProvideRoomQty_Summary,
            wThisCounterAllReject,
            wRelatedThisCounter
        )
        SELECT  A.wHotelRequestRid,
                A.wTotalProvideRoomQty_Summary,
                B.wThisCounterAllReject,
                B.wRelatedThisCounter
        FROM (
            SELECT  wHotelRequestRid ,
                    wTotalProvideRoomQty_Summary = SUM(wTotalProvideRoomQty) ,
                    wThisCounterAllRejectQty = SUM(CASE WHEN wIsReject = 'Y' AND wCounterRid = @pCounterRid THEN 1 ELSE 0 END),
                    wRelatedThisCounterQty = SUM(CASE WHEN wCounterRid = @pCounterRid THEN 1 ELSE 0 END)
            FROM  dbo.eHotelRequestDtl
            GROUP BY wHotelRequestRid
        ) A
        OUTER APPLY (
            SELECT  wThisCounterAllReject = IIF(A.wThisCounterAllRejectQty = A.wRelatedThisCounterQty AND A.wRelatedThisCounterQty > 0, 'Y', 'N'),
                    wRelatedThisCounter = IIF(A.wRelatedThisCounterQty > 0, 'Y', 'N')
        ) B
        OPTION(RECOMPILE);

        -- Insert statements for procedure here
        ;WITH tResult AS (
            SELECT  ehr.wEventCodeRid ,
                    wSeqNo = 0 ,
                    wBookingRid = CONVERT(BIGINT, 0),
                    ehr.RowID ,
                    wRequestRID = ehr.RowID ,
                    wRefNo = '' ,
                    ehr.wRequestNo ,
                    ehr.wReqUserRid ,
                    ehr.wRegion ,
                    wAgentCodeIn = ehr.wReqAgentCodeIn ,
                    wReqAgentCode_Display = rqAgent.wAgentCode_Display ,
                    wImportantLevel = CONVERT(INT, 0),
                    wImportantColor = CONVERT(VARCHAR(8), ''),
                    ehr.wNumberOfRoom ,
                    ehr.wDayOfStay ,
                    ehr.wStartDate ,
                    ehr.wDebitAgentCodeIn ,
                    ehr.wReqCustomerRid ,
                    ehr.wReqCounterRid ,
                    ehr.wApprovalAgentCodeIn ,
                    ehr.wDebitCounterRid ,
                    ehr.wAsstBookerEmail ,
                    ehr.wDeptFollwedCd ,
                    ehr.wStaffFollwedRid ,
                    ehr.wStaffTelephone ,
                    ehr.wOwnerAuthTelephone ,
                    ehr.wDebitCustomerRid ,
                    ehr.wReqDepartment ,
                    ehr.wAsstBooker ,
                    ehr.wAssBookerTel ,
                    wRegionCode = ehr.wRegion ,
                    ehr.wHotelCodeSCV ,
                    ehr.wEndDate ,
                    wHotelRequest = CONVERT(NVARCHAR(MAX), ''),
                    wHotelRid =  CONVERT(NVARCHAR(MAX), ''),
                    ehr.wIsAgentHotel ,
                    ehr.wIsSelectRoom ,
                    ehr.wBedType ,
                    ehr.wRemark ,
                    ehr.wStatus ,
                    ehr.wCrtDt ,
                    ehr.wCrtBy ,
                    ehr.wUpdDt ,
                    ehr.wUpdBy ,
                    wRoomAssigned = CONVERT(VARCHAR(5), ehd.wTotalProvideRoomQty_Summary) + '/' + CONVERT(VARCHAR(5), ehr.wNumberOfRoom) ,
                    ehr.wLockCounterRid ,
                    wIsLock = CONVERT(CHAR(1), IIF(ISNULL(ehr.wLockCounterRid, 0) <> 0, 'Y', 'N')),
                    wUpdByCName = IIF(@pLangCd = 'en-GB', usr.wName, usr.wCName),
                    wCreatedByCName = IIF(@pLangCd = 'en-GB', crusr.wName, crusr.wCName),
                    wCounterRid = ehr.wCounterRid ,
                    wIsSelected = CAST(0 AS BIT) ,
                    wHasAccess = CAST(( CASE @pTaskType WHEN 'MA' THEN IIF(mahr.RowID IS NULL, 0, 1)
                                                        WHEN 'MR' THEN IIF( ehr.wCounterRid = @pCounterRid, 1, 0)
                                                        ELSE 1 END ) AS BIT) ,
                    wIsEligibleForReject = CASE WHEN ehr.wStatus = 'P' AND ehd.wRelatedThisCounter = 'Y' AND ehd.wThisCounterAllReject = 'N' THEN CAST(1 AS BIT)--加上AND ehd.wThisCounterAllReject='N' 已经拒绝派房的CheckBox就不显示了
                                                ELSE CAST(0 AS BIT)
                                           END ,
                    wIsRejected = ehd.wThisCounterAllReject ,
                    wRequestedServiceCounter = msc.wName ,
                    wReqUserRidByCName = IIF(@pLangCd = 'en-GB', rqusr.wName, rqusr.wCName) ,
                    ehr.wUnqualifiedRid ,
                    ehr.wCancelReasonCd ,
                    ehr.wOtherReason ,
                    ehr.wCancelDt ,
                    ehr.wCancelBy ,
                    wReqAgentCodeByName = IIF(@pLangCd = 'en-GB', rqAgent.wEName, rqAgent.wCName),
                    ehr.wCoordinator,
                    ehr.wIsUser,
                    ehr.wUser
            FROM dbo.eHotelRequest ehr WITH(NOLOCK)
            INNER JOIN RollsMary.dbo.mAgent rqAgent WITH(NOLOCK) ON rqAgent.wAgentCodeIn = ehr.wReqAgentCodeIn
            INNER JOIN dbo.mServiceCounter msc WITH(NOLOCK) ON msc.RowID = ehr.wReqCounterRid
            LEFT JOIN RollsMary.dbo.mUsr usr WITH(NOLOCK) ON usr.RowID = ehr.wUpdBy
            LEFT JOIN RollsMary.dbo.mUsr crusr WITH(NOLOCK) ON crusr.RowID = ehr.wCrtBy
            LEFT JOIN RollsMary.dbo.mUsr rqusr WITH(NOLOCK) ON rqusr.RowID = ehr.wReqUserRid
            LEFT JOIN #vHotelRequestDtl ehd ON ehd.wHotelRequestRid = ehr.RowID
            LEFT JOIN #vMAHotelRequest mahr ON mahr.RowID = ehr.RowID
            LEFT JOIN #vFilter_ReqCounter v ON v.RowID = ehr.wReqCounterRid
            LEFT JOIN #vFilter_Status vs ON vs.wStatus = ehr.wStatus
            WHERE ehr.wCounterRid > 0
                AND (   @pTaskType IS NULL 
                  OR (@pTaskType = 'MA' AND mahr.RowID IS NOT NULL)
                  OR (@pTaskType = 'MR' AND ehr.wCounterRid = @pCounterRid)
                )
                AND ehr.wCrtDt BETWEEN @vFromCrtDt AND @vToCrtDt
                AND ( @vReqCounterCount = 0 OR v.RowID IS NOT NULL )
                AND ( @pReqAgentCodeIn IS NULL OR @pReqAgentCodeIn = ehr.wReqAgentCodeIn )
                AND ( @pRegion IS NULL OR @pRegion = ehr.wRegion )
                AND ( @pIsRejected IS NULL OR @pIsRejected = ehd.wThisCounterAllReject )
                AND ( @pHotelRequest IS NULL OR ehr.wHotelCodeSCV LIKE '%' + @pHotelRequest + '%')
                AND ( @pNumberOfRoom = 0 OR @pNumberOfRoom = ehr.wNumberOfRoom )
                AND ( @pStartDate IS NULL
                 OR ( @pFromStartDate <= ehr.wStartDate AND @pToStartDate >= ehr.wStartDate )
                )
                AND ( @pStartDate IS NOT NULL
                 OR ( ehr.wStartDate <= @pToStartDate AND ehr.wEndDate > @pFromStartDate )
                )
                AND ( @pIsAgentHotel IS NULL OR @pIsAgentHotel = ehr.wIsAgentHotel )
                AND ( @vStatusCount = 0 OR vs.wStatus IS NOT NULL )
                AND ( @pHotelRequestRid IS NULL OR @pHotelRequestRid = ehr.RowID )
        ),
        tCount AS (
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        SELECT  tResult.* ,
                wRecordCount
        INTO #tResult
        FROM    tResult ,
                tCount
        ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt END DESC ,
                 CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo END DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
        
        UPDATE r
        SET wHotelRequest = (SELECT STUFF(( SELECT CONCAT(', ', h.wName, '(', SUM(hrd.wTotalProvideRoomQty), ')')
                                            FROM dbo.eHotelRequestDtl hrd WITH(NOLOCK)
                                            INNER JOIN dbo.mHotel h WITH(NOLOCK) ON hrd.wHotelCode = h.wCode
                                            WHERE hrd.wHotelRequestRid = r.RowID
                                            GROUP BY h.wName , hrd.wHotelCode
                                            FOR XML PATH('')), 1, 2, '')
                            ) ,
            wHotelRid = ( SELECT STUFF(( SELECT CONCAT(', ', h.RowID)
                                        FROM dbo.eHotelRequestDtl hrd WITH(NOLOCK)
                                        INNER JOIN dbo.mHotel h WITH(NOLOCK) ON hrd.wHotelCode = h.wCode
                                        WHERE hrd.wHotelRequestRid = r.RowID
                                        GROUP BY h.RowID , hrd.wHotelCode
                                        FOR XML PATH('') ), 1, 2, '')
                        )
        FROM #tResult r;

        -- 2019-10-24: OP#34588，三月轉碼
        -------------------------------------------------------------
        DECLARE @vXML XML,
                @vResultXML XML;

        SET @vXML = (
            SELECT  wAgentCodeIn = r.wAgentCodeIn,
                    wCompNo      = @vCompNo,
                    wYearMonth   = FORMAT(ym.wYearMonth, 'yyyyMM')
            FROM #tResult r
            CROSS JOIN (
                SELECT  wYearMonth   = @vNow
                UNION
                SELECT  wYearMonth   = DATEADD(MONTH, -1, @vNow)
                UNION
                SELECT  wYearMonth   = DATEADD(MONTH, -2, @vNow)
            ) ym
            GROUP BY r.wAgentCodeIn, ym.wYearMonth
            FOR XML RAW('Record'), ROOT('DataSet')
        );
        
        -- 集團、場館轉碼
        EXEC util.GetRollingAndWinLoss @pXML = @vXML, @pResultXML = @vResultXML OUTPUT;

        -- 集團轉碼
        SELECT  tmp.wAgentCodeIn,
                wRollingHKD = SUM(wRollingHKD)
        INTO #vGroupRolling
        FROM (
            SELECT  wAgentCodeIn = T.tmp.value('@wAgentCodeIn',     'VARCHAR(14)'),
                    wYearMonth   = T.tmp.value('@wYearMonth',    'VARCHAR(6)'),
                    wRollingHKD  = T.tmp.value('@wRollingHKD',   'NUMERIC(18, 4)')
            FROM @vResultXML.nodes('DataSet/Record/Group/Rolling') T(tmp)
        ) tmp
        GROUP BY tmp.wAgentCodeIn;

        -- 場館轉碼
        SELECT  tmp.wAgentCodeIn,
                wRollingHKD = SUM(wRollingHKD)
        INTO #vCompanyRolling
        FROM (
            SELECT  wAgentCodeIn = T.tmp.value('@wAgentCodeIn',     'VARCHAR(14)'),
                    wYearMonth   = T.tmp.value('@wYearMonth',    'VARCHAR(6)'),
                    wRollingHKD  = T.tmp.value('@wRollingHKD',   'NUMERIC(18, 4)')
            FROM @vResultXML.nodes('DataSet/Record/Company/Rolling') T(tmp)
        ) tmp
        GROUP BY tmp.wAgentCodeIn;
        -------------------------------------------------------------

        -- 2019-10-24: OP#34588，戶口重視程度
        -------------------------------------------------------------
        EXEC util.CaculateAgentImportantLevel @pRollingXML = @vResultXML, @pResultXML = @vResultXML OUTPUT;
    
        CREATE TABLE #vAgentImportant (
            wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
            wImportantLevel INT,
            wImportantColor VARCHAR(8)
        );

        INSERT INTO #vAgentImportant (
            wAgentCodeIn,
            wImportantLevel,
            wImportantColor
        )
        SELECT  wAgentCodeIn    = T.tmp.value('@wAgentCodeIn',      'VARCHAR(14)'),
                wImportantLevel = T.tmp.value('@wImportantLevel',   'INT'),
                wImportantColor = T.tmp.value('@wImportantColor',   'VARCHAR(8)')
        FROM @vResultXML.nodes('/DataSet/Record') T(tmp);
        
        UPDATE r
        SET wImportantLevel = ai.wImportantLevel,
            wImportantColor = ai.wImportantColor
        FROM #tResult r
        INNER JOIN #vAgentImportant ai ON ai.wAgentCodeIn = r.wAgentCodeIn
        -------------------------------------------------------------

        ;WITH tTaskSheetHotel AS (
            SELECT  hrd.wHotelRequestRid, 
                    hrd.wCounterRid, 
                    wCounterName = sc.wName,
                    wResponseRemark = ( SELECT CONCAT( h.wName, N': ', x.wRemark)
                                        FROM dbo.eTaskSheet x
                                        WHERE x.RowID = MAX(ts.RowID))
            FROM dbo.eTaskSheet ts WITH(NOLOCK)
            INNER JOIN dbo.eHotelRequestDtl hrd WITH(NOLOCK) ON ts.wRelatedRid = hrd.RowID
            INNER JOIN dbo.mHotel h WITH(NOLOCK) ON hrd.wHotelCode = h.wCode
            INNER JOIN dbo.mServiceCounter sc WITH(NOLOCK) ON ts.wCounterRid = sc.RowID
            WHERE wRelatedType = 'eHotelRequestDtl'
            GROUP BY hrd.wHotelRequestRid, hrd.wCounterRid, sc.wName, h.wName
        ), 
        tTaskSheetCounter AS (
            SELECT  wHotelRequestRid,
                    wResponseRemark = cte.wCounterName + '\r\n' +
                        ( SELECT STUFF(( SELECT CONCAT('\r\n' , x.wResponseRemark)
                          FROM tTaskSheetHotel x
                          WHERE	x.wHotelRequestRid = cte.wHotelRequestRid AND x.wCounterRid = cte.wCounterRid
                          FOR XML PATH('')), 1, 4, N''))
            FROM tTaskSheetHotel cte
            GROUP BY cte.wHotelRequestRid, cte.wCounterRid, cte.wCounterName
        ),
        tRequestTaskSheet AS (
            SELECT  rts.wHotelRequestRid,
                    wResponseRemark = (SELECT STUFF((SELECT '\r\n\r\n' + sts.wResponseRemark
                                                 FROM tTaskSheetCounter sts 
                                                 WHERE sts.wHotelRequestRid = rts.wHotelRequestRid
                                                 FOR XML PATH('')), 1, 8, N'' ))
            FROM tTaskSheetCounter AS rts
            GROUP BY rts.wHotelRequestRid
        )
        --tRollingAmt AS (
        --    SELECT  wAgentCodeIn ,
        --            wGroupRollingHKD = SUM(wRollingAPlayHKD + wRollingBPlayHKD + wRollingInstantSettledAPlayHKD + wRollingInstantSettledBPlayHKD) ,
        --            wCompRollingHKD = SUM(IIF( wCompNo = @vCompNo, (wRollingAPlayHKD + wRollingBPlayHKD) - (wRollingInstantSettledAPlayHKD + wRollingInstantSettledBPlayHKD), 0))
        --    FROM RollsMary.dbo.mAgentBalRollingMonth WITH(NOLOCK)
        --    WHERE wYearMth = @vYearMth
        --    GROUP BY wAgentCodeIn
        --)

        SELECT  r.*,
                wGroupRollingHKD = ISNULL(gr.wRollingHKD, 0) ,
                wCompRollingHKD = ISNULL(cr.wRollingHKD, 0) ,
                wResponseRemark = REPLACE(rts.wResponseRemark, '\r\n', CHAR(10))
        FROM #tResult r
        LEFT JOIN #vGroupRolling gr ON gr.wAgentCodeIn = r.wAgentCodeIn
        LEFT JOIN #vCompanyRolling cr ON cr.wAgentCodeIn = r.wAgentCodeIn
        LEFT JOIN tRequestTaskSheet rts ON rts.wHotelRequestRid = r.wRequestRID
        OPTION(RECOMPILE);
        
        IF OBJECT_ID('tempdb..#vFilter_ReqCounter') IS NOT NULL
            DROP TABLE #vFilter_ReqCounter;

        IF OBJECT_ID('tempdb..#vFilter_Status') IS NOT NULL
            DROP TABLE #vFilter_Status;

        IF OBJECT_ID('tempdb..#vMAHotelRequest') IS NOT NULL
            DROP TABLE #vMAHotelRequest;

        IF OBJECT_ID('tempdb..#vHotelRequestDtl') IS NOT NULL
            DROP TABLE #vHotelRequestDtl;

        IF OBJECT_ID('tempdb..#vGroupRolling') IS NOT NULL
            DROP TABLE #vGroupRolling;

        IF OBJECT_ID('tempdb..#vCompanyRolling') IS NOT NULL
            DROP TABLE #vCompanyRolling;

        IF OBJECT_ID('tempdb..#vAgentImportant') IS NOT NULL
            DROP TABLE #vAgentImportant;

        IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
            DROP TABLE #tResult;
    END;
GO
