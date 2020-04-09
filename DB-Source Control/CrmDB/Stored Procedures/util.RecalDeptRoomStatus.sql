SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [util].[RecalDeptRoomStatus]
    @pXML   XML = NULL
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount    INT = 0,
                @pErrCode           INT = 0,
                @pErrMsg            NVARCHAR(200) = '';

        CREATE TABLE #vDeptReqRoom_DataSet (RowID BIGINT PRIMARY KEY);

        INSERT INTO #vDeptReqRoom_DataSet (RowID)
        SELECT tmp.RowID FROM (
            SELECT RowID = T.tmp.value('@wDeptReqRoomRid', 'BIGINT')
            FROM @pXML.nodes('DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID > 0 GROUP BY tmp.RowID;

        -- 需求狀態對照表
        DECLARE @vStatusMap AS TABLE(
            wStatus VARCHAR(20),
            wMapValue INT,
            wStatusName NVARCHAR(50)
            PRIMARY KEY(wStatus, wMapValue)
        );
        INSERT INTO @vStatusMap( 
            wStatus, 
            wMapValue, 
            wStatusName 
        )
        SELECT  wStatus     = wCode, 
                wMapValue   = wSeqNo, 
                wStatusName = wTitle
        FROM dbo.mLookUp WITH(NOLOCK)
        WHERE wType = 'DEPTROOM_RESPONSE_STATUS' AND wLangCd = 'zh-TW';

        -- 完成狀態（計算得出）
        SELECT  RowID = rep.wDeptReqRoomRid,
                wReqStatus = ( SELECT TOP(1) wStatus FROM @vStatusMap WHERE wMapValue = MIN(map.wMapValue))
        INTO #cteReqStatus
        FROM dbo.eDeptRespRoom AS rep WITH(NOLOCK)
        INNER JOIN @vStatusMap AS map ON rep.wRepStatus = map.wStatus
        INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = rep.wDeptReqRoomRid
        WHERE rep.wStatus = 'A'
            AND rep.wDeptReqRoomRid > 0
            --AND (@pXML IS NULL OR tmp.RowID IS NOT NULL)
        GROUP BY rep.wDeptReqRoomRid;

        SELECT  RowID = rep.wDeptReqRoomRid,
                wIsExtRoom = 'Y'
        INTO #cteExtRoom
        FROM dbo.eDeptRespRoom AS rep  WITH(NOLOCK)
        INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = rep.wDeptReqRoomRid
        WHERE rep.wStatus = 'A'
            AND rep.wDeptReqRoomRid > 0 
            AND rep.wIsExtRoom = 'Y' 
            -- AND (@pXML IS NULL OR tmp.RowID IS NOT NULL)
        GROUP BY rep.wDeptReqRoomRid;

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            UPDATE req
            SET wReqStatus = ISNULL(rs.wReqStatus, 'NEW'),
                wIsExtRoom = ISNULL(er.wIsExtRoom, 'N')
            FROM dbo.eDeptReqRoom req
            INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = req.RowID
            LEFT JOIN #cteReqStatus rs ON rs.RowID = req.RowID
            LEFT JOIN #cteExtRoom er ON er.RowID = req.RowID
            --WHERE @pXML IS NULL OR tmp.RowID IS NOT NULL;

            IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            BEGIN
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
        END CATCH;

        IF OBJECT_ID('tempdb..#cteReqStatus') IS NOT NULL
            DROP TABLE #cteReqStatus;

        IF OBJECT_ID('tempdb..#cteExtRoom') IS NOT NULL
            DROP TABLE #cteExtRoom;

        IF OBJECT_ID('tempdb..#vDeptReqRoom_DataSet') IS NOT NULL
            DROP TABLE #vDeptReqRoom_DataSet;
    END
GO
