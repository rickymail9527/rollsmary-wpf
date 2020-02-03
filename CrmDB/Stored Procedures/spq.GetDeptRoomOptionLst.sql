SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetDeptRoomOptionLst]
    @pLangCd    VARCHAR(10) = 'zh-TW'
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------------------
        -- DECLARE @vResult TABLE (wValue XML);

        -- SELECT * FROM @vResult;
        -------------------------------------------------------------
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        DECLARE @vXML       XML,
                @vResultXML XML;

        SET @vResultXML = N'<OptionLst />';

        -- Request Department
        -------------------------------------------------------------
        DECLARE @vDeptRoomDepartment TABLE(
            wCode       NVARCHAR(50) PRIMARY KEY, 
            wTitle      NVARCHAR(50), 
            wSeqNo      INT,
            wStatus     CHAR(1)
        );
        INSERT INTO @vDeptRoomDepartment (
            wCode, 
            wTitle, 
            wSeqNo,
            wStatus
        )
        SELECT  wCode,
                wTitle,
                wSeqNo,
                wStatus = IIF(wStatus = 'A' AND wCanSelect = 'Y', 'A', 'T')
        FROM dbo.mLookUp WITH(NOLOCK)
        WHERE wType = 'DEPTREQROOM_DEPARMENT'
            AND wLangCd = @pLangCd;

        SET @vXML = (
            SELECT  wCode, 
                    wTitle, 
                    wSeqNo,
                    wStatus
            FROM @vDeptRoomDepartment            
            FOR XML RAW('RequestDept'), ROOT('RequestDeptLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Region
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  wCode,
                    wTitle,
                    wStatus
            FROM dbo.mLookUp WITH(NOLOCK)
            WHERE wType = 'REGION'
                AND wLangCd = @pLangCd
            FOR XML RAW('Region'), ROOT('RegionLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Event Type
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  wCode,
                    wTitle,
                    wSeqNo,
                    wStatus
            FROM dbo.mLookUp WITH(NOLOCK)
            WHERE wLangCd = @pLangCd
                AND wType = 'DEPTREQROOM_EVENT_TYPE'
            FOR XML RAW('EventType'), ROOT('EventTypeLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Dept Status
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  wCode,
                    wTitle,
                    wColor = CASE wCode WHEN 'RA'    THEN '#FFF5A623'   -- 需求申请 --> CL
                                        WHEN 'CB'    THEN '#FFF5A623'   -- 客人自訂 --> CL3
                                        WHEN 'RQ'    THEN '#FFF5A623'   -- 排隊 --> CB、CL
                                        WHEN 'CL'    THEN '#FFD74153'   -- 取消行程 --> 
                                        WHEN 'CS_RQ' THEN '#FFF5A623'   -- CS排隊
                                        WHEN 'CS_RU' THEN '#FFF5A623'   -- CS更正 --> CL2
                                        WHEN 'CS_RA' THEN '#FF4B8C00'   -- CS直批 --> CL3
                                        WHEN 'CS_RC' THEN '#FF4B8C00'   -- CS確認 --> CL2
                                        WHEN 'CS_RJ' THEN '#FFD74153'   -- CS拒絕 --> CS_RJ
                                        WHEN 'CS_ST' THEN '#FF4B8C00'   -- CS轉介太旅
                                        WHEN 'CS_AH' THEN '#FF4B8C00'   -- 確認派房
                                        WHEN 'CS_UQ' THEN '#FFD74153'   -- 不達標
                                        WHEN 'CS_MM' THEN '#FFD74153'   -- 輸入錯誤
                                        WHEN 'RC'    THEN '#FF4B8C00'   -- 需要確認  --> CL3
                                        WHEN 'RU'    THEN '#FFF5A623'   -- 需要更正  --> CL2
                                        WHEN 'CL2'   THEN '#FFD74153'   -- 取消行程(2)
                                        WHEN 'CL3'   THEN '#FFD74153'   -- 取消行程(3)
                                        WHEN 'TK'    THEN '#FF4B8C00'   -- 已取匙
                                        ELSE '' END,
                    wSeqNo,
                    wStatus
            FROM dbo.mLookUp WITH(NOLOCK)
            WHERE wLangCd = @pLangCd
                AND wType = 'DEPTROOM_PROCESS_STATUS'
            FOR XML RAW('DeptStatus'), ROOT('DeptStatusLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Request/Response Status
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  wCode,
                    wTitle,
                    wColor = CASE wCode WHEN 'NEW' THEN '#FF4B8C00'  -- 新增中
                                        WHEN 'P'   THEN '#FFF5A623'  -- 處理中
                                        WHEN 'C'   THEN '#FF347BCC'  -- 完成
                                        WHEN 'RJ'  THEN '#FFD74153'  -- 已拒絕
                                        WHEN 'UQ'  THEN '#FFD74153'  -- 不達標
                                        WHEN 'CL'  THEN '#FFD74153'  -- 取消
                                        ELSE '' END,
                    wSeqNo,
                    wStatus
            FROM dbo.mLookUp WITH(NOLOCK)
            WHERE wLangCd = @pLangCd
                AND wType = 'DEPTROOM_RESPONSE_STATUS'
            ORDER BY wSeqNo
            FOR XML RAW('RequestStatus'), ROOT('RequestStatusLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- dbo.mHotel
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  RowID, 
                    wCode, 
                    wName = CASE @pLangCd WHEN 'en-GB' THEN wEname
                                          ELSE wName END, 
                    wRegion, 
                    wIsBase, 
                    wStatus 
            FROM dbo.mHotel WITH(NOLOCK)
            FOR XML RAW('Hotel'), ROOT('HotelLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- dbo.mHotelRoom
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  RowID, 
                    wCode, 
                    wName, 
                    wHotelRID, 
                    wStatus 
            FROM dbo.mHotelRoom WITH(NOLOCK)
            FOR XML RAW('HotelRoom'), ROOT('HotelRoomLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- 特别事件
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  RowID,
                    wName ,
                    wCode,
                    wStartDate,
                    wEndDate,
                    wBookingStartDate,
                    wBookingEndDate,
                    wColorRGB,
                    wStatus
            FROM dbo.mEvent
            FOR XML RAW('Event'), ROOT('EventLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Agent Account Type
        -------------------------------------------------------------
        SET @vXML = (
            SELECT wCode,
                   wTitle,
                   wBackground,
                   wForeground,
                   wSeqNo 
            FROM dbo.fnGetAgentAccountType(@pLangCd)
            FOR XML RAW ('AccountType'), ROOT('AccountTypeLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Agent Type
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  wCode,
                    wTitle,
                    wBackground,
                    wForeground,
                    wSeqNo
            FROM dbo.fnGetAgentType(@pLangCd) 
            FOR XML RAW('AgentType'), ROOT('AgentTypeLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Agent Identity Type
        -------------------------------------------------------------
        SET @vXML = (
            SELECT wCode,
                   wTitle,
                   wBackground,
                   wForeground,
                   wSeqNo 
            FROM dbo.fnGetAgentIdentityType(@pLangCd) 
            FOR XML RAW('IdentityType'), ROOT('IdentityTypeLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Agent Important Level
        -------------------------------------------------------------
        SET @vXML = '
            <AgentLevelLst>
                <AgentLevel wCode="1" wTitle="1" wBackground="#D10820"/>
                <AgentLevel wCode="2" wTitle="2" wBackground="#F5A623"/>
                <AgentLevel wCode="3" wTitle="3" wBackground="#7367BA"/>
                <AgentLevel wCode="4" wTitle="4" wBackground="#B2B2B2"/>
                <AgentLevel wCode="5" wTitle="5" wBackground="#5C5A6A"/>
                <AgentLevel wCode="6" wTitle="6" wBackground="#C2DEFF"/>
            </AgentLevelLst>
        ';

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -- Staff
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  u.RowID,
                    u.wCName,
                    wEName = u.wName,
                    u.wDept, -- 部門
                    wPrivateTel = CONCAT(IIF(NULLIF(u.wPrivateTelCountryCode, '') IS NULL, '', '+' + REPLACE(u.wPrivateTelCountryCode, '+', '')),
                                         IIF(NULLIF(u.wPrivateTel, '') IS NULL, '', '-' + REPLACE(u.wPrivateTel, '-', ''))), -- 刪除空白電話（原來顯示成：+-）
                
                    u.wStatus -- 狀態
            FROM RollsMary.dbo.mUsr u WITH(NOLOCK)
            INNER JOIN @vDeptRoomDepartment dept ON dept.wCode = u.wDept
            FOR XML RAW('Staff'), ROOT('StaffLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]');

        -------------------------------------------------------------
        SELECT wValue = @vResultXML;
    END
GO
