SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetCustWinLossTran_Offline]
(
    @pXML XML,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pOfflineRIDMappingXML XML OUTPUT,
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sThisTableName VARCHAR(50) = 'eCustWinLossTran', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sLoopStart INT = 1,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now(),
            @sCurrCustWinLossRID BIGINT = -1,
            @sCurrSeatID INT = -1,
            @sNewSeatID INT = -1,
            @sCurrTableCodeIn VARCHAR(14),
            @sNewTableCodeIn VARCHAR(14),
            @sXMLStr NVARCHAR(MAX),
            @sOldXMLStr NVARCHAR(MAX),
            @dXmlRowId BIGINT,
            @dAgentLineGrp AS NVARCHAR(10),
            @dAgentCodeIn AS VARCHAR(14),
            @dDate DATE,
            @dCompNo INT,
            @dCageCodeIn VARCHAR(14),
            @sOperationType VARCHAR(400),
            @sTableFollowBy BIGINT,
            @vXML XML,
            @sGuid VARCHAR(30);


    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
    );
    --SELECT * FROM @sReturnRowID RETURN;
    
    DECLARE @spLogXml XML,
            @tmpGuid VARCHAR(30)
        =   CONCAT(FORMAT(DATEADD(HOUR, 8, dbo.fnUTC8Now()), 'yyyyMMddHHmmssfff'), '_', @pMainCompNo, '00_SCWL'),
            @custWinLossTranRid BIGINT,
            @spLogRemark VARCHAR(255),
            @spLogUpdBy BIGINT,
            @spLogUpdDt DATETIME = @sUpdDt,
            @currSPName VARCHAR(255) =
            (
                SELECT OBJECT_NAME(@@PROCID)
            );

    SELECT @spLogXml =
    (
        SELECT @tmpGuid AS wGuid,
               dbo.fnUTC8Now() AS wExecDateTime,
               @currSPName AS wSPName,
               'Start of ' + @currSPName AS wRemark,
               @spLogUpdDt AS wUpdDt,
               'I' AS RecordState
        FOR XML RAW('Record'), ROOT('DataSet')
    );
    
    EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml,
                                   @pMainCompNo,
                                   'N',
                                   @pErrCode OUTPUT,
                                   @pErrMsg OUTPUT;

    CREATE TABLE #sDataSet_OfflineRIDMapping
    (
        RowID BIGINT,
		wHeadTranDtlRID BIGINT ,
		wTailTranDtlRID BIGINT ,
        wTableName VARCHAR(50),
        wOfflineRID BIGINT,
        wMappingStr VARCHAR(50),
        wOnlineRID BIGINT,
        wIsDeleted CHAR(1)
    );

    DECLARE @sRtnXML AS XML;

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
           *
    INTO #sSetCustWinLossTranDataSet
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wCompNo INT,
            wCageCodeIn VARCHAR(14),
            wRollTranNo VARCHAR(14),
            wDate DATE,
            wCustName NVARCHAR(50),
            wCapitalRemark NVARCHAR(1000),
            wLeaveRemark NVARCHAR(200),
            wCustRemark NVARCHAR(200),
            wLikeRemark NVARCHAR(200),
            wStartTime DATETIME2(7),
            wEndTime DATETIME2(7),
            wWinLoss NUMERIC(18, 4),
            wTableCodeIn VARCHAR(14),
            wRealStartTime DATETIME2(7),
            wRealEndTime DATETIME2(7),
            wStatus CHAR(1),
            wRemark NVARCHAR(200),
            wUpdBy BIGINT,
            wUpdDt DATETIME2(7),
            wCapitalAmt NUMERIC(18, 4),
            wCustomerRid BIGINT,
            wRollingAmt NUMERIC(18, 4),
            wBatchNo VARCHAR(14),
            wCurrCode VARCHAR(3),
            wFxRate NUMERIC(12, 6),
            wOperateType VARCHAR(5),
            wPlayType VARCHAR(10),
            wRouteUsrID VARCHAR(50),
            wRouteSessionID VARCHAR(50),
            wAgentType VARCHAR(15),
            wSeatID INT,
            wRelateCustWLTranRID BIGINT,
            wIsShareGame CHAR(1),
            wIsGambleTableUp CHAR(1),
            wGambleTableUpAmt NUMERIC(18, 4),
            wPotentialSMS CHAR(1),
            wSeatType VARCHAR(5),
            wOccupiedTable CHAR(1),
            wGunterLogin VARCHAR(30),
            wGunterPassword VARCHAR(30),
            wSMSRemark NVARCHAR(200),
            wShowSMSRemark CHAR(1),
            wAgentStaffName NVARCHAR(50),
            wAgentNickName NVARCHAR(80),

            --20171010 客人詳細 新修改
            wIpadWinLoss NUMERIC(18, 4),
            wIpadStatus CHAR(1),
            wIpadEndTime DATETIME2,
            wIpadRemark NVARCHAR(800),
            wIpadCapitalRemark NVARCHAR(2000),
            wIpadLeaveRemark NVARCHAR(400),
            wMDAgentType NVARCHAR(15),
            wOpenSMSStatus CHAR(1),

            --2018-04-17 Solution of OP#18208 [場面IPAD] 重複顯示記錄問題
            wGuid VARCHAR(30),
            wAgentCodeIn VARCHAR(14)
        );

    DECLARE @sOrgCustWinLossTranData AS TABLE
    (
        RowID BIGINT,
        wCompNo INT,
        wCageCodeIn VARCHAR(14),
        wRollTranNo VARCHAR(14),
        wDate DATE,
        wCustName NVARCHAR(50),
        wCapitalRemark NVARCHAR(1000),
        wLeaveRemark NVARCHAR(200),
        wCustRemark NVARCHAR(200),
        wLikeRemark NVARCHAR(200),
        wStartTime DATETIME2(7),
        wEndTime DATETIME2(7),
        wWinLoss NUMERIC(18, 4),
        wTableCodeIn VARCHAR(14),
        wRealStartTime DATETIME2(7),
        wRealEndTime DATETIME2(7),
        wStatus CHAR(1),
        wRemark NVARCHAR(200),
        wUpdBy BIGINT,
        wUpdDt DATETIME2(7),
        wCapitalAmt NUMERIC(18, 4),
        wCustomerRid BIGINT,
        wRollingAmt NUMERIC(18, 4),
        wBatchNo VARCHAR(14),
        wCurrCode VARCHAR(3),
        wFxRate NUMERIC(12, 6),
        wOperateType VARCHAR(5),
        wPlayType VARCHAR(10),
        wRouteUsrID VARCHAR(50),
        wRouteSessionID VARCHAR(50),
        wAgentType VARCHAR(15),
        wSeatID INT,
        wRelateCustWLTranRID BIGINT,
        wIsShareGame CHAR(1),
        wIsGambleTableUp CHAR(1),
        wGambleTableUpAmt NUMERIC(18, 4),
        wPotentialSMS CHAR(1),
        wSeatType VARCHAR(5),
        wOccupiedTable CHAR(1),
        wGunterLogin VARCHAR(30),
        wGunterPassword VARCHAR(30),
        wSMSRemark NVARCHAR(200),
        wShowSMSRemark CHAR(1),
        wAgentStaffName NVARCHAR(100),
        wAgentNickName NVARCHAR(80),

        --20171010 客人詳細 新修改
        wIpadWinLoss NUMERIC(18, 4),
        wIpadStatus CHAR(1),
        wIpadEndTime DATETIME2,
        wIpadRemark NVARCHAR(800),
        wIpadCapitalRemark NVARCHAR(2000),
        wIpadLeaveRemark NVARCHAR(400),
        wMDAgentType NVARCHAR(15),
        wPlayRatio NUMERIC(18, 4),
        wTopAmt NUMERIC(18, 4),
        wRefNoBPlay VARCHAR(200),
        wOpenSMSStatus CHAR(1),

        --2018-04-17 Solution of OP#18208 [場面IPAD] 重複顯示記錄問題
        wGuid VARCHAR(30),
        wAgentCodeIn VARCHAR(14)
    );

    DECLARE @sLogTraceTime NVARCHAR(MAX),
            @sLogTracePrevTime DATETIME2,
            @sLogTraceCurTime DATETIME2,
            @sLogTraceBeginTranTime DATETIME2,
            @sLogTraceDuration NUMERIC(12, 3),
            @sLogStartTime DATETIME;
    DECLARE @sLogRtnCode INT,
            @sLogErrMsg NVARCHAR(2000);
    --DECLARE @sProcessGuid uniqueidentifier
    --SET @sProcessGuid=newid()

    /* Trace Time */
    SET @sLogStartTime = GETDATE();
    SET @sLogTraceCurTime = @sLogStartTime;
    SELECT TOP 1
           @sLogTraceTime
               = (' Begin of SP (RollTranNo' + ds.wRollTranNo + ',CWLRID' + CAST(ds.RowID AS VARCHAR(20)) + ') : '
                  + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + CHAR(13) + CHAR(10)
                 ) -- trace time
    FROM #sSetCustWinLossTranDataSet ds;

    -- Get param from select dbo.fnGetAllFieldNameInTable('eCustWinLossTran','','Y','N','N','')
    -- better don't put everything within try, for example
    -- getting mSysTable value
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        WITH cteAllWriteRollTran
        AS (SELECT ert.wAgentCodeIn,
                   ert.wTranNo,
                   ert.wCardCode,
                   ISNULL(ert.wShowType, '') AS wShowType,
                   ert.wAgentStaffName,
                   ert.wRefNoBPlay
            FROM RollsMary_Offline.dbo.eRollTran ert WITH (NOLOCK)),
             cteAllReadRollTran
        AS (SELECT ert.wAgentCodeIn,
                   ert.wTranNo,
                   ert.wCardCode,
                   ISNULL(ert.wShowType, '') AS wShowType,
                   ert.wAgentStaffName,
                   ert.wRefNoBPlay
            FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK)
                LEFT JOIN cteAllWriteRollTran wrt
                    ON wrt.wTranNo = ert.wTranNo
            WHERE wrt.wTranNo IS NULL),
             cteAllRollTran
        AS (SELECT ert.wAgentCodeIn,
                   ert.wTranNo,
                   ert.wCardCode,
                   ert.wShowType,
                   ert.wAgentStaffName,
                   ert.wRefNoBPlay
            FROM cteAllWriteRollTran ert
            UNION ALL
            SELECT ert.wAgentCodeIn,
                   ert.wTranNo,
                   ert.wCardCode,
                   ert.wShowType,
                   ert.wAgentStaffName,
                   ert.wRefNoBPlay
            FROM cteAllReadRollTran ert),
             cteAllWriteCustWinLossTran
        AS (SELECT RowID,
                   wCompNo,
                   wCageCodeIn,
                   wRollTranNo,
                   wDate,
                   wCustName,
                   wCapitalRemark,
                   wLeaveRemark,
                   wCustRemark,
                   wLikeRemark,
                   wStartTime,
                   wEndTime,
                   wWinLoss,
                   wTableCodeIn,
                   wRealStartTime,
                   wRealEndTime,
                   wStatus,
                   wRemark,
                   wUpdBy,
                   wUpdDt,
                   wCapitalAmt,
                   wCustomerRid,
                   wRollingAmt,
                   wBatchNo,
                   wCurrCode,
                   wFxRate,
                   wOperateType,
                   wPlayType,
                   wRouteUsrID,
                   wRouteSessionID,
                   wAgentType,
                   wRelateCustWLTranRID,
                   wIsShareGame,
                   wIsGambleTableUp,
                   wGambleTableUpAmt,
                   wPotentialSMS,
                   wSeatType,
                   wOccupiedTable,
                   wGunterLogin,
                   wGunterPassword,
                   wSMSRemark,
                   wShowSMSRemark,
                   wMDAgentType,
                   wOpenSMSStatus,
                   wGuid
            FROM RollsMary_Offline.dbo.eCustWinLossTran WITH (NOLOCK)),
             cteAllReadCustWinLossTran
        AS (SELECT ecwlt.RowID,
                   ecwlt.wCompNo,
                   ecwlt.wCageCodeIn,
                   ecwlt.wRollTranNo,
                   ecwlt.wDate,
                   ecwlt.wCustName,
                   ecwlt.wCapitalRemark,
                   ecwlt.wLeaveRemark,
                   ecwlt.wCustRemark,
                   ecwlt.wLikeRemark,
                   ecwlt.wStartTime,
                   ecwlt.wEndTime,
                   ecwlt.wWinLoss,
                   ecwlt.wTableCodeIn,
                   ecwlt.wRealStartTime,
                   ecwlt.wRealEndTime,
                   ecwlt.wStatus,
                   ecwlt.wRemark,
                   ecwlt.wUpdBy,
                   ecwlt.wUpdDt,
                   ecwlt.wCapitalAmt,
                   ecwlt.wCustomerRid,
                   ecwlt.wRollingAmt,
                   ecwlt.wBatchNo,
                   ecwlt.wCurrCode,
                   ecwlt.wFxRate,
                   ecwlt.wOperateType,
                   ecwlt.wPlayType,
                   ecwlt.wRouteUsrID,
                   ecwlt.wRouteSessionID,
                   ecwlt.wAgentType,
                   ecwlt.wRelateCustWLTranRID,
                   ecwlt.wIsShareGame,
                   ecwlt.wIsGambleTableUp,
                   ecwlt.wGambleTableUpAmt,
                   ecwlt.wPotentialSMS,
                   ecwlt.wSeatType,
                   ecwlt.wOccupiedTable,
                   ecwlt.wGunterLogin,
                   ecwlt.wGunterPassword,
                   ecwlt.wSMSRemark,
                   ecwlt.wShowSMSRemark,
                   ecwlt.wMDAgentType,
                   ecwlt.wOpenSMSStatus,
                   ecwlt.wGuid
            FROM RollsMary.dbo.eCustWinLossTran ecwlt WITH (NOLOCK)
                LEFT JOIN cteAllWriteCustWinLossTran wcwlt
                    ON wcwlt.RowID = ecwlt.RowID
            WHERE wcwlt.RowID IS NULL),
             cteAllCustWinLossTran
        AS (SELECT *
            FROM cteAllWriteCustWinLossTran
            UNION ALL
            SELECT *
            FROM cteAllReadCustWinLossTran),
             cteCustWinLossDtl
        AS (SELECT RowID,
                   wCustWinLossTranRID,
                   wTableCodeIn,
                   wSeatID,
                   wCapital,
                   wWinLoss,
                   wRolling,
                   wUpdBy,
                   wUpdDt
            FROM RollsMary_Offline.dbo.eCustWinLossDtl WITH (NOLOCK)
            UNION ALL
            SELECT RowID,
                   wCustWinLossTranRID,
                   wTableCodeIn,
                   wSeatID,
                   wCapital,
                   wWinLoss,
                   wRolling,
                   wUpdBy,
                   wUpdDt
            FROM RollsMary.dbo.eCustWinLossDtl WITH (NOLOCK)),
             cteCwl
        AS (SELECT cwl.RowID AS wCustWinLossTranRID,
                   cwl.wCustomerRid,
                   rt.wAgentStaffName,
                   ma.wNickName AS wAgentNickName,
                   cwl.wTableCodeIn,
                   cwl.wSeatType,
                   cwld.wSeatID,
                   cwl.wOccupiedTable,
                   cwl.wCapitalRemark,
                   cwl.wLeaveRemark,
                   cwl.wCustRemark,
                   cwl.wLikeRemark,
                   cwl.wOperateType,
                   cwl.wPlayType,
                   cwl.wStatus,
                   drf.wRemark AS wRemark_IPad,
                   drf.wWinLoss AS wWinLoss_IPad,
                   drf.wStatus AS wStatus_IPad,
                   drf.wEndTime AS wEndTime_IPad,
                   drf.wCapitalRemark_IPad,
                   drf.wLeaveRemark_IPad,
                   tmp.wMDAgentType,
                   tmp.wUpdBy,
                   --ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
                   --ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
                   cwl.wRemark,
                   cwl.wRealStartTime AS wStartTime,
                   cwl.wRealEndTime AS wEndTime,
                   cwl.wCurrCode,
                   cwl.wWinLoss,
                   cwl.wRollingAmt,
                   rt.wRefNoBPlay,
                   cwl.wCustName,
                   tmp.wOpenSMSStatus,
                   tmp.wGuid,
                   tmp.wAgentCodeIn
            FROM #sSetCustWinLossTranDataSet AS tmp
                INNER JOIN cteAllCustWinLossTran AS cwl
                    ON cwl.RowID = tmp.RowID
                LEFT JOIN cteCustWinLossDtl AS cwld
                    ON cwl.RowID = cwld.wCustWinLossTranRID
                LEFT JOIN cteAllRollTran AS rt
                    ON cwl.wRollTranNo = rt.wTranNo
                --LEFT JOIN dbo.eBPlayTran AS ebpt ON ebpt.wRefNo = rt.wRefNoBPlay
                --LEFT JOIN dbo.eBPlayTranAgent AS ebpta ON ebpta.wBPlayTranRID = ebpt.RowID				
                LEFT JOIN RollsMary.dbo.mAgent AS ma WITH (NOLOCK)
                    ON rt.wAgentCodeIn = ma.wAgentCodeIn
                LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS drf WITH (NOLOCK)
                    ON cwl.RowID = drf.wCustWinLossTranRID
            WHERE tmp.wRowNum = @sLoopStart)
        INSERT INTO @sOrgCustWinLossTranData
        (
            RowID,
            wCapitalRemark,
            wLeaveRemark,
            wCustRemark,
            wLikeRemark,
            wTableCodeIn,
            wCustomerRid,
            wOperateType,
            wPlayType,
            wSeatID,
            wSeatType,
            wStatus,
            wOccupiedTable,
            wAgentStaffName,
            wAgentNickName,
            wIpadWinLoss,
            wIpadStatus,
            wIpadEndTime,
            wIpadRemark,
            wIpadCapitalRemark,
            wIpadLeaveRemark,
            wMDAgentType,
            wUpdBy,
            wUpdDt,
            wRemark,
            wStartTime,
            wEndTime,
            wCurrCode,
            wWinLoss,
            wRollingAmt,
            wRefNoBPlay,
            wCustName,
            wOpenSMSStatus,
            wGuid,
            wAgentCodeIn
        )
        SELECT wCustWinLossTranRID,
               wCapitalRemark,
               wLeaveRemark,
               wCustRemark,
               wLikeRemark,
               wTableCodeIn,
               wCustomerRid,
               wOperateType,
               wPlayType,
               wSeatID,
               wSeatType,
               wStatus,
               wOccupiedTable,
               wAgentStaffName,
               wAgentNickName,
               wWinLoss_IPad,
               wStatus_IPad,
               wEndTime_IPad,
               wRemark_IPad,
               wCapitalRemark_IPad,
               wLeaveRemark_IPad,
               wMDAgentType,
               wUpdBy,
               dbo.fnUTC8Now(),
               wRemark,
               wStartTime,
               wEndTime,
               wCurrCode,
               wWinLoss,
               wRollingAmt,
               wRefNoBPlay,
               wCustName,
               wOpenSMSStatus,
               wGuid,
               wAgentCodeIn
        FROM cteCwl;

        SET @sLogTracePrevTime = @sLogTraceCurTime;
        SET @sLogTraceCurTime = GETDATE();
        SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
        SET @sLogTraceTime
            = @sLogTraceTime + N' SetCustWinLossTran Action Line336(Start) : '
              + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
              + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

        DECLARE @vCntRec INT;
        SELECT @vCntRec = COUNT(*)
        FROM #sSetCustWinLossTranDataSet;


        SET @sLoopStart = 1;

        WHILE (@sLoopStart <= @vCntRec)
        BEGIN
            IF @pActionType = 'I'
            BEGIN
                IF
                (
                    SELECT RowID FROM #sSetCustWinLossTranDataSet WHERE wRowNum = @sLoopStart
                ) <= 0
                BEGIN
                    EXEC RollsMary.spa.GetRowID_Offline @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                END;
                ELSE
                BEGIN
                    SET @sRowID =
                    (
                        SELECT RowID FROM #sSetCustWinLossTranDataSet WHERE wRowNum = @sLoopStart
                    );
                END;

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' Insert eCustWinLossTran Line367(Start) : ' + CAST(@sRowID AS VARCHAR(20))
                      + N' ,' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100))
                      + N' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                SELECT @sGuid = wGuid
                FROM #sSetCustWinLossTranDataSet
                WHERE wRowNum = @sLoopStart;

                INSERT INTO [RollsMary_Offline].[dbo].[eCustWinLossTran]
                (
                    RowID,
                    wCompNo,
                    wCageCodeIn,
                    wRollTranNo,
                    wDate,
                    wCustName,
                    wCapitalRemark,
                    wLeaveRemark,
                    wCustRemark,
                    wLikeRemark,
                    wStartTime,
                    wEndTime,
                    wWinLoss,
                    wTableCodeIn,
                    wRealStartTime,
                    wRealEndTime,
                    wStatus,
                    wRemark,
                    wUpdBy,
                    wUpdDt,
                    wCapitalAmt,
                    wCustomerRid,
                    wRollingAmt,
                    wBatchNo,
                    wCurrCode,
                    wFxRate,
                    wOperateType,
                    wPlayType,
                    wRouteUsrID,
                    wRouteSessionID,
                    wAgentType,
                    wRelateCustWLTranRID,
                    wIsShareGame,
                    wIsGambleTableUp,
                    wGambleTableUpAmt,
                    wPotentialSMS,
                    wSeatType,
                    wOccupiedTable,
                    wGunterLogin,
                    wGunterPassword,
                    wSMSRemark,
                    wShowSMSRemark,
                    wMDAgentType,
                    wOpenSMSStatus,
                    wGuid,
                    wAgentCodeIn,
                    wAgentStaffName
                )
                SELECT @sRowID,
                       wCompNo,
                       wCageCodeIn,
                       wRollTranNo,
                       wDate,
                       wCustName,
                       wCapitalRemark,
                       wLeaveRemark,
                       wCustRemark,
                       wLikeRemark,
                       wStartTime,
                       wEndTime,
                       wWinLoss,
                       wTableCodeIn,
                       wRealStartTime,
                       wRealEndTime,
                       wStatus,
                       wRemark,
                       wUpdBy,
                       @sUpdDt,
                       wCapitalAmt,
                       wCustomerRid,
                       wRollingAmt,
                       wBatchNo,
                       wCurrCode,
                       wFxRate,
                       wOperateType,
                       wPlayType,
                       wRouteUsrID,
                       wRouteSessionID,
                       wAgentType,
                       wRelateCustWLTranRID,
                       ISNULL(wIsShareGame, 'N'),
                       ISNULL(wIsGambleTableUp, 'N'),
                       wGambleTableUpAmt,
                       wPotentialSMS,
                       ISNULL(wSeatType, 'SIT'),
                       ISNULL(wOccupiedTable, 'N'),
                       ISNULL(wGunterLogin, ''),
                       ISNULL(wGunterPassword, ''),
                       ISNULL(wSMSRemark, ''),
                       ISNULL(wShowSMSRemark, ''),
                       ISNULL(wMDAgentType, ''),
                       ISNULL(wOpenSMSStatus, 'Y'),
                       ISNULL(wGuid, ''),
                       wAgentCodeIn,
                       wAgentStaffName
                FROM #sSetCustWinLossTranDataSet
                WHERE wRowNum = @sLoopStart;

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' Insert eCustWinLossTran Line466(End) : ' + CAST(@sRowID AS VARCHAR(20))
                      + N' ,' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100))
                      + N' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                --Log SP Execution
                SET @spLogUpdBy =
                (
                    SELECT wUpdBy FROM #sSetCustWinLossTranDataSet WHERE wRowNum = @sLoopStart
                );
                SELECT @spLogXml =
                (
                    SELECT @tmpGuid AS wGuid,
                           @sRowID AS wReferRid,
                           dbo.fnUTC8Now() AS wExecDateTime,
                           @currSPName AS wSPName,
                           'Insert ' + @currSPName AS wRemark,
                           @spLogUpdBy AS wUpdBy,
                           @spLogUpdDt AS wUpdDt,
                           'I' AS RecordState
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml,
                                               @pMainCompNo,
                                               'N',
                                               @pErrCode OUTPUT,
                                               @pErrMsg OUTPUT;
                --End Log Sp Execution

                SET @sNewSeatID = -1;
                SET @sNewTableCodeIn = '';

                SELECT @sNewSeatID = tmp.wSeatID,
                       @sNewTableCodeIn = tmp.wTableCodeIn
                FROM #sSetCustWinLossTranDataSet tmp
                WHERE tmp.wRowNum = @sLoopStart;

                --Offline Tran Dtl Row Mapping eCustWinLossTran
                INSERT INTO #sDataSet_OfflineRIDMapping
                (
                    RowID,
					wHeadTranDtlRID ,
					wTailTranDtlRID ,
                    wTableName,
                    wOfflineRID,
                    wMappingStr,
                    wOnlineRID,
                    wIsDeleted
                )
                VALUES
                (   0,                  -- RowID - bigint
			        0 ,					-- wHeadTranDtlRID - bigint
			        0 ,					-- wTailTranDtlRID - bigint
                    'eCustWinLossTran', -- wTableName - varchar(50)
                    @sRowID,            -- wOfflineRID - bigint
                    @sGuid,             -- wMappingStr - varchar(50)
                    0,                  -- wOnlineRID - bigint
                    'Y'                 -- wIsDeleted - char(1)
                    );
                --End Offline Tran Dtl Row Mapping eCustWinLossTran

                IF @sNewSeatID > 0
                   AND ISNULL(@sNewTableCodeIn, '') <> ''
                BEGIN
                    --INSERT INTO [dbo].[eCustWinLossDtl] (
                    --	--RowID - this column value is auto-generated
                    --	wCustWinLossTranRID,
                    --	wTableCodeIn,
                    --	wSeatID,
                    --	wCapital,
                    --	wWinLoss,
                    --	wRolling,
                    --	wUpdBy,
                    --	wUpdDt
                    --	)
                    SET @sXMLStr =
                    (
                        SELECT
                            -- RowID - bigint
                            @sRowID AS wCustWinLossTranRID, -- wCustWinLossTranRID - bigint
                            wTableCodeIn,                   -- varchar
                            wSeatID,                        -- int
                            wCapitalAmt,                    -- numeric
                            wWinLoss,                       -- numeric
                            wRollingAmt,                    -- numeric
                            wUpdBy,                         -- bigint
                            @sUpdDt AS wUpdDt,              -- datetime2
                            RecordState = 'I'
                        FROM #sSetCustWinLossTranDataSet
                        WHERE wRowNum = @sLoopStart
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

                    IF (@sXMLStr <> '')
                    BEGIN

                        SET @sLogTracePrevTime = @sLogTraceCurTime;
                        SET @sLogTraceCurTime = GETDATE();
                        SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                        SET @sLogTraceTime
                            = @sLogTraceTime + N' SetCustWinLossDtl Line510(Start) : '
                              + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100))
                              + N' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                        EXEC RollsMary.spa.SetCustWinLossDtl @pXML = @sXMLStr,             -- xml
                                                   @pMainCompNo = @pMainCompNo,  -- int
                                                   @pNonceToken = @pNonceToken,  -- varchar(64)
                                                   @pErrCode = @pErrCode OUTPUT, -- int
                                                   @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)				    

                        SET @sLogTracePrevTime = @sLogTraceCurTime;
                        SET @sLogTraceCurTime = GETDATE();
                        SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                        SET @sLogTraceTime
                            = @sLogTraceTime + N' SetCustWinLossDtl Line520(End) : '
                              + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100))
                              + N' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                        EXEC RollsMary.spa.SetCustWinLossDtl_Offline @pXML = @sXMLStr,                         -- xml
                                                           @pMainCompNo = @pMainCompNo,              -- int
                                                           @pNonceToken = @pNonceToken,              -- varchar(64)
                                                           @pOfflineRIDMappingXML = @sRtnXML OUTPUT, -- XML
                                                           @pErrCode = @pErrCode OUTPUT,             -- int
                                                           @pErrMsg = @pErrMsg OUTPUT;               -- nvarchar(200)		

                        --Offline Tran Dtl Row Mapping eCustWinLossDtl
                        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sRtnXML;

                        INSERT INTO #sDataSet_OfflineRIDMapping
                        (
                            RowID,
							wHeadTranDtlRID ,
							wTailTranDtlRID ,
                            wTableName,
                            wOfflineRID,
                            wMappingStr,
                            wOnlineRID,
                            wIsDeleted
                        )
                        SELECT RowID,
                               wHeadTranDtlRID,
							   wTailTranDtlRID,
                               wTableName,
                               wOfflineRID,
                               @sGuid + '_' + wMappingStr, -- Append Guid
                               wOnlineRID,
                               wIsDeleted
                        FROM
                            OPENXML(@sDocHandle, 'DataSet/Record', 1)
                            WITH
                            (
                                RowID BIGINT,
                                wHeadTranDtlRID BIGINT,
								wTailTranDtlRID BIGINT,
                                wTableName VARCHAR(50),
                                wOfflineRID BIGINT,
                                wMappingStr VARCHAR(50),
                                wOnlineRID BIGINT,
                                wIsDeleted CHAR(1)
                            );
						--End Offline Tran Dtl Row Mapping eCustWinLossDtl
                    END;

                END;

                --20171010 客人詳細 新修改
                SET @sXMLStr =
                (
                    SELECT *
                    FROM
                    (
                        SELECT @sRowID AS wCustWinLossTranRID,
                               wIpadWinLoss AS wWinLoss,
                               wIpadStatus AS wStatus,
                               wIpadEndTime AS wEndTime,
                               wIpadRemark AS wRemark,
                               wIpadCapitalRemark AS wCapitalRemark_IPad,
                               wIpadLeaveRemark AS wLeaveRemark_IPad,
                               wUpdBy AS wUpdBy,
                               @sUpdDt AS wUpdDt
                        FROM #sSetCustWinLossTranDataSet
                        WHERE ISNULL(wIpadStatus, '') <> ''
                              AND wRowNum = @sLoopStart
                    ) AS tempXML
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                --Offline Tran Dtl Row Mapping
                IF (@sXMLStr <> '')
                BEGIN

                    SET @sLogTracePrevTime = @sLogTraceCurTime;
                    SET @sLogTraceCurTime = GETDATE();
                    SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                    SET @sLogTraceTime
                        = @sLogTraceTime + N' SetCustWinLossDtl_Draft Line549(Start) : '
                          + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                          + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                    EXEC RollsMary.[spa].[SetCustWinLossDtl_Draft] @sXMLStr,
                                                         'I',
                                                         @pMainCompNo,
                                                         @pNonceToken,
                                                         0,
                                                         @pErrCode OUTPUT,
                                                         @pErrMsg OUTPUT;

                    SET @sLogTracePrevTime = @sLogTraceCurTime;
                    SET @sLogTraceCurTime = GETDATE();
                    SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                    SET @sLogTraceTime
                        = @sLogTraceTime + N' SetCustWinLossDtl_Draft Line561(End) : '
                          + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                          + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                    EXEC RollsMary.[spa].[SetCustWinLossDtl_Draft_Offline] @sXMLStr,
                                                                 'I',
                                                                 @pMainCompNo,
                                                                 @pNonceToken,
                                                                 0,
                                                                 @sRtnXML OUTPUT,
                                                                 @pErrCode OUTPUT,
                                                                 @pErrMsg OUTPUT;

                    --Offline Tran Dtl Row Mapping eCustWinLossDtl_Draft
                    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sRtnXML;

                    INSERT INTO #sDataSet_OfflineRIDMapping
                    (
                        RowID,
                        wHeadTranDtlRID,
						wTailTranDtlRID,
                        wTableName,
                        wOfflineRID,
                        wMappingStr,
                        wOnlineRID,
                        wIsDeleted
                    )
                    SELECT RowID,
                           wHeadTranDtlRID,
						   wTailTranDtlRID,
                           wTableName,
                           wOfflineRID,
                           @sGuid, -- Append Guid
                           wOnlineRID,
                           wIsDeleted
                    FROM
                        OPENXML(@sDocHandle, 'DataSet/Record', 1)
                        WITH
                        (
                            RowID BIGINT,
                            wHeadTranDtlRID BIGINT,
							wTailTranDtlRID BIGINT,
                            wTableName VARCHAR(50),
                            wOfflineRID BIGINT,
                            wMappingStr VARCHAR(50),
                            wOnlineRID BIGINT,
                            wIsDeleted CHAR(1)
                        );
					--End Offline Tran Dtl Row Mapping eCustWinLossDtl_Draft								
                END;
            END;
            ELSE IF @pActionType = 'U'
            BEGIN
                -- Comment field(s) not allow to update
                -- For exmaple Here, wCashChip & wNNChip is not allowed to update

                UPDATE cwl
                SET
                    -- Can use select dbo.fnGetAllFieldNameInTable('eCustWinLossTran','','N','N','Y','tmp') to get below string
                    wCompNo = tmp.wCompNo,
                    wCageCodeIn = tmp.wCageCodeIn,
                    wRollTranNo = tmp.wRollTranNo,
                    wDate = tmp.wDate,
                    wCustName = tmp.wCustName,
                    wCapitalRemark = tmp.wCapitalRemark,
                    wLeaveRemark = tmp.wLeaveRemark,
                    wCustRemark = tmp.wCustRemark,
                    wLikeRemark = tmp.wLikeRemark,
                    wStartTime = tmp.wStartTime,
                    wEndTime = tmp.wEndTime,
                    wWinLoss = tmp.wWinLoss,
                    wTableCodeIn = tmp.wTableCodeIn,
                    wRealStartTime = tmp.wRealStartTime,
                    wRealEndTime = tmp.wRealEndTime,
                    wStatus = tmp.wStatus,
                    wRemark = tmp.wRemark,
                    wUpdBy = tmp.wUpdBy,
                    wUpdDt = @sUpdDt,
                    wCapitalAmt = tmp.wCapitalAmt,
                    wCustomerRid = tmp.wCustomerRid,
                    wRollingAmt = tmp.wRollingAmt,
                    wBatchNo = tmp.wBatchNo,
                    wCurrCode = tmp.wCurrCode,
                    wFxRate = tmp.wFxRate,
                    wOperateType = tmp.wOperateType,
                    wPlayType = tmp.wPlayType,
                    wRouteUsrID = tmp.wRouteUsrID,
                    wRouteSessionID = tmp.wRouteSessionID,
                    wAgentType = tmp.wAgentType,
                    wIsShareGame = ISNULL(tmp.wIsShareGame, 'N'),
                    wIsGambleTableUp = ISNULL(tmp.wIsGambleTableUp, 'N'),
                    wGambleTableUpAmt = tmp.wGambleTableUpAmt,
                    wPotentialSMS = (CASE
                                         WHEN cwl.wPotentialSMS <> 'N'
                                              AND cwl.wPotentialSMS <> '' THEN
                    (CASE
                         WHEN ISNULL(tmp.wPotentialSMS, 'N') = 'N' THEN
                             cwl.wPotentialSMS
                         ELSE
                             tmp.wPotentialSMS
                     END
                    )
                                         ELSE
                                             tmp.wPotentialSMS
                                     END
                                    ),
                    wSeatType = ISNULL(tmp.wSeatType, 'SIT'),
                    wOccupiedTable = ISNULL(tmp.wOccupiedTable, 'N'),
                    cwl.wGunterLogin = ISNULL(tmp.wGunterLogin, ''),
                    cwl.wGunterPassword = ISNULL(tmp.wGunterPassword, ''),
                    cwl.wSMSRemark = ISNULL(tmp.wSMSRemark, ''),
                    cwl.wShowSMSRemark = ISNULL(tmp.wShowSMSRemark, ''),
                    cwl.wMDAgentType = ISNULL(tmp.wMDAgentType, ''),
                    cwl.wOpenSMSStatus = ISNULL(tmp.wOpenSMSStatus, 'Y'),
                    cwl.wAgentCodeIn = tmp.wAgentCodeIn,
                    cwl.wAgentStaffName = tmp.wAgentStaffName
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN [RollsMary_Offline].[dbo].[eCustWinLossTran] cwl
                        ON cwl.RowID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart
                      AND cwl.RowID = tmp.RowID;

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' UPDATE eCustWinLossTran Line621(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                --Log SP Execution
                SET @spLogUpdBy =
                (
                    SELECT wUpdBy FROM #sSetCustWinLossTranDataSet WHERE wRowNum = @sLoopStart
                );
                SET @sRowID =
                (
                    SELECT cwl.RowID
                    FROM RollsMary.[dbo].[eCustWinLossTran] cwl
                        INNER JOIN #sSetCustWinLossTranDataSet tmp
                            ON tmp.wRowNum = @sLoopStart
                               AND cwl.RowID = tmp.RowID
                );
                SELECT @spLogXml =
                (
                    SELECT @tmpGuid AS wGuid,
                           @sRowID AS wReferRid,
                           dbo.fnUTC8Now() AS wExecDateTime,
                           @currSPName AS wSPName,
                           'Update ' + @currSPName AS wRemark,
                           @spLogUpdBy AS wUpdBy,
                           @spLogUpdDt AS wUpdDt,
                           'I' AS RecordState
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml,
                                               @pMainCompNo,
                                               'N',
                                               @pErrCode OUTPUT,
                                               @pErrMsg OUTPUT;
                --End Log Sp Execution

                UPDATE cwl
                SET wCustName = tmp.wCustName,
                    wCustomerRid = tmp.wCustomerRid
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN [RollsMary_Offline].[dbo].[eCustWinLossTran] cwl
                        ON cwl.wRelateCustWLTranRID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart
                      AND
                      (
                          cwl.wCustName <> tmp.wCustName
                          OR cwl.wCustomerRid = tmp.wCustomerRid
                      );

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' UPDATE eCustWinLossTran Line633(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                SET @sCurrSeatID = -1;
                SET @sCurrTableCodeIn = '';

                SELECT TOP 1
                       @sCurrSeatID = ecwld.wSeatID
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN RollsMary_Offline.dbo.eCustWinLossDtl ecwld WITH
                    (NOLOCK)
                        ON ecwld.wCustWinLossTranRID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart
                ORDER BY ecwld.RowID DESC;

                SELECT TOP 1
                       @sCurrTableCodeIn = ecwt.wTableCodeIn
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN RollsMary_Offline.dbo.eCustWinLossTran ecwt WITH
                    (NOLOCK)
                        ON ecwt.RowID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart
                ORDER BY ecwt.RowID DESC;

                SET @sNewSeatID = -1;
                SET @sNewTableCodeIn = '';

                SELECT @sNewSeatID = tmp.wSeatID,
                       @sNewTableCodeIn = tmp.wTableCodeIn
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN [RollsMary_Offline].[dbo].[eCustWinLossTran] cwl WITH
                    (NOLOCK)
                        ON cwl.RowID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart;

                SET @sCurrCustWinLossRID = -1;

                SELECT @sCurrCustWinLossRID = cwl.RowID
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN [RollsMary_Offline].[dbo].[eCustWinLossTran] cwl WITH
                    (NOLOCK)
                        ON cwl.RowID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart;

                --SET @pErrMsg = CAST(@sCurrTableCodeIn AS nvarchar)
                --RAISERROR(@pErrMsg, 11,1)

                IF ISNULL(@sCurrTableCodeIn, '') = ''
                   AND @sCurrCustWinLossRID > 0
                BEGIN --離座
                    --RAISERROR (
                    --		'a',
                    --		11,
                    --		1
                    --		)
                    DELETE cwd
                    FROM #sSetCustWinLossTranDataSet tmp
                        INNER JOIN [RollsMary_Offline].[dbo].[eCustWinLossDtl] cwd WITH
                        (NOLOCK)
                            ON cwd.wCustWinLossTranRID = tmp.RowID
                    WHERE tmp.wRowNum = @sLoopStart;

                    SET @sLogTracePrevTime = @sLogTraceCurTime;
                    SET @sLogTraceCurTime = GETDATE();
                    SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                    SET @sLogTraceTime
                        = @sLogTraceTime + N' DELETE eCustWinLossDtl Line688(End) : '
                          + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                          + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                --INSERT INTO dbo.eCustWinLossDtl (
                --	--RowID - this column value is auto-generated
                --	wCustWinLossTranRID,
                --	wTableCodeIn,
                --	wSeatID,
                --	wCapital,
                --	wWinLoss,
                --	wRolling,
                --	wUpdBy,
                --	wUpdDt
                --	)
                --SELECT
                --	--RowID, -- bigint
                --	RowID, -- bigint
                --	wTableCodeIn, -- varchar
                --	wSeatID, -- int
                --	wCapitalAmt, -- numeric
                --	wWinLoss, -- numeric
                --	wRollingAmt, -- numeric
                --	wUpdBy, -- bigint
                --	wUpdDt -- datetime2
                --FROM #sSetCustWinLossTranDataSet tmp
                --WHERE tmp.wRowNum = @sLoopStart
                END;
                ELSE IF (
                            (
                                @sCurrSeatID > 0
                                AND @sNewSeatID > 0
                                AND @sCurrSeatID <> @sNewSeatID
                            )
                            OR
                            (
                                ISNULL(@sCurrTableCodeIn, '') <> ''
                                AND ISNULL(@sNewTableCodeIn, '') <> ISNULL(@sCurrTableCodeIn, '')
                            )
                        )
                        AND @sCurrCustWinLossRID > 0
                BEGIN -- 轉枱/轉座
                    --RAISERROR (
                    --		'b',
                    --		11,
                    --		1
                    --		)
                    --DELETE cwd
                    --FROM [dbo].[eCustWinLossDtl] cwd
                    --INNER JOIN #sSetCustWinLossTranDataSet tmp
                    --	ON tmp.wRowNum = @sLoopStart
                    --		AND cwd.wCustWinLossTranRID = tmp.RowID

                    --SET @pErrMsg = CAST((SELECT cwd.wSeatID
                    --		FROM #sSetCustWinLossTranDataSet tmp
                    --		WHERE tmp.wRowNum = @sLoopStart) AS nvarchar)
                    --RAISERROR(@pErrMsg, 11,1)

                    UPDATE cwd
                    SET cwd.wSeatID =
                        (
                            SELECT tmp.wSeatID
                            FROM #sSetCustWinLossTranDataSet tmp
                            WHERE tmp.wRowNum = @sLoopStart
                        ),
                        cwd.wTableCodeIn =
                        (
                            SELECT tmp.wTableCodeIn
                            FROM #sSetCustWinLossTranDataSet tmp
                            WHERE tmp.wRowNum = @sLoopStart
                        )
                    FROM #sSetCustWinLossTranDataSet tmp
                        INNER JOIN RollsMary_Offline.dbo.eCustWinLossDtl cwd WITH
                        (NOLOCK)
                            ON cwd.wCustWinLossTranRID = tmp.RowID
                    WHERE tmp.wRowNum = @sLoopStart;

                    SET @sLogTracePrevTime = @sLogTraceCurTime;
                    SET @sLogTraceCurTime = GETDATE();
                    SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                    SET @sLogTraceTime
                        = @sLogTraceTime + N' UPDATE eCustWinLossDtl Line760(End) : '
                          + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                          + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                END;
                ELSE IF ISNULL(@sCurrTableCodeIn, '') <> ''
                        AND ISNULL(@sCurrSeatID, 0) <= 0
                        AND @sNewSeatID > 0
                        AND @sCurrCustWinLossRID > 0
                BEGIN --入座		
                    --RAISERROR (
                    --		'c',
                    --		11,
                    --		1
                    --		)
                    --INSERT INTO dbo.eCustWinLossDtl (
                    --	--RowID - this column value is auto-generated
                    --	wCustWinLossTranRID,
                    --	wTableCodeIn,
                    --	wSeatID,
                    --	wCapital,
                    --	wWinLoss,
                    --	wRolling,
                    --	wUpdBy,
                    --	wUpdDt
                    --	)
                    --SELECT
                    --	--RowID, -- bigint
                    --	RowID, -- bigint
                    --	wTableCodeIn, -- varchar
                    --	wSeatID, -- int
                    --	wCapitalAmt, -- numeric
                    --	wWinLoss, -- numeric
                    --	wRollingAmt, -- numeric
                    --	wUpdBy, -- bigint
                    --	wUpdDt -- datetime2
                    --FROM #sSetCustWinLossTranDataSet tmp
                    --WHERE tmp.wRowNum = @sLoopStart

                    SET @sXMLStr =
                    (
                        SELECT
                            -- RowID - bigint
                            RowID AS wCustWinLossTranRID, -- wCustWinLossTranRID - bigint
                            wTableCodeIn,                 -- varchar
                            wSeatID,                      -- int
                            wCapitalAmt,                  -- numeric
                            wWinLoss,                     -- numeric
                            wRollingAmt,                  -- numeric
                            wUpdBy,                       -- bigint
                            wUpdDt = @sUpdDt,             -- datetime2
                            RecordState = 'I'
                        FROM #sSetCustWinLossTranDataSet
                        WHERE wRowNum = @sLoopStart
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

                    IF (@sXMLStr <> '')
                    BEGIN
                        EXEC RollsMary.spa.SetCustWinLossDtl_Offline @pXML = @sXMLStr,                         -- xml
                                                           @pMainCompNo = @pMainCompNo,              -- int
                                                           @pNonceToken = @pNonceToken,              -- varchar(64)
                                                           @pOfflineRIDMappingXML = @sRtnXML OUTPUT, -- XML
                                                           @pErrCode = @pErrCode OUTPUT,             -- int
                                                           @pErrMsg = @pErrMsg OUTPUT;               -- nvarchar(200)				    

                        SET @sLogTracePrevTime = @sLogTraceCurTime;
                        SET @sLogTraceCurTime = GETDATE();
                        SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                        SET @sLogTraceTime
                            = @sLogTraceTime + N' SetCustWinLossDtl Line823(End) : '
                              + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100))
                              + N' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                    END;
                END;

                --20171010 客人詳細 新修改
                SET @sXMLStr =
                (
                    SELECT *
                    FROM
                    (
                        SELECT RowID AS wCustWinLossTranRID,
                               wIpadWinLoss AS wWinLoss,
                               wIpadStatus AS wStatus,
                               wIpadEndTime AS wEndTime,
                               wIpadRemark AS wRemark,
                               wIpadCapitalRemark AS wCapitalRemark_IPad,
                               wIpadLeaveRemark AS wLeaveRemark_IPad,
                               wUpdBy AS wUpdBy,
                               @sUpdDt AS wUpdDt
                        FROM #sSetCustWinLossTranDataSet
                        WHERE ISNULL(wIpadStatus, '') <> ''
                              AND wRowNum = @sLoopStart
                    ) AS tempXML
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                IF (@sXMLStr <> '')
                BEGIN
                    EXEC RollsMary.[spa].[SetCustWinLossDtl_Draft_Offline] @sXMLStr,
                                                                 'U',
                                                                 @pMainCompNo,
                                                                 @pNonceToken,
                                                                 0,
                                                                 @sRtnXML OUTPUT, -- XML
                                                                 @pErrCode OUTPUT,
                                                                 @pErrMsg OUTPUT;

                    SET @sLogTracePrevTime = @sLogTraceCurTime;
                    SET @sLogTraceCurTime = GETDATE();
                    SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                    SET @sLogTraceTime
                        = @sLogTraceTime + N' SetCustWinLossDtl_Draft Line859(End) : '
                          + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                          + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                END;

            END;
            ELSE IF @pActionType = 'D'
            BEGIN
                DECLARE @sFollowStaffXMLStr XML,
                        @sRtnRowID BIGINT;
                SET @sFollowStaffXMLStr =
                (
                    SELECT *
                    FROM
                    (
                        SELECT ecwls.RowID AS RowID,
                               ecwls.wCustWinLossTranRID AS wCustWinLossTranRID,
                               ecwls.wOperateTranDtlRID AS wOperateTranDtlRID,
                               ecwls.wFollowBy AS wFollowBy,
                               ecwls.wStartDt AS wStartDt,
                               ecwls.wEndDt AS wEndDt,
                               'D' AS wStatus,
                               ecwls.wUpdDt AS wUpdDt,
                               ecwls.wAuthBy AS wAuthBy
                        FROM #sSetCustWinLossTranDataSet scwt
                            INNER JOIN RollsMary_Offline.dbo.eCustWinLossStaff ecwls WITH
                            (NOLOCK)
                                ON ecwls.wCustWinLossTranRID = scwt.RowID
                    ) AS tempXML
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC RollsMary.[spa].[SetCustWinLossStaff] @sFollowStaffXMLStr,
                                                 'U',
                                                 @pMainCompNo,
                                                 @pNonceToken,
                                                 @sRtnRowID OUTPUT,
                                                 @pErrCode OUTPUT,
                                                 @pErrMsg OUTPUT;

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' SetCustWinLossStaff Line896(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                --DELETE
                --FROM dbo.eCustWinLossRemark
                --WHERE wCustWinLossTranRID IN (SELECT wCustWinLossTranRID FROM #sSetCustWinLossTranDataSet)

                DELETE cwl
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN [RollsMary_Offline].[dbo].[eCustWinLossRemark] cwl WITH
                    (NOLOCK)
                        ON cwl.wCustWinLossTranRID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart;

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' DELETE eCustWinLossRemark Line909(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                DELETE cwl
                FROM #sSetCustWinLossTranDataSet tmp
                    INNER JOIN [RollsMary_Offline].[dbo].[eCustWinLossTran] cwl WITH
                    (NOLOCK)
                        ON cwl.RowID = tmp.RowID
                WHERE tmp.wRowNum = @sLoopStart;

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' DELETE eCustWinLossTran Line918(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

                --20171010 客人詳細 新修改
                SET @sXMLStr =
                (
                    SELECT *
                    FROM
                    (
                        SELECT RowID AS wCustWinLossTranRID,
                               wIpadWinLoss AS wWinLoss,
                               wIpadStatus AS wStatus,
                               wIpadEndTime AS wEndTime,
                               wIpadRemark AS wRemark,
                               wIpadCapitalRemark AS wCapitalRemark_IPad,
                               wIpadLeaveRemark AS wLeaveRemark_IPad,
                               wUpdBy AS wUpdBy,
                               @sUpdDt AS wUpdDt
                        FROM #sSetCustWinLossTranDataSet
                    ) AS tempXML
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC RollsMary.[spa].[SetCustWinLossDtl_Draft_Offline] @sXMLStr,
                                                             'D',
                                                             @pMainCompNo,
                                                             @pNonceToken,
                                                             0,
                                                             @sRtnXML OUTPUT,
                                                             @pErrCode OUTPUT,
                                                             @pErrMsg OUTPUT;

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' SetCustWinLossDtl_Draft Line949(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time

            END;

            SET @sLoopStart = @sLoopStart + 1;
        END;


        IF @pActionType IN ( 'I', 'U', 'D' )
        BEGIN
            SELECT @sRecCount = COUNT(*)
            FROM #sSetCustWinLossTranDataSet;
            SET @sRuningIndex = 1;
            DECLARE @dSyncUrl AS NVARCHAR(3000);

            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                SET @dSyncUrl = NULL;

                SELECT @dAgentCodeIn = b.wAgentCodeIn,
                       @dXmlRowId = a.RowID,
                       @dDate = a.wDate,
                       @dCompNo = a.wCompNo,
                       @dCageCodeIn = a.wCageCodeIn
                FROM #sSetCustWinLossTranDataSet a
                    INNER JOIN RollsMary.dbo.eRollTran AS b WITH
                    (NOLOCK)
                        ON a.wRollTranNo = b.wTranNo
                WHERE wRowNum = @sRuningIndex;

                SELECT TOP 1
                       @dAgentLineGrp = wLineGrp
                FROM RollsMary.dbo.mAgent WITH
                    (NOLOCK)
                WHERE wAgentCodeIn = @dAgentCodeIn;
                SET @dAgentLineGrp = ISNULL(@dAgentLineGrp, '');

                SELECT TOP 1
                       @dSyncUrl = wValue
                FROM RollsMary.dbo.mSysTable WITH
                    (NOLOCK)
                WHERE wItemCode = 'SYNC_URL_' + CONVERT(VARCHAR(10), @dAgentLineGrp);

                IF @dSyncUrl IS NOT NULL
                BEGIN
                    --EXEC spa.SynRecToOthLineGrp
                    --(
                    /*
							@pCompMainNo	 = @pMainCompNo,
							@pTableName		 = 'eChipTran',
							@pRowId			 = @dXmlRowId,
							@pActionType	 = @pActionType, -- I/U/D
							@pAgentLineGrp	 = @dAgentLineGrp,
							@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
							@pIsPostNow		 = 0,
							@pErrCode		 = @pErrCode OUTPUT,
							@pErrMsg		 = @pErrMsg OUTPUT
							*/
                    --)
                    SELECT @vXML =
                    (
                        SELECT @pMainCompNo AS pCompMainNo,
                               'eCustWinLossTran' AS pTableName,
                               @dXmlRowId AS pRowId,
                               @pActionType AS pActionType,
                               @dAgentLineGrp AS pAgentLineGrp,
                               'DEFAULT' AS pSyncType,
                               0 AS pIsPostNow
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

                    EXEC RollsMary.[spa].[SetQueProcs] 'SYOTHGRP',
                                             @vXML,
                                             @pErrCode OUTPUT,
                                             @pErrMsg OUTPUT;

                    SET @sLogTracePrevTime = @sLogTraceCurTime;
                    SET @sLogTraceCurTime = GETDATE();
                    SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                    SET @sLogTraceTime
                        = @sLogTraceTime + N' SetQueProcs Line1007(End) : '
                          + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                          + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time
                END;

                SET @sRuningIndex = @sRuningIndex + 1;

                -- Recal Day staging table
                --2018-03-16 14:50 CALL UTIL.RecalAgentBalRollingDay改為Queue
                EXEC RollsMary.spa.SetQueProcsRecalRollDay @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
                                                 @pFmDate = @dDate,             -- date
                                                 @pToDate = @dDate,             -- date
                                                 @pCompNo = @dCompNo,           -- int
                                                 @pCageCodeIn = @dCageCodeIn;   -- varchar(14)

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' SetQueProcsRecalRollDay Line1022(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time
            /*
					2018-03-16 14:50 改為Queue
					 EXEC util.RecalAgentBalRollingDay @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
						@pFmDate = @dDate, -- date
						@pToDate = @dDate, -- date
						@pCompNo = @dCompNo, -- int
						@pCageCodeIn = @dCageCodeIn, -- varchar(14)
						@pPreview = 'N', -- varchar(1)
						@pUpdate = 'Y' -- varchar(1)
					*/
            END;
            IF @pErrCode <> 0
                RAISERROR(@pErrMsg, 16, 1);

            ------------Task #35630 日誌log2017年7月26日 begin-----------------
            SET @sOperationType = (CASE
                                       WHEN @pActionType = 'I' THEN
                                           '18'
                                       WHEN @pActionType = 'D' THEN
                                           '17'
                                       ELSE
                                           ''
                                   END
                                  ); --IIF(@pActionType = 'D','17','');

            SELECT @sTableFollowBy = wFollowBy
            FROM RollsMary.dbo.eCustWinLossTableStaff WITH
                (NOLOCK)
            WHERE wTableRID IN
                  (
                      SELECT CAST(wTableCodeIn AS BIGINT)FROM #sSetCustWinLossTranDataSet
                  )
                  AND wStatus = 'O';

            IF @pActionType = 'I'
               OR @pActionType = 'D'
            BEGIN
                SET @sXMLStr =
                (
                    SELECT tempXML.RowID AS wCustWinLossTranRID,
                           @sOperationType AS wOperationType,
                           tempXML.wCustomerRid,
                           tempXML.wAgentStaffName,
                           tempXML.wAgentNickName,
                           tempXML.wTableCodeIn,
                           tempXML.wSeatType,
                           tempXML.wSeatID,
                           tempXML.wOccupiedTable,
                           tempXML.wCapitalRemark,
                           tempXML.wLeaveRemark,
                           tempXML.wCustRemark,
                           tempXML.wLikeRemark,
                           tempXML.wOperateType,
                           tempXML.wPlayType,
                           tempXML.wStatus,
                           @sTableFollowBy AS wTableFollowBy,
                           tempXML.wIpadWinLoss AS wWinLoss_IPad,
                           tempXML.wIpadStatus AS wStatus_IPad,
                           tempXML.wIpadEndTime AS wEndTime_IPad,
                           tempXML.wIpadRemark AS wRemark_IPad,
                           tempXML.wIpadCapitalRemark AS wCapitalRemark_IPad,
                           tempXML.wIpadLeaveRemark AS wLeaveRemark_IPad,
                           tempXML.wMDAgentType,
                           tempXML.wUpdBy,
                           @sUpdDt AS wUpdDt,
                           ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
                           ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
                           tempXML.wRemark,
                           tempXML.wRealStartTime AS wStartTime,
                           tempXML.wRealEndTime AS wEndTime,
                           tempXML.wCurrCode,
                           tempXML.wWinLoss,
                           tempXML.wRollingAmt,
                           ert.wRefNoBPlay AS wRefNoBPlay,
                           tempXML.wCustName,
                           tempXML.wOpenSMSStatus
                    FROM #sSetCustWinLossTranDataSet AS tempXML
                        LEFT JOIN RollsMary.dbo.eRollTran AS ert WITH
                        (NOLOCK)
                            ON ert.wTranNo = tempXML.wRollTranNo
                        LEFT JOIN RollsMary.dbo.eBPlayTran AS ebpt WITH
                        (NOLOCK)
                            ON ebpt.wRefNo = ert.wRefNoBPlay
                        LEFT JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta WITH
                        (NOLOCK)
                            ON ebpta.wAgentCodeIn = ert.wAgentCodeIn
                               AND ebpta.wBPlayTranRID = ebpt.RowID
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                EXEC RollsMary.spa.SetCustWinLossTranLog @pXML = @sXMLStr,             -- xml
                                               @pActionType = 'I',           -- char(1)
                                               @pMainCompNo = @pMainCompNo,  -- int
                                               @pNonceToken = @pNonceToken,  -- varchar(64)
                                               @pErrCode = @pErrCode OUTPUT, -- int
                                               @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

                SET @sLogTracePrevTime = @sLogTraceCurTime;
                SET @sLogTraceCurTime = GETDATE();
                SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
                SET @sLogTraceTime
                    = @sLogTraceTime + N' SetCustWinLossTranLog Line1100(End) : '
                      + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)) + N' , Duration (s):'
                      + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10); -- trace time
            END;
            ELSE
            BEGIN
                SET @sOldXMLStr =
                (
                    SELECT tempXML.RowID AS wCustWinLossTranRID,
                           tempXML.wCustomerRid,
                           tempXML.wAgentStaffName,
                           tempXML.wAgentNickName,
                           tempXML.wTableCodeIn,
                           tempXML.wSeatType,
                           tempXML.wSeatID,
                           tempXML.wOccupiedTable,
                           tempXML.wCapitalRemark,
                           tempXML.wLeaveRemark,
                           tempXML.wCustRemark,
                           tempXML.wLikeRemark,
                           tempXML.wOperateType,
                           tempXML.wPlayType,
                           tempXML.wStatus,
                           @sTableFollowBy AS wTableFollowBy,
                           tempXML.wIpadWinLoss AS wWinLoss_IPad,
                           tempXML.wIpadStatus AS wStatus_IPad,
                           tempXML.wIpadEndTime AS wEndTime_IPad,
                           tempXML.wIpadRemark AS wRemark_IPad,
                           tempXML.wIpadCapitalRemark AS wCapitalRemark_IPad,
                           tempXML.wIpadLeaveRemark AS wLeaveRemark_IPad,
                           tempXML.wMDAgentType,
                           tempXML.wUpdBy,
                           @sUpdDt AS wUpdDt,
                           ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
                           ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
                           tempXML.wRemark,
                           tempXML.wStartTime,
                           tempXML.wEndTime,
                           tempXML.wCurrCode,
                           tempXML.wWinLoss,
                           tempXML.wRollingAmt,
                           ert.wRefNoBPlay AS wRefNoBPlay,
                           tempXML.wCustName,
                           tempXML.wOpenSMSStatus
                    FROM @sOrgCustWinLossTranData AS tempXML
                        LEFT JOIN RollsMary.dbo.eRollTran AS ert WITH
                        (NOLOCK)
                            ON ert.wTranNo = tempXML.wRollTranNo
                        LEFT JOIN RollsMary.dbo.eBPlayTran AS ebpt WITH
                        (NOLOCK)
                            ON ebpt.wRefNo = ert.wRefNoBPlay
                        LEFT JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta WITH
                        (NOLOCK)
                            ON ebpta.wAgentCodeIn = ert.wAgentCodeIn
                               AND ebpta.wBPlayTranRID = ebpt.RowID
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                SET @sXMLStr =
                (
                    SELECT tempXML.RowID AS wCustWinLossTranRID,
                           tempXML.wCustomerRid,
                           tempXML.wAgentStaffName,
                           tempXML.wAgentNickName,
                           tempXML.wTableCodeIn,
                           tempXML.wSeatType,
                           tempXML.wSeatID,
                           tempXML.wOccupiedTable,
                           tempXML.wCapitalRemark,
                           tempXML.wLeaveRemark,
                           tempXML.wCustRemark,
                           tempXML.wLikeRemark,
                           tempXML.wOperateType,
                           tempXML.wPlayType,
                           tempXML.wStatus,
                           @sTableFollowBy AS wTableFollowBy,
                           tempXML.wIpadWinLoss AS wWinLoss_IPad,
                           tempXML.wIpadStatus AS wStatus_IPad,
                           tempXML.wIpadEndTime AS wEndTime_IPad,
                           tempXML.wIpadRemark AS wRemark_IPad,
                           tempXML.wIpadCapitalRemark AS wCapitalRemark_IPad,
                           tempXML.wIpadLeaveRemark AS wLeaveRemark_IPad,
                           tempXML.wMDAgentType,
                           tempXML.wUpdBy,
                           @sUpdDt AS wUpdDt,
                           ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
                           ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
                           tempXML.wRemark,
                           tempXML.wRealStartTime AS wStartTime,
                           tempXML.wRealEndTime AS wEndTime,
                           tempXML.wCurrCode,
                           tempXML.wWinLoss,
                           tempXML.wRollingAmt,
                           ert.wRefNoBPlay AS wRefNoBPlay,
                           tempXML.wCustName,
                           tempXML.wOpenSMSStatus
                    FROM #sSetCustWinLossTranDataSet AS tempXML
                        LEFT JOIN RollsMary.dbo.eRollTran AS ert WITH
                        (NOLOCK)
                            ON ert.wTranNo = tempXML.wRollTranNo
                        LEFT JOIN RollsMary.dbo.eBPlayTran AS ebpt WITH
                        (NOLOCK)
                            ON ebpt.wRefNo = ert.wRefNoBPlay
                        LEFT JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta WITH
                        (NOLOCK)
                            ON ebpta.wAgentCodeIn = ert.wAgentCodeIn
                               AND ebpta.wBPlayTranRID = ebpt.RowID
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                --EXEC [spa].[ProcessCustWinLossTranLog]
                -- @pXML = @sXMLStr, -- xml
                -- @pOldXML = @sOldXMLStr,
                -- @pActionType = 'I', -- char(1)
                -- @pMainCompNo = @pMainCompNo, -- int
                -- @pNonceToken = @pNonceToken, -- varchar(64)
                -- @pRtnRowID	= 0,
                -- @pErrCode = @pErrCode OUTPUT, -- int
                -- @pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)

                SELECT @vXML =
                (
                    SELECT @sXMLStr AS wXML,
                           @sOldXMLStr AS wOldXML,
                           'I' AS wActionType,
                           @pMainCompNo AS wMainCompNo,
                           @pNonceToken AS wNonceToken,
                           0 AS wRtnRowID
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC RollsMary.[spa].[SetQueProcs] 'PROSSCUSTWINLOSSTRANLOG',
                                         @vXML,
                                         @pErrCode OUTPUT,
                                         @pErrMsg OUTPUT;
            END;

        ------------Task #35630 日誌log2017年7月26日 end-----------------

        END;

        -- Start Offline Tran Dtl Row Mapping Output 20180424
        IF (@pActionType = 'I')
        BEGIN
            SET @pOfflineRIDMappingXML =
            (
                SELECT sdsorm.RowID,
                       sdsorm.wHeadTranDtlRID,
					   sdsorm.wTailTranDtlRID,
                       sdsorm.wTableName,
                       sdsorm.wOfflineRID,
                       sdsorm.wMappingStr,
                       sdsorm.wOnlineRID,
                       sdsorm.wIsDeleted
                FROM #sDataSet_OfflineRIDMapping sdsorm
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END;
        -- End Offline Tran Dtl Row Mapping Output 20180424
	
        --Log SP Execution
        SELECT @spLogXml =
        (
            SELECT @tmpGuid AS wGuid,
                   @sRowID AS wReferRid,
                   dbo.fnUTC8Now() AS wExecDateTime,
                   @currSPName AS wSPName,
                   'End of ' + @currSPName AS wRemark,
                   @spLogUpdDt AS wUpdDt,
                   @spLogUpdBy AS wUpdBy,
                   'I' AS RecordState
            FOR XML RAW('Record'), ROOT('DataSet')
        );
        EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml,
                                       @pMainCompNo,
                                       'N',
                                       @pErrCode OUTPUT,
                                       @pErrMsg OUTPUT;
        --End Log Sp Execution

        -- Return RowID affected
        --SELECT RowID = RowID
        --FROM #sSetCustWinLossTranDataSet
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;

        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;
        -- Write Log
        EXEC RollsMary.spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    /* Trace Time */
    SET @sLogTracePrevTime = @sLogStartTime;
    SET @sLogTraceCurTime = GETDATE();
    SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
    SET @sLogTraceTime
        = N'Total Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15))
          + (CASE
                 WHEN @sLogTraceBeginTranTime IS NOT NULL THEN
                     ' , Update Duration (s):'
                     + CAST((DATEDIFF(ms, @sLogTraceBeginTranTime, @sLogTraceCurTime) * 0.001) AS VARCHAR(15))
                 ELSE
                     ''
             END
            ) + CHAR(13) + CHAR(10) + @sLogTraceTime + N' resultHandle : '
          + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime, 121) AS VARCHAR(100)); -- trace time
    BEGIN TRY
        IF @sLogTraceDuration > 10
        BEGIN
            EXEC RollsMary.spa.RmTempDb_WriteLog 0,
                                       0,
                                       N'spa.SetCustWinLossTran',
                                       @sLogTraceTime,
                                       @sLogRtnCode OUTPUT,
                                       @sLogErrMsg OUTPUT;
        END;
    END TRY
    BEGIN CATCH
    END CATCH;
    
    IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
        DROP TABLE #sDataSet_OfflineRIDMapping;
END;






GO
