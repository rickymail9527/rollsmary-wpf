SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGiftAgentAccountType]
(
    @pBaseJson NVARCHAR(MAX), --TestMode, NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX),
    @pMainCompNo INT,
    @pIsReturnRID CHAR(1) = 'N',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ---------end result set--------

    DECLARE @sThisTableName VARCHAR(50) = 'GiftAgentAccountType',
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    ----------Base Param------------------------------------
    DECLARE @sTestMode INT = 0,                         -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
            @sNonceToken VARCHAR(64) = '',
            @sLastUpdDT DATETIME2(7) = dbo.fnUTC8Now(); -- For Checking Update is valid

    SELECT *
    INTO #sBaseDataSet_GiftAgentAccountType
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT,
            NonceToken VARCHAR(64),
            LastUpdDT DATETIME2(7)
        );

    IF EXISTS (SELECT 1 FROM #sBaseDataSet_GiftAgentAccountType ds)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(ds.TestMode, 0),
               @sNonceToken = ISNULL(ds.NonceToken, ''),
               @sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
        FROM #sBaseDataSet_GiftAgentAccountType ds;
    END;
    ---------- END Base Param------------------------------------

    SELECT RowNum = ROW_NUMBER() OVER (ORDER BY CrtTimestamp),
           *
    INTO #sDataSet_SetGiftAgentAccountType
    FROM
        OPENJSON(@pJson)
        WITH
        (
            AgentCodeIn VARCHAR(14),
            LatestAgentAccountTypeTranRID BIGINT,
            LatestAgentAccountTypeTranUpdDT DATETIME2(7),
            LatestMonthlyAccountType VARCHAR(20),
            LatestMonthlyUpdDT DATETIME2(7),
            RecStatus CHAR(1),
            CrtTimestamp DATETIME2(7),
            CrtBy BIGINT,
            UpdDT DATETIME2(7),
            UpdBy BIGINT,
            ReserveDT DATETIME2(7),
            RecordState VARCHAR(1)
        );
    BEGIN TRY

        --update records
        UPDATE tmp
        SET RecordState = 'I',
			LatestAgentAccountTypeTranRID = 0,
			LatestAgentAccountTypeTranUpdDT = '1900-01-01',
			LatestMonthlyAccountType = '',
			LatestMonthlyUpdDT = '1900-01-01',
			RecStatus = 'A',
			CrtBy = tmp.UpdBy
        FROM #sDataSet_SetGiftAgentAccountType tmp
            LEFT JOIN dbo.GiftAgentAccountType gaat
                ON tmp.AgentCodeIn = gaat.AgentCodeIn
        WHERE gaat.AgentCodeIn IS NULL;


        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetGiftAgentAccountType
            WHERE RecordState = 'D'
        )
        BEGIN
            --;THROW 70002, 'Deleted operation is not allowed', 1;
            UPDATE gaat_t
            SET RecStatus = 'T',
                UpdDT = @sNow
            FROM [dbo].[GiftAgentAccountType] gaat_t
                INNER JOIN #sDataSet_SetGiftAgentAccountType tmp
                    ON gaat_t.AgentCodeIn = tmp.AgentCodeIn
            WHERE tmp.RecordState = 'D';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetGiftAgentAccountType
            WHERE RecordState = 'U'
        )
        BEGIN
			
            UPDATE gaat_t
            SET LatestAgentAccountTypeTranRID = ISNULL(
                                                          tmp.LatestAgentAccountTypeTranRID,
                                                          gaat_t.LatestAgentAccountTypeTranRID
                                                      ),
                LatestAgentAccountTypeTranUpdDT = ISNULL(
                                                            tmp.LatestAgentAccountTypeTranUpdDT,
                                                            gaat_t.LatestAgentAccountTypeTranUpdDT
                                                        ),
                LatestMonthlyAccountType = ISNULL(tmp.LatestMonthlyAccountType, gaat_t.LatestMonthlyAccountType),
                LatestMonthlyUpdDT = ISNULL(tmp.LatestMonthlyUpdDT, gaat_t.LatestMonthlyUpdDT),
                RecStatus = ISNULL(tmp.RecStatus, gaat_t.RecStatus),
                UpdDT = @sNow,
                UpdBy = ISNULL(tmp.UpdBy, gaat_t.UpdBy),
                ReserveDT = ISNULL(tmp.ReserveDT, gaat_t.ReserveDT)
            FROM [dbo].[GiftAgentAccountType] gaat_t
                INNER JOIN #sDataSet_SetGiftAgentAccountType tmp
                    ON gaat_t.AgentCodeIn = tmp.AgentCodeIn
            WHERE tmp.RecordState = 'U';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetGiftAgentAccountType
            WHERE RecordState = 'I'
        )
        BEGIN

            INSERT INTO [dbo].[GiftAgentAccountType]
            (
                AgentCodeIn,
                LatestAgentAccountTypeTranRID,
                LatestAgentAccountTypeTranUpdDT,
                LatestMonthlyAccountType,
                LatestMonthlyUpdDT,
                RecStatus,
                CrtTimestamp,
                CrtBy,
                UpdDT,
                UpdBy,
                ReserveDT
            )
            SELECT AgentCodeIn,
                   LatestAgentAccountTypeTranRID,
                   LatestAgentAccountTypeTranUpdDT,
                   LatestMonthlyAccountType,
                   LatestMonthlyUpdDT,
                   RecStatus,
                   @sNow,
                   UpdBy,
                   @sNow,
                   UpdBy,
                   ReserveDT
            FROM #sDataSet_SetGiftAgentAccountType
            WHERE RecordState = 'I';
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

        -- Return AgentCodeIn List
        IF @pIsReturnRID = 'Y'
        BEGIN
            SELECT AgentCodeIn
            FROM #sDataSet_SetGiftAgentAccountType;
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
            SET @pErrCode = 999;
        END;

        IF @pErrMsg = ''
        BEGIN
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
        END;

        -- DROP TABLE IF EXISTS #sDataSet_SetGiftAgentAccountType 
        -- DROP TABLE IF EXISTS #sBaseDataSet_GiftAgentAccountType 

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log	
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;

        END;
        ELSE
            THROW;

    END CATCH;

    DROP TABLE IF EXISTS #sDataSet_SetGiftAgentAccountType;
    DROP TABLE IF EXISTS #sBaseDataSet_GiftAgentAccountType;
END;
GO
