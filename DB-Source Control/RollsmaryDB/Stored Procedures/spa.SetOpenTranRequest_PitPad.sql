SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOpenTranRequest_PitPad]
(
    @pXMLhdr XML,
	@pXMLdtl XML,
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

	/*
	DECLARE @sResultSet TABLE (
      RowID  BIGINT
    )     
    SELECT * FROM @sResultSet; RETURN
	--*/

    DECLARE @sThisTableName VARCHAR(50) = 'eOpenTranRequest',
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
			@sDocHandle INT,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;

			CREATE TABLE #RowID_SetOpenTranRequest(
				RowID BIGINT
			)

			INSERT #RowID_SetOpenTranRequest
			EXEC [spa].[SetOpenTranRequest]
				@pXML = @pXMLhdr,
				@pMainCompNo = @pMainCompNo,
				@pTestMode = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
				@pNonceToken = '',
				@pReturnResultSet = 'Y',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT
				
			SET @sRowID = (Select RowID from #RowID_SetOpenTranRequest)

			EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLdtl;

			SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
				   *
			INTO #sDataSet_SetOpenTranRequestDtl_dummy
			FROM
				OPENXML(@sDocHandle, 'DataSet/Record', 1)
				WITH
				(
					RowId BIGINT,
					wRequestRid BIGINT,
					wToAgentCodeIn VARCHAR(14),
					wAction VARCHAR(20),
					wAmount NUMERIC,
					wUpdBy BIGINT,
					wUpdDt DATETIME2,
					RecordState VARCHAR(1)
				);

			UPDATE #sDataSet_SetOpenTranRequestDtl_dummy SET wRequestRid = @sRowID;

			SET @pXMLdtl = (SELECT * from #sDataSet_SetOpenTranRequestDtl_dummy
			FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC [spa].[SetOpenTranRequestDtl]
				@pXML = @pXMLdtl,
				@pMainCompNo = @pMainCompNo,
				@pTestMode = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
				@pNonceToken = '',
				@pReturnResultSet = 'N',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

        END;

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END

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
    IF OBJECT_ID('tempdb..#sDataSet_SetOpenTranRequestDtl_dummy') IS NOT NULL
        DROP TABLE #sDataSet_SetOpenTranRequestDtl_dummy;
	IF OBJECT_ID('tempdb..#RowID_SetOpenTranRequest') IS NOT NULL
        DROP TABLE #RowID_SetOpenTranRequest;
END;
GO
