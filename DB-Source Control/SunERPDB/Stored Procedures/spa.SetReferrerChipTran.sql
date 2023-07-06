SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReferrerChipTran]
    @pBaseJson NVARCHAR(MAX),
    @pJson NVARCHAR(MAX),
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pIsReturnRID CHAR(1) = 'Y',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;


    DECLARE @sBeginTranCount INT = 0,
            @sThisTableName VARCHAR(50) = 'ReferrerChipTran', -- For RowID
            @sRowID BIGINT = 0,
            @sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
            @sTestMode INT = 0,                               -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
            @sNonceToken VARCHAR(64);

    DECLARE @BaseJsonDataTable TABLE
    (
        TestMode INT,
        NonceToken VARCHAR(64)
    );

    DECLARE @vDataSet_SetReferrerChipTran TABLE
    (
        RowID BIGINT,
        CrtTimestamp DATETIME2(7),
        ReferrerProfileRID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
        TranType VARCHAR(2),
        SubType VARCHAR(10),
        CurrCode VARCHAR(3),
        FxRate NUMERIC(12, 6),
        Amt NUMERIC(18, 4),
        TotSetAmt NUMERIC(18, 4),
        UUID VARCHAR(30),
        IsTransfer CHAR(1),
        CustomerRid BIGINT,
        SysRemark NVARCHAR(1500),
        Remark NVARCHAR(1500),
        UpdBy BIGINT,
        UpdDT DATETIME2(7),
        AuthBy BIGINT,
		RecordSource VARCHAR(10)
    );

    -- insert baseJson and Json into temp tables 
    INSERT INTO @BaseJsonDataTable
    (
        TestMode,
        NonceToken
    )
    SELECT TestMode,
           NonceToken
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT '$.TestMode',
            NonceToken VARCHAR(64) '$.NonceToken'
        );

    IF EXISTS (SELECT 1 FROM @BaseJsonDataTable b)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(b.TestMode, 0),
               @sNonceToken = ISNULL(b.NonceToken, '')
        FROM @BaseJsonDataTable b;
    END;

    INSERT INTO @vDataSet_SetReferrerChipTran
    (
        RowID,
        CrtTimestamp,
        ReferrerProfileRID,
		CompNo,
		CageCodeIn,
        TranType,
        SubType,
        CurrCode,
        FxRate,
        Amt,
        TotSetAmt,
        UUID,
        IsTransfer,
        CustomerRid,
        SysRemark,
        Remark,
        UpdBy,
        UpdDT,
        AuthBy,
		RecordSource
    )
    SELECT RowID,
           CrtTimestamp,
           ReferrerProfileRID,
		   CompNo,
		   CageCodeIn,
           TranType,
           SubType,
           CurrCode,
           FxRate,
           Amt,
           TotSetAmt,
           UUID,
           IsTransfer,
           CustomerRid,
           SysRemark,
           Remark,
           UpdBy,
           UpdDT,
           AuthBy,
		   RecordSource
    FROM
        OPENJSON(@pJson)
        WITH
        (
            RowID BIGINT '$.RowID',
            CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
            ReferrerProfileRID BIGINT '$.ReferrerProfileRID',
			CompNo INT '$.CompNo',
			CageCodeIn VARCHAR(14) '$.CageCodeIn',
            TranType VARCHAR(2) '$.TranType',
            SubType VARCHAR(10) '$.SubType',
            CurrCode VARCHAR(3) '$.CurrCode',
            FxRate NUMERIC(12, 6) '$.FxRate',
            Amt NUMERIC(18, 4) '$.Amt',
            TotSetAmt NUMERIC(18, 4) '$.TotSetAmt',
            UUID VARCHAR(30) '$.UUID',
            IsTransfer CHAR(1) '$.IsTransfer',
            CustomerRid BIGINT '$.CustomerRid',
            SysRemark NVARCHAR(1500) '$.SysRemark',
            Remark NVARCHAR(1500) '$.Remark',
            UpdBy BIGINT '$.UpdBy',
            UpdDT DATETIME2(7) '$.UpdDT',
            AuthBy BIGINT '$.AuthBy',
			RecordSource VARCHAR(10) '$.RecordSource'
        );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        -- loop here
        IF @pActionType = 'I'
        BEGIN
            EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

            INSERT INTO dbo.ReferrerChipTran
            (
                RowID,
                CrtTimestamp,
                ReferrerProfileRID,
				CompNo,
				CageCodeIn,
                TranType,
                SubType,
                CurrCode,
                FxRate,
                Amt,
                TotSetAmt,
                UUID,
                IsTransfer,
                CustomerRid,
                SysRemark,
                Remark,
                UpdBy,
                UpdDT,
                AuthBy,
				RecordSource
            )
            SELECT @sRowID,
                   @sUpdDt AS CrtTimestamp,
                   ds.ReferrerProfileRID,
				   ds.CompNo,
				   ds.CageCodeIn,
                   ds.TranType,
                   ds.SubType,
                   ds.CurrCode,
                   ds.FxRate,
                   ds.Amt,
                   ds.TotSetAmt,
                   ds.UUID,
                   ds.IsTransfer,
                   ds.CustomerRid,
                   ds.SysRemark,
                   ds.Remark,
                   ds.UpdBy,
                   @sUpdDt AS UpdDT,
                   ds.AuthBy,
				   ds.RecordSource
            FROM @vDataSet_SetReferrerChipTran ds;

            UPDATE vdssr
            SET vdssr.RowID = @sRowID
            FROM @vDataSet_SetReferrerChipTran vdssr;
        END;
        ELSE IF @pActionType = 'U'
        BEGIN
            UPDATE r
            SET r.SysRemark = tmp.SysRemark,
                r.Remark = tmp.Remark,
                r.UpdBy = tmp.UpdBy,
                r.UpdDT = @sUpdDt
            FROM dbo.ReferrerChipTran r
                INNER JOIN @vDataSet_SetReferrerChipTran tmp
                    ON tmp.RowID = r.RowID;
        END;
        ELSE IF @pActionType = 'D'
        BEGIN
            --DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
            -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
            RAISERROR('Deleted operation is not allowed', 16, 1);
        END;

        -- Return RowID affected
        IF (@pIsReturnRID = 'Y')
        BEGIN
            SELECT RowID
            FROM @vDataSet_SetReferrerChipTran;
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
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
                @sErrMessageLog NVARCHAR(4000),
                @sErrorMessage NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
            SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);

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
                                   @sErrorMessage,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;
END;
GO
