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

        DECLARE @sBeginTranCount    INT = 0,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        SET @pRequestDept = NULLIF(@pRequestDept, '');
        SET @pUpdBy       = IIF(@pUpdBy <= 0, NULL, @pUpdBy);

        -- dbo.eDeptReqRoom
        -----------------------------------------------------------------------
        DECLARE @vSetDeptReqRoom_DataSet TABLE ( RowID  BIGINT, wUpdBy BIGINT);

        INSERT INTO @vSetDeptReqRoom_DataSet (RowID, wUpdBy)
        SELECT tmp.RowID, IIF(tmp.wUpdBy <= 0, NULL, tmp.wUpdBy)
        FROM (
            SELECT  RowID   = T.tmp.value('@RowID', 'BIGINT'),
                    wUpdBy  = T.tmp.value('@wUpdBy','BIGINT')
            FROM @pXML.nodes('DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID IS NOT NULL AND tmp.RowID > 0;

        -- 部門狀態
        -----------------------------------------------------------------------
        DECLARE @vDeptStatus TABLE(
            wStatus     VARCHAR(20) PRIMARY KEY,
            wStatusName NVARCHAR(50)
        );

        INSERT INTO @vDeptStatus( 
            wStatus,  
            wStatusName 
        )
        SELECT  wStatus     = wCode, 
                wStatusName = wTitle
        FROM dbo.mLookUp WITH(NOLOCK)
        WHERE wType = 'DEPTROOM_PROCESS_STATUS' AND wLangCd = 'zh-TW';

        -- dbo.eDeptRespRoom
        -----------------------------------------------------------------------
        DECLARE @vSetDeptRespRoom_DataSet TABLE ( 
            RowID                BIGINT, 
            wRequestNo           VARCHAR(32),
            wDeptReqRoomRID      BIGINT,
            wAgentCode_Display   NVARCHAR(64),
            wAgentCode_Name      NVARCHAR(64),
            wApplyStaff          NVARCHAR(64),
            wNewLatestDeptStatus VARCHAR(20), 
            wNewLatestRepStatus  VARCHAR(20), 
            wOldLatestDeptStatus VARCHAR(20), 
            wOldLatestRepStatus  VARCHAR(20), 
            wUpdBy               BIGINT 
        );

        INSERT INTO @vSetDeptRespRoom_DataSet (
            RowID, 
            wRequestNo,
            wAgentCode_Display,
            wAgentCode_Name,
            wDeptReqRoomRID,
            wApplyStaff,
            wNewLatestDeptStatus, 
            wNewLatestRepStatus, 
            wOldLatestDeptStatus, 
            wOldLatestRepStatus, 
            wUpdBy
        )
        SELECT  resp.RowID,
                req.wRequestNo,
                ma.wAgentCode_Display,
                wAgentCode_Name      = ma.wCName,
                wDeptReqRoomRID      = req.RowID,
                wApplyStaff          = ISNULL(mu.wADAccount, ''),
                wNewLatestDeptStatus = resp.wDeptStatus,
                wNewLatestRepStatus  = resp.wRepStatus,
                wOldLatestDeptStatus = resp.wLatestDeptStatus,
                wOldLatestRepStatus  = resp.wLatestRepStatus,
                wUpdBy               = COALESCE(tmp.wUpdBy, @pUpdBy, resp.wUpdBy)
        FROM dbo.eDeptRespRoom resp WITH(NOLOCK)
        INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = resp.wDeptReqRoomRid
        INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = req.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = req.wApplyStaffRid
        LEFT JOIN @vSetDeptReqRoom_DataSet tmp ON tmp.RowID = req.RowID
        WHERE resp.wStatus = 'A'
            AND req.wStatus = 'A'
            AND ( resp.wLatestDeptStatus <> resp.wDeptStatus
               OR resp.wLatestRepStatus <> resp.wRepStatus
            )
            AND ((@pXML IS NULL AND req.wIsTestMode = 'Y' AND req.wRequestDepartment = @pRequestDept) OR (tmp.RowID IS NOT NULL AND req.wIsTestMode = 'Y'));

        -----------------------------------------------------------------------
        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            UPDATE resp
            SET wGUID             = NEWID(),
                wLatestDeptStatus = tmp.wNewLatestDeptStatus,
                wLatestRepStatus  = tmp.wNewLatestRepStatus,
                wUpdDt            = @sNow,
                wUpdBy            = COALESCE(tmp.wUpdBy, @pUpdBy, resp.wUpdBy)
            FROM dbo.eDeptRespRoom resp
            INNER JOIN @vSetDeptRespRoom_DataSet tmp ON tmp.RowID = resp.RowID;

            UPDATE req
            SET wGUID       = NEWID(),
                wIsTestMode = 'N',
                wUpdDt      = @sNow,
                wUpdBy      = COALESCE(tmp.wUpdBy, @pUpdBy, req.wUpdBy)
            FROM dbo.eDeptReqRoom req
            LEFT JOIN @vSetDeptReqRoom_DataSet tmp ON tmp.RowID = req.RowID
            WHERE req.wStatus = 'A'
                AND ((@pXML IS NULL AND req.wIsTestMode = 'Y' AND req.wRequestDepartment = @pRequestDept) OR (tmp.RowID IS NOT NULL AND req.wIsTestMode = 'Y'));

            -- OP#35514，API send message至要求人sunpeople IM上
            ----------------------------------------------------------------------
            ;WITH cteResult AS (
                SELECT  tmp.wRequestNo,
                        tmp.wDeptReqRoomRID,
                        wDeptRespRoomRID = tmp.RowID,
                        tmp.wAgentCode_Display,
                        tmp.wAgentCode_Name,
                        tmp.wApplyStaff,
                        wFollowStaff = '',
                        wDeptStatus = ds.wStatus,
                        wDeptStatusName = ds.wStatusName,
                        wType = 'DeptStatus'
                FROM @vSetDeptRespRoom_DataSet tmp
                INNER JOIN @vDeptStatus ds ON ds.wStatus = tmp.wNewLatestDeptStatus
                WHERE tmp.wApplyStaff <> ''
                    AND tmp.wNewLatestDeptStatus <> tmp.wOldLatestDeptStatus
                UNION ALL
                SELECT tmp.wRequestNo,
                        tmp.wDeptReqRoomRID,
                        wDeptRespRoomRID = tmp.RowID,
                        tmp.wAgentCode_Display,
                        tmp.wAgentCode_Name,
                        tmp.wApplyStaff,
                        wFollowStaff = '',
                        wDeptStatus = '',
                        wDeptStatusName = '',
                        wType = CONCAT('RespStatus', '_', tmp.wNewLatestRepStatus)
                FROM @vSetDeptRespRoom_DataSet tmp
                WHERE tmp.wApplyStaff <> ''
                    AND tmp.wNewLatestRepStatus IN ('C', 'CL')
                    AND tmp.wNewLatestRepStatus <> tmp.wOldLatestRepStatus
            )

            SELECT @pXML = (
                SELECT wRequestNo,
                       wDeptReqRoomRID,
                       wDeptRespRoomRID,
                       wAgentCode_Display,
                       wAgentCode_Name,
                       wApplyStaff,
                       wDeptStatus,
                       wType 
                FROM cteResult
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF @pXML IS NOT NULL
                EXEC spa.SunPeople_WriteApiLogForDeptRoom @pXML;
                
            ----------------------------------------------------------------------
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
