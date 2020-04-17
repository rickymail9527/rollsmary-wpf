SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineInfo]
    @pMainCompNo INT,
    @pCageCodeIn VARCHAR(14),
    @pType VARCHAR(30),
    @pSPName VARCHAR(50),
    @pGuid VARCHAR(30),
    @pParamJSON NVARCHAR(MAX),
    @pParamUpdate NVARCHAR(MAX),
    @pIsSkipBatchNTran CHAR(1) = 'N',
    @pOfflineRIDMappingXML XML,
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT,
    @pOfflineTranRID BIGINT = 0 OUTPUT,
    @pOfflineTranMaxSeq INT = 0 OUTPUT
AS
BEGIN
    DECLARE @sBeginTranCount INT,
            @sIsOnline CHAR(1),
            @sLastOfflineDateTime DATETIME2,
            @sCageCodeIn VARCHAR(14),
            @sDtlType VARCHAR(50),
            @sSPName VARCHAR(50),
            @sBatchID BIGINT,
            @sTranDtlRID BIGINT,
            @sDocHandle INT,
            @sBatchXML XML,
            @sTranXML XML,
            @sTranDtlXML XML,
            @sMapXML XML;

    --result set
    --DECLARE @sReturnRowID TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sReturnRowID; RETURN
    --end result 

    CREATE TABLE #sDataSet_OfflineRIDMapping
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

    SET @pMainCompNo = ISNULL(@pMainCompNo, 0);
    SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');
    SET @pType = ISNULL(@pType, '');
    SET @pSPName = ISNULL(@pSPName, '');
    SET @pGuid = ISNULL(@pGuid, '');
    SET @pParamJSON = ISNULL(@pParamJSON, '');
    SET @pParamUpdate = ISNULL(@pParamUpdate, '');
    SET @pIsSkipBatchNTran = ISNULL(@pIsSkipBatchNTran, 'N');
    SET @sDtlType = UPPER(@pType + '-' + @pSPName);
    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0,
           @pErrMsg = '';

    BEGIN TRY
        --Check Offline Status
        ;
        SELECT @sIsOnline = func.wIsOnline,
               @sLastOfflineDateTime = func.wOfflineDateTime,
               @sBatchID = func.wBatchID
        FROM RollsMary.dbo.fnGetOfflineStatus() func;

        IF @sIsOnline = 'N'
        BEGIN
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            IF @pIsSkipBatchNTran = 'N'
            BEGIN
                --If Batch ID is missed, it will created a new one.
                --SetOfflineTranBatch
                ;
                IF @sBatchID IS NULL
                BEGIN
                    SET @sBatchXML =
                    (
                        SELECT 0 AS RowID,
                               'O' AS wStatus,
                               @sLastOfflineDateTime AS wOfflineDateTime,
                               NULL AS wStartSyncDateTime,
                               NULL AS wLastSyncDateTime,
                               'I' AS RecordState
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

                    EXEC [spa].[SetOfflineTranBatch] @sBatchXML,
                                                     @pMainCompNo,
                                                     0,
                                                     @sBatchID OUT,
                                                     @pErrCode OUT,
                                                     @pErrMsg OUT;

                    IF @pErrCode > 0
                    BEGIN
                        RAISERROR(@pErrMsg, 16, 1);
                    END;
                END;


                --Add an offline Transaction
                --SetOfflineTran
                ;
                SET @sTranXML =
                (
                    SELECT 0 AS RowID,
                           @pMainCompNo AS wCompNo,
                           @pCageCodeIn AS wCageCodeIn,
                           dbo.fnUTC8Now() AS wCurDateTime,
                           @sBatchID AS wBatchID,
                           @pType AS wType,
                           'O' AS wStatus,
                           @pGuid AS wGuid,
                           'N' AS wIsCompletedTran,
                           'I' AS RecordState
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC [spa].[SetOfflineTran] @sTranXML,
                                            @pMainCompNo,
                                            0,
                                            @pOfflineTranRID OUT,
                                            @pErrCode OUT,
                                            @pErrMsg OUT;

                IF @pErrCode > 0
                BEGIN
                    RAISERROR(@pErrMsg, 16, 1);
                END;

                SET @pOfflineTranMaxSeq = 1;
            END;

            IF @pOfflineTranRID > 0
               AND @pOfflineTranMaxSeq > 0
            BEGIN
                --Update OfflineTran yet finished
                UPDATE dbo.eOfflineTran
                SET wIsCompletedTran = 'N'
                WHERE RowID = @pOfflineTranRID;

                --Add an offline transaction detail(Step)
                --SetOfflineTranDtl
                ;
                SET @sTranDtlXML =
                (
                    SELECT 0 AS RowID,
                           @pOfflineTranRID AS wTranRID,
                           @sDtlType AS wType,
                           @pParamJSON AS wParams,
                           @pParamUpdate AS wParamsUpdate,
                           @pOfflineTranMaxSeq AS wSeq,
                           'O' AS wStatus,
                           '' AS wRemark,
                           'I' AS RecordState
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC [spa].[SetOfflineTranDtl] @sTranDtlXML,
                                               @pMainCompNo,
                                               0,
                                               @sTranDtlRID OUT,
                                               @pErrCode OUT,
                                               @pErrMsg OUT;

                IF @pErrCode > 0
                BEGIN
                    RAISERROR(@pErrMsg, 16, 1);
                END;

                IF @sTranDtlRID > 0
                BEGIN
                    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pOfflineRIDMappingXML;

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
						   wMappingStr,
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

					--Set wIsDeleted = 'N' if there exist a record already
					SET @sMapXML = 
					(
						SELECT	IIF(eotdm.RowID IS NOT NULL, eotdm.RowID, ds.RowID) AS RowID,
								IIF(eotdm.RowID IS NOT NULL, eotdm.wHeadTranDtlRID, @sTranDtlRID) AS wHeadTranDtlRID,
								@sTranDtlRID AS wTailTranDtlRID,
								ds.wTableName AS wTableName,
								ds.wOfflineRID AS wOfflineRID,
								ISNULL(IIF(eotdm.RowID IS NOT NULL, eotdm.wMappingStr, ds.wMappingStr), '') AS wMappingStr,
								IIF(eotdm.RowID IS NOT NULL, eotdm.wOnlineRID, ds.wOnlineRID) AS wOnlineRID,
								IIF(eotdm.RowID IS NOT NULL, 'N', ds.wIsDeleted) AS wIsDeleted,
								IIF(eotdm.RowID IS NOT NULL, 'U', 'I') AS RecordState
						FROM #sDataSet_OfflineRIDMapping ds
						LEFT JOIN dbo.eOfflineTranDtlMapping eotdm ON ds.wTableName = eotdm.wTableName AND ds.wOfflineRID = eotdm.wOfflineRID
						FOR XML RAW('Record'), ROOT('DataSet')
					);

					EXECUTE [spa].[SetOfflineTranDtlMapping] @sMapXML,
															 @pMainCompNo,
															 0,
															 @pErrCode OUTPUT,
															 @pErrMsg OUTPUT;

					IF @pErrCode > 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;

					EXEC sp_xml_removedocument @sDocHandle;
                END;
            END;

            IF @sBeginTranCount = 0
               AND @@trancount > 0
            BEGIN
                COMMIT;
            END;

            --Return Offline Tran ID && Seq for later use e.g. SMS			 
            SELECT @pOfflineTranMaxSeq = MAX(eotd.wSeq)
            FROM dbo.eOfflineTranDtl eotd
            WHERE eotd.wTranRID = @pOfflineTranRID;

            SET @pOfflineTranMaxSeq = ISNULL(@pOfflineTranMaxSeq, 0);

            IF @pOfflineTranRID > 0
            BEGIN
                SET @pOfflineTranMaxSeq = @pOfflineTranMaxSeq + 1;
            END;

			RETURN;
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
        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
        DROP TABLE #sDataSet_OfflineRIDMapping;
END;
GO
