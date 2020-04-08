SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcs]
    @pXML         XML,
    @pActionType  CHAR(1),           -- I/U/D
    @pMainCompNo  INT,
    @pTestMode    INT           = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pIsReturnRID CHAR(1),
    @pNonceToken  VARCHAR(64),
    @pErrCode     INT           = 0 OUTPUT,
    @pErrMsg      NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
	DECLARE @sThisTableName  VARCHAR(50)  = 'SMSQueProcs', -- For RowID
			@sBeginTranCount INT          = 0,
			@sRecCount       INT          = 0,
			@sRuningIndex    INT          = 1,
			@sRowID          BIGINT       = 0,
			@sNow            DATETIME2(7) = dbo.fnUTC8Now(),
			@sDelaySec       INT          = 60,
			@sActionDT		 DATETIME2(7) = NULL;

	SET @sActionDT = (DATEADD(SECOND, @sDelaySec, @sNow));

    DECLARE @vDataSet_SMSQueProcs TABLE
    (
        wRowNum     BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID       BIGINT,
        CompNo      INT,
        SMSType     VARCHAR(50),
        ReferRID    BIGINT,
        UUID        VARCHAR(30),
        JsonRequest NVARCHAR(MAX),
        JsonContent NVARCHAR(MAX),
        RecStatus   VARCHAR(1),
        CrtDT       DATETIME2,
        CrtBy       BIGINT,
        UpdDT       DATETIME2,
        UpdBy       BIGINT,
        Response    NVARCHAR(MAX),
        Priority    INT,
        ActionDT    DATETIME2
    );

    --for dbml
    /*
	SELECT RowID AS RowID
	FROM @vDataSet_SMSQueProcs;
	RETURN;
	--*/

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';


    INSERT INTO @vDataSet_SMSQueProcs
    (
        RowID,
        CompNo,
        SMSType,
        ReferRID,
        UUID,
        JsonRequest,
        JsonContent,
        RecStatus,
        CrtDT,
        CrtBy,
        UpdDT,
        UpdBy,
        Response,
        Priority,
        ActionDT
    )
    SELECT T.tmp.value('@RowID', 'BIGINT')              AS RowID,
           T.tmp.value('@CompNo', 'INT')                AS CompNo,
           T.tmp.value('@SMSType', 'VARCHAR(50)')       AS SMSType,
           T.tmp.value('@ReferRID', 'BIGINT')           AS ReferRID,
           T.tmp.value('@UUID', 'VARCHAR(30)')          AS UUID,
           T.tmp.value('@JsonRequest', 'NVARCHAR(MAX)') AS JsonRequest,
           T.tmp.value('@JsonContent', 'NVARCHAR(MAX)') AS JsonContent,
           T.tmp.value('@RecStatus', 'VARCHAR(1)')      AS RecStatus,
           T.tmp.value('@CrtDT', 'DATETIME2')           AS CrtDT,
           T.tmp.value('@CrtBy', 'BIGINT')              AS CrtBy,
           T.tmp.value('@UpdDT', 'DATETIME2')           AS UpdDT,
           T.tmp.value('@UpdBy', 'BIGINT')              AS UpdBy,
           T.tmp.value('@Response', 'NVARCHAR(MAX)')    AS Response,
           T.tmp.value('@Priority', 'INT')              AS Priority,
           T.tmp.value('@ActionDT', 'DATETIME2')        AS ActionDT
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF
        (
            SELECT COUNT(1) FROM @vDataSet_SMSQueProcs AS vdssqp
        ) > 1
        BEGIN
            DECLARE @sRtnCodeLog1    INT,
                    @sErrMessageLog1 NVARCHAR(4000);
            DECLARE @slogMsg NVARCHAR(2000);
            SET @slogMsg = N'SMS count > 0' + CAST(@pXML AS NVARCHAR(MAX));
            EXEC spa.WriteErrorLog 99,
                                   99,
                                   'DB',
                                   'SETQUEPROCS',
                                   'SetSMSQueProcs',
                                   @slogMsg,
                                   @sRtnCodeLog1 OUTPUT,
                                   @sErrMessageLog1 OUTPUT;
        END;

        IF @pActionType = 'I'
        BEGIN
            -- Special Handling for 'PITTRAN', 'PITTRAN_TRIP' Hold SMS, 因為有可能係 Gen SMS 期間做左接觸, 所以要由 H --> O
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM @vDataSet_SMSQueProcs AS vdssqp
                    WHERE vdssqp.RecStatus IN ( 'H' )
                          AND vdssqp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' )
                )
                BEGIN
                    UPDATE vdssqp
                    SET vdssqp.RecStatus = 'O'
                    FROM @vDataSet_SMSQueProcs               AS vdssqp
                    INNER JOIN dbo.PitTran                   AS pt
                        ON pt.RowID = vdssqp.ReferRID
                    INNER JOIN RollsMary.dbo.eMDContactNotes AS emcn WITH (READCOMMITTEDLOCK)
                        ON emcn.wRollTranNo = pt.RollTranNo
                           AND vdssqp.RecStatus IN ( 'H' )
                           AND vdssqp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' )
                    WHERE pt.RecStatus <> 'D';
                END;
            END;

            -- Set RowID by Sequence
            UPDATE @vDataSet_SMSQueProcs
            SET RowID = 0;
            SELECT @sRecCount = COUNT(*)
            FROM @vDataSet_SMSQueProcs;
            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                UPDATE @vDataSet_SMSQueProcs
                SET RowID = @sRowID
                WHERE wRowNum = @sRuningIndex;
                SET @sRuningIndex = @sRuningIndex + 1;
            END;

            -- MAIN Logic here, example here is inserting dataset to eChipTran
            INSERT INTO dbo.SMSQueProcs
            (
                RowID,
                CompNo,
                SMSType,
                ReferRID,
                UUID,
                JsonRequest,
                JsonContent,
                RecStatus,
                CrtDT,
                CrtBy,
                UpdDT,
                UpdBy,
                Response,
                Priority,
                ActionDT
            )
            SELECT TOP 1
                   qp.RowID,
                   qp.CompNo,
                   qp.SMSType,
                   qp.ReferRID,
                   qp.UUID,
                   qp.JsonRequest,
                   qp.JsonContent,
                   qp.RecStatus,
                   @sNow                                                                                                                                         AS CrtDT,
                   qp.CrtBy,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS UpdDT,
				   @sNow AS UpdDT,
                   qp.UpdBy,
                   qp.Response,
                   qp.Priority,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS ActionDT
				   IIF(qp.RecStatus = 'O', IIF(@sActionDT >= qp.ActionDT, @sActionDT, qp.ActionDT), qp.ActionDT) AS ActionDT
            FROM @vDataSet_SMSQueProcs AS qp
            WHERE qp.SMSType NOT IN ( 'PITTRAN', 'PITTRAN_TRIP', 'MD_TRIP' );

            INSERT INTO dbo.SMSQueProcs
            (
                RowID,
                CompNo,
                SMSType,
                ReferRID,
                UUID,
                JsonRequest,
                JsonContent,
                RecStatus,
                CrtDT,
                CrtBy,
                UpdDT,
                UpdBy,
                Response,
                Priority,
                ActionDT
            )
            SELECT TOP 1
                   qp.RowID,
                   qp.CompNo,
                   qp.SMSType,
                   qp.ReferRID,
                   qp.UUID,
                   qp.JsonRequest,
                   qp.JsonContent,
                   qp.RecStatus,
                   @sNow                                                                                                                                         AS CrtDT,
                   qp.CrtBy,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS UpdDT,
				   @sNow AS UpdDT,
                   qp.UpdBy,
                   qp.Response,
                   qp.Priority,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS ActionDT
				   IIF(qp.RecStatus = 'O', IIF(@sActionDT >= qp.ActionDT, @sActionDT, qp.ActionDT), qp.ActionDT) AS ActionDT
            FROM @vDataSet_SMSQueProcs        AS qp
            LEFT JOIN dbo.PitTran             AS pt
                ON qp.ReferRID = pt.RowID
            LEFT JOIN RollsMary.dbo.mSysTable AS mst
                ON mst.wItemCode IN ( 'PROPS_CHIP_ACCT', 'PROPS_CHIP_ACCT_SCMV3' )
                   AND mst.wValue = pt.AgentCodeIn
            WHERE qp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP', 'MD_TRIP' )
                  AND mst.wValue IS NULL;
        END;
        ELSE IF @pActionType = 'U'
        BEGIN
            -- Comment field(s) not allow to update
            -- For exmaple Here, wCashChip & wNNChip is not allowed to update
            UPDATE ci
            SET ci.CompNo = tmp.CompNo,
                ci.SMSType = tmp.SMSType,
                ci.ReferRID = tmp.ReferRID,
                ci.UUID = tmp.UUID,
                ci.JsonRequest = tmp.JsonRequest,
                ci.JsonContent = tmp.JsonContent,
                ci.RecStatus = tmp.RecStatus,
                ci.UpdDT = @sNow,
                ci.UpdBy = tmp.UpdBy,
                ci.Response = tmp.Response,
                ci.Priority = tmp.Priority,
                ci.ActionDT = tmp.ActionDT
            FROM dbo.SMSQueProcs             AS ci
            INNER JOIN @vDataSet_SMSQueProcs AS tmp
                ON ci.RowID = tmp.RowID;
        END;
        ELSE IF @pActionType = 'D'
        BEGIN
            --DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
            -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
            RAISERROR('Deleted operation is not allowed', 16, 1);
        END;

        -- Return RowID affected
        IF @pIsReturnRID = 'Y'
        BEGIN
            SELECT RowID AS RowID
            FROM @vDataSet_SMSQueProcs;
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
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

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
