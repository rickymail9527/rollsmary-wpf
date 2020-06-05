SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentProfileOthers]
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

    DECLARE @sThisTableName  VARCHAR(50) = 'AgentProfileOthers',
            @sBeginTranCount INT         = 0,
            @sRecCount       INT         = 0,
            @sCurrIndex      INT         = 1,
            @sRowID          BIGINT      = 0,
            @sNow            DATETIME2   = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    DECLARE @vDataSet_SetgentProfileOthers TABLE
        (
            wRowNum           BIGINT IDENTITY(1, 1) PRIMARY KEY,
            RowID             BIGINT,
            CrtTimestamp      DATETIME2(7),
            AgentCodeIn       VARCHAR(14),
            UseDefaultSet     VARCHAR(1),
            CallBeforeIOU     VARCHAR(1),
            CreditAmt         NUMERIC(18,4),
            CreditDay         INT,
            ReceivePromoSMS   VARCHAR(1),
            AllowChipInvoice  VARCHAR(1),
            AllowWithdrawWin  VARCHAR(1),
            NotifyRollingCash VARCHAR(1),
			MthEndComm        NUMERIC(18,4), -- 月結抽取佣金
			MthEndSharePoint  NUMERIC(18,4), -- 月結給予共通積分
			MthEndNoSharePoint NUMERIC(18,4), -- 月結給予不共通積分
            RecStatus         CHAR(1),
            UpdBy             BIGINT,
            UpdDT             DATETIME2(7),
            RecordState       VARCHAR(1)
        );

    INSERT INTO @vDataSet_SetgentProfileOthers ( RowID,
                                                 CrtTimestamp,
                                                 AgentCodeIn,
                                                 UseDefaultSet,
                                                 CallBeforeIOU,
                                                 CreditAmt,
                                                 CreditDay,
                                                 ReceivePromoSMS,
                                                 AllowChipInvoice,
                                                 AllowWithdrawWin,
                                                 NotifyRollingCash,
												 MthEndComm,
												 MthEndSharePoint,
												 MthEndNoSharePoint,
                                                 RecStatus,
                                                 UpdBy,
                                                 UpdDT,
                                                 RecordState )
                SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
                       CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
                       AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                       UseDefaultSet = T.tmp.value('@UseDefaultSet', 'VARCHAR(1)'),
                       CallBeforeIOU = T.tmp.value('@CallBeforeIOU', 'VARCHAR(1)'),
                       CreditAmt = T.tmp.value('@CreditAmt', 'NUMERIC(18,4)'),
                       CreditDay = T.tmp.value('@CreditDay', 'INT'),
                       ReceivePromoSMS = T.tmp.value('@ReceivePromoSMS', 'VARCHAR(1)'),
                       AllowChipInvoice = T.tmp.value('@AllowChipInvoice', 'VARCHAR(1)'),
                       AllowWithdrawWin = T.tmp.value('@AllowWithdrawWin', 'VARCHAR(1)'),
                       NotifyRollingCash = T.tmp.value('@NotifyRollingCash', 'VARCHAR(1)'),
					   MthEndComm = T.tmp.value('@MthEndComm', 'NUMERIC(18,4)'),
					   MthEndSharePoint = T.tmp.value('@MthEndSharePoint', 'NUMERIC(18,4)'),
					   MthEndNoSharePoint = T.tmp.value('@MthEndNoSharePoint', 'NUMERIC(18,4)'),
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

        IF EXISTS ( SELECT 1 FROM @vDataSet_SetgentProfileOthers WHERE RecordState = 'I' )
        BEGIN
            -- Set RowID by Sequence
            UPDATE @vDataSet_SetgentProfileOthers
            SET    RowID = 0
            WHERE  RecordState = 'I';

            SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetgentProfileOthers;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN
                IF EXISTS (   SELECT 1
                              FROM   @vDataSet_SetgentProfileOthers
                              WHERE  RecordState = 'I'
                                     AND wRowNum = @sCurrIndex )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo,
                                      @sThisTableName,
                                      @sRowID OUTPUT;
                    UPDATE @vDataSet_SetgentProfileOthers
                    SET    RowID = @sRowID
                    WHERE  wRowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

            INSERT INTO [dbo].[AgentProfileOthers] ( RowID,
                                                     CrtTimestamp,
                                                     AgentCodeIn,
                                                     UseDefaultSet,
                                                     CallBeforeIOU,
                                                     CreditAmt,
                                                     CreditDay,
                                                     ReceivePromoSMS,
                                                     AllowChipInvoice,
                                                     AllowWithdrawWin,
                                                     NotifyRollingCash,
													 MthEndComm,
												     MthEndSharePoint,
												     MthEndNoSharePoint,
                                                     RecStatus,
                                                     UpdBy,
                                                     UpdDT )
                        SELECT RowID,
                               CrtTimestamp = dbo.fnUTC8Now(),
                               AgentCodeIn,
                               UseDefaultSet,
                               CallBeforeIOU,
                               CreditAmt,
                               CreditDay,
                               ReceivePromoSMS,
                               AllowChipInvoice,
                               AllowWithdrawWin,
                               NotifyRollingCash,
							   MthEndComm,
							   MthEndSharePoint,
							   MthEndNoSharePoint,
                               RecStatus,
                               UpdBy,
                               UpdDT = @sNow
                        FROM   @vDataSet_SetgentProfileOthers
                        WHERE  RecordState = 'I';
        END;

        IF EXISTS ( SELECT 1 FROM @vDataSet_SetgentProfileOthers WHERE RecordState = 'U' )
        BEGIN
            UPDATE apo_t
            SET   -- CrtTimestamp = tmp.CrtTimestamp,
                   AgentCodeIn = tmp.AgentCodeIn,
                   UseDefaultSet = tmp.UseDefaultSet,
                   CallBeforeIOU = tmp.CallBeforeIOU,
                   CreditAmt = tmp.CreditAmt,
                   CreditDay = tmp.CreditDay,
                   ReceivePromoSMS = tmp.ReceivePromoSMS,
                   AllowChipInvoice = tmp.AllowChipInvoice,
                   AllowWithdrawWin = tmp.AllowWithdrawWin,
                   NotifyRollingCash = tmp.NotifyRollingCash,
				   MthEndComm = tmp.MthEndComm,
				   MthEndSharePoint = tmp.MthEndSharePoint,
				   MthEndNoSharePoint = tmp.MthEndNoSharePoint,
                   RecStatus = tmp.RecStatus,
                   UpdBy = tmp.UpdBy,
                   UpdDT = @sNow
            FROM   [dbo].[AgentProfileOthers] apo_t
                   INNER JOIN
                   @vDataSet_SetgentProfileOthers tmp ON apo_t.RowID = tmp.RowID
            WHERE  tmp.RecordState = 'U';
        END;

        IF EXISTS ( SELECT 1 FROM @vDataSet_SetgentProfileOthers WHERE RecordState = 'D' )
        BEGIN
            PRINT 'DELETE Prcs';
        --;THROW 70002, 'Deleted operation is not allowed', 1;
        /* -- Optional, depends on have RecStatus or not
					UPDATE  apo_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[AgentProfileOthers] apo_t
                            INNER JOIN @vDataSet_SetgentProfileOthers tmp ON apo_t.RowID = tmp.RowID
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
            SELECT RowID FROM @vDataSet_SetgentProfileOthers;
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

END;
GO
