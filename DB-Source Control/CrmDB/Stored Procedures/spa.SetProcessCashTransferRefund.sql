SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessCashTransferRefund]
-- Add the parameters for the stored procedure here
(
    @pXML XML,
    @pMainCompNo INT,
    @pReturnResultSet CHAR(1) = 'N',
    @pNonceToken VARCHAR(64),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Result AS TABLE
    (
        RowID BIGINT
    );

    --SELECT * FROM @Result
    DECLARE @sBeginTranCount INT = 0,
            @sDocHandle INT;


    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
           *
    INTO #sDataSet_ProcessCashTransferRefund
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wRefNo VARCHAR(30),
            wRefRID BIGINT,
            wInAgentCodeIn VARCHAR(14),
            wOutAgentCodeIn VARCHAR(14),
            wCurrCode VARCHAR(3),
            wAmount DECIMAL(18, 4),
            wType VARCHAR(10),
            wRemark NVARCHAR(1000),
            wStatus CHAR(1),
            wTransferGUID VARCHAR(30),
            wCrtBy BIGINT,
            wCrtDt DATETIME2(7),
            wUpdBy BIGINT,
            wUpdDt DATETIME2(7),
			wCancelReason NVARCHAR(200),
            RecordState VARCHAR(1)
        );

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
        ------ Checking -----
		IF NOT EXISTS
		(
			SELECT 1
			FROM SUNERP.dbo.LookUpItem lui
				INNER JOIN #sDataSet_ProcessCashTransferRefund spc
					ON lui.RecCode = spc.wUpdBy
			WHERE lui.RecType = 'CASH_TRANSFER_REFUND'
				  AND lui.RecStatus = 'A'
		)
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'此經手人沒有審批人權限';
			RAISERROR(@pErrMsg, 16, 1);
		END;

        INSERT INTO @Result
        (
            RowID
        )
        EXEC spa.SetCashTransferRefund @pXML = @pXML,                         -- xml
                                       @pMainCompNo = @pMainCompNo,           -- int
                                       @pReturnResultSet = @pReturnResultSet, -- char(1)
                                       @pNonceToken = @pNonceToken,           -- varchar(64)
                                       @pErrCode = @pErrCode OUTPUT,          -- int
                                       @pErrMsg = @pErrMsg OUTPUT;            -- nvarchar(200)

        IF @pErrCode <> 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowID
            FROM @Result;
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
            IF @xstate != 0
                ROLLBACK;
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

    IF OBJECT_ID('tempdb..#sDataSet_ProcessCashTransferRefund') IS NOT NULL
        DROP TABLE #sDataSet_ProcessCashTransferRefund;
END;
GO
