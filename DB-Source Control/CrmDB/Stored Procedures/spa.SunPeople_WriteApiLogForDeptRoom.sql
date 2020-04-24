SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SunPeople_WriteApiLogForDeptRoom]
    @pXML   XML
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sURL           NVARCHAR(1000),
                @sApiName       NVARCHAR(100),
                @sMainCompNo    INT = 10,
                @sNow           DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sToken         NVARCHAR(64) = '007f6c988553e05a49e129099e969a90',
                @sGroupID       NVARCHAR(64),
                @sSender        NVARCHAR(64),
                @sPostData      NVARCHAR(MAX),
                @sAPILogErrCode INT,
                @sAPILogErrMsg  NVARCHAR(200);

        SET @sApiName = 'CRM_Api_SunPeople_DeptRoomMessage';
        SET @sURL = (SELECT TOP(1) wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'SUNPEOPLE_DEPTROOMIMMESSAGE_URL_V1');
        
        ----------------------------------------------------------------
        DECLARE @vDeptRespRoom_DataSet TABLE (
            RowNum              INT,            -- 行號
            wRequestNo          VARCHAR(32),    -- 需求編號
            wDeptReqRoomRID     BIGINT,         -- dbo.eDeptReqRoom.RowID
            wDeptRespRoomRID    BIGINT,         -- dbo.eDeptRespRoom.RowID
            wAgentCode_Display  NVARCHAR(64),   -- 戶口號碼
            wAgentCode_Name     NVARCHAR(64),   -- 戶口名稱
            wApplyStaff         NVARCHAR(64),   -- 要求人
            wFollowStaff        NVARCHAR(64),   -- 跟進人
            wDeptStatus         NVARCHAR(16),   -- 部門狀態
            wDeptStatusName     NVARCHAR(16),
            wType               VARCHAR(32)     -- Message類型
        );

        INSERT INTO @vDeptRespRoom_DataSet (
            RowNum,
            wRequestNo,
            wDeptReqRoomRID,
            wDeptRespRoomRID,
            wAgentCode_Display,
            wAgentCode_Name,
            wApplyStaff,
            wFollowStaff,
            wDeptStatus,
            wDeptStatusName,
            wType
        )
        SELECT  RowNum              = ROW_NUMBER() OVER (ORDER BY @sNow),
                wRequestNo          = T.tmp.value('@wRequestNo',            'VARCHAR(32)'),
                wDeptReqRoomRID     = T.tmp.value('@wDeptReqRoomRID',       'BIGINT'),
                wDeptRespRoomRID    = T.tmp.value('@wDeptRespRoomRID',      'BIGINT'),
                wAgentCode_Display  = T.tmp.value('@wAgentCode_Display',    'NVARCHAR(64)'),
                wAgentCode_Name     = T.tmp.value('@wAgentCode_Name',       'NVARCHAR(64)'),
                wApplyStaff         = T.tmp.value('@wApplyStaff',           'NVARCHAR(64)'),
                wFollowStaff        = T.tmp.value('@wFollowStaff',          'NVARCHAR(64)'),
                wDeptStatus         = T.tmp.value('@wDeptStatus',           'NVARCHAR(16)'),
                wDeptStatusName     = T.tmp.value('@wDeptStatusName',       'NVARCHAR(16)'),
                wType               = T.tmp.value('@wType',                 'VARCHAR(32)')
        FROM @pXML.nodes('/DataSet/Record') T(tmp);
        
        -- Write Api Log
        ----------------------------------------------------------------
        DECLARE @pRequestNo          NVARCHAR(256),
                @pDeptReqRoomRID     BIGINT,
                @pDeptRespRoomRID    BIGINT,
                @pAgentCode_Display  NVARCHAR(64),
                @pAgentCode_Name     NVARCHAR(64),
                @pApplyStaff         NVARCHAR(64),
                @pFollowStaff        NVARCHAR(64),
                @pDeptStatus         NVARCHAR(64),
                @pDeptStatusName     NVARCHAR(64),
                @pType               NVARCHAR(64);

        DECLARE @sRuningIndex INT,
                @sRecCount    INT;

        SET @sRuningIndex = 0;
        SET @sRecCount = (SELECT COUNT(1) FROM @vDeptRespRoom_DataSet);

        WHILE @sRuningIndex < @sRecCount
        BEGIN
            SET @sRuningIndex = @sRuningIndex + 1;

            SELECT  @pRequestNo          = wRequestNo,
                    @pDeptReqRoomRID     = wDeptReqRoomRID,
                    @pDeptRespRoomRID    = wDeptRespRoomRID,
                    @pAgentCode_Display  = wAgentCode_Display,
                    @pAgentCode_Name     = wAgentCode_Name,
                    @pApplyStaff         = wApplyStaff,
                    @pFollowStaff        = wFollowStaff,
                    @pDeptStatus         = wDeptStatus,
                    @pDeptStatusName     = wDeptStatusName,
                    @pType               = wType
            FROM @vDeptRespRoom_DataSet
            WHERE RowNum = @sRuningIndex;

            IF ISNULL(@pApplyStaff, '') = '' OR ISNULL(@pRequestNo, '') NOT LIKE 'P%'
                CONTINUE;

            SET @pRequestNo = CONCAT('[', @pRequestNo, ']', '(assistant://allocateroom?request_no=', @pRequestNo, ')');

            -- 轉換部門狀態
            ----------------------------------------------------------------
            IF @pType = 'DeptStatus' AND ISNULL(@pDeptStatus, '') <> ''
            BEGIN
                SET @pDeptStatusName = CONCAT('<', @pDeptStatusName, '>', CASE @pDeptStatus WHEN 'CS_RC' THEN N'(有房可安排)' 
                                                                                            WHEN 'CS_RU' THEN N'(無法安排已推介其他酒店)' 
                                                                                            WHEN 'CS_RQ' THEN N'(需排隊會盡快回覆)' 
                                                                                            ELSE N'' END
                                             );

                SET @sPostData = CONCAT(
                    '{', 
                        '"names":"', @pApplyStaff, '"',
                        ',"token":"', @sToken, '"',
                        ',"sender":"', @sSender, '"',
                        ',"text":"', N'訂單編號：', @pAgentCode_Display, ' ', @pAgentCode_Name, ' ', @pRequestNo, N'狀態轉變為：', @pDeptStatusName, N'，請至派房管理內查閱並回覆狀態。"',
                        ',"group_id":"', @sGroupID, '"',
                    '}'
                );
            END

            -- ChatBox留言
            ----------------------------------------------------------------
            IF @pType = 'IM'
            BEGIN
                SET @sPostData = CONCAT(
                    '{', 
                        '"names":"', @pApplyStaff, '"',
                        ',"token":"', @sToken, '"',
                        ',"sender":"', @sSender, '"',
                        ',"text":', N'"訂單編號：', @pAgentCode_Display, ' ', @pAgentCode_Name, ' ', @pRequestNo, N'，有一則新留言，請至派房管理內查閱並回覆。"',
                        ',"group_id":"', @sGroupID, '"',
                    '}'
                );
            END

            -- 有跟進人
            ----------------------------------------------------------------
            IF @pType = 'FollowUser' AND ISNULL(@pFollowStaff, '') <> ''
            BEGIN
                SET @sPostData = CONCAT(
                    '{', 
                        '"names":"', @pApplyStaff, '"',
                        ',"token":"', @sToken, '"',
                        ',"sender":"', @sSender, '"',
                        ',"text":', N'"訂單編號：', @pAgentCode_Display, ' ', @pAgentCode_Name, ' ', @pRequestNo, N'已有跟進人：', @pFollowStaff, N'，請至派房管理內查閱。"',
                        ',"group_id":"', @sGroupID, '"',
                    '}'
                );
            END

            -- 完成訂單
            ----------------------------------------------------------------
            IF @pType = 'RespStatus_C'
            BEGIN
                SET @sPostData = CONCAT(
                    '{', 
                        '"names":"', @pApplyStaff, '"',
                        ',"token":"', @sToken, '"',
                        ',"sender":"', @sSender, '"',
                        ',"text":', N'"訂單編號：', @pAgentCode_Display, ' ', @pAgentCode_Name, ' ', @pRequestNo, N'已完成，請至派房管理內查閱。"',
                        ',"group_id":"', @sGroupID, '"',
                    '}'
                );
            END

            -- 取消訂單
            ----------------------------------------------------------------
            IF @pType = 'RespStatus_CL'
            BEGIN
                SET @sPostData = CONCAT(
                    '{', 
                        '"names":"', @pApplyStaff, '"',
                        ',"token":"', @sToken, '"',
                        ',"sender":"', @sSender, '"',
                        ',"text":', N'"訂單編號：', @pAgentCode_Display, ' ', @pAgentCode_Name, ' ', @pRequestNo, N'已取消，請至派房管理內查閱。"',
                        ',"group_id":"', @sGroupID, '"',
                    '}'
                );
            END
            
            IF ISNULL(@sPostData, '') <> '' AND ISNULL(@sURL, '') <> ''
            BEGIN
                BEGIN TRY
                    EXEC RollsMary.spa.WriteApiLog  @pCompNo    = @sMainCompNo, 
                                                    @pApiName   = @sApiName, 
                                                    @pQueryStr  = @sURL, 
                                                    @pPostData  = @sPostData, 
                                                    @pTranType  = 'O', 
                                                    @pSrc       = 'MARY', 
                                                    @pResponse  = N'', 
                                                    @pFailCnt   = 0, 
                                                    @pReferRID  = 0, 
                                                    @pStatus    = 'O', 
                                                    @pActionDt  = NULL, 
                                                    @pType      = 'SYNC', 
                                                    @pRtnCode   = @sAPILogErrCode OUTPUT, 
                                                    @pErrMsg    = @sAPILogErrMsg OUTPUT;
                END TRY
                BEGIN CATCH
                
                END CATCH
            END
            ----------------------------------------------------------------
        END
    END
GO
