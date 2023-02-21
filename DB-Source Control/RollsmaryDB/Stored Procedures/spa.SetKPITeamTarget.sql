SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetKPITeamTarget]
(
    @pXML        XML,
    @pMainCompNo INT,
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    SET FMTONLY OFF;

    DECLARE @sThisTableName VARCHAR(50) = 'eTeamTarget', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sLoopStart INT = 1,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
    );

    --SELECT * FROM @sReturnRowID
    --RETURN;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT ROW_NUMBER() OVER (ORDER BY RowID) AS wRowNum,
           *
    INTO #sDataSet_SetTeamTarget
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wCurDateTime DATETIME2,
            wDeptRid BIGINT,
            wTeamRid BIGINT,
            wYearMth VARCHAR(6),
            wGroupID VARCHAR(10),
            wType VARCHAR(30),
            wTarget DECIMAL(18, 4),
            wPoint INT,
			wAmount numeric(18, 4),
            wStatus CHAR(1),
            wUpdBy BIGINT,
            wUpdDt DATETIME2,
            wKPIType VARCHAR(20),
            RecordState VARCHAR(1)
        );

    BEGIN TRY

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetTeamTarget))
        BEGIN
            IF EXISTS
            (
                SELECT 1
                FROM #sDataSet_SetTeamTarget AS tmp
                WHERE tmp.wRowNum = @sLoopStart
                      AND tmp.wYearMth < FORMAT(dbo.fnUTC8Now(), 'yyyyMM')
            )
            BEGIN
                ;
                THROW 50001, N'不可輸入年份月份小於今天', 1;
            END;

            IF
            (
                SELECT RecordState
                FROM #sDataSet_SetTeamTarget
                WHERE wRowNum = @sLoopStart
            ) = 'I'
            BEGIN
                --IF EXISTS (	SELECT 1
                --		FROM #sDataSet_SetTeamTarget tmp
                --		INNER JOIN dbo.eTeamTarget AS ett ON tmp.wYearMth = ett.wYearMth
                --									  AND tmp.wDeptRid = ett.wDeptRid
                --									  AND tmp.wType = ett.wType
                --		WHERE tmp.wRowNum = @sLoopStart
                --			 AND ett.wStatus = 'A'
                --	 )
                --BEGIN
                --;
                --THROW 50001, N'已有相同的設定', 1;
                --END;

                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                --EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
                INSERT INTO dbo.eTeamTarget
                (
                    RowID,
                    wCurDateTime,
                    wDeptRid,
                    wTeamRid,
                    wYearMth,
                    wGroupID,
                    wType,
                    wTarget,
                    wPoint,
					wAmount,
                    wStatus,
                    wUpdBy,
                    wUpdDt,
                    wKPIType
                )
                SELECT @sRowID,
                       dbo.fnUTC8Now(),
                       wDeptRid,
                       wTeamRid,
                       wYearMth,
                       wGroupID,
                       wType,
                       wTarget,
                       wPoint,
					   wAmount,
                       wStatus,
                       wUpdBy,
                       @sUpdDt,
                       wKPIType
                FROM #sDataSet_SetTeamTarget
                WHERE wRowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM #sDataSet_SetTeamTarget
                WHERE wRowNum = @sLoopStart
            ) = 'U'
            BEGIN
                --IF EXISTS (	SELECT 1
                --		FROM [dbo].[eTeamTarget] ct
                --		INNER JOIN #sDataSet_SetTeamTarget tmp ON tmp.wRowNum = @sLoopStart
                --											AND ct.RowID = tmp.RowID
                --		WHERE ct.wYearMth < (CAST(DATEPART(YEAR, GETDATE()) AS VARCHAR(4)) + FORMAT(GETDATE(), 'MM'))
                --	 )
                --BEGIN
                --;
                --THROW 50001, N'已有相同的設定', 1;
                --END;

                --IF EXISTS (	SELECT 1
                --		FROM #sDataSet_SetTeamTarget tmp
                --		INNER JOIN dbo.eRoleTarget AS ett ON tmp.wYearMth = ett.wYearMth
                --									  AND tmp.wDeptRid = ett.wDeptRid
                --									  AND tmp.wType = ett.wType
                --		WHERE tmp.wRowNum = @sLoopStart
                --			 AND ett.wStatus = 'A'
                --			 AND tmp.RowID <> ett.RowID
                --	 )
                --BEGIN
                --;
                --THROW 50001, 'This type can only add once in the same year month', 1;
                --END;

                UPDATE ct
                SET ct.wType = tmp.wType,
                    ct.wTeamRid = tmp.wTeamRid,
                    ct.wTarget = tmp.wTarget,
                    ct.wPoint = tmp.wPoint,
					ct.wAmount = tmp.wAmount,
                    ct.wUpdBy = tmp.wUpdBy,
                    ct.wUpdDt = dbo.fnUTC8Now()
                FROM dbo.eTeamTarget AS ct
                INNER JOIN #sDataSet_SetTeamTarget AS tmp
                    ON tmp.wRowNum = @sLoopStart
                       AND ct.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM #sDataSet_SetTeamTarget
                WHERE wRowNum = @sLoopStart
            ) = 'T'
            BEGIN
                -- DELETE = Set wStatus to 'T'

                UPDATE ct
                SET ct.wStatus = 'T',
                    ct.wUpdBy = tmp.wUpdBy,
                    ct.wUpdDt = dbo.fnUTC8Now()
                FROM dbo.eTeamTarget AS ct
                INNER JOIN #sDataSet_SetTeamTarget AS tmp
                    ON tmp.wRowNum = @sLoopStart
                       AND ct.RowID = tmp.RowID;

            END;

            SET @sLoopStart = @sLoopStart + 1;
        END;

        -- Return RowID affected
        SELECT RowID AS RowID
        FROM #sDataSet_SetTeamTarget;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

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
            -- transaction created within this sp
            ROLLBACK;
        END;

        -- Write Log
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
