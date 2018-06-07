SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOnline]
    (
      @pMainCompNo INT ,
      @pStartSyncDateTime DATETIME2 ,
      @pLastSyncDateTime DATETIME2 ,
      @pErrCode INT OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;

     --result set
     --DECLARE @sReturnRowID TABLE (
     --  RowID  BIGINT
     --)     
     --SELECT * FROM @sReturnRowID; RETURN
     --end result 

        DECLARE @pBatchXML XML ,
            @pTranXML XML ,
            @pTranDtlXML XML ,
            @pIISXML XML ,
            @sBeginTranCount INT = 0 ,
            @sTmpRID BIGINT ,
            @sCompNo INT;

        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            SET @pTranDtlXML = ( SELECT eotd.RowID ,
                                        eotd.wTranRID ,
                                        eotd.wType ,
                                        eotd.wParams ,
								eotd.wParamsUpdate ,
                                        eotd.wSeq ,
                                        'C' AS wStatus ,
                                        eotd.wRemark ,
                                        'U' AS RecordState
                                 FROM   dbo.eOfflineTranDtl eotd
                                        INNER JOIN dbo.eOfflineTran eot ON eot.RowID = eotd.wTranRID
                                                              AND eot.wStatus = 'O'
                                                              AND eot.wCompNo = @pMainCompNo
                                 WHERE  eotd.wStatus = 'O'
                               FOR
                                 XML RAW('Record') ,
                                     ROOT('DataSet')
                               );

            EXEC [spa].[SetOfflineTranDtl] @pTranDtlXML, @pMainCompNo, 0, @sTmpRID OUT, @pErrCode OUT, @pErrMsg OUT;

            IF @pErrCode <> 0
                BEGIN
                    RAISERROR(@pErrMsg, @pErrCode, 1);
                END;

            SET @pTranXML = ( SELECT    eot.RowID ,
                                        eot.wCompNo ,
                                        eot.wCageCodeIn ,
                                        eot.wCurDateTime ,
                                        eot.wBatchID ,
                                        eot.wType ,
                                        'C' AS wStatus ,
                                        eot.wGuid ,
								eot.wIsCompletedTran ,
                                        'U' AS RecordState
                              FROM      dbo.eOfflineTran eot
                              WHERE     eot.wStatus = 'O'
                                        AND eot.wCompNo = @pMainCompNo
                            FOR
                              XML RAW('Record') ,
                                  ROOT('DataSet')
                            );

            EXEC [spa].[SetOfflineTran] @pTranXML, @pMainCompNo, 0, @sTmpRID OUT,
                @pErrCode OUT, @pErrMsg OUT;

            IF @pErrCode <> 0
                BEGIN
                    RAISERROR(@pErrMsg, @pErrCode, 1);
                END;

            SET @pBatchXML = ( SELECT   eotb.RowID ,
                                        'C' AS wStatus ,
                                        eotb.wOfflineDateTime ,
                                        @pStartSyncDateTime AS wStartSyncDateTime ,
                                        @pLastSyncDateTime AS wLastSyncDateTime ,
                                        'U' AS RecordState
                               FROM     dbo.eOfflineTranBatch eotb
                               WHERE    eotb.wStatus = 'O'
                             FOR
                               XML RAW('Record') ,
                                   ROOT('DataSet')
                             );

            SELECT  @pBatchXML;

            EXEC [spa].[SetOfflineTranBatch] @pBatchXML, @pMainCompNo, 0,
                @sTmpRID OUT, @pErrCode OUT, @pErrMsg OUT;

            IF @pErrCode <> 0
                BEGIN
                    RAISERROR(@pErrCode, 11, 1);
                END;

            SET @pIISXML = ( SELECT DISTINCT
                                    mi.RowID ,
                                    mi.wAddress ,
                                    mi.wHQ ,
                                    mi.wMaster ,
                                    mi.wSlave ,
                                    mi.wStatus ,
                                    'Y' AS wIsOnline ,
                                    mi.wLastCheckDateTime ,
                                    @pLastSyncDateTime AS wLastOfflineDateTime ,
                                    mi.wSignalRURL
                             FROM   dbo.mIIS mi
                                    INNER JOIN dbo.mIISComp mic ON mic.wRefRID = mi.RowID
                             WHERE  mi.wIsOnline = 'N'
                           FOR
                             XML RAW('Record') ,
                                 ROOT('DataSet')
                           );

            EXEC [spa].[SetIIS] @pIISXML, @pErrCode, @pErrMsg;

            IF @pErrCode <> 0
                BEGIN
                    RAISERROR(@pErrMsg, @pErrCode, 1);
                END;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN			
                    COMMIT;
                END;

        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END;
        
        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
    END;
GO
