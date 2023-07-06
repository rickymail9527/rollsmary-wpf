SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNVIP_GetCompOnDutyVIPStaff]
--@pUsrRowID BIGINT

/*
		EXEC [apiGet].[SUNVIP_GetCompOnDutyVIPStaff]
	*/
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE @dbml AS TABLE
    (
        [wCompNo] INT,
        [wStatus] VARCHAR(7),
        [wUsrRID] BIGINT,
        [wStaffEName] NVARCHAR(40)
    );

    --RETURN SELECT * FROM @dbml

    CREATE TABLE #VIPUsrLst
    (
        [RowID] BIGINT
    );

    CREATE TABLE #VIPRealTimeWork_OnDuty
    (
        [RowID] BIGINT,
        [wCurDateTime] DATETIME2(7),
        [wRecordDatetime] DATETIME2(7),
        [wType] VARCHAR(50),
        [wUsrRID] BIGINT
    );

    CREATE TABLE #VIPRealTimeWork_OtherType
    (
        [RowID] BIGINT,
        [wCurDateTime] DATETIME2(7),
        [wRecordDatetime] DATETIME2(7),
        [wType] VARCHAR(50),
        [wUsrRID] BIGINT
    );

    CREATE TABLE #VIPRealTimeWork_Result
    (
        [RowID] BIGINT,
        [wCurDateTime] DATETIME2(7),
        [wRecordDatetime] DATETIME2(7),
        [wType] VARCHAR(50),
        [wUsrRID] BIGINT,
        [RowID_fianlStatus] BIGINT,
        [wCurDateTime_fianlStatus] DATETIME2(7),
        [wRecordDatetime_fianlStatus] DATETIME2(7),
        [wType_fianlStatus] VARCHAR(50),
        [wUsrRID_fianlStatus] BIGINT
    );

    CREATE TABLE #VIPRollTranInTouch
    (
        [RowID] BIGINT,
        [wCurDateTime] DATETIME2(7),
        [wRecordDatetime] DATETIME2(7),
        [wUsrRID] BIGINT
    );

    INSERT INTO #VIPUsrLst
    SELECT u.RowID
    FROM dbo.mUsr u
        INNER JOIN dbo.mDepartment d
            ON u.wDept = d.wCode
               AND d.wDeptCode_CRM = 'VIP'
               AND u.wStatus = 'ACTIVE';

    -- SELECT * FROM #VIPUsrLst

    WITH cteOnduty
    AS (SELECT
            --w.*,
            w.RowID,
            w.wCurDateTime,
            wDtl.wRecordDatetime,
            wDtl.wType,
            s.wUsrRID,
            ROW_NUMBER() OVER (PARTITION BY s.wUsrRID ORDER BY wRecordDatetime DESC) AS RecordDTSeq
        FROM eVIPRealTimeWork w
            LEFT JOIN eVIPRealTimeWorkDtl wDtl
                ON w.RowID = wDtl.wVIPRealTimeWorkRid
            LEFT JOIN eVIPServiceStaff s
                ON w.RowID = s.wTableRid
            INNER JOIN #VIPUsrLst VIPUsr
                ON s.wUsrRID = VIPUsr.RowID
        WHERE wDtl.wType = 'ONDUTY'),
         cteOndutyFilter
    AS (SELECT RowID,
               wCurDateTime,
               wRecordDatetime,
               wType,
               wUsrRID,
               RecordDTSeq
        FROM cteOnduty
        WHERE RecordDTSeq = 1)
    INSERT INTO #VIPRealTimeWork_OnDuty
    SELECT RowID,
           wCurDateTime,
           wRecordDatetime,
           wType,
           wUsrRID
    FROM cteOndutyFilter;

    --SELECT * FROM #VIPRealTimeWork_OnDuty;

    WITH cteOtherType
    AS (SELECT
            --w.*,
            w.RowID,
            w.wCurDateTime,
            wDtl.wRecordDatetime,
            wDtl.wType,
            s.wUsrRID,
            ROW_NUMBER() OVER (PARTITION BY s.wUsrRID ORDER BY wRecordDatetime DESC) AS RecordDTSeq
        FROM eVIPRealTimeWork w
            LEFT JOIN eVIPRealTimeWorkDtl wDtl
                ON w.RowID = wDtl.wVIPRealTimeWorkRid
            LEFT JOIN eVIPServiceStaff s
                ON w.RowID = s.wTableRid
            INNER JOIN #VIPUsrLst VIPUsr
                ON s.wUsrRID = VIPUsr.RowID
        WHERE wDtl.wType IN ( 'OFFDUTY', 'ATTENDANCE', 'MOVE', 'NONAGENTJOB', 'ONSITE' )
              AND
              (
                  wDtl.wCompNo <> 0
                  OR wDtl.wLocationCompNo <> 0
                  OR wDtl.wToLocationCompNo <> 0
              )),
         cteOtherTypeFilter
    AS (SELECT RowID,
               wCurDateTime,
               wRecordDatetime,
               wType,
               wUsrRID,
               RecordDTSeq
        FROM cteOtherType
        WHERE RecordDTSeq = 1)
    INSERT INTO #VIPRealTimeWork_OtherType
    SELECT RowID,
           wCurDateTime,
           wRecordDatetime,
           wType,
           wUsrRID
    FROM cteOtherTypeFilter;

    --SELECT * FROM #VIPRealTimeWork_OtherType;

    INSERT INTO #VIPRealTimeWork_Result
    SELECT onduty.RowID,
           onduty.wCurDateTime,
           onduty.wRecordDatetime,
           onduty.wType,
           onduty.wUsrRID,
           o.RowID,
           o.wCurDateTime,
           o.wRecordDatetime,
           o.wType,
           o.wUsrRID
    FROM #VIPRealTimeWork_OnDuty onduty
        INNER JOIN #VIPRealTimeWork_OtherType o
            ON onduty.wUsrRID = o.wUsrRID
    WHERE onduty.wRecordDatetime < o.wRecordDatetime;

    --SELECT * FROM #VIPRealTimeWork_Result

    --Special Handling: after offduty still have other record type
    UPDATE #VIPRealTimeWork_Result
    SET wType_fianlStatus = (CASE
                                 WHEN w.wVIPRealTimeWorkRid IS NULL THEN
                                     result.wType_fianlStatus
                                 ELSE
                                     w.wType
                             END
                            )
    FROM #VIPRealTimeWork_Result result
        LEFT JOIN eVIPRealTimeWorkDtl w
            ON w.wRecordDatetime
               BETWEEN result.wRecordDatetime AND result.wRecordDatetime_fianlStatus
               AND w.wType = 'OFFDUTY'
        INNER JOIN eVIPServiceStaff staff
            ON w.RowID = staff.wTableRid
               AND result.wUsrRID = staff.wUsrRID;

    --SELECT * FROM #VIPRealTimeWork_Result

    INSERT INTO #VIPRollTranInTouch
    SELECT t.RowID,
           t.wCurDateTime,
           tDtl.wRecordDatetime,
           s.wUsrRID
    FROM eVIPRealTimeWork t
        LEFT JOIN eVIPRealTimeWorkDtl tDtl
            ON t.RowID = tDtl.wVIPRealTimeWorkRid
        INNER JOIN eVIPServiceStaff s
            ON tDtl.RowID = s.wTableRid
        INNER JOIN #VIPRealTimeWork_Result result
            ON result.wRecordDatetime_fianlStatus > tDtl.wRecordDatetime
               AND s.wUsrRID = result.wUsrRID;
    --SELECT * FROM #VIPRollTranInTouch

    WITH cteData
    AS (SELECT CASE result.wType_fianlStatus
                   WHEN 'MOVE' THEN
                       dtl.wToLocationCompNo
                   WHEN 'NONAGENTJOB' THEN
                       dtl.wLocationCompNo
                   ELSE
                       dtl.wCompNo
               END AS wCompNo,
               CASE result.wType_fianlStatus
                   --WHEN 'OFFDUTY' THEN NULL
                   WHEN 'ATTENDANCE' THEN
                       'ARRIVED'
                   WHEN 'MOVE' THEN
               (CASE
                    WHEN it.RowID IS NULL THEN
                        'ONGOING'
                    ELSE
                        'ARRIVED'
                END
               )
                   WHEN 'NONAGENTJOB' THEN
                       'ARRIVED'
                   WHEN 'ONSITE' THEN
                       'ONSITE'
               END AS wStatus,
               result.wUsrRID,
               u.wName AS [wStaffEName]
        FROM #VIPRealTimeWork_Result result
            INNER JOIN eVIPRealTimeWorkDtl dtl
                ON result.RowID_fianlStatus = dtl.wVIPRealTimeWorkRid
            LEFT JOIN #VIPRollTranInTouch it
                ON result.wUsrRID = it.wUsrRID
            LEFT JOIN dbo.mUsr u
                ON result.wUsrRID = u.RowID
        WHERE
            --result.wRecordDatetime_fianlStatus > it.wRecordDatetime and
            result.wType_fianlStatus != 'OFFDUTY' --filter off duty record
    ),
         cteDisplay
    AS (SELECT wCompNo,
               wStatus,
               wUsrRID,
               [wStaffEName]
        FROM cteData
        GROUP BY wCompNo,
                 wStatus,
                 wUsrRID,
                 [wStaffEName])
    SELECT wCompNo,
           wStatus,
           wUsrRID,
           [wStaffEName]
    FROM cteDisplay;

    IF OBJECT_ID('tempdb..#VIPUsrLst') IS NOT NULL
        DROP TABLE #VIPUsrLst;

    IF OBJECT_ID('tempdb..#VIPRealTimeWork_OnDuty') IS NOT NULL
        DROP TABLE #VIPRealTimeWork_OnDuty;

    IF OBJECT_ID('tempdb..#VIPRealTimeWork_OtherType') IS NOT NULL
        DROP TABLE #VIPRealTimeWork_OtherType;

    IF OBJECT_ID('tempdb..#VIPRealTimeWork_Result') IS NOT NULL
        DROP TABLE #VIPRealTimeWork_Result;

    IF OBJECT_ID('tempdb..#VIPRollTranInTouch') IS NOT NULL
        DROP TABLE #VIPRollTranInTouch;

END;
GO
