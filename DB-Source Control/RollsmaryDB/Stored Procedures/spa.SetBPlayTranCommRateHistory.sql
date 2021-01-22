SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetBPlayTranCommRateHistory]
(
    @pXML XML,
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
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

    DECLARE @sThisTableName VARCHAR(50) = 'eBPlayTranCommRateHistory',
            @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
           *
    INTO #sDataSet_SetBPlayTranCommRateHistory
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wRefNo VARCHAR(20),
            wCommRateFrom NUMERIC(18, 4),
            wCommRateTo NUMERIC(18, 4),
            wDrinkRateFrom NUMERIC(18, 4),
            wDrinkRateTo NUMERIC(18, 4),
			wRewardCommRateFrom NUMERIC(18,4),
			wRewardCommRateTo NUMERIC(18,4),
            wUpdBy BIGINT,
            wUpdDt DATETIME2,
            RecordState VARCHAR(1)
        );
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetBPlayTranCommRateHistory
            WHERE RecordState = 'I'
        )
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sDataSet_SetBPlayTranCommRateHistory
            SET RowID = 0
            WHERE RecordState = 'I';

            INSERT INTO [dbo].[eBPlayTranCommRateHistory]
            (
                wRefNo,
                wCommRateFrom,
                wCommRateTo,
                wDrinkRateFrom,
                wDrinkRateTo,
				wRewardCommRateFrom,
				wRewardCommRateTo,
                wUpdBy,
                wUpdDt
            )
            SELECT wRefNo,
                   wCommRateFrom,
                   wCommRateTo,
                   wDrinkRateFrom,
                   wDrinkRateTo,
				   wRewardCommRateFrom,
				   wRewardCommRateTo,
                   wUpdBy,
                   wUpdDt
            FROM #sDataSet_SetBPlayTranCommRateHistory
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetBPlayTranCommRateHistory
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE bptcrh_t
            SET wRefNo = tmp.wRefNo,
                wCommRateFrom = tmp.wCommRateFrom,
                wCommRateTo = tmp.wCommRateTo,
                wDrinkRateFrom = tmp.wDrinkRateFrom,
                wDrinkRateTo = tmp.wDrinkRateTo,				
				wRewardCommRateFrom = tmp.wRewardCommRateFrom,
				wRewardCommRateTo = tmp.wRewardCommRateTo,
                wUpdBy = tmp.wUpdBy,
                wUpdDt = tmp.wUpdDt
            FROM [dbo].[eBPlayTranCommRateHistory] bptcrh_t
                INNER JOIN #sDataSet_SetBPlayTranCommRateHistory tmp
                    ON bptcrh_t.RowID = tmp.RowID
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
    IF OBJECT_ID('tempdb..#sDataSet_SetBPlayTranCommRateHistory') IS NOT NULL
        DROP TABLE #sDataSet_SetBPlayTranCommRateHistory;
END;
GO
