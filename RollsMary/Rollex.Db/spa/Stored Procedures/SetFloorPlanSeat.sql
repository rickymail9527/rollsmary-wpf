
CREATE PROCEDURE [spa].[SetFloorPlanSeat]
    (
      @pXML XML ,
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @sLoopStart INT = 1 ,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now() ,
            @sXMLStr NVARCHAR(MAX)
        DECLARE @sReturnRowID TABLE ( RowID BIGINT )

        SET @sBeginTranCount = @@trancount;

        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustWinLossDtl
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCustWinLossTranRID BIGINT,
			wTableCodeIn VARCHAR(14),
			wSeatID INT,
			wUpdBy BIGINT,
			wUpdDt DATETIME2,
			RecordState VARCHAR(1)
			)

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN
                END

            SET @sLoopStart = 1

            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sDataSet
                                   ) )
                BEGIN
                    IF ( SELECT RecordState
                         FROM   #sDataSet
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN
                            SET @sXMLStr = ( SELECT *
                                             FROM   ( SELECT  RowID = 0 ,
                                                              wCustWinLossTranRID = cwlt.RowID ,
                                                              wTableCodeIn = ds.wTableCodeIn ,
                                                              wSeatID = ds.wSeatID ,
                                                              wCapital = ISNULL(cwlt.wCapitalAmt,
                                                              0) ,
                                                              wWinLoss = ISNULL(cwlt.wWinLoss,
                                                              0) ,
                                                              wRolling = ISNULL(cwlt.wRollingAmt,
                                                              0) ,
                                                              wUpdBy = cwlt.wUpdBy ,
                                                              wUpdDt = cwlt.wUpdDt ,
                                                              RecordState = 'I'
                                                      FROM    dbo.eCustWinLossTran
                                                              AS cwlt
                                                              INNER JOIN #sDataSet
                                                              AS ds ON cwlt.RowID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                                    ) AS tempXML
                                           FOR
                                             XML RAW('Record') ,
                                                 ROOT('DataSet')
                                           )

                            EXEC [spa].[SetCustWinLossDtl]
							@pXML = @sXMLStr,
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = @pNonceToken,
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT							 

                            UPDATE  cwlt
                            SET     cwlt.wTableCodeIn = ds.wTableCodeIn
                            FROM    dbo.eCustWinLossTran AS cwlt
                                    INNER JOIN #sDataSet AS ds ON cwlt.RowID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                            
                        END
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sDataSet
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN			
                                SET @sXMLStr = ( SELECT *
                                                 FROM   ( SELECT
                                                              cwld.RowID ,
                                                              cwld.wCustWinLossTranRID ,
                                                              ds.wTableCodeIn ,
                                                              ds.wSeatID ,
                                                              wCapital = ISNULL(cwlt.wCapitalAmt,
                                                              0) ,
                                                              wWinLoss = ISNULL(cwlt.wWinLoss,
                                                              0) ,
                                                              wRolling = ISNULL(cwlt.wRollingAmt,
                                                              0) ,
                                                              cwld.wUpdBy ,
                                                              cwld.wUpdDt ,
                                                              RecordState = 'U'
                                                          FROM
                                                              dbo.eCustWinLossDtl
                                                              AS cwld
                                                              INNER JOIN #sDataSet
                                                              AS ds ON cwld.wCustWinLossTranRID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                                        ) AS tempXML
                                               FOR
                                                 XML RAW('Record') ,
                                                     ROOT('DataSet')
                                               )
                                EXEC [spa].[SetCustWinLossDtl] @sXMLStr,
                                    @pMainCompNo, @pNonceToken,
                                    @pErrCode OUTPUT, @pErrMsg OUTPUT
                            END
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   #sDataSet
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                AND ( SELECT    COUNT(*)
                                      FROM      dbo.eCustWinLossDtl AS cwld
                                                INNER JOIN #sDataSet AS ds ON cwld.wCustWinLossTranRID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                    ) > 0
                                BEGIN
                                    SET @sXMLStr = ( SELECT *
                                                     FROM   ( SELECT
                                                              cwld.RowID ,
                                                              cwld.wCustWinLossTranRID ,
                                                              ds.wTableCodeIn ,
                                                              ds.wSeatID ,
                                                              cwld.wCapital ,
                                                              cwld.wWinLoss ,
                                                              cwld.wRolling ,
                                                              cwld.wUpdBy ,
                                                              cwld.wUpdDt ,
                                                              RecordState = 'D'
                                                              FROM
                                                              dbo.eCustWinLossDtl
                                                              AS cwld
                                                              INNER JOIN #sDataSet
                                                              AS ds ON cwld.wCustWinLossTranRID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                                            ) AS tempXML
                                                   FOR
                                                     XML RAW('Record') ,
                                                         ROOT('DataSet')
                                                   )
                                    EXEC [spa].[SetCustWinLossDtl] @sXMLStr,
                                        @pMainCompNo, @pNonceToken,
                                        @pErrCode OUTPUT, @pErrMsg OUTPUT
                                END

                    SET @sLoopStart = @sLoopStart + 1
                END

		-- Return RowID affected
            SELECT  RowID = RowID
            FROM    #sDataSet

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT
                END
        END TRY

        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000)

            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID)

            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END

		-- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        END CATCH

        EXEC sp_xml_removedocument @sDocHandle
        IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
            DROP TABLE #sDataSet
    END