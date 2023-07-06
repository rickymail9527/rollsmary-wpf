SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetDeptRoomRequestLst]
    @pEventRid      BIGINT, -- 特別事件， NOT NULL
    @pFollowStaff   BIGINT, -- 跟進同事， NULL
    @pRequestRid    BIGINT, -- 房間需求， NULL
	-- OP#44456
	@pRecStatusKeys VARCHAR(200),
	@pKeywords		NVARCHAR(MAX),
    @pErrMsg        NVARCHAR(200) OUTPUT

	/*
	Description:
	************
	OP#44456


	Remarks: 
	********
	11/10/2021 UPDATE

	Search code: 1.01
	Default不apply任可filter = 顯示要求人為自己的transaction
	5個logic為 "or"的filter


	Example Execution:
	******************
	DECLARE @pErrMsg NVARCHAR(200);
	EXEC apiGet.SUNCRM_GetDeptRoomRequestLst @pEventRid = 0,            -- bigint
												@pFollowStaff = 36000000010021,         -- bigint
												@pRequestRid = 0,          -- bigint
												@pRecStatusKeys = '',      -- varchar(200)
												@pKeywords = N'',          -- nvarchar(max)
												@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

	SELECT * FROM Rollsmary.dbo.mUsr AS mu WHERE mu.wUsrId = '01080057'


	DECLARE @pErrMsg NVARCHAR(200);
	EXEC test.SUNCRM_GetDeptRoomRequestLst_ryan @pEventRid = 0,            -- bigint
												@pFollowStaff = 36000000010021,         -- bigint
												@pRequestRid = 0,          -- bigint
												@pRecStatusKeys = '',      -- varchar(200)
												@pKeywords = N'',          -- nvarchar(max)
												@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

	*/
AS
    BEGIN
        SET NOCOUNT ON;

        ------------------------------dbml-------------------------------
        --DECLARE @vResult TABLE (
        --    wType   VARCHAR(50)     NOT NULL,
        --    wData   NVARCHAR(MAX)   NOT NULL
        --);

        --SELECT * FROM @vResult;
        ----------------------------END dbml-----------------------------

        DECLARE 
		@sToday DATE = CONVERT(DATE, dbo.fnUTC8Now()),
		@sRecStatusKeys VARCHAR(200),
		@sKeywords NVARCHAR(MAX) =  ISNULL(@pKeywords, N''),
		@sKeywordsForLikeOp NVARCHAR(MAX);


        -- 2019-05-16：允許Get一般事件嘅數據
        -- SET @pEventRid      = IIF(@pEventRid <= 0, NULL, @pEventRid);
        SET @pEventRid      = IIF(ISNULL(@pEventRid, 0) <= 0, 0, @pEventRid);
        SET @pFollowStaff   = IIF(@pFollowStaff <= 0, NULL, @pFollowStaff);
        SET @pRequestRid    = IIF(@pRequestRid <= 0, NULL, @pRequestRid);
		SET @sRecStatusKeys =  ISNULL(@pRecStatusKeys, '');

		-- keyword variable
		IF @sKeywords <> ''
		BEGIN
			SET @sKeywordsForLikeOp = '%' + @sKeywords + '%'
		END

        SET @pErrMsg        = 'OK';

        -------------------------------------------------------------------------
        CREATE TABLE #vResult(
            wType   VARCHAR(50)     NOT NULL,
            wData   NVARCHAR(MAX)   NOT NULL,
			wStartDate  DATE
        );
        -------------------------------------------------------------------------
        CREATE TABLE #vDeptRoom(
            wRequestRid     BIGINT,
            wRequestNo      VARCHAR(14)
            PRIMARY KEY (wRequestRid, wRequestNo)
        );
        -------------------------------------------------------------------------
        DECLARE @vAccountType TABLE (
            wCode       VARCHAR(10)     NOT NULL,
            wTitle      NVARCHAR(10)    NOT NULL,
            wBackground CHAR(7)         NOT NULL,
            wForeground CHAR(7)         NOT NULL,
            PRIMARY KEY (wCode)
        );
        INSERT INTO @vAccountType(wCode, wTitle, wBackground, wForeground)
	    SELECT wCode, 
               wTitle, 
               wBackground, 
               wForeground
        FROM CRM.dbo.fnGetAgentAccountType('zh-TW');
        -------------------------------------------------------------------------
        DECLARE @vAgentIdentity TABLE(
            wAgentIdentity      VARCHAR(30)     NOT NULL,
            wAgentIdentityName  NVARCHAR(50)    NOT NULL,
            wBackground         CHAR(7)         NOT NULL,
            wForeground         CHAR(7)         NOT NULL,
            PRIMARY KEY(wAgentIdentity)
        );
		--------------------------------------------------------------------------
		CREATE TABLE #sSelectedRecStatuses(
			RecStatusKey VARCHAR(30)
		);

		CREATE TABLE #sDeptRoomRaw(
			RequestRid		BIGINT,
			RequestNo		VARCHAR(14),
			StaffFollowedRid	BIGINT,
			LatestDeptStatus	VARCHAR(20),
			LatestRepStatus		VARCHAR(20)

		);

		CREATE TABLE #sTReqStatus (
			wDeptReqRoomRid		BIGINT,
			wRepStatus			VARCHAR(20)
		);

		CREATE TABLE #sDeptRoom(
			RequestRid		BIGINT,
			RequestNo		VARCHAR(14),
			RecStatus		VARCHAR(20),
			StaffFollowedRid	BIGINT,
			RepStatus		VARCHAR(20)
		);


		CREATE TABLE #sRecStatusData(
			RecType			VARCHAR(30),
			RecStatusKey	VARCHAR(50)
			--,
			-- Title			NVARCHAR(50)
		)


		IF @sRecStatusKeys <> ''
		BEGIN
		INSERT INTO #sSelectedRecStatuses
		(
			RecStatusKey
		)
		SELECT item 
		FROM dbo.fnSplit(@pRecStatusKeys,'|') 
		WHERE item <> ''
		END



        /*
        INSERT INTO @vAgentIdentity(wAgentIdentity, wAgentIdentityName, wBackground, wForeground)
        VALUES ('SHARE',                N'股東',          '#b9a46d',      '#fefefe'),
               ('SEC_SHARE',            N'二線股東',      '#b9a46d',      '#fefefe'),
               ('AGENT',                N'代理',          '#55b85d',      '#fefefe'),
               ('CREDIT_AGENT',         N'批額代理',      '#55b85d',      '#fefefe'),
               ('GAMBLERS',             N'玩家',          '#f460b5',      '#fefefe'),
               ('CREDIT_GAMBLERS',      N'批額玩家',      '#f460b5',      '#fefefe'),
               ('SEC_AGENT',            N'二線代理',      '#39d1db',      '#fefefe'),
               ('SEC_CREDIT_AGENT',     N'二線批額代理',  '#39d1db',      '#fefefe'),
               ('SEC_GAMBLERS',         N'二線玩家',      '#39d1db',      '#fefefe'),
               ('SEC_CREDIT_GAMBLERS',  N'二線批額玩家',  '#39d1db',      '#fefefe');
        */

        INSERT INTO @vAgentIdentity(wAgentIdentity, wAgentIdentityName, wBackground, wForeground)
        SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentType('zh-TW');
        -------------------------------------------------------------------------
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
        FROM CRM.dbo.mLookUp
        WHERE wType = 'DEPTROOM_RESPONSE_STATUS' AND wLangCd = 'zh-TW';
        -------------------------------------------------------------------------
        DECLARE @vDept TABLE(
            wCode       VARCHAR(30) PRIMARY KEY,
            wShortCode  VARCHAR(10),
            wName       NVARCHAR(50)
        );

        INSERT INTO @vDept(
            wCode,
            wShortCode, 
            wName
        )
        SELECT 
            wCode, 
            wShortCode = CASE wCode WHEN 'DEVELOP' THEN 'MD' WHEN 'HOUSEKEEPER' THEN 'VIP' WHEN 'ROOM' THEN 'CS' ELSE wCode END,
            wTitle
        FROM CRM.dbo.mLookUp
        WHERE wType = 'DEPTREQROOM_DEPARMENT' AND wLangCd = 'zh-TW';
        -------------------------------------------------------------------------
        -- 部門狀態
        DECLARE @vDeptStatus TABLE (
            wCode   VARCHAR(10)     NOT NULL,
            wTitle  NVARCHAR(10)    NOT NULL,
            PRIMARY KEY (wCode)
        );
        INSERT INTO @vDeptStatus(wCode, wTitle)
        SELECT wCode, wTitle
        FROM CRM.dbo.mLookUp 
        WHERE wType = 'DEPTROOM_PROCESS_STATUS'AND wLangCd = 'zh-TW'
		;
        -------------------------------------------------------------------------

		INSERT INTO #sRecStatusData
		(
	    
			RecType,
			RecStatusKey
		)
		SELECT
		'DEPT_RESP' AS RecType,
		wStatus AS RecStatusKey
		FROM @vStatusMap AS vsm
		Where wStatus IN ('C','CL')

		INSERT INTO #sRecStatusData
		(
			RecType,
			RecStatusKey
		)
		VALUES
		(   'CS_NOT_FOLLOWED', -- RecType - varchar(30)
			'CS_NOT_FOLLOWED' -- RecStatusKey - varchar(50)
		)

		INSERT INTO #sRecStatusData
		(
			RecType,
			RecStatusKey
		)
		SELECT 
		'DEPT_PROCESS' AS RecType,
		CASE 
			WHEN wCode = 'CS_RU' OR wCode = 'CS_RC' OR wCode = 'CS_RA' 
				THEN 'CS_ASSISTANT_CONFIRM'
			ELSE wCode
		END AS RecStatusKey
		FROM @vDeptStatus AS vds
		Where wCode IN ('CS_RU','CS_RC','CS_RA', 'CS_RQ')



        IF @pEventRid IS NULL AND @pRequestRid IS NULL
            SET @pErrMsg = N'特別事件不能為空值';

        IF @pErrMsg = 'OK'
        BEGIN
            -- 選擇符合條件的的部門酒店訂房的RowID到臨時表
            -- 2019-05-29: OP#29817，一般及所有"事件"更改為以"要求人"為事件跟進人
            --WITH tAgentFollow AS (
            --    SELECT af.wAgentCodeIn, afd.wUsrRid 
            --    FROM RollsMary.dbo.mAgentFollowDtl afd
            --    INNER JOIN RollsMary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid
            --    WHERE NULLIF(af.wYearMth, '') IS NULL
            --        AND NULLIF(afd.wYearMth, '') IS NULL
            --        AND af.wStatus = 'A' AND afd.wStatus = 'A'
            --)

			-- added on 27/07/2021
			INSERT INTO #sDeptRoomRaw
			(
			    RequestRid,
			    RequestNo,
			    StaffFollowedRid,
			    LatestDeptStatus,
				LatestRepStatus
			)
			SELECT
			req.RowID,
			req.wRequestNo AS RequestNo,
			req.wStaffFollowedRid AS StaffFollowedRid,
			rep.wLatestDeptStatus AS LatestDeptStatus,
			rep.wLatestRepStatus AS LatestRepStatus
			FROM CRM.dbo.eDeptReqRoom AS req
			INNER JOIN CRM.dbo.eDeptRespRoom AS rep
				ON rep.wDeptReqRoomRid = req.RowID
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = req.wAgentCodeIn
			LEFT JOIN CRM.dbo.mHotel h 
				ON h.RowID = req.wHotelRid

			WHERE
			req.wStatus = 'A' AND rep.wStatus = 'A'
			AND (@pEventRid IS NULL OR @pEventRid = req.wEventRid)
			AND (@pFollowStaff IS NULL OR @pFollowStaff = req.wApplyStaffRid)
			AND (@pRequestRid IS NULL OR @pRequestRid = req.RowID)
			AND (@sKeywords = '' 
				OR 
				(ma.wAgentCode = @sKeywords Or ma.wAgentCode_Old = @sKeywords Or ma.wAgentCode_Src = @sKeywords OR ma.wAgentCode = @sKeywords OR ma.wCName LIKE @sKeywordsForLikeOp OR ma.wNickName LIKE @sKeywordsForLikeOp OR req.wRequestNo LIKE @sKeywordsForLikeOp OR h.wName LIKE @sKeywordsForLikeOp))
			AND (DATEADD(DAY, 7, req.wEndDate) > @sToday ) -- CheckOut Date + 7 > Current Date 就需要顯示

			INSERT INTO #sTReqStatus
			(
			    wDeptReqRoomRid,
			    wRepStatus
			)
			SELECT  
			dr.RequestRid AS wDeptReqRoomRid,
			wRepStatus = ( SELECT TOP(1) wStatus FROM @vStatusMap WHERE wMapValue = MIN(map.wMapValue))
            FROM #sDeptRoomRaw AS dr
            INNER JOIN @vStatusMap AS map ON dr.LatestRepStatus = map.wStatus
            --WHERE dr.wDeptReqRoomRid > 0 AND dr.wStatus = 'A'
            GROUP BY dr.RequestRid
			

			INSERT INTO #sDeptRoom
			(
			    RequestRid,
			    RequestNo,
			    RecStatus,
				StaffFollowedRid,
				RepStatus
			)
			SELECT
			req.RequestRid, 
			req.RequestNo,
			CASE 
				-- WHEN req.StaffFollowedRid = 0 THEN 'CS_NOT_FOLLOWED'
				WHEN (req.LatestDeptStatus = 'CS_RU' OR  req.LatestDeptStatus = 'CS_RC' OR req.LatestDeptStatus = 'CS_RA' ) THEN 'CS_ASSISTANT_CONFIRM'
				--WHEN req.LatestDeptStatus = 'CS_RQ' THEN 'CS_QUEUE'
				--WHEN strs.wRepStatus = 'C' THEN 'COMPLETED'
				--WHEN strs.wRepStatus = 'CL' THEN 'CANCELLED'
				ELSE req.LatestDeptStatus
			END AS RecStatus,
			req.StaffFollowedRid,
			strs.wRepStatus AS RepStatus
			FROM #sDeptRoomRaw req
			LEFT JOIN #sTReqStatus strs
				ON strs.wDeptReqRoomRid = req.RequestRid
			WHERE
			-- 1.01
			(@sRecStatusKeys = ''
			OR
				(
					req.StaffFollowedRid = 0 OR 
					(
						req.StaffFollowedRid <> 0 AND (req.LatestDeptStatus IN ('CS_RU','CS_RC','CS_RA','CS_RQ') OR strs.wRepStatus IN ('C','CL'))
					)
				)
			)
			-- TEST PRINT
			-- SELECT * FROM #sDeptRoom AS sdr


			-------------------------------------------------



			INSERT INTO #vDeptRoom(wRequestRid, wRequestNo)
			SELECT DISTINCT
			dr.RequestRid,
            dr.RequestNo

			FROM #sDeptRoom dr
			WHERE 
			-- 1.01
			(@sRecStatusKeys = '' OR
				(
					--NOT EXISTS (SELECT 1 FROM #sSelectedRecStatuses ssrs INNER JOIN #sRecStatusData srsd ON srsd.RecStatusKey = ssrs.RecStatusKey WHERE srsd.RecType = 'CS_NOT_FOLLOWED')
					--OR 
					EXISTS(SELECT 1 FROM #sSelectedRecStatuses WHERE dr.StaffFollowedRid = 0 AND RecStatusKey = 'CS_NOT_FOLLOWED' )
				)
				OR
				(
					--NOT EXISTS (SELECT 1 FROM #sSelectedRecStatuses ssrs INNER JOIN #sRecStatusData srsd ON srsd.RecStatusKey = ssrs.RecStatusKey WHERE srsd.RecType = 'DEPT_PROCESS')
					--OR 
					EXISTS(SELECT 1 FROM #sSelectedRecStatuses WHERE RecStatusKey = dr.RecStatus)
				)
				OR 
				(
					--NOT EXISTS (SELECT 1 FROM #sSelectedRecStatuses ssrs INNER JOIN #sRecStatusData srsd ON srsd.RecStatusKey = ssrs.RecStatusKey WHERE srsd.RecType = 'DEPT_RESP')
					--OR 
					EXISTS(SELECT 1 FROM #sSelectedRecStatuses WHERE RecStatusKey = dr.RepStatus)
				)
			)
			GROUP BY dr.RequestRid, dr.RequestNo

			-- TEST PRINT
			-- SELECT * FROM #vDeptRoom AS vdr


            --INSERT INTO #vDeptRoom(wRequestRid, wRequestNo)
            --SELECT req.RowID, req.wRequestNo
            --FROM CRM.dbo.eDeptReqRoom req
            --INNER JOIN CRM.dbo.eDeptRespRoom rep ON rep.wDeptReqRoomRid = req.RowID
            ----LEFT JOIN tAgentFollow af ON af.wAgentCodeIn = req.wAgentCodeIn -- 2019-05-29: OP#29817，一般及所有"事件"更改為以"要求人"為事件跟進人 
            --WHERE req.wStatus = 'A' AND rep.wStatus = 'A'
            --    AND (@pEventRid IS NULL OR (@pEventRid = req.wEventRid AND (rep.wStartDate >= @sToday OR rep.wEndDate >= @sToday)))
            --    -- AND (@pFollowStaff IS NULL OR @pFollowStaff = af.wUsrRid) -- 2019-05-29: OP#29817，一般及所有"事件"更改為以"要求人"為事件跟進人
            --    AND (@pFollowStaff IS NULL OR @pFollowStaff = req.wApplyStaffRid)
            --    AND (@pRequestRid IS NULL OR @pRequestRid = req.RowID)
            --GROUP BY req.RowID, req.wRequestNo
            --OPTION(RECOMPILE);

		
            ---------------------------------------------------eDeptReqRoom------------------------------------------
            --;WITH tReqStatus AS ( -- 完成狀態（計算得出）
            --    SELECT  dr.wDeptReqRoomRid,
            --            wRepStatus = ( SELECT TOP(1) wStatus FROM @vStatusMap WHERE wMapValue = MIN(map.wMapValue))
            --    FROM CRM.dbo.eDeptRespRoom AS dr
            --    INNER JOIN @vStatusMap AS map ON dr.wLatestRepStatus = map.wStatus
            --    WHERE dr.wDeptReqRoomRid > 0 AND dr.wStatus = 'A'
            --    GROUP BY dr.wDeptReqRoomRid
            --)

            SELECT
                dr.RowID,
                dr.wRequestNo,
                wEventName = ISNULL(me.wName, N'一般'),
                ma.wAgentCodeIn,
                ma.wAgentCode_Display,
                ma.wNickName,
                ma.wCName,
                wAgentLevelCode = ma.wAccountType,
                wAgentLevelName = al.wTitle,
                wAgentLevelBackground = al.wBackground,
                wAgentLevelForeground = al.wForeground,
                wAgentIdentityCode = CONVERT(NVARCHAR(30), ''),
                wAgentIdentityName = CONVERT(NVARCHAR(30), ''),
                wAgentIdentityBackground = CONVERT(CHAR(7), ''),
                wAgentIdentityForeground = CONVERT(CHAR(7), ''),
                wHotelName = h.wName,
                wRoomName = hr.wName,
                wBigBedCount = dr.wBigBedQty,
                wTwinBedCount = dr.wTwinBedQty,
                wSetRoomCount = dr.wSuiteRoom1Qty,
                dr.wDayOfStay,
                dr.wStartDate,
                dr.wEndDate,
                dr.wRemark,
                wFollowStaffName = muf.wCName,
                wFollowStaffRid = 0,
                wFollowStaffIDNo = muf.wUsrId,
                wFollowDeptCode = dept.wShortCode,
                wFollowDeptName = dept.wName,
                dr.wIsNewReqRoom,
                dr.wIsCancel,
                dr.wTotalAmt,
                -- wReqStatus = CONVERT(NVARCHAR(10), ISNULL(IIF(dp.wRepStatus = 'CL' AND dr.wIsCancel = 'Y', 'CL', NULLIF(dp.wRepStatus, 'CL')), 'P')), -- 當所有sub record變成取消且main record要求取消，此時main record status = 'CL'，否則如果是'CL'自動變成'P'
                wReqStatus = ISNULL(dp.wRepStatus, 'P'), -- 2018-12-28：當所有sub record變成取消，此時main record status = 'CL'
                wReqStatusName = CONVERT(NVARCHAR(30), ''),
                wIsCustomerOrder = IIF(dr.wRequestDepartment = 'ROOM', 'Y', 'N')
            INTO #vDeptReqRoomResult
            FROM #vDeptRoom vdr
            INNER JOIN CRM.dbo.eDeptReqRoom dr ON dr.RowID = vdr.wRequestRid
            INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = dr.wAgentCodeIn
            LEFT JOIN CRM.dbo.mEvent me ON me.RowID = dr.wEventRid
            LEFT JOIN CRM.dbo.mHotel h ON h.RowID = dr.wHotelRid
            LEFT JOIN CRM.dbo.mHotelRoom hr ON hr.RowID = dr.wRoomRid
            LEFT JOIN dbo.mUsr muf ON muf.RowID = dr.wStaffFollowedRid
            LEFT JOIN #sTReqStatus dp ON dp.wDeptReqRoomRid = dr.RowID
            LEFT JOIN @vDept dept ON dept.wCode = dr.wDeptFollowedCode
            LEFT JOIN @vAccountType al ON al.wCode = ma.wAccountType;

            IF EXISTS (SELECT 1 FROM #vDeptReqRoomResult)
            BEGIN
                -- 獲取戶口身份，以下避免戶口重複獲取
                DECLARE @vAgent TABLE(
                    wAgentCodeIn VARCHAR(14) PRIMARY KEY, 
                    wAgentIdentity NVARCHAR(50)
                );

                INSERT INTO @vAgent(wAgentCodeIn)
                SELECT DISTINCT wAgentCodeIn FROM #vDeptReqRoomResult;

                UPDATE @vAgent SET wAgentIdentity = (SELECT TOP(1) wAgentIdentity FROM RollsMary.dbo.fnGetAgentIdentity(wAgentCodeIn));

                -- 戶口身份，狀態顯示中文
                UPDATE r
                SET r.wAgentIdentityCode = ai.wAgentIdentity,
                    r.wAgentIdentityName = ai.wAgentIdentityName,
                    r.wAgentIdentityBackground = ai.wBackground,
                    r.wAgentIdentityForeground = ai.wForeground,
                    r.wReqStatusName = sm.wStatusName        
                FROM #vDeptReqRoomResult r
                LEFT JOIN @vAgent va ON va.wAgentCodeIn = r.wAgentCodeIn
                LEFT JOIN @vAgentIdentity ai ON ai.wAgentIdentity = va.wAgentIdentity
                LEFT JOIN @vStatusMap sm ON sm.wStatus = r.wReqStatus;
            END;

            INSERT INTO #vResult(wType, wData, wStartDate)
            SELECT
                wType = 'eDeptReqRoom',
                wData = (SELECT * FROM #vDeptReqRoomResult dr WHERE dr.RowID = vdr.RowID FOR XML RAW('Record')),
				vdr.wStartDate -- added on 28/07/2021
            FROM #vDeptReqRoomResult vdr;
            -------------------------------------------------END eDeptReqRoom----------------------------------------

            ---------------------------------------------------eDeptRespRoom------------------------------------------
            SELECT
                dr.RowID,
                vdr.wRequestNo,
				dr.wRoomRid, -- added on 28/07/2021
                wHotelName = h.wName,
                wRoomName = hr.wName,
                wBigBedCount = dr.wBigBedQty,
                wTwinBedCount = dr.wTwinBedQty,
                wSetRoomCount = dr.wSuiteRoom1Qty,
                dr.wStartDate,
                dr.wEndDate,
                dr.wDayOfStay,
                dr.wTotalAmount,
                dr.wRemark,
                dr.wIsApproved,
                wRepStatus = wLatestRepStatus,
                map.wStatusName,
                wDeptStatus = dr.wLatestDeptStatus,
                wDeptStatusName = ds.wTitle
            INTO #vDeptRepRoomResult
            FROM CRM.dbo.eDeptRespRoom dr
            INNER JOIN #vDeptRoom vdr ON vdr.wRequestRid = dr.wDeptReqRoomRid
            INNER JOIN @vStatusMap map ON map.wStatus = dr.wLatestRepStatus
            LEFT JOIN @vDeptStatus ds ON ds.wCode = dr.wLatestDeptStatus
            LEFT JOIN CRM.dbo.mHotel h ON h.RowID = dr.wHotelRid
            LEFT JOIN CRM.dbo.mHotelRoom hr ON hr.RowID = dr.wRoomRid
            WHERE dr.wStatus = 'A';

            INSERT INTO #vResult(wType, wData, wStartDate)
            SELECT
                wType = 'eDeptRespRoom',
                wData = (SELECT * FROM #vDeptRepRoomResult dr WHERE dr.RowID = vdr.RowID FOR XML RAW('Record')),
				vdr.wStartDate -- added on 28/07/2021
            FROM #vDeptRepRoomResult vdr;
            -------------------------------------------------END eDeptRespRoom----------------------------------------

            -- 2019-01-24：CRM_IM的db部署在另外一台服務器，不可以直接這樣取數據，要在code再call CRM_IM的sp取數據
            -------------------------------------------------ofMessageArchive-----------------------------------------
            --DECLARE @sNow DATETIME2(7) = '1970-01-01 08:00:00';

            --SELECT 
            --    RowID = messageID,
            --    vdr.wRequestNo,
            --    wSender = SUBSTRING(fromJID, 0, CHARINDEX('@', fromJID)), 
            --    wSendDate = DATEADD(SECOND, sentDate / 1000, @sNow),
            --    wMessage = body,
            --    wSenderName = CAST('' AS NVARCHAR(50)),
            --    wSenderEmpNo = CAST('' AS NVARCHAR(50)),
            --    wSenderDept = CAST('' AS NVARCHAR(50)),
            --    wSenderDeptName = CAST('' AS NVARCHAR(50))
            --INTO #vChatResult
            --FROM CRM_IM.dbo.ofMessageArchive msg
            --INNER JOIN #vDeptRoom vdr ON 1 = 1
            --WHERE msg.toJID LIKE 'roomchat_' + vdr.wRequestNo + '%';

            --UPDATE cr
            --SET wSenderName = mu.wCName,
            --    wSenderEmpNo = mu.wUsrId,
            --    wSenderDept = CASE mu.wDept WHEN 'DEVELOP' THEN 'MD' WHEN 'HOUSEKEEPER' THEN 'VIP' WHEN 'ROOM' THEN 'CS' ELSE wCode END,
            --    wSenderDeptName = dept.wCName
            --FROM #vChatResult cr
            --INNER JOIN dbo.mUsr mu ON mu.wUsrId = cr.wSender
            --INNER JOIN dbo.mDepartment dept ON dept.wCode = mu.wDept AND dept.wUserLineGrp = '' AND dept.wIsRealDept = 'Y'

            --INSERT INTO #vResult(wType, wData)
            --SELECT
            --    wType = 'eChat',
            --    wData = (SELECT * FROM #vChatResult cr WHERE cr.RowID = vcr.RowID FOR XML RAW('Record'))
            --FROM #vChatResult vcr;
            -------------------------------------------------END ofMessageArchive----------------------------------------
        END;

        SELECT wType, wData 
		FROM #vResult
		ORDER BY IIF(wType = 'eDeptReqRoom' ,0 ,1), wStartDate; -- added on 28/07/2021

        IF OBJECT_ID('tempdb..#vDeptReqRoomResult') IS NOT NULL
            DROP TABLE #vDeptReqRoomResult;

        IF OBJECT_ID('tempdb..#vDeptRepRoomResult') IS NOT NULL
            DROP TABLE #vDeptRepRoomResult;

        IF OBJECT_ID('tempdb..#vChatResult') IS NOT NULL
            DROP TABLE #vChatResult;

        IF OBJECT_ID('tempdb..#vDeptRoom') IS NOT NULL
            DROP TABLE #vDeptRoom;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;

		-- added on 27/07/2021
		IF OBJECT_ID('tempdb..#sSelectedRecStatuses') IS NOT NULL
            DROP TABLE #sSelectedRecStatuses;

		IF OBJECT_ID('tempdb..#sDeptRoomRaw') IS NOT NULL
            DROP TABLE #sDeptRoomRaw;

		IF OBJECT_ID('tempdb..#sTReqStatus') IS NOT NULL
            DROP TABLE #sTReqStatus;

		IF OBJECT_ID('tempdb..#sDeptRoom') IS NOT NULL
            DROP TABLE #sDeptRoom;

		IF OBJECT_ID('tempdb..#sRecStatusData') IS NOT NULL
            DROP TABLE #sRecStatusData;

    END;
GO
