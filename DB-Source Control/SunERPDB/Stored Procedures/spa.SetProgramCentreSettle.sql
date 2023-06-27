SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProgramCentreSettle]
(
    @pBaseJson NVARCHAR(MAX), --TestMode, NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX),
    @pMainCompNo INT,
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

    DECLARE @sThisTableName VARCHAR(50) = 'ProgramCentreSettle',
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    ----------Base Param------------------------------------
    DECLARE @sTestMode INT = 0,                         -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
            @sNonceToken VARCHAR(64) = '',
            @sLastUpdDT DATETIME2(7) = dbo.fnUTC8Now(); -- For Checking Update is valid

    SELECT *
    INTO #sBaseDataSet_ProgramCentreSettle
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT,
            NonceToken VARCHAR(64),
            LastUpdDT DATETIME2(7)
        );

    IF EXISTS (SELECT 1 FROM #sBaseDataSet_ProgramCentreSettle ds)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(ds.TestMode, 0),
               @sNonceToken = ISNULL(ds.NonceToken, ''),
               @sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
        FROM #sBaseDataSet_ProgramCentreSettle ds;
    END;
    ---------- END Base Param------------------------------------

    SELECT RowNum = ROW_NUMBER() OVER (ORDER BY CrtTimestamp),
           *
    INTO #sDataSet_SetProgramCentreSettle
    FROM
        OPENJSON(@pJson)
        WITH
        (
            RowID BIGINT,
            CrtTimestamp DATETIME2(7),
            ProgramCentreRID BIGINT,
            RecStatus CHAR(1),
            UUID VARCHAR(30),
            CurrCode VARCHAR(3),
            LocationGrp VARCHAR(15),
            RollingAmt NUMERIC(18, 4),
            CommAmt NUMERIC(18, 4),
            CommAmtHKD NUMERIC(18, 4),
            RewardsAmt NUMERIC(18, 4),
            RewardsAmtHKD NUMERIC(18, 4),
            ExpFreeAmt NUMERIC(18, 4),
            ExpFreeAmtHKD NUMERIC(18, 4),
            ExpAmt NUMERIC(18, 4),
            ExpAmtHKD NUMERIC(18, 4),
            FxRate NUMERIC(12, 6),
            NetCommAmt NUMERIC(18, 4),
            NetCommAmtHKD NUMERIC(18, 4),
            NetRewardsAmt NUMERIC(18, 4),
            NetRewardsAmtHKD NUMERIC(18, 4),
            UpdBy BIGINT,
            UpdDT DATETIME2(7),
			ReferrerCommAmt NUMERIC(18, 4),
			ReferrerCommAmtHKD NUMERIC(18, 4),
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
            FROM #sDataSet_SetProgramCentreSettle
            WHERE RecordState = 'I'
        )
        BEGIN
            -- Set RowID by Sequence

            SELECT @sRecCount = COUNT(*)
            FROM #sDataSet_SetProgramCentreSettle;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN

                SELECT @sRowID = RowID
                FROM #sDataSet_SetProgramCentreSettle
                WHERE RowNum = @sCurrIndex;

                IF (ISNULL(@sRowID, 0) = 0)
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    UPDATE #sDataSet_SetProgramCentreSettle
                    SET RowID = @sRowID
                    WHERE RowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

            INSERT INTO [dbo].[ProgramCentreSettle]
            (
                RowID,
                CrtTimestamp,
                ProgramCentreRID,
                RecStatus,
                UUID,
                CurrCode,
                LocationGrp,
                RollingAmt,
                CommAmt,
                CommAmtHKD,
                RewardsAmt,
                RewardsAmtHKD,
                ExpFreeAmt,
                ExpFreeAmtHKD,
                ExpAmt,
                ExpAmtHKD,
                FxRate,
                NetCommAmt,
                NetCommAmtHKD,
                NetRewardsAmt,
                NetRewardsAmtHKD,
                UpdBy,
                UpdDT,
				ReferrerCommAmt,
				ReferrerCommAmtHKD
            )
            SELECT RowID,
                   @sNow,
                   ProgramCentreRID,
                   RecStatus,
                   UUID,
                   CurrCode,
                   LocationGrp,
                   RollingAmt,
                   CommAmt,
                   CommAmtHKD,
                   RewardsAmt,
                   RewardsAmtHKD,
                   ExpFreeAmt,
                   ExpFreeAmtHKD,
                   ExpAmt,
                   ExpAmtHKD,
                   FxRate,
                   NetCommAmt,
                   NetCommAmtHKD,
                   NetRewardsAmt,
                   NetRewardsAmtHKD,
                   UpdBy,
                   @sNow,
				   ReferrerCommAmt,
				   ReferrerCommAmtHKD
            FROM #sDataSet_SetProgramCentreSettle
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetProgramCentreSettle
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE pcs_t
            SET UpdDT = @sNow,
                ProgramCentreRID = tmp.ProgramCentreRID,
                RecStatus = tmp.RecStatus,
                UUID = tmp.UUID,
                CurrCode = tmp.CurrCode,
                LocationGrp = tmp.LocationGrp,
                RollingAmt = tmp.RollingAmt,
                CommAmt = tmp.CommAmt,
                CommAmtHKD = tmp.CommAmtHKD,
                RewardsAmt = tmp.RewardsAmt,
                RewardsAmtHKD = tmp.RewardsAmtHKD,
                ExpFreeAmt = tmp.ExpFreeAmt,
                ExpFreeAmtHKD = tmp.ExpFreeAmtHKD,
                ExpAmt = tmp.ExpAmt,
                ExpAmtHKD = tmp.ExpAmtHKD,
                FxRate = tmp.FxRate,
                NetCommAmt = tmp.NetCommAmt,
                NetCommAmtHKD = tmp.NetCommAmtHKD,
                NetRewardsAmt = tmp.NetRewardsAmt,
                NetRewardsAmtHKD = tmp.NetRewardsAmtHKD,
                UpdBy = tmp.UpdBy,
				ReferrerCommAmt = tmp.ReferrerCommAmt,
				ReferrerCommAmtHKD = tmp.ReferrerCommAmtHKD
            FROM [dbo].[ProgramCentreSettle] pcs_t
                INNER JOIN #sDataSet_SetProgramCentreSettle tmp
                    ON pcs_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetProgramCentreSettle
            WHERE RecordState = 'D'
        )
        BEGIN
            --;THROW 70002, 'Deleted operation is not allowed', 1;
            UPDATE pcs_t
            SET RecStatus = 'T',
                UpdDT = @sNow
            FROM [dbo].[ProgramCentreSettle] pcs_t
                INNER JOIN #sDataSet_SetProgramCentreSettle tmp
                    ON pcs_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'D';
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

        -- Return RowID List
        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowID
            FROM #sDataSet_SetProgramCentreSettle;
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

        IF @pErrMsg = ''
        BEGIN
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
        END;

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

    IF OBJECT_ID('tempdb..#sDataSet_SetProgramCentreSettle') IS NOT NULL
        DROP TABLE #sDataSet_SetProgramCentreSettle;
END;
GO
