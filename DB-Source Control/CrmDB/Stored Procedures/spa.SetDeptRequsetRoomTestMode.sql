SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetDeptRequsetRoomTestMode]
    @pXML           XML,
    @pRequestDept   NVARCHAR(30),
    @pUpdBy         BIGINT,
    @pMainCompNo    INT,
    @pTestMode      INT = 0,
    @pErrCode       INT = 0 OUTPUT ,
    @pErrMsg        NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------
        --DECLARE @vResult TABLE (RowID BIGINT);

        --SELECT * FROM @vResult;
        -------------------------------------------------

        DECLARE @sBeginTranCount    INT = 0,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        SET @pRequestDept = NULLIF(@pRequestDept, '');
        SET @pUpdBy = IIF(@pUpdBy <= 0, NULL, @pUpdBy);

        DECLARE @vSetDeptReqRoom_DataSet TABLE ( RowID  BIGINT, wUpdBy BIGINT);

        INSERT INTO @vSetDeptReqRoom_DataSet (RowID, wUpdBy)
        SELECT tmp.RowID, tmp.wUpdBy
        FROM (
            SELECT  RowID = T.tmp.value('@RowID',   'BIGINT'),
                    wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT')
            FROM @pXML.nodes('DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID > 0;

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            UPDATE resp
            SET wLatestDeptStatus = resp.wDeptStatus,
                wLatestRepStatus = resp.wRepStatus,
                wUpdBy = COALESCE(tmp.wUpdBy, @pUpdBy, resp.wUpdBy),
                wUpdDt = @sNow
            FROM dbo.eDeptRespRoom resp
            INNER JOIN dbo.eDeptReqRoom req ON req.RowID = resp.wDeptReqRoomRid
            LEFT JOIN @vSetDeptReqRoom_DataSet tmp ON tmp.RowID = req.RowID
            WHERE resp.wStatus = 'A'
                AND req.wStatus = 'A'
                AND ( resp.wLatestDeptStatus <> resp.wDeptStatus
                    OR resp.wLatestRepStatus <> resp.wRepStatus
                )
                AND ((@pXML IS NULL AND req.wIsTestMode = 'Y' AND req.wRequestDepartment = @pRequestDept) OR tmp.RowID IS NOT NULL);

            UPDATE req
            SET wIsTestMode = 'N',
                wUpdBy = COALESCE(tmp.wUpdBy, @pUpdBy, req.wUpdBy),
                wUpdDt = @sNow
            FROM dbo.eDeptReqRoom req
            LEFT JOIN @vSetDeptReqRoom_DataSet tmp ON tmp.RowID = req.RowID
            WHERE req.wStatus = 'A'
                AND ((@pXML IS NULL AND req.wIsTestMode = 'Y' AND req.wRequestDepartment = @pRequestDept) OR (tmp.RowID IS NOT NULL AND req.wIsTestMode = 'Y'));

            IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN
                ELSE
                    COMMIT TRAN;
            END

        END TRY
        BEGIN CATCH
            DECLARE @xstate INT ,
                    @sProcedureName VARCHAR(100) ,
                    @sCatchErrorCode INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @sRtnCodeLog INT ,
                    @sErrMessageLog NVARCHAR(4000);
	        
            SET @xstate             = XACT_STATE();
            SET @sProcedureName     = OBJECT_NAME(@@PROCID);
            SET @sCatchErrorCode    = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            
            SET @pErrCode = IIF(ISNULL(@pErrCode, 0) = 0, @sCatchErrorCode, @pErrCode);
            SET @pErrMsg = CONCAT(IIF(ISNULL(@pErrMsg, '') = '', '', @pErrMsg + CHAR(10)), '(', @sCatchErrorCode, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK TRAN;
            END
            ELSE
                THROW;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
    END
GO
