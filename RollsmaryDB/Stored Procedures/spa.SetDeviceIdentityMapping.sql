SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetDeviceIdentityMapping] ( @pXML XML,
                                                   @pActionType CHAR(1), -- I/U/D
                                                   @pMainCompNo INT,
                                                   @pNonceToken VARCHAR(64),
                                                   @pErrCode INT = 0 OUTPUT,
                                                   @pErrMsg NVARCHAR(200) OUTPUT,
                                                   @pReturnRID BIGINT OUTPUT )
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'mDeviceIdentityMapping',
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT;

        DECLARE @sReturnRowID TABLE ( RowID BIGINT );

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
			wType VARCHAR(50),
			wDeviceID VARCHAR(50),
			wIdentity VARCHAR(50)
			);

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @pActionType = 'I'
                AND EXISTS ( SELECT 1
                             FROM   dbo.mDeviceIdentityMapping dim
                             INNER JOIN #sDataSet ds
                             ON     dim.wType = ds.wType
                                    AND dim.wDeviceID = ds.wDeviceID )
                BEGIN
                    SET @pActionType = 'U';
                    UPDATE  #sDataSet
                    SET     RowID = ( SELECT    dim.RowID
                                      FROM      dbo.mDeviceIdentityMapping dim
                                      INNER JOIN #sDataSet ds
                                      ON        dim.wType = ds.wType
                                                AND dim.wDeviceID = ds.wDeviceID );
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

                    INSERT  INTO dbo.mDeviceIdentityMapping
                            ( RowID,
                              wType,
                              wDeviceID,
                              wIdentity,
                              wUpdDt )
                    SELECT  RowID,
                            wType,
                            wDeviceID,
                            wIdentity,
                            dbo.fnUTC8Now()
                    FROM    #sDataSet;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  dim
                        SET     wType = ISNULL(tmp.wType, dim.wType),
                                wDeviceID = ISNULL(tmp.wDeviceID, dim.wDeviceID),
                                wIdentity = ISNULL(tmp.wIdentity, dim.wIdentity),
                                wUpdDt = dbo.fnUTC8Now()
                        FROM    dbo.mDeviceIdentityMapping dim
                        INNER JOIN #sDataSet tmp
                        ON      dim.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mDeviceIdentityMapping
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
