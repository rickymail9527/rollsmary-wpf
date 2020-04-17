SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetShiftCut_PLACE_Offline_Sync]
(
    @pCompNo INT,
    @pCageCodeIn VARCHAR(14),
    @pUpdBy BIGINT,
    @pNonceToken VARCHAR(64),
    @pParamUpdateXML XML,
    @pOfflineDtlRID BIGINT,
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sBeginTranCount INT = 0;
    DECLARE @sUTCTime DATETIME2 = DATEADD(HOUR, 8, SYSUTCDATETIME());
    DECLARE @sShiftDate DATETIME2 = DATEADD(DAY, DATEDIFF(DAY, 0, @sUTCTime), 0);
    DECLARE @sStartTime DATETIME2;
    DECLARE @sUpdBy BIGINT;
    DECLARE @sUpdDt DATETIME2;
    --Table Row ID
    DECLARE @sPlaceShiftRID BIGINT;
    DECLARE @sCustWinLossRID BIGINT;
    DECLARE @sLastDateRID BIGINT = 0;
    DECLARE @sTableCodeIn VARCHAR(14);
    DECLARE @sXMLStr NVARCHAR(MAX);
    DECLARE @sLoopStart INT = 1;
    DECLARE @pRtnRowID BIGINT;

    DECLARE @sOfflinePlaceShiftRID BIGINT;

    DECLARE @sDocHandle INT;

    BEGIN TRY
        -->>>>for result set
        --SELECT @sShiftDate AS wShiftDate
        --RETURN;
        --<<<<

        CREATE TABLE #sData_PlaceShiftRID
        (
            RowID BIGINT
        );

        SET @sBeginTranCount = @@trancount;

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pParamUpdateXML;

        SELECT *
        INTO #sDataSet_ParamUpdate
        FROM
            OPENXML(@sDocHandle, 'DataSet/Record', 1)
            WITH
            (
                wTableName VARCHAR(50),
                RowID BIGINT,
                wShiftDateTime DATETIME2,
                wUpdDt DATETIME2
            );

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        EXEC spa.GetRowID @pCompNo, 'ePlaceShift', @sPlaceShiftRID OUTPUT;

        SELECT TOP 1
               @sLastDateRID = eps.RowID
        FROM dbo.ePlaceShift eps
        WHERE eps.wCompNo = @pCompNo
              AND eps.wCageCodeIn = @pCageCodeIn
              AND eps.wComplete = 0
        ORDER BY eps.RowID DESC;

        IF @sLastDateRID > 0
        BEGIN
            UPDATE dbo.ePlaceShift
            SET wComplete = 1 -- smallint
            WHERE RowID = @sLastDateRID;

            SELECT TOP 1
                   @sShiftDate = DATEADD(DAY, 1, eps.wDate)
            FROM dbo.ePlaceShift eps
            WHERE eps.RowID = @sLastDateRID;
        END;
        ELSE
        BEGIN
            SELECT TOP 1
                   @sShiftDate = ISNULL(ecs.wDate, DATEADD(HOUR, 8, SYSUTCDATETIME()))
            FROM dbo.eCompShift ecs
            WHERE ecs.wCageCodeIn = @pCageCodeIn
                  AND ecs.wComplete = 0
                  AND ecs.wLineGrp = '';
        END;

        --Start Alfred Offline Tran Date Sync 20180220
        SELECT TOP 1
               @sOfflinePlaceShiftRID = RowID,
               @sShiftDate = ISNULL(wShiftDateTime, @sShiftDate),
               @sUTCTime = ISNULL(wUpdDt, @sUTCTime)
        FROM #sDataSet_ParamUpdate
        WHERE wTableName = 'ePlaceShift';
        --End Alfred Offline Tran Date Sync 20180220
        ;

        --INSERT INTO dbo.ePlaceShift (
        --	RowID,
        --	wCompNo,
        --	wCageCodeIn,
        --	wDate,
        --	wEndDateTime,
        --	wComplete,
        --	wUpdBy,
        --	wUpdDt
        --	)
        --VALUES (
        --	@sPlaceShiftRID, -- RowID - bigint
        --	@pCompNo, -- wCompNo - int
        --	@pCageCodeIn, -- wCageCodeIn - varchar
        --	@sShiftDate, -- wDate - date
        --	@sUTCTime, -- wEndDateTime - datetime2
        --	0, -- wComplete - smallint
        --	@pUpdBy, -- wUpdBy - bigint
        --	@sUTCTime -- wUpdDt - datetime2
        --	)
        SET @sXMLStr =
        (
            SELECT @sPlaceShiftRID AS RowID,    -- RowID - bigint
                   @pCompNo AS wCompNo,         -- wCompNo - int
                   @pCageCodeIn AS wCageCodeIn, -- wCageCodeIn - varchar
                   @sShiftDate AS wDate,        -- wDate - date
                   @sUTCTime AS wEndDateTime,   -- wEndDateTime - datetime2
                   0 AS wComplete,              -- wComplete - smallint
                   @pUpdBy AS wUpdBy,           -- wUpdBy - bigint
                   @sUTCTime AS wUpdDt          -- wUpdDt - datetime2
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF ISNULL(@sXMLStr, '') <> ''
        BEGIN
            INSERT INTO #sData_PlaceShiftRID
            EXEC spa.SetPlaceShift @sXMLStr,
                                   'I',
                                   @pCompNo,
                                   @pNonceToken,
                                   @pErrCode OUTPUT,
                                   @pErrMsg OUTPUT;

            SELECT TOP 1
                   @sPlaceShiftRID = RowID
            FROM #sData_PlaceShiftRID;
        END;

        SELECT IDENTITY(INT) AS TmpID,
               ecwlt.RowID AS RowID,
               ecwlt.RowID AS NewRowID, -- will replaced by new generated one
               ecwlt.wTableCodeIn AS wTableCodeIn,
               ecwlt.wStartTime AS wStartTime,
               ert.wAgentCodeIn AS wAgentCodeIn,
               ecwlt.wCustName AS wCustName,
               ecwlt.wUpdBy AS wUpdBy,
               ecwlt.wUpdDt AS wUpdDt
        INTO #sCustWinLossRID
        FROM dbo.eCustWinLossTran ecwlt
            INNER JOIN dbo.eRollTran ert WITH
            (NOLOCK)
                ON ecwlt.wRollTranNo = ert.wTranNo
        WHERE ecwlt.wStatus = 'O'
              AND ecwlt.wCageCodeIn = @pCageCodeIn;

        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sCustWinLossRID))
        BEGIN
            EXEC spa.GetRowID @pCompNo, 'eCustWinLossTran', @sCustWinLossRID OUTPUT;

            UPDATE dbo.#sCustWinLossRID
            SET NewRowID = @sCustWinLossRID
            WHERE TmpID = @sLoopStart;

            SET @sLoopStart = @sLoopStart + 1;
        END;

        --SELECT @sTableCodeIn = ecwlt.wTableCodeIn,
        --	@sCustName = wCustName,
        --	@sStartTime = wStartTime,
        --	@sUpdBy = wUpdBy,
        --	@sUpdDt = wUpdDt
        --FROM dbo.eCustWinLossTran ecwlt
        --WHERE RowID = (
        --		SELECT RowID
        --		FROM dbo.#sCustWinLossRID scwlr
        --		WHERE scwlr.TmpID = @sLoopStart
        --		)
        UPDATE ecwlt
        SET ecwlt.wEndTime = @sUTCTime, -- datetime2			   
            ecwlt.wRealEndTime = NULL,  -- datetime2
            ecwlt.wStatus = 'C'         -- char
        FROM dbo.eCustWinLossTran AS ecwlt
            INNER JOIN dbo.#sCustWinLossRID scwlr
                ON ecwlt.RowID = scwlr.RowID;

        SET @sXMLStr =
        (
            SELECT *
            FROM
            (
                SELECT scwlr.NewRowID AS RowID,                                              -- bigint
                       ecwlt.wCompNo AS wCompNo,                                             -- int
                       ecwlt.wCageCodeIn AS wCageCodeIn,                                     -- varchar
                       ecwlt.wRollTranNo AS wRollTranNo,                                     -- varchar
                       @sShiftDate AS wDate,                                                 -- date
                       ecwlt.wCustName AS wCustName,                                         -- nvarchar
                       '<' + ecwlt.wCapitalRemark + '>' AS wCapitalRemark,                   -- nvarchar
                       ecwlt.wLeaveRemark AS wLeaveRemark,                                   -- nvarchar
                       ecwlt.wCustRemark AS wCustRemark,                                     -- nvarchar
                       ecwlt.wLikeRemark AS wLikeRemark,                                     -- nvarchar
                       DATEADD(ms, 1, @sUTCTime) AS wStartTime,                              -- datetime2
                       NULL AS wEndTime,                                                     -- datetime2
                       ecwlt.wWinLoss AS wWinLoss,                                           -- numeric
                       ecwlt.wTableCodeIn AS wTableCodeIn,                                   -- varchar
                       ecwlt.wRealStartTime AS wRealStartTime,                               -- datetime2
                       ecwlt.wRealEndTime AS wRealEndTime,                                   -- datetime2
                       'O' AS wStatus,                                                       -- char
                       ecwlt.wRemark AS wRemark,                                             -- nvarchar
                       ecwlt.wUpdBy AS wUpdBy,                                               -- bigint
                       @sUTCTime AS wUpdDt,                                                  -- datetime2
                       ecwlt.wCapitalAmt AS wCapitalAmt,                                     -- numeric
                       ecwlt.wCustomerRid AS wCustomerRid,                                   -- bigint
                       ecwlt.wRollingAmt AS wRollingAmt,                                     -- numeric
                       ISNULL(ecwlt.wBatchNo, CAST(ecwlt.RowID AS VARCHAR(14))) AS wBatchNo, -- varchar
                       ISNULL(ecwlt.wCurrCode, 'HKD') AS wCurrCode,                          -- char
                       ecwlt.wFxRate AS wFxRate,                                             -- numeric
                       ecwlt.wOperateType AS wOperateType,                                   -- varchar
                       ecwlt.wPlayType AS wPlayType,                                         -- varchar
                       ecwlt.wRouteUsrID AS wRouteUsrID,                                     -- varchar
                       ecwlt.wRouteSessionID AS wRouteSessionID,                             -- varchar
                       ecwlt.wAgentType AS wAgentType,                                       -- varchar
                       CASE
                           WHEN ISNULL(ecwlt.wRelateCustWLTranRID, 0) = 0 THEN
                               ecwlt.RowID
                           ELSE
                               ecwlt.wRelateCustWLTranRID
                       END AS wRelateCustWLTranRID,
                       ecwlt.wPotentialSMS AS wPotentialSMS,
                       ecwlt.wIsShareGame AS wIsShareGame,
                       ecwlt.wIsGambleTableUp AS wIsGambleTableUp,
                       ecwlt.wSMSRemark AS wSMSRemark,
                       ecwlt.wShowSMSRemark AS wShowSMSRemark,
                       ecwld.wSeatID,
                       ecwldd.wWinLoss AS wIpadWinLoss,
                       ecwldd.wStatus AS wIpadStatus,
                       ecwldd.wEndTime AS wIpadEndTime,
                       ecwldd.wRemark AS wIpadRemark
                FROM dbo.eCustWinLossTran AS ecwlt
                    INNER JOIN #sCustWinLossRID AS scwlr
                        ON ecwlt.RowID = scwlr.RowID
                    LEFT JOIN dbo.eCustWinLossDtl ecwld
                        ON ecwld.wCustWinLossTranRID = ecwlt.RowID
                    LEFT JOIN dbo.eCustWinLossDtl_Draft AS ecwldd
                        ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
            ) AS tempXML
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        EXEC spa.SetCustWinLossTran @sXMLStr,
                                    'I',
                                    @pCompNo,
                                    @pNonceToken,
                                    @pErrCode OUTPUT,
                                    @pErrMsg OUTPUT;

        /*Switch Shift update Follow Staff*/
        DECLARE @sFollowStaffXMLStr XML;
        SET @sFollowStaffXMLStr =
        (
            SELECT *
            FROM
            (
                SELECT ecwls.RowID AS RowID,
                       scwlr.NewRowID AS wCustWinLossTranRID,
                       ecwls.wOperateTranDtlRID,
                       ecwls.wFollowBy,
                       ecwls.wStartDt,
                       ecwls.wEndDt,
                       ecwls.wStatus AS wStatus,
                       ecwls.wUpdDt,
                       ecwls.wAuthBy
                FROM dbo.eCustWinLossStaff ecwls
                    INNER JOIN #sCustWinLossRID scwlr
                        ON ecwls.wCustWinLossTranRID = scwlr.RowID
                           AND ecwls.wStatus IN ( 'O', 'P' )
            ) AS tempXML
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        EXEC spa.SetCustWinLossStaff @sFollowStaffXMLStr,
                                     'U',
                                     @pCompNo,
                                     @pNonceToken,
                                     @pRtnRowID OUTPUT,
                                     @pErrCode OUTPUT,
                                     @pErrMsg OUTPUT;

        --SELECT @sAgentCodeIn = wAgentCodeIn
        --FROM dbo.eRollTran ert
        --INNER JOIN dbo.eCustWinLossTran ecwlt
        --	ON ert.wTranNo = ecwlt.wRollTranNo
        UPDATE ett
        SET --wInDateTime = @sStartTime, -- datetime2								    
            ett.wStatus = 'C',                           -- char
            ett.wUpdBy = ISNULL(scwlr.wUpdBy, 0),        -- bigint
            ett.wUpdDt = ISNULL(scwlr.wUpdDt, @sUTCTime) -- datetime2	
        FROM dbo.eTableTran ett
            INNER JOIN dbo.#sCustWinLossRID scwlr
                ON ett.wTableCodeIn = scwlr.wTableCodeIn
                   AND ett.wStatus = 'O'
                   AND ett.wAgentCodeIn = scwlr.wAgentCodeIn
                   AND ett.wCustName = scwlr.wCustName;

        SET @sXMLStr =
        (
            SELECT *
            FROM
            (
                SELECT
                    --0, -- RowID - bigint
                    scwlr.NewRowID AS wCustWinLossTranRID,                    -- wCustWinLossTranRID - bigint
                    ecwlr.wRemarkType AS wRemarkType,                         -- wRemarkType - varchar
                    ecwlr.wAction AS wAction,                                 -- wAction - varchar
                    ecwlr.wAmt AS wAmt,                                       -- wAmt - numeric
                    ecwlr.wAmtType AS wAmtType,                               -- wAmtType - varchar
                    ecwlr.wSeqNo AS wSeqNo,                                   -- wSeqNo - smallint
                    @sUTCTime AS wUpdDt,                                      -- wUpdDt - datetime2
                    ISNULL(ecwlr.wDate, CONVERT(DATE, @sShiftDate)) AS wDate, -- wDate - date
                    ecwlr.wIsAddCapital AS wIsAddCapital,                     -- wIsAddCapital - char
                    'I' AS RecordState,
                    ecwlr.wInputType
                FROM dbo.eCustWinLossRemark AS ecwlr
                    INNER JOIN dbo.#sCustWinLossRID AS scwlr
                        ON ecwlr.wCustWinLossTranRID = scwlr.RowID
            ) AS tempXML
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF ISNULL(@sXMLStr, '') <> ''
        BEGIN
            EXEC spa.SetCustWinLossRemark @sXMLStr,
                                          @pCompNo,
                                          @pNonceToken,
                                          @pErrCode OUTPUT,
                                          @pErrMsg OUTPUT;
        END

        -- Start Update Mapping with Online RID
        ;
        WITH cteData (wTableName, wOnlineRID, wMappingStr)
        AS (
           -- Map copied ePlaceShift
           SELECT 'ePlaceShift' AS wTableName,
                  @sLastDateRID AS wOnlineRID,
                  CAST(@sLastDateRID AS VARCHAR(50)) + 'U' AS wMappingStr
           UNION ALL

           -- Map new ePlaceShift
           SELECT 'ePlaceShift' AS wTableName,
                  @sPlaceShiftRID AS wOnlineRID,
                  CAST(@sOfflinePlaceShiftRID AS VARCHAR(50)) AS wMappingStr
           UNION ALL

           -- Map copied eCustWinLossTran
           SELECT 'eCustWinLossTran' AS wTableName,
                  ecwlt.RowID AS wOnlineRID,
                  CAST(ecwlt.RowID AS VARCHAR(50)) + 'U' AS wMappingStr
		   FROM dbo.eCustWinLossTran ecwlt
				INNER JOIN #sCustWinLossRID scwlr
					ON scwlr.RowID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'C'

           UNION ALL

           -- Map new eCustWinLossTran
           SELECT 'eCustWinLossTran' AS wTableName,
                  ecwlt.RowID AS wOnlineRID,
                  CAST(ecwlt.wRelateCustWLTranRID AS VARCHAR(50)) AS wMappingStr
           FROM dbo.eCustWinLossTran ecwlt
				INNER JOIN #sCustWinLossRID scwlr
					ON scwlr.NewRowID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'O'

           UNION ALL

           -- Map new eCustWinLossDtl
           SELECT 'eCustWinLossDtl' AS wTableName,
                  ecwld.RowID AS wOnlineRID,
                  CAST(ecwlt.wRelateCustWLTranRID AS VARCHAR(50)) + '_' + ecwld.wTableCodeIn + '_' + CAST(ecwld.wSeatID AS VARCHAR(50)) AS wMappingStr
           FROM dbo.eCustWinLossTran ecwlt
			   INNER JOIN #sCustWinLossRID scwlr
					ON scwlr.NewRowID = ecwlt.RowID
               INNER JOIN dbo.eCustWinLossDtl ecwld
                   ON ecwld.wCustWinLossTranRID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'O'

           UNION ALL

           -- Map new eCustWinLossDtl_Draft
           SELECT 'eCustWinLossDtl_Draft' AS wTableName,
                  ecwldd.RowID AS wOnlineRID,
                  CAST(ecwlt.wRelateCustWLTranRID AS VARCHAR(50)) AS wMappingStr
           FROM dbo.eCustWinLossTran ecwlt
			   INNER JOIN #sCustWinLossRID scwlr
					ON scwlr.NewRowID = ecwlt.RowID
               INNER JOIN dbo.eCustWinLossDtl_Draft ecwldd
                   ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'O'

           UNION ALL

           -- Map copied eCustWinLossStaff
           SELECT 'eCustWinLossStaff' AS wTableName,
                  ecwls.RowID AS wOnlineRID,
                  CAST(ecwls.RowID AS VARCHAR(50)) + 'U' AS wMappingStr
           FROM dbo.eCustWinLossStaff ecwls
               INNER JOIN #sCustWinLossRID scwlr
                   ON ecwls.wCustWinLossTranRID = scwlr.NewRowID
           WHERE ecwls.wStatus IN ( 'O', 'P' )

           UNION ALL

           -- Map copied eTableTran
           SELECT 'eTableTran' AS wTableName,
                  ett.RowID AS wOnlineRID,
                  CAST(ett.RowID AS VARCHAR(50)) + 'U' AS wMappingStr
           FROM dbo.eTableTran ett
               INNER JOIN #sCustWinLossRID scwlr
                   ON ett.wTableCodeIn = scwlr.wTableCodeIn
                      AND ett.wStatus = 'C'
                      AND ett.wAgentCodeIn = scwlr.wAgentCodeIn
                      AND ett.wCustName = scwlr.wCustName

           UNION ALL

           -- Map new eCustWinLossRemark
           SELECT 'eCustWinLossRemark' AS wTableName,
                  ecwlr.RowID AS wOnlineRID,
                  CAST(ecwlt.wRelateCustWLTranRID AS VARCHAR(50)) + '_' + ecwlr.wRemarkType + '_' + CAST(ecwlr.wSeqNo AS VARCHAR(50)) AS wMappingStr
           FROM dbo.eCustWinLossTran ecwlt
			   INNER JOIN #sCustWinLossRID scwlr
					ON scwlr.NewRowID = ecwlt.RowID
               INNER JOIN dbo.eCustWinLossRemark ecwlr
                   ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'O'

           UNION ALL

           -- Map new eCustWinLossReading
           SELECT 'eCustWinLossReading' AS wTableName,
                  ecwlr.RowID AS wOnlineRID,
                  CAST(ecwlt.wRelateCustWLTranRID AS VARCHAR(50)) + '_' + CAST(ecwlr.wSeqNo AS VARCHAR(50)) AS wMappingStr
           FROM dbo.eCustWinLossTran ecwlt
			   INNER JOIN #sCustWinLossRID scwlr
					ON scwlr.NewRowID = ecwlt.RowID
               INNER JOIN dbo.eCustWinLossReading ecwlr
                   ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
           WHERE ecwlt.wStatus = 'O')
        UPDATE eotdm
        SET eotdm.wOnlineRID = cd.wOnlineRID
        FROM dbo.eOfflineTranDtlMapping eotdm
            INNER JOIN cteData cd
                ON cd.wTableName = eotdm.wTableName
                   AND cd.wMappingStr = eotdm.wMappingStr
        WHERE wHeadTranDtlRID = @pOfflineDtlRID

        -- End Update Mapping with Online RID
        ;

        --CLOSE vCursor
        --DEALLOCATE vCursor
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

        SELECT @sShiftDate AS wShiftDate;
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
        EXEC spa.WriteErrorLog @pCompNo,
                               @pCageCodeIn,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sCustWinLossRID') IS NOT NULL
        DROP TABLE #sCustWinLossRID;

    IF OBJECT_ID('tempdb..#sDataSet_ParamUpdate') IS NOT NULL
        DROP TABLE #sDataSet_ParamUpdate;

    IF OBJECT_ID('tempdb..##sData_PlaceShiftRID') IS NOT NULL
        DROP TABLE #sData_PlaceShiftRID;
END;

GO
