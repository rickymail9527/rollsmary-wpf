SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetUsrSMSGroupSet]
(
    @pXML        XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT,
    @pRtnTable   CHAR(1) = 'Y'
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'UsrSMSGroupSet', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sLoopStart INT = 1,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
    );
    --select * from @sReturnRowID

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;


    --  SetUsrSMSGroupSet
    SELECT ROW_NUMBER() OVER (ORDER BY RowID) AS wRowNum,
           *
    INTO #sDataSet_SetUsrSMSGroupSet
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            SMSGrp VARCHAR(50),
            AgentCodeIn VARCHAR(14),
            CustomerRid BIGINT,
            OutputType VARCHAR(10),
            RecStatus CHAR(1),
            RecordState VARCHAR(1)
        );

    BEGIN TRY

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetUsrSMSGroupSet))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM #sDataSet_SetUsrSMSGroupSet
                WHERE wRowNum = @sLoopStart
            ) = 'I'
            BEGIN

                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                INSERT INTO dbo.UsrSMSGroupSet
                (
                    RowID,
                    SMSGrp,
                    AgentCodeIn,
                    CustomerRID,
                    OutputType,
                    RecStatus
                )
                SELECT @sRowID,
                       ds.SMSGrp,
                       ds.AgentCodeIn,
                       ds.CustomerRid,
                       ds.OutputType,
                       ds.RecStatus
                FROM #sDataSet_SetUsrSMSGroupSet AS ds
                LEFT JOIN RollsMary.dbo.mAgent AS ma
                    ON ma.wAgentCodeIn = ds.AgentCodeIn
                WHERE ds.wRowNum = @sLoopStart
                      AND ISNULL(ma.wAuthIdentity, '') <> 'MDBOSS';

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM #sDataSet_SetUsrSMSGroupSet
                WHERE wRowNum = @sLoopStart
            ) = 'U'
            BEGIN


                UPDATE ct
                SET ct.SMSGrp = tmp.SMSGrp,
                    ct.AgentCodeIn = tmp.AgentCodeIn,
                    ct.CustomerRID = tmp.CustomerRid,
                    ct.OutputType = tmp.OutputType,
                    ct.RecStatus = tmp.RecStatus
                FROM dbo.UsrSMSGroupSet AS ct
                INNER JOIN #sDataSet_SetUsrSMSGroupSet AS tmp
                    ON tmp.wRowNum = @sLoopStart
                       AND ct.RowID = tmp.RowID;


            END;
            ELSE IF
            (
                SELECT RecordState
                FROM #sDataSet_SetUsrSMSGroupSet
                WHERE wRowNum = @sLoopStart
            ) = 'D'
            BEGIN

                --Delete mean update wExpireDate to now

                DELETE ct
                FROM dbo.UsrSMSGroupSet AS ct
                INNER JOIN #sDataSet_SetUsrSMSGroupSet AS tmp
                    ON tmp.wRowNum = @sLoopStart
                       AND ct.RowID = tmp.RowID;

            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;


        -- Return RowID affected
        IF (@pRtnTable = 'Y')
        BEGIN
            SELECT RowID AS RowID
            FROM #sDataSet_SetUsrSMSGroupSet;
        END;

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
        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               'DB',
                               'ERROR',
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;


GO
