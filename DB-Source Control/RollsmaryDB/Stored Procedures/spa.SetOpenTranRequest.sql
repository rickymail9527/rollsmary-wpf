SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOpenTranRequest]
(
    @pXML XML,
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pReturnResultSet CHAR(1) = 'N',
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

    DECLARE @sThisTableName VARCHAR(50) = 'eOpenTranRequest',
            @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
           *
    INTO #sDataSet_SetOpenTranRequest
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wCompNo INT,
            wCageCodeIn VARCHAR(14),
            wCurDateTime DATETIME2,
            wTranType VARCHAR(20),
            wAgentCodeIn VARCHAR(14),
            wCustomerRid BIGINT,
            wMDUsrRid BIGINT,
            wStatus CHAR(1),
            wRemark NVARCHAR(2000),
            wSysRemark NVARCHAR(2000),
            wCurrCode VARCHAR(3),
            wAmount NUMERIC,
            wAction VARCHAR(20),
            wOperator VARCHAR(20),
            wShowType VARCHAR(5),
            wIsRead CHAR(1),
            wIsIVR CHAR(1),
            wIVRAuthBy VARCHAR(14),
            wIVRAuthDt DATETIME2,
            wCageAuthBy BIGINT,
            wGUID VARCHAR(30),
            wUpdBy BIGINT,
            wUpdDt DATETIME2,
            RecordState VARCHAR(1),
            wCageUpdBy BIGINT,
            wCageUpdDt DATETIME2
        );
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOpenTranRequest
            WHERE RecordState = 'I'
        )
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sDataSet_SetOpenTranRequest
            SET RowID = 0
            WHERE RecordState = 'I';

            SELECT @sRecCount = COUNT(*)
            FROM #sDataSet_SetOpenTranRequest;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM #sDataSet_SetOpenTranRequest
                    WHERE RecordState = 'I'
                          AND wRowNum = @sCurrIndex
                )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    UPDATE #sDataSet_SetOpenTranRequest
                    SET RowID = @sRowID
                    WHERE wRowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

            INSERT INTO [dbo].[eOpenTranRequest]
            (
				RowID,
                wCompNo,
                wCageCodeIn,
                wCurDateTime,
                wTranType,
                wAgentCodeIn,
                wCustomerRid,
                wMDUsrRid,
                wStatus,
                wRemark,
                wSysRemark,
                wCurrCode,
                wAmount,
                wAction,
                wOperator,
                wShowType,
                wIsRead,
                wIsIVR,
                wIVRAuthBy,
                wIVRAuthDt,
                wCageAuthBy,
                wGUID,
                wUpdBy,
                wUpdDt,
				wCageUpdBy,
                wCageUpdDt
            )
            SELECT
				   RowID,
                   wCompNo,
                   wCageCodeIn,
                   wCurDateTime,
                   wTranType,
                   wAgentCodeIn,
                   wCustomerRid,
                   wMDUsrRid,
                   wStatus,
                   wRemark,
                   wSysRemark,
                   wCurrCode,
                   wAmount,
                   wAction,
                   wOperator,
                   wShowType,
                   wIsRead,
                   wIsIVR,
                   wIVRAuthBy,
                   wIVRAuthDt,
                   wCageAuthBy,
                   wGUID,
                   wUpdBy,
                   wUpdDt,
				   wCageUpdBy,
				   wCageUpdDt
            FROM #sDataSet_SetOpenTranRequest
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOpenTranRequest
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE otr_t
            SET wCompNo = tmp.wCompNo,
                wCageCodeIn = tmp.wCageCodeIn,
                wCurDateTime = tmp.wCurDateTime,
                wTranType = tmp.wTranType,
                wAgentCodeIn = tmp.wAgentCodeIn,
                wCustomerRid = tmp.wCustomerRid,
                wMDUsrRid = tmp.wMDUsrRid,
                wStatus = tmp.wStatus,
                wRemark = tmp.wRemark,
                wSysRemark = tmp.wSysRemark,
                wCurrCode = tmp.wCurrCode,
                wAmount = tmp.wAmount,
                wAction = tmp.wAction,
                wOperator = tmp.wOperator,
                wShowType = tmp.wShowType,
                wIsRead = tmp.wIsRead,
                wIsIVR = tmp.wIsIVR,
                wIVRAuthBy = tmp.wIVRAuthBy,
				wIVRAuthDt = tmp.wIVRAuthDt,
				wCageAuthBy = tmp.wCageAuthBy,
				wGUID = tmp.wGUID,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt,
				wCageUpdBy = tmp.wCageUpdBy,
				wCageUpdDt = tmp.wCageUpdDt
            FROM [dbo].[eOpenTranRequest] otr_t
                INNER JOIN #sDataSet_SetOpenTranRequest tmp
                    ON otr_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U';
        END;

        --IF EXISTS
        --(
        --    SELECT 1
        --    FROM #sDataSet_SetOpenTranRequest
        --    WHERE RecordState = 'D'
        --)
        --BEGIN
        --    ----;THROW 70002, 'Deleted operation is not allowed', 1;
        --    UPDATE otr_t
        --    SET wStatus = 'T',
        --        wUpdDt = @sNow
        --    FROM [dbo].[eOpenTranRequest] otr_t
        --        INNER JOIN #sDataSet_SetOpenTranRequest tmp
        --            ON otr_t.RowID = tmp.RowID
        --    WHERE tmp.RecordState = 'D';
        --END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

        -- Return RowID List
        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT @sRowID as RowID;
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
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;

    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_SetOpenTranRequest') IS NOT NULL
        DROP TABLE #sDataSet_SetOpenTranRequest;
END;
GO
