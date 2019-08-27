SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[ClearRollsMary_Offline]
(
    @pCompNo INT,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sBeginTranCount INT = 0,
            @sSqlStr NVARCHAR(MAX),
            @sNow DATETIME2 = RollsMary.dbo.fnUTC8Now(),
            @sLogXML XML,
			@sIsHQ CHAR(1);

    BEGIN TRY

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

	--Cannot perform ClearRollsMary_Offline in HQ
	IF EXISTS(SELECT 1 FROM RollsMary.dbo.mIIS WHERE wMaster = 'Y' AND wSlave = 'N' AND wHQ = 'Y')
	BEGIN
		RAISERROR('Cannot perform ClearRollsMary_Offline in HQ', 16, 1);
	END;

	IF EXISTS(SELECT 1 FROM RollsMary_Offline.dbo.eOfflineTranDtl roeotd LEFT JOIN RollsMary.dbo.eOfflineTranDtl reotd ON reotd.RowID = roeotd.RowID WHERE reotd.RowID IS NULL OR reotd.wStatus = 'O')
		OR EXISTS(	SELECT 1
					FROM RollsMary_Offline.dbo.eOfflineTranDtlMapping roeotdm
					LEFT JOIN RollsMary.dbo.eOfflineTranDtlMapping reotdm ON reotdm.RowID = roeotdm.RowID
					LEFT JOIN RollsMary.dbo.eOfflineTranDtl reotd ON reotd.RowID = roeotdm.wTailTranDtlRID
					WHERE reotdm.RowID IS NULL 
					OR reotd.RowID IS NULL
					OR reotdm.wOnlineRID = 0
					OR reotd.wStatus = 'O')
	BEGIN
		RAISERROR('Replication is not finished. Rows cannot be completed deleted', 16, 1);
	END;

    DECLARE @sTblToBeDeleted TABLE
    (
        [name] NVARCHAR(128),
        [rows] CHAR(20),
        [reserved] VARCHAR(18),
        [data] VARCHAR(18),
        [index_size] VARCHAR(18),
        [unused] VARCHAR(18)
    );

    DECLARE @sSqlToBeDeleted TABLE
    (
        wSqlStr NVARCHAR(MAX),
        wSeqNo INT
    );

    -- Get all tables
    INSERT INTO @sTblToBeDeleted
    (
        [name],
        [rows],
        [reserved],
        [data],
        [index_size],
        [unused]
    )
    EXEC RollsMary_Offline.sys.sp_MSforeachtable @command1 = "EXEC RollsMary_Offline.sys.sp_spaceused '?'";

    -- Excluded empty tables
    DELETE FROM @sTblToBeDeleted
    WHERE [rows] = 0;

    -- Excluded some tables not to be deleted
    DELETE FROM @sTblToBeDeleted
    WHERE [name] IN ( 'mSeqNo', 'mIIS', 'mIISComp', 'eOfflineTranBatch', 'eOfflineTran', 'eOfflineTranDtl',
                      'eOfflineTranDtlMapping', 'mOfflineStep', 'eOfflineStepLog', 'eOfflineStepLogDtl', 'eOfflineOA'
                    );

    -- Excluded tables that are already recorded
    WITH cteOfflineTranDtlMapping
    AS (SELECT DISTINCT
               wTableName AS [name]
        FROM RollsMary_Offline.dbo.eOfflineTranDtlMapping roeotdm)
    DELETE tbl
    FROM @sTblToBeDeleted tbl
        INNER JOIN cteOfflineTranDtlMapping map
            ON tbl.[name] = map.[name];

    -- Combine all sql statements needed to be executed
    WITH cteData
    AS (
       --Mapping detail can be different because of any update performed after sync
       --wTailTranDtlRID is changed to last transaction of updating the row
       --wIsDeleted is changed to 'N' if any update performed 
       SELECT N'DELETE FROM RollsMary_Offline.dbo.' + reotdm.wTableName + ' WHERE RowID = '
              + CAST(reotdm.wOfflineRID AS NVARCHAR) AS [sqlStr],
              0 AS [seqNo]
       FROM RollsMary_Offline.dbo.eOfflineTranDtlMapping roeotdm
           INNER JOIN RollsMary.dbo.eOfflineTranDtlMapping reotdm
               ON reotdm.RowID = roeotdm.RowID
           INNER JOIN RollsMary.dbo.eOfflineTranDtl roeotd
               ON roeotd.RowID = roeotdm.wTailTranDtlRID
       WHERE roeotdm.wIsDeleted = 'Y'
			 OR roeotd.wStatus = 'C' -- second, in case of any following update, last transactions of rows have been ever performed in HQ

       UNION ALL

       --Make sure all mapping done before deleting other unrecorded rows
       SELECT N'TRUNCATE TABLE RollsMary_Offline.dbo.' + tbl.[name] AS [sqlStr],
              1 AS [seqNo]
       FROM @sTblToBeDeleted tbl)
    INSERT INTO @sSqlToBeDeleted
    (
        wSqlStr,
        wSeqNo
    )
    SELECT [sqlStr],
           [seqNo]
    FROM cteData;

    SET @sLogXML =
    (
        SELECT 0 AS RowID,
               @sNow AS wDateTime,
               wSqlStr AS wActionDesc,
               'I' AS RecordState
        FROM @sSqlToBeDeleted
        FOR XML RAW('Record'), ROOT('DataSet')
    );

        -- Execute all Delete/Truncate statements
        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT wSqlStr
        FROM @sSqlToBeDeleted
        ORDER BY wSeqNo;

        OPEN vRecCursor;
        FETCH NEXT FROM vRecCursor
        INTO @sSqlStr;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC sp_executesql @sSqlStr;

            FETCH NEXT FROM vRecCursor
            INTO @sSqlStr;
        END;
        CLOSE vRecCursor;
        DEALLOCATE vRecCursor;

        --Log down all Delete/Truncate statements
        EXEC [RollsMary_Offline].[spa].[SetOfflineClearLog] @sLogXML,
                                                            @pCompNo,
                                                            @pTestMode,
                                                            '',
                                                            'N',
                                                            @pErrCode OUTPUT,
                                                            @pErrMsg OUTPUT;

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

		IF @pTestMode = 1
		BEGIN
			SELECT wSqlStr FROM @sSqlToBeDeleted ORDER BY wSeqNo;
		END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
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

        SET @sErrorNum = ERROR_NUMBER();
        SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 70001;
        END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate != 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pCompNo,
                                   @pCompNo,
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;

    END CATCH;
END;
GO
