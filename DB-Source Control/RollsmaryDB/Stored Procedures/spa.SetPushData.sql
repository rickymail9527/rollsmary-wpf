SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPushData] ( @pXML XML,
                                      @pActionType CHAR(1), -- I/U/D
                                      @pMainCompNo INT,
                                      @pNonceToken VARCHAR(64),
                                      @pErrCode INT = 0 OUTPUT,
                                      @pErrMsg NVARCHAR(200) OUTPUT,
                                      @pReturnRID BIGINT OUTPUT )
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'ePushData',
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT;

        DECLARE @sReturnRowID TABLE ( RowID BIGINT );

		--SELECT * FROM @sReturnRowID; RETURN;

        SET @sBeginTranCount = @@trancount;

        SELECT  @pErrCode = 0,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument
            @sDocHandle OUTPUT,
            @pXML;

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                *
        INTO    #sDataSet
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wTarget VARCHAR(50),
			wKey VARCHAR(200),
			wValue NVARCHAR(2000),
			wType VARCHAR(50),
			wDetails NVARCHAR(MAX),
			wStatusCode	VARCHAR(50)
			);

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @pActionType = 'I'
                BEGIN
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID
                                @pMainCompNo,
                                @sThisTableName,
                                @sRowID OUTPUT;

                            UPDATE  #sDataSet
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;

                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;

                    INSERT  dbo.ePushData
                            ( wTarget,
                              wKey,
                              wValue,
                              wType,
                              wDetails,
                              wStatusCode,
                              wUpdDt )
                    SELECT  wTarget,
                            ISNULL(wKey, ''),
                            wValue,
                            wType,
                            ISNULL(wDetails, ''),
                            ISNULL(wStatusCode, ''),
                            dbo.fnUTC8Now()
                    FROM    #sDataSet;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  pd
                        SET     wTarget = ISNULL(tmp.wTarget, pd.wTarget),
                                wKey = ISNULL(tmp.wKey, pd.wKey),
                                wValue = ISNULL(tmp.wValue, pd.wValue),
                                wType = ISNULL(tmp.wType, pd.wType),
                                wDetails = ISNULL(tmp.wDetails, pd.wDetails),
                                wStatusCode = ISNULL(tmp.wStatusCode, pd.wStatusCode),
                                wUpdDt = dbo.fnUTC8Now()
                        FROM    dbo.ePushData pd
                        INNER JOIN #sDataSet tmp
                        ON      pd.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.ePushData
                            WHERE   RowID IN ( SELECT   RowID
                                               FROM     #sDataSet );
                        END;

            SELECT TOP 1
                    @pReturnRID = RowID
            FROM    #sDataSet;

            SELECT  RowID = RowID
            FROM    #sDataSet;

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

            SELECT  @sErrorNum = ERROR_NUMBER(),
                    @sCatchErrorMessage = ERROR_MESSAGE(),
                    @xstate = XACT_STATE(),
                    @sProcedureName = OBJECT_NAME(@@PROCID);

            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1 )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END;

		-- Write Log
            EXEC spa.WriteErrorLog
                @pMainCompNo,
                @pMainCompNo,
                @sProcedureName,
                @pErrMsg,
                @sRtnCodeLog OUTPUT,
                @sErrMessageLog OUTPUT;
        END CATCH;

        EXEC sp_xml_removedocument
            @sDocHandle;
    END;
GO
