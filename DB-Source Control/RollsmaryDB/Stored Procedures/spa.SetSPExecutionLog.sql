SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSPExecutionLog]
(
    @pXML XML,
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

    DECLARE @sThisTableName VARCHAR(50) = 'eSPExecutionLog',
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
    INTO #sDataSet_SetSPExecutionLog
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
			RowID bigint,
			wReferRid bigint,
			wGuid varchar(30),
			wExecDateTime datetime2(7),
			wSPName varchar(255),
			wRemark nvarchar(255),
			wUpdBy varchar(255),
			wUpdDt datetime2(7),
			RecordState char(1)
        );
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetSPExecutionLog
            WHERE RecordState = 'I'
        )
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sDataSet_SetSPExecutionLog
            SET RowID = 0
            WHERE RecordState = 'I';

            SELECT @sRecCount = COUNT(*)
            FROM #sDataSet_SetSPExecutionLog;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM #sDataSet_SetSPExecutionLog
                    WHERE RecordState = 'I'
                          AND wRowNum = @sCurrIndex
                )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    UPDATE #sDataSet_SetSPExecutionLog
                    SET RowID = @sRowID
                    WHERE wRowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

            INSERT INTO [dbo].[eSPExecutionLog]
            (
				wReferRid,
				wGuid,
				wExecDateTime,
				wSPName,
				wRemark,
				wUpdBy,
				wUpdDt
            )
            SELECT
				wReferRid,
				wGuid,
				wExecDateTime,
				wSPName,
				wRemark,
				wUpdBy,
				wUpdDt
            FROM #sDataSet_SetSPExecutionLog
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetSPExecutionLog
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE otr_t
            SET 
				wReferRid = tmp.wReferRid,
				wGuid = tmp.wGuid,
				wExecDateTime = tmp.wExecDateTime,
				wSPName = tmp.wSPName,
				wRemark = tmp.wRemark,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt
            FROM [dbo].[eSPExecutionLog] otr_t
                INNER JOIN #sDataSet_SetSPExecutionLog tmp
                    ON otr_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U';
        END;

		Declare @wGuid varchar(30) = (SELECT wGuid FROM #sDataSet_SetSPExecutionLog),
		@wReferRid bigint = (SELECT wReferRid FROM #sDataSet_SetSPExecutionLog),
		@wUpdBy bigint = (SELECT wUpdBy FROM #sDataSet_SetSPExecutionLog)

		UPDATE dbo.eSpExecutionLog SET wReferRid = @wReferRid, wUpdBy = @wUpdBy
		WHERE @wGuid IS NOT NULL AND wGuid = @wGuid AND wReferRid IS NULL

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

        -- Return RowID List
        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowID
            FROM #sDataSet_SetSPExecutionLog;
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
    IF OBJECT_ID('tempdb..#sDataSet_SetSPExecutionLog') IS NOT NULL
        DROP TABLE #sDataSet_SetSPExecutionLog;
END;
GO
