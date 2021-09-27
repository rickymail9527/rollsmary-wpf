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

    --IF @@trancount = 0
    --    SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE @dbml AS TABLE
    (
        [wCompNo]     INT,
        [wStatus]     VARCHAR(7),
        [wUsrRID]     BIGINT,
        [wStaffEName] NVARCHAR(40)
    );

    --RETURN SELECT * FROM @dbml

    CREATE TABLE #VIPUsrLst
    (
        [RowID] BIGINT
    );

    CREATE TABLE #VIPRealTimeWork_OnDuty
    (
        [RowID]           BIGINT,
        [wCurDateTime]    DATETIME2(7),
        [wRecordDatetime] DATETIME2(7),
        [wType]           VARCHAR(50),
        [wUsrRID]         BIGINT
    );

    CREATE TABLE #VIPRealTimeWork_OtherType
    (
        [RowID]           BIGINT,
        [wCurDateTime]    DATETIME2(7),
        [wRecordDatetime] DATETIME2(7),
        [wType]           VARCHAR(50),
        [wUsrRID]         BIGINT
    );

    CREATE TABLE #VIPRealTimeWork_Result
    (
        [RowID]                       BIGINT,
        [wCurDateTime]                DATETIME2(7),
        [wRecordDatetime]             DATETIME2(7),
        [wType]                       VARCHAR(50),
        [wUsrRID]                     BIGINT,
        [RowID_fianlStatus]           BIGINT,
        [wCurDateTime_fianlStatus]    DATETIME2(7),
        [wRecordDatetime_fianlStatus] DATETIME2(7),
        [wType_fianlStatus]           VARCHAR(50),
        [wUsrRID_fianlStatus]         BIGINT
    );

    CREATE TABLE #VIPRollTranInTouch
    (
        [RowID]           BIGINT,
        [wCurDateTime]    DATETIME2(7),
        [wRecordDatetime] DATETIME2(7),
        [wUsrRID]         BIGINT
    );

    INSERT INTO #VIPUsrLst
    SELECT u.RowID
    FROM dbo.mUsr AS u
    INNER JOIN dbo.mDepartment AS d
        ON u.wDept = d.wCode
           AND d.wDeptCode_CRM = 'VIP'
           AND u.wStatus = 'ACTIVE';

    --SELECT * FROM #VIPUsrLst

    WITH cteOnduty AS
    (
        SELECT
            --w.*,
            w.RowID,
            w.wCurDateTime,
            wDtl.wRecordDatetime,
            wDtl.wType,
            s.wUsrRID,
            ROW_NUMBER() OVER (PARTITION BY s.wUsrRID ORDER BY wDtl.wRecordDatetime DESC) AS RecordDTSeq
        FROM dbo.eVIPRealTimeWork AS w
        LEFT JOIN dbo.eVIPRealTimeWorkDtl AS wDtl
            ON w.RowID = wDtl.wVIPRealTimeWorkRid
        LEFT JOIN dbo.eVIPServiceStaff AS s
            ON w.RowID = s.wTableRid
               AND s.wTableName = 'eVIPRealTimeWork'
        INNER JOIN #VIPUsrLst AS VIPUsr
            ON s.wUsrRID = VIPUsr.RowID
        WHERE wDtl.wType = 'ONDUTY'
    ),
         cteOndutyFilter AS
    (
        SELECT cteOnduty.RowID,
               cteOnduty.wCurDateTime,
               cteOnduty.wRecordDatetime,
               cteOnduty.wType,
               cteOnduty.wUsrRID,
               cteOnduty.RecordDTSeq
        FROM cteOnduty
        WHERE cteOnduty.RecordDTSeq = 1
    )
    INSERT INTO #VIPRealTimeWork_OnDuty
    SELECT cteOndutyFilter.RowID,
           cteOndutyFilter.wCurDateTime,
           cteOndutyFilter.wRecordDatetime,
           cteOndutyFilter.wType,
           cteOndutyFilter.wUsrRID
    FROM cteOndutyFilter;

    --SELECT * FROM #VIPRealTimeWork_OnDuty;

    WITH cteOtherType AS
    (
        SELECT
            --w.*,
            w.RowID,
            w.wCurDateTime,
            wDtl.wRecordDatetime,
            wDtl.wType,
            s.wUsrRID,
            ROW_NUMBER() OVER (PARTITION BY s.wUsrRID ORDER BY wDtl.wRecordDatetime DESC) AS RecordDTSeq
        FROM dbo.eVIPRealTimeWork AS w
        LEFT JOIN dbo.eVIPRealTimeWorkDtl AS wDtl
            ON w.RowID = wDtl.wVIPRealTimeWorkRid
        LEFT JOIN dbo.eVIPServiceStaff AS s
            ON w.RowID = s.wTableRid
               AND s.wTableName = 'eVIPRealTimeWork'
        INNER JOIN #VIPUsrLst AS VIPUsr
            ON s.wUsrRID = VIPUsr.RowID
        WHERE (
                  (
                      wDtl.wType IN ( 'ATTENDANCE', 'MOVE', 'NONAGENTJOB', 'ONSITE' )
                      AND
                      (
                          wDtl.wCompNo <> 0
                          OR wDtl.wLocationCompNo <> 0
                          OR wDtl.wToLocationCompNo <> 0
                      )
                  )
                  OR wDtl.wType = 'OFFDUTY'
              )
    ),
         cteOtherTypeFilter AS
    (
        SELECT cteOtherType.RowID,
               cteOtherType.wCurDateTime,
               cteOtherType.wRecordDatetime,
               cteOtherType.wType,
               cteOtherType.wUsrRID,
               cteOtherType.RecordDTSeq
        FROM cteOtherType
        WHERE cteOtherType.RecordDTSeq = 1
    )
    INSERT INTO #VIPRealTimeWork_OtherType
    SELECT cteOtherTypeFilter.RowID,
           cteOtherTypeFilter.wCurDateTime,
           cteOtherTypeFilter.wRecordDatetime,
           cteOtherTypeFilter.wType,
           cteOtherTypeFilter.wUsrRID
    FROM cteOtherTypeFilter;

    --SELECT * FROM #VIPRealTimeWork_OtherType;

    INSERT INTO #VIPRealTimeWork_Result
    (
        RowID,
        wCurDateTime,
        wRecordDatetime,
        wType,
        wUsrRID,
        RowID_fianlStatus,
        wCurDateTime_fianlStatus,
        wRecordDatetime_fianlStatus,
        wType_fianlStatus,
        wUsrRID_fianlStatus
    )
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
    FROM #VIPRealTimeWork_OnDuty AS onduty
    INNER JOIN #VIPRealTimeWork_OtherType AS o
        ON onduty.wUsrRID = o.wUsrRID
    WHERE onduty.wRecordDatetime < o.wRecordDatetime;

    --SELECT * FROM #VIPRealTimeWork_Result

    --Special Handling: after offduty still have other record type
    UPDATE #VIPRealTimeWork_Result
    SET wType_fianlStatus = (CASE WHEN w.wVIPRealTimeWorkRid IS NULL THEN result.wType_fianlStatus ELSE w.wType END)
    FROM #VIPRealTimeWork_Result AS result
    LEFT JOIN dbo.eVIPRealTimeWorkDtl AS w
        ON w.wRecordDatetime
           BETWEEN result.wRecordDatetime AND result.wRecordDatetime_fianlStatus
           AND w.wType = 'OFFDUTY'
    LEFT JOIN dbo.eVIPRealTimeWork AS evrtw
        ON evrtw.RowID = w.wVIPRealTimeWorkRid
    INNER JOIN dbo.eVIPServiceStaff AS staff
        ON evrtw.RowID = staff.wTableRid
           AND result.wUsrRID = staff.wUsrRID
           AND staff.wTableName = 'eVIPRealTimeWork';

    --SELECT * FROM #VIPRealTimeWork_Result

   INSERT INTO #VIPRollTranInTouch
    SELECT t.RowID,
           t.wCurDateTime,
           t.wRecordDatetime,
           s.wUsrRID
    FROM dbo.eVIPRollTranInTouch AS t
    INNER JOIN dbo.eVIPServiceStaff AS s
        ON t.RowID = s.wTableRid
           AND s.wTableName = 'eVIPRollTranInTouch'
    INNER JOIN #VIPRealTimeWork_Result AS result
        ON result.wRecordDatetime_fianlStatus < t.wRecordDatetime
           AND s.wUsrRID = result.wUsrRID;

    --SELECT * FROM #VIPRollTranInTouch

    WITH cteData AS
    (
        SELECT CASE result.wType_fianlStatus
                   WHEN 'MOVE' THEN dtl.wToLocationCompNo
                   WHEN 'NONAGENTJOB' THEN dtl.wLocationCompNo
                   ELSE dtl.wCompNo
               END AS wCompNo,
               CASE result.wType_fianlStatus
                   --WHEN 'OFFDUTY' THEN NULL
                   WHEN 'ATTENDANCE' THEN 'ARRIVED'
                   WHEN 'MOVE' THEN (CASE WHEN it.RowID IS NULL THEN 'ONGOING' ELSE 'ARRIVED' END)
                   WHEN 'NONAGENTJOB' THEN 'ARRIVED'
                   WHEN 'ONSITE' THEN 'ONSITE'
               END AS wStatus,
               result.wUsrRID,
               u.wName AS [wStaffEName]
        FROM #VIPRealTimeWork_Result AS result
        INNER JOIN dbo.eVIPRealTimeWorkDtl AS dtl
            ON result.RowID_fianlStatus = dtl.wVIPRealTimeWorkRid
        LEFT JOIN #VIPRollTranInTouch AS it
            ON result.wUsrRID = it.wUsrRID
        LEFT JOIN dbo.mUsr AS u
            ON result.wUsrRID = u.RowID
        WHERE
            --result.wRecordDatetime_fianlStatus > it.wRecordDatetime and
            result.wType_fianlStatus != 'OFFDUTY' --filter off duty record
    ),
         cteDisplay AS
    (
        SELECT cteData.wCompNo,
               cteData.wStatus,
               cteData.wUsrRID,
               cteData.wStaffEName
        FROM cteData
        GROUP BY cteData.wCompNo,
                 cteData.wStatus,
                 cteData.wUsrRID,
                 cteData.wStaffEName
    )
    SELECT cteDisplay.wCompNo,
           cteDisplay.wStatus,
           cteDisplay.wUsrRID,
           cteDisplay.wStaffEName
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
