SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineTranDtlMapping]
(
    @pXML XML,
    @pCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sThisTableName VARCHAR(50) = 'eOfflineTranDtlMapping',
            @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sRecCount INT = 0,
            @sRunningIndex INT = 1,
            @sRowID BIGINT = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
           *
    INTO #sDataSet_SetOfflineTranDtlMapping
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
            wIsDeleted CHAR(1),
            RecordState VARCHAR(1)
        );
    BEGIN TRY
		IF EXISTS( SELECT	1
					FROM	dbo.eOfflineTranDtlMapping eotdm
					INNER JOIN #sDataSet_SetOfflineTranDtlMapping sdssotdm ON eotdm.RowID = sdssotdm.RowID
					WHERE sdssotdm.RowID > 0
					AND sdssotdm.RecordState = 'I' )
		BEGIN
			;
			THROW 50001, 'Data is duplicated', 1;
		END;

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineTranDtlMapping
            WHERE RecordState = 'I'
        )
        BEGIN
            -- Set RowID by Sequence
            --UPDATE  #sDataSet_SetOfflineTranDtlMapping
            --SET     RowID = 0
            --WHERE   RecordState = 'I';

            SELECT @sRecCount = COUNT(*)
            FROM #sDataSet_SetOfflineTranDtlMapping;

            WHILE @sRunningIndex <= @sRecCount
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM #sDataSet_SetOfflineTranDtlMapping
                    WHERE RecordState = 'I'
                          AND wRowNum = @sRunningIndex
                          AND RowID = 0
                )
                BEGIN
                    -- ReadOnly login cannot select sequence
                    EXEC RollsMary_Offline.spa.GetRowID @pCompNo,
                                                        @sThisTableName,
                                                        @sRowID OUTPUT;
                    UPDATE #sDataSet_SetOfflineTranDtlMapping
                    SET RowID = @sRowID
                    WHERE wRowNum = @sRunningIndex;
                END;
                SET @sRunningIndex = @sRunningIndex + 1;
            END;

            INSERT INTO [dbo].[eOfflineTranDtlMapping]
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
                   wMappingStr,
                   wOnlineRID,
                   wIsDeleted
            FROM #sDataSet_SetOfflineTranDtlMapping
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineTranDtlMapping
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE otdm_t
            SET wHeadTranDtlRID = tmp.wHeadTranDtlRID,
				wTailTranDtlRID = tmp.wTailTranDtlRID,
                wTableName = tmp.wTableName,
                wOfflineRID = tmp.wOfflineRID,
                wMappingStr = tmp.wMappingStr,
                wOnlineRID = tmp.wOnlineRID,
                wIsDeleted = tmp.wIsDeleted
            FROM [dbo].[eOfflineTranDtlMapping] otdm_t
                INNER JOIN #sDataSet_SetOfflineTranDtlMapping tmp
                    ON otdm_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U';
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

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_SetOfflineTranDtlMapping') IS NOT NULL
        DROP TABLE #sDataSet_SetOfflineTranDtlMapping;
END;



GO
