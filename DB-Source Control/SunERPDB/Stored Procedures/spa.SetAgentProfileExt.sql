SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentProfileExt]
	/*
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
	*/
    (
        @pXML             XML,
        @pMainCompNo      INT,
        @pTestMode        INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @pNonceToken      VARCHAR(64),
        @pReturnResultSet CHAR(1) = 'N',
        @pErrCode         INT           = 0 OUTPUT,
        @pErrMsg          NVARCHAR(200) OUTPUT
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

    DECLARE @sThisTableName  VARCHAR(50) = 'AgentProfileExt',
            @sBeginTranCount INT         = 0,
            @sRecCount       INT         = 0,
            @sCurrIndex      INT         = 1,
            @sRowID          BIGINT      = 0,
            @sNow            DATETIME2   = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    CREATE TABLE #sDataSet_SetgentProfileExt
        (
            wRowNum                 BIGINT IDENTITY(1, 1) PRIMARY KEY,
            RowID                   BIGINT,
            CrtTimestamp            DATETIME2(7),
            AgentCodeIn             VARCHAR(14),
            PointExpiryPeriod       INT,
            PointDiscount           DECIMAL(18,4),
            InstHavePoint           VARCHAR(1),
            InstIncludeShareArchive VARCHAR(1),
            InstMthCommLocationGrp  VARCHAR(200),
            CanBPlayMaxRatio        VARCHAR(1),
            IsBPlaySecretPlay       VARCHAR(1),
            BPlayMaxLimitMultiple   NUMERIC(18,4),
            CreditDay               INT,
            PenaltyRate             NUMERIC(18,4),
            EnableAppsSetting       VARCHAR(1),
            NotifyBeforeDueDate     INT,
            EnableOverdueApproval   VARCHAR(1),
            ConditionOverdueDay     INT,
            ConditionOverAmout      NUMERIC(18,4),
            ApproveRolling          VARCHAR(1),
            ApproveWithdrawal       VARCHAR(1),
            RecStatus               CHAR(1),
            UpdBy                   BIGINT,
            UpdDT                   DATETIME2(7),
            RecordState             VARCHAR(1)
        );

    INSERT INTO #sDataSet_SetgentProfileExt ( RowID,
                                              CrtTimestamp,
                                              AgentCodeIn,
                                              PointExpiryPeriod,
                                              PointDiscount,
                                              InstHavePoint,
                                              InstIncludeShareArchive,
                                              InstMthCommLocationGrp,
                                              CanBPlayMaxRatio,
                                              IsBPlaySecretPlay,
                                              BPlayMaxLimitMultiple,
                                              CreditDay,
                                              PenaltyRate,
                                              EnableAppsSetting,
                                              NotifyBeforeDueDate,
                                              EnableOverdueApproval,
                                              ConditionOverdueDay,
                                              ConditionOverAmout,
                                              ApproveRolling,
                                              ApproveWithdrawal,
                                              RecStatus,
                                              UpdBy,
                                              UpdDT,
                                              RecordState )
                SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
                       CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
                       AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                       PointExpiryPeriod = T.tmp.value('@PointExpiryPeriod', 'INT'),
                       PointDiscount = T.tmp.value('@PointDiscount', 'DECIMAL(18,4)'),
                       InstHavePoint = T.tmp.value('@InstHavePoint', 'VARCHAR(1)'),
                       InstIncludeShareArchive = T.tmp.value('@InstIncludeShareArchive', 'VARCHAR(1)'),
                       InstMthCommLocationGrp = T.tmp.value('@InstMthCommLocationGrp', 'VARCHAR(200)'),
                       CanBPlayMaxRatio = T.tmp.value('@CanBPlayMaxRatio', 'VARCHAR(1)'),
                       IsBPlaySecretPlay = T.tmp.value('@IsBPlaySecretPlay', 'VARCHAR(1)'),
                       BPlayMaxLimitMultiple = T.tmp.value('@BPlayMaxLimitMultiple', 'NUMERIC(18,4)'),
                       CreditDay = T.tmp.value('@CreditDay', 'INT'),
                       PenaltyRate = T.tmp.value('@PenaltyRate', 'NUMERIC(18,4)'),
                       EnableAppsSetting = T.tmp.value('@EnableAppsSetting', 'VARCHAR(1)'),
                       NotifyBeforeDueDate = T.tmp.value('@NotifyBeforeDueDate', 'INT'),
                       EnableOverdueApproval = T.tmp.value('@EnableOverdueApproval', 'VARCHAR(1)'),
                       ConditionOverdueDay = T.tmp.value('@ConditionOverdueDay', 'INT'),
                       ConditionOverAmout = T.tmp.value('@ConditionOverAmout', 'NUMERIC(18,4)'),
                       ApproveRolling = T.tmp.value('@ApproveRolling', 'VARCHAR(1)'),
                       ApproveWithdrawal = T.tmp.value('@ApproveWithdrawal', 'VARCHAR(1)'),
                       RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
                       UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
                       UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
                       RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
                FROM   @pXML.nodes('/DataSet/Record') T(tmp);


    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS ( SELECT 1 FROM #sDataSet_SetgentProfileExt WHERE RecordState = 'I' )
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sDataSet_SetgentProfileExt SET RowID = 0 WHERE RecordState = 'I';

            SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetgentProfileExt;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN
                IF EXISTS (   SELECT 1
                              FROM   #sDataSet_SetgentProfileExt
                              WHERE  RecordState = 'I'
                                     AND wRowNum = @sCurrIndex )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo,
                                      @sThisTableName,
                                      @sRowID OUTPUT;
                    UPDATE #sDataSet_SetgentProfileExt
                    SET    RowID = @sRowID
                    WHERE  wRowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

            INSERT INTO [dbo].[AgentProfileExt] ( RowID,
                                                  CrtTimestamp,
                                                  AgentCodeIn,
                                                  PointExpiryPeriod,
                                                  PointDiscount,
                                                  InstHavePoint,
                                                  InstIncludeShareArchive,
                                                  InstMthCommLocationGrp,
                                                  CanBPlayMaxRatio,
                                                  IsBPlaySecretPlay,
                                                  BPlayMaxLimitMultiple,
                                                  CreditDay,
                                                  PenaltyRate,
                                                  EnableAppsSetting,
                                                  NotifyBeforeDueDate,
                                                  EnableOverdueApproval,
                                                  ConditionOverdueDay,
                                                  ConditionOverAmout,
                                                  ApproveRolling,
                                                  ApproveWithdrawal,
                                                  RecStatus,
                                                  UpdBy,
                                                  UpdDT )
                        SELECT RowID,
                               CrtTimestamp = dbo.fnUTC8Now(),
                               AgentCodeIn,
                               PointExpiryPeriod,
                               PointDiscount,
                               InstHavePoint,
                               InstIncludeShareArchive,
                               InstMthCommLocationGrp,
                               CanBPlayMaxRatio,
                               IsBPlaySecretPlay,
                               BPlayMaxLimitMultiple,
                               CreditDay,
                               PenaltyRate,
                               EnableAppsSetting,
                               NotifyBeforeDueDate,
                               EnableOverdueApproval,
                               ConditionOverdueDay,
                               ConditionOverAmout,
                               ApproveRolling,
                               ApproveWithdrawal,
                               RecStatus,
                               UpdBy,
                               UpdDT = @sNow
                        FROM   #sDataSet_SetgentProfileExt
                        WHERE  RecordState = 'I';
        END;

        IF EXISTS ( SELECT 1 FROM #sDataSet_SetgentProfileExt WHERE RecordState = 'U' )
        BEGIN
            UPDATE ape_t
            SET    --CrtTimestamp = tmp.CrtTimestamp,
                   AgentCodeIn = tmp.AgentCodeIn,
                   PointExpiryPeriod = tmp.PointExpiryPeriod,
                   PointDiscount = tmp.PointDiscount,
                   InstHavePoint = tmp.InstHavePoint,
                   InstIncludeShareArchive = tmp.InstIncludeShareArchive,
                   InstMthCommLocationGrp = tmp.InstMthCommLocationGrp,
                   CanBPlayMaxRatio = tmp.CanBPlayMaxRatio,
                   IsBPlaySecretPlay = tmp.IsBPlaySecretPlay,
                   BPlayMaxLimitMultiple = tmp.BPlayMaxLimitMultiple,
                   CreditDay = tmp.CreditDay,
                   PenaltyRate = tmp.PenaltyRate,
                   EnableAppsSetting = tmp.EnableAppsSetting,
                   NotifyBeforeDueDate = tmp.NotifyBeforeDueDate,
                   EnableOverdueApproval = tmp.EnableOverdueApproval,
                   ConditionOverdueDay = tmp.ConditionOverdueDay,
                   ConditionOverAmout = tmp.ConditionOverAmout,
                   ApproveRolling = tmp.ApproveRolling,
                   ApproveWithdrawal = tmp.ApproveWithdrawal,
                   RecStatus = tmp.RecStatus,
                   UpdBy = tmp.UpdBy,
                   UpdDT = @sNow
            FROM   [dbo].[AgentProfileExt] ape_t
                   INNER JOIN
                   #sDataSet_SetgentProfileExt tmp ON ape_t.RowID = tmp.RowID
            WHERE  tmp.RecordState = 'U';
        END;

        IF EXISTS ( SELECT 1 FROM #sDataSet_SetgentProfileExt WHERE RecordState = 'D' )
        BEGIN
            PRINT 'DELETE Prcs';
        --;THROW 70002, 'Deleted operation is not allowed', 1;
        /* -- Optional, depends on have RecStatus or not
					UPDATE  ape_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[AgentProfileExt] ape_t
                            INNER JOIN #sDataSet_SetgentProfileExt tmp ON ape_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
					*/
        END;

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
            SELECT RowID FROM #sDataSet_SetgentProfileExt;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000);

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

    IF OBJECT_ID('tempdb..#sDataSet_SetgentProfileExt') IS NOT NULL
        DROP TABLE #sDataSet_SetgentProfileExt;
END;
GO
