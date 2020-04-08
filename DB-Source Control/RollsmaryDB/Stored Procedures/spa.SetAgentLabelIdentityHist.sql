SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentLabelIdentityHist]
(
    @pXML        XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sThisTableName  VARCHAR(50) = 'mAgentLabelIdentityHist', -- For RowID
            @sBeginTranCount INT         = 0,
            @sLoopStart      INT         = 1,
            @sRowID          BIGINT      = 0,
            @sDocHandle      INT,
            @sNow            DATETIME2   = dbo.fnUTC8Now(),
            @sYearMth        VARCHAR(6)  = dbo.fnGetNowPeriodYearMonth(95);

    SET @sBeginTranCount = @@TRANCOUNT;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    --SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID), *
    SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS wRowNum,
           *
    INTO #sDataSet_SetAgentLabelIdentityHist
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            wAgentCodeIn VARCHAR(14),
            wDepartmentCD VARCHAR(30),
            wYearMth VARCHAR(6),
            wType VARCHAR(30),
            wValue VARCHAR(50),
            wUpdBy BIGINT,
            wUpdDt DATETIME2(7),
            RecordState VARCHAR(1)
        );

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        -- Change Insert to Update if record already existing in DB
        UPDATE sdssalih
        SET sdssalih.RecordState = 'U'
        FROM #sDataSet_SetAgentLabelIdentityHist AS sdssalih
        INNER JOIN dbo.mAgentLabelIdentityHist   AS malih
            ON malih.wAgentCodeIn = sdssalih.wAgentCodeIn
               AND malih.wDepartmentCD = sdssalih.wDepartmentCD
               AND malih.wType = sdssalih.wType
               AND malih.wYearMth = IIF(ISNULL(sdssalih.wYearMth, '') = '', @sYearMth, sdssalih.wYearMth)
               AND sdssalih.RecordState = 'I';

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetAgentLabelIdentityHist))
        BEGIN
            IF
            (
                SELECT RecordState
                FROM #sDataSet_SetAgentLabelIdentityHist
                WHERE wRowNum = @sLoopStart
            ) = 'I'
            BEGIN
                INSERT INTO dbo.mAgentLabelIdentityHist
                (
                    wAgentCodeIn,
                    wDepartmentCD,
                    wYearMth,
                    wType,
                    wValue,
                    wUpdBy,
                    wUpdDt
                )
                SELECT
                    -- Can use 
                    -- SELECT dbo.fnGetAllFieldNameInTable('mAgentLabelIdentityHist','ct','N','N','Y','tmp') 
                    -- to get below string
                    wAgentCodeIn,
                    wDepartmentCD,
                    IIF(ISNULL(wYearMth, '') = '', @sYearMth, wYearMth),
                    wType,
                    wValue,
                    wUpdBy,
                    ISNULL(wUpdDt, @sNow)
                FROM #sDataSet_SetAgentLabelIdentityHist
                WHERE wRowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM #sDataSet_SetAgentLabelIdentityHist
                WHERE wRowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE ct
                SET ct.wAgentCodeIn = tmp.wAgentCodeIn,
                    ct.wDepartmentCD = tmp.wDepartmentCD,
                    ct.wYearMth = IIF(ISNULL(tmp.wYearMth, '') = '', @sYearMth, tmp.wYearMth),
                    ct.wType = tmp.wType,
                    ct.wValue = tmp.wValue,
                    ct.wUpdBy = tmp.wUpdBy,
                    ct.wUpdDt = ISNULL(tmp.wUpdDt, @sNow)
                FROM dbo.mAgentLabelIdentityHist               AS ct
                INNER JOIN #sDataSet_SetAgentLabelIdentityHist AS tmp
                    ON tmp.wAgentCodeIn = ct.wAgentCodeIn
                       AND tmp.wDepartmentCD = ct.wDepartmentCD
                       AND tmp.wType = ct.wType
                       AND tmp.wYearMth = ct.wYearMth
					   AND tmp.wValue <> ct.wValue
                       AND tmp.wRowNum = @sLoopStart;

            END;

            SET @sLoopStart = @sLoopStart + 1;
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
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

        SELECT @sErrorNum          = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate             = XACT_STATE(),
               @sProcedureName     = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            ROLLBACK;
        END;

        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;


GO
