SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMDAgentFollowMovementV2]
(
    /*
	版面:新代理跟進管理 Update

	DECLARE @xml XML, @pErrMsg nvarchar(200),@pRtnAgentFollowMovementRid BIGINT
	SET @xml = CONVERT(XML,N'<DataSet><Record RowID="0" wCreateDate="2017-11-23 17:00" wCreateBy="1" wStatus="C" wApproveStatus="S" wUpdBy="1" RecordState="I"/></DataSet>');
	EXEC [spa].[SetProcessMDAgentFollowMovement] @xml,10,0,'','Y',@pRtnAgentFollowMovementRid output,'',@pErrMsg output;
	SELECT  @pRtnAgentFollowMovementRid AS RowID,  @pErrMsg AS wErrMsg
	select *  from dbo.eAgentFollowMovement where RowID = @pRtnAgentFollowMovementRid

*/
    @pXML                       XML,
    @pMainCompNo                INT = 10,
    @pTestMode                  INT = 0,              -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken                VARCHAR(64),
    @pReturnResultSet           CHAR(1) = 'N',
    @pRtnAgentFollowMovementRid BIGINT        OUTPUT, --eAgentFollowMovement.RowID
    @pErrCode                   INT           = 0 OUTPUT,
    @pErrMsg                    NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE @sThisTableName VARCHAR(50) = 'eAgentFollowMovement',
            @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
            --Param
            @pRowID BIGINT,
            @pCreateDate DATETIME2(7),
            @pCreateBy BIGINT,
            @pStatus CHAR(1),
            @pApproveStatus CHAR(1),
            @pUpdDt DATETIME2(7),
            @pUpdBy BIGINT,
            @pRecordState VARCHAR(1),
		    @pIsSyncToSUNPBX BIT =0,
			@pAgentCodeIn VARCHAR(14)='';

    DECLARE @rtnRidTable AS TABLE
    (
        RowID BIGINT
    );

    DECLARE @sIntroduceFollowStaff TABLE
    (
        wAgentCodeIn VARCHAR(14)
    );

	DECLARE @sAgentCodeInSyncToSUNPBX TABLE(
		wAgentCodeIn VARCHAR(14)
	)

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT ROW_NUMBER() OVER (ORDER BY wUpdDt) AS wRowNum,
           *
    INTO #sDs_Movement
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wCreateDate DATETIME2(7),
            wCreateBy BIGINT,
            wStatus CHAR(1),
            wApproveStatus CHAR(1),
            wExportPDFVersion VARCHAR(20),
            wExportPDFDate DATETIME2(7),
            wExportPDFBy BIGINT,
            wUpdDt DATETIME2(7),
            wUpdBy BIGINT,
            RecordState VARCHAR(1)
        );


    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SELECT @sRecCount = COUNT(1)
        FROM #sDs_Movement;
        IF @sRecCount > 1
        BEGIN
            SET @pErrCode = 1001;
            SET @pErrMsg = N'@pXML只能傳一條Record';
            RAISERROR(@pErrMsg, 16, 1);
        END;
        ELSE IF @sRecCount = 0
        BEGIN
            SET @pErrCode = 1002;
            SET @pErrMsg = N'@pXML沒有Record';
            RAISERROR(@pErrMsg, 16, 1);
        END;

        SELECT @pRowID = RowID,
               @pCreateDate = wCreateDate,
               @pCreateBy = wCreateBy,
               @pStatus = wStatus,
               @pApproveStatus = wApproveStatus,
               @pUpdDt = wUpdDt,
               @pUpdBy = wUpdBy,
               @pRecordState = RecordState
        FROM #sDs_Movement;

        --修改或刪除時的Check
        IF @pRecordState IN ( 'U', 'D' )
        BEGIN
            IF ISNULL(@pRowID, 0) <= 0
            BEGIN
                SET @pErrCode = 1003;
                SET @pErrMsg = N'修改或刪除時,RowID的值不能為0';
                RAISERROR(@pErrMsg, 16, 1);
            END;
            ELSE IF (NOT EXISTS
                 (
                     SELECT 1
                     FROM dbo.eAgentFollowMovement
                     WHERE RowID = @pRowID
                 )
                    )
            BEGIN
                SET @pErrCode = 1004;
                SET @pErrMsg = N'修改或刪除的Record不存在';
                RAISERROR(@pErrMsg, 16, 1);
            END;
        --ELSE IF (SELECT TOP 1 wStatus FROM dbo.eAgentFollowMovement WHERE RowID = @pRowID) IN('T','C') --狀態= 停用 / 完成 不能修改任何內容.
        --BEGIN

        --	SET @pErrCode = 1020;
        --	SET @pErrMsg = N'狀態= 停用 / 完成 不能修改任何內容';
        --	RAISERROR(@pErrMsg,16,1);
        --END
        END;

        IF (EXISTS
        (
            SELECT 1
            FROM dbo.eAgentFollowMovement
            WHERE wStatus IN ( 'A', 'P' )
                  AND RowID <> @pRowID
        )
           )
        BEGIN
            /*重要, 臨時去掉用於Demo, 不要PUSH到V2db 2017.11.28 SIMON*/
            --SET @pErrCode = 1005;
            --SET @pErrMsg = N'已經有一條管理記錄正在處理中(有效/處理中),不能同時處理兩條, 要將之前一條記錄完成.'
            --RAISERROR(@pErrMsg,16,1);	
            PRINT ('');
        END;
        IF @pStatus = 'P'
        BEGIN
            IF @pApproveStatus = 'S'
            BEGIN
                SET @pStatus = 'C';
            END;
            ELSE IF @pApproveStatus = 'R'
            BEGIN
                SET @pStatus = 'A';
                SET @pApproveStatus = NULL;
            END;
        END;

        IF @pRecordState = 'I'
        BEGIN
            SET @pRowID = 0;
            EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @pRowID OUTPUT;
            UPDATE #sDs_Movement
            SET RowID = @pRowID;

            INSERT INTO dbo.eAgentFollowMovement
            (
                RowID,
                wCreateDate,
                wCreateBy,
                wStatus,
                wApproveStatus,
                wExportPDFVersion,
                wExportPDFDate,
                wExportPDFBy,
                wUpdDt,
                wUpdBy
            )
            VALUES
            (@pRowID, ISNULL(@pCreateDate, GETDATE()), ISNULL(@pCreateBy, @pUpdBy), @pStatus, @pApproveStatus, NULL, NULL, NULL, @sNow, @pUpdBy);

        END;
        ELSE IF @pRecordState = 'U'
        BEGIN
            UPDATE dbo.eAgentFollowMovement
            SET wCreateDate = @pCreateDate,
                wStatus = @pStatus,
                wApproveStatus = @pApproveStatus,
                wUpdBy = @pUpdBy,
                wUpdDt = @sNow
            WHERE RowID = @pRowID;

            IF @pStatus = 'C'
               AND @pApproveStatus = 'S'
            BEGIN
                /* wStatus  = C & wApproveStatus  = S 時, 
				-- 要將eAgentFollowMovementDtl的信息寫入到mAgentFollow & mAgentFollowDtl
				*********未完成**********
				Relate: mAgentFollow, mAgentFollowDtl, mAgent, mUsr, mTeam
				Step1:有mAgentFollowDtl的eAgentFollowMovementDtl.wAgentFollowDtlRid >0
				Step2:再從dbo.fnGetMDAgentLst()找出市場部未有Follow的eAgentFollowMovementDtl.wAgentFollowDtlRid = 0
				*/
                --Step1:有mAgentFollowDtl的eAgentFollowMovementDtl.wAgentFollowDtlRid >0
                --U/D
                --eAgentFollowMovementDtl->改了wUsrRid
                SELECT ROW_NUMBER() OVER (PARTITION BY dtl.wType ORDER BY dtl.wAgentCodeIn) AS wRowNum,
                       dtl.RowID,
                       dtl.wAgentFollowMovementRid,
                       dtl.wAgentFollowDtlRid,
                       dtl.wAgentCodeIn,
                       dtl.wTeamRid,
                       dtl.wUsrRid,
                       dtl.wIsMainInCharge,
                       dtl.wTeamRid_org,
                       dtl.wUsrRid_org,
                       dtl.wIsMainInCharge_org,
                       dtl.wAction,
                       dtl.wUpdDt,
                       dtl.wUpdBy,
                       dtl.wIsCommOrg,
                       dtl.wIsCommNew,
                       dtl.wActionCode,
                       dtl.wActionDesc,
                       dtl.wActionRemark,
                       dtl.wType
                INTO #sDs_MovementDtl
                FROM dbo.eAgentFollowMovementDtl AS dtl
                WHERE dtl.wAgentFollowMovementRid = @pRowID;

                SELECT @sRecCount = COUNT(*)
                FROM #sDs_MovementDtl
                WHERE wType = 'FOLLOW';
                SET @sLoopStart = 1;

                DECLARE @sHdrTableName VARCHAR(50) = 'mAgentFollow', -- For RowID
                        @sDtlTableName VARCHAR(50) = 'mAgentFollowDtl',
                        @sAction CHAR(1),
                        @sAgentFollowDtlRid BIGINT,
                        @sDtlStatus CHAR(1),
                        @sAgentCodeIn VARCHAR(14),
                        @sTeamRid_org BIGINT,
                        @sUsrRid_org BIGINT,
                        @sTeamRid BIGINT,
                        @sUsrRid BIGINT,
                        @sHdrRowID BIGINT = 0,
                        @sDtlRowID BIGINT = 0;

                -- Step 1 處理新跟進人 wType = FOLLOW
                WHILE (@sLoopStart <= @sRecCount)
                BEGIN
                    SELECT @sAction = wAction,
                           @sAgentFollowDtlRid = wAgentFollowDtlRid,
                           @sAgentCodeIn = wAgentCodeIn,
                           @sTeamRid_org = wTeamRid_org,
                           @sUsrRid_org = wUsrRid_org,
                           @sTeamRid = wTeamRid,
                           @sUsrRid = wUsrRid
                    FROM #sDs_MovementDtl
                    WHERE wRowNum = @sLoopStart
                          AND wType = 'FOLLOW';

                    SET @sHdrRowID = 0;

                    -- Get the Current 'Y' IsComm and update it to 'N'
                    BEGIN
                        DECLARE @sCurrFollowIsComm CHAR(1) = 'N';

                        UPDATE mafd
                        SET @sCurrFollowIsComm = mafd.wIsComm,
                            mafd.wIsComm = 'N',
                            mafd.wUpdBy = @pUpdBy,
                            mafd.wUpdDt = @sNow
                        FROM dbo.mAgentFollowDtl AS mafd
                        INNER JOIN dbo.mAgentFollow AS maf
                            ON maf.RowID = mafd.wAgentFollowRid
                               AND maf.wYearMth = mafd.wYearMth
                        WHERE mafd.wYearMth = ''
                              AND mafd.wIsComm = 'Y'
                              AND maf.wAgentCodeIn = @sAgentCodeIn
                              AND mafd.wUsrRid = @sUsrRid;
                    END;

                    BEGIN
                        --新增mAgentFollow/取得
                        IF (
                               ISNULL(@sAction, '') <> 'D'
                               AND NOT EXISTS
                        (
                            SELECT 1
                            FROM dbo.mAgentFollow AS maf
                            WHERE maf.wAgentCodeIn = @sAgentCodeIn
                                  AND maf.wTeamRid = @sTeamRid
                                  AND maf.wStatus = 'A'
                                  AND maf.wYearMth = ''
                        )
                           )
                        BEGIN

                            EXEC spa.GetRowID @pMainCompNo, @sHdrTableName, @sHdrRowID OUTPUT;
                            INSERT INTO dbo.mAgentFollow
                            (
                                RowID,
                                wCurDateTime,
                                wAgentCodeIn,
                                wDeptRid,
                                wTeamRid,
                                wStatus,
                                wUpdBy,
                                wUpdDt,
                                wYearMth,
                                wOrgRID
                            )
                            SELECT @sHdrRowID,
                                   @sNow,
                                   dtl.wAgentCodeIn,
                                   t.wDeptRID,
                                   dtl.wTeamRid,
                                   'A',
                                   dtl.wUpdBy,
                                   @sNow,
                                   t.wYearMth,
                                   @sHdrRowID
                            FROM #sDs_MovementDtl AS dtl
                            INNER JOIN dbo.mTeam AS t
                                ON dtl.wTeamRid = t.RowID
                            WHERE dtl.wRowNum = @sLoopStart
                                  AND dtl.wType = 'FOLLOW';;
                        END;
                        ELSE
                        BEGIN
                            SELECT @sHdrRowID = maf.RowID
                            FROM dbo.mAgentFollow AS maf
                            WHERE maf.wAgentCodeIn = @sAgentCodeIn
                                  AND maf.wTeamRid = @sTeamRid
                                  AND maf.wStatus = 'A'
                                  AND maf.wYearMth = '';
                        END;

                        BEGIN
                            -- 所有Update會先Terminate舊record
                            UPDATE afd
                            SET afd.wStatus = 'T',
                                afd.wUpdBy = @pUpdBy,
                                afd.wUpdDt = @sNow
                            FROM dbo.mAgentFollowDtl AS afd
                            INNER JOIN #sDs_MovementDtl AS afmd
                                ON afd.RowID = afmd.wAgentFollowDtlRid
                            WHERE afmd.wRowNum = @sLoopStart
                                  AND afmd.wType = 'FOLLOW';;

                            IF ISNULL(@sAction, '') <> 'D' -- Action = 'I', 'U'
                            BEGIN
                                EXEC spa.GetRowID @pMainCompNo, @sDtlTableName, @sDtlRowID OUTPUT;
                                INSERT INTO dbo.mAgentFollowDtl
                                (
                                    RowID,
                                    wAgentFollowRid,
                                    wUsrRid,
                                    wStatus,
                                    wUpdBy,
                                    wUpdDt,
                                    wYearMth,
                                    wOrgRID,
                                    wIsMainInCharge,
                                    wCurDateTime,
                                    wIsComm
                                )
                                SELECT @sDtlRowID,
                                       @sHdrRowID,
                                       dtl.wUsrRid,
                                       'A',
                                       @pUpdBy,
                                       @sNow,
                                       '',
                                       @sDtlRowID,
                                       dtl.wIsMainInCharge,
                                       @sNow,
                                       ISNULL(@sCurrFollowIsComm, 'N')
                                FROM #sDs_MovementDtl AS dtl
                                WHERE dtl.wRowNum = @sLoopStart
                                      AND dtl.wType = 'FOLLOW';

						   
								  INSERT INTO @sAgentCodeInSyncToSUNPBX (wAgentCodeIn) 
								  VALUES (@sAgentCodeIn);
								  SET @pIsSyncToSUNPBX =1;		



                            END;
						
                        END;

                    END;

                    --eAgentFollowMovement->改了

                    --OP#16177,介紹助理
                    IF EXISTS
                    (
                        SELECT 1
                        FROM dbo.mAgentFollowDtl AS afd
                        WHERE afd.RowID = @sDtlRowID
                              AND afd.wIsMainInCharge = 'Y'
                              AND ISNULL(afd.wUsrRid, 0) <> 0
                    )
                    BEGIN
                        IF NOT EXISTS
                        (
                            SELECT 1
                            FROM @sIntroduceFollowStaff
                            WHERE wAgentCodeIn = @sAgentCodeIn
                        )
                        BEGIN
                            INSERT INTO @sIntroduceFollowStaff
                            (
                                wAgentCodeIn
                            )
                            VALUES
                            (@sAgentCodeIn);
                        END;
                    END;

                    PRINT ('');
                    SET @sLoopStart = @sLoopStart + 1;
                END;

                SELECT @sRecCount = COUNT(*)
                FROM #sDs_MovementDtl
                WHERE wType = 'ISCOMM';
                SET @sLoopStart = 1;

                -- step 2. 處理業績跟進 wType = ISCOMM
                WHILE (@sLoopStart <= @sRecCount)
                BEGIN
                    SELECT @sAction = wAction,
                           @sAgentFollowDtlRid = wAgentFollowDtlRid,
                           @sAgentCodeIn = wAgentCodeIn,
                           @sTeamRid_org = wTeamRid_org,
                           @sUsrRid_org = wUsrRid_org,
                           @sTeamRid = wTeamRid,
                           @sUsrRid = wUsrRid
                    FROM #sDs_MovementDtl
                    WHERE wRowNum = @sLoopStart
                          AND wType = 'ISCOMM';

                    SET @sHdrRowID = 0;

                    BEGIN
                        --新增mAgentFollow/取得
                        IF (
                               ISNULL(@sAction, '') <> 'D'
                               AND NOT EXISTS
                        (
                            SELECT 1
                            FROM dbo.mAgentFollow AS maf
                            WHERE maf.wAgentCodeIn = @sAgentCodeIn
                                  AND maf.wTeamRid = @sTeamRid
                                  AND maf.wStatus = 'A'
                                  AND maf.wYearMth = ''
                        )
                           )
                        BEGIN

                            EXEC spa.GetRowID @pMainCompNo, @sHdrTableName, @sHdrRowID OUTPUT;
                            INSERT INTO dbo.mAgentFollow
                            (
                                RowID,
                                wCurDateTime,
                                wAgentCodeIn,
                                wDeptRid,
                                wTeamRid,
                                wStatus,
                                wUpdBy,
                                wUpdDt,
                                wYearMth,
                                wOrgRID
                            )
                            SELECT @sHdrRowID,
                                   @sNow,
                                   dtl.wAgentCodeIn,
                                   t.wDeptRID,
                                   dtl.wTeamRid,
                                   'A',
                                   dtl.wUpdBy,
                                   @sNow,
                                   t.wYearMth,
                                   @sHdrRowID
                            FROM #sDs_MovementDtl AS dtl
                            INNER JOIN dbo.mTeam AS t
                                ON dtl.wTeamRid = t.RowID
                            WHERE dtl.wRowNum = @sLoopStart
                                  AND dtl.wType = 'ISCOMM';
                        END;
                        ELSE
                        BEGIN
                            SELECT @sHdrRowID = maf.RowID
                            FROM dbo.mAgentFollow AS maf
                            WHERE maf.wAgentCodeIn = @sAgentCodeIn
                                  AND maf.wTeamRid = @sTeamRid
                                  AND maf.wStatus = 'A'
                                  AND maf.wYearMth = '';
                        END;

                        -- Update all IsComm to 'N'
                        BEGIN
                            UPDATE mafd
                            SET mafd.wIsComm = 'N',
                                mafd.wUpdBy = @pUpdBy,
                                mafd.wUpdDt = @sNow
                            FROM dbo.mAgentFollowDtl AS mafd
                            INNER JOIN dbo.mAgentFollow AS maf
                                ON maf.RowID = mafd.wAgentFollowRid
                                   AND maf.wYearMth = mafd.wYearMth
                            WHERE mafd.wYearMth = ''
                                  AND mafd.wIsComm = 'Y'
                                  AND maf.wAgentCodeIn = @sAgentCodeIn;
                        END;

                        BEGIN
                            IF EXISTS
                            (
                                SELECT 1
                                FROM dbo.mAgentFollowDtl AS mafd
                                WHERE mafd.wAgentFollowRid = @sHdrRowID
                                      AND mafd.wUsrRid = @sUsrRid
                                      AND mafd.wStatus = 'A'
                                      AND mafd.wYearMth = ''
                            )
                            BEGIN
                                UPDATE mafd
                                SET mafd.wIsComm = 'Y',
                                    mafd.wUpdBy = @pUpdBy,
                                    mafd.wUpdDt = @sNow
                                FROM dbo.mAgentFollowDtl AS mafd
                                WHERE mafd.wAgentFollowRid = @sHdrRowID
                                      AND mafd.wUsrRid = @sUsrRid
                                      AND mafd.wStatus = 'A'
                                      AND mafd.wYearMth = '';
                            END;
                            ELSE
                            BEGIN
                                EXEC spa.GetRowID @pMainCompNo, @sDtlTableName, @sDtlRowID OUTPUT;
                                INSERT INTO dbo.mAgentFollowDtl
                                (
                                    RowID,
                                    wAgentFollowRid,
                                    wUsrRid,
                                    wStatus,
                                    wUpdBy,
                                    wUpdDt,
                                    wYearMth,
                                    wOrgRID,
                                    wIsMainInCharge,
                                    wCurDateTime,
                                    wIsComm
                                )
                                SELECT @sDtlRowID,
                                       @sHdrRowID,
                                       dtl.wUsrRid,
                                       'T',
                                       @pUpdBy,
                                       @sNow,
                                       '',
                                       @sDtlRowID,
                                       dtl.wIsMainInCharge,
                                       @sNow,
                                       'Y'
                                FROM #sDs_MovementDtl AS dtl
                                WHERE dtl.wRowNum = @sLoopStart
                                      AND dtl.wType = 'ISCOMM' AND dtl.wAction !='D';
									  									  
								
								  INSERT INTO @sAgentCodeInSyncToSUNPBX (wAgentCodeIn) 
								  VALUES (@sAgentCodeIn);
								  SET @pIsSyncToSUNPBX =1;		

                            END;
                        END;

                    END;

                    PRINT ('');
                    SET @sLoopStart = @sLoopStart + 1;
                END;

                -- Remove mAgentFollow if there is no active Dtl
                BEGIN;
                    WITH cteAgentWithoutFollow AS
                    (
                        SELECT maf.RowID
                        FROM #sDs_MovementDtl AS sdmd
                        INNER JOIN dbo.mAgentFollowDtl AS mafd
                            ON mafd.RowID = sdmd.wAgentFollowDtlRid
                        INNER JOIN dbo.mAgentFollow AS maf
                            ON maf.RowID = mafd.wAgentFollowRid
                               AND maf.wYearMth = mafd.wYearMth
                        LEFT JOIN dbo.mAgentFollowDtl AS oafd
                            ON oafd.wAgentFollowRid = maf.RowID
                               AND oafd.RowID <> sdmd.wAgentFollowDtlRid
                        WHERE sdmd.wAction = 'D'
                              AND maf.wYearMth = ''
                              AND oafd.wYearMth = ''
                        GROUP BY maf.RowID
                        HAVING COUNT(IIF(oafd.wStatus = 'A', 1, NULL)) = 0
                               AND COUNT(IIF(oafd.wIsComm = 'Y', 1, NULL)) = 0
                    )
                    UPDATE maf
                    SET maf.wStatus = 'T',maf.wUpdDt=@sNow
                    FROM dbo.mAgentFollow AS maf
                    INNER JOIN cteAgentWithoutFollow AS awof
                        ON awof.RowID = maf.RowID;
                END;

                -- Send AGENTMDFOLLOWUPD SMS
                DECLARE @pReturnRID BIGINT,
                        @sStartRID BIGINT = 0;

				SELECT @sRecCount = COUNT(*)
                FROM #sDs_MovementDtl
                WHERE wType = 'FOLLOW';
                SET @sLoopStart = 1;

                EXEC spa.GetRowID_Mut @pCompNo = @pMainCompNo,          -- int
                                      @pTableName = 'eQueProcs',        -- varchar(50)
                                      @pRecNum = @sRecCount,            -- bigint
                                      @pReturnRID = @pReturnRID OUTPUT; -- bigint

                SET @sStartRID = @pReturnRID - @sRecCount;

                INSERT INTO dbo.eQueProcs
                (
                    RowID,
                    wCompNo,
                    wProcsType,
                    wSpName,
                    wSpParam,
                    wStatus,
                    wCrtDt,
                    wCrtBy,
                    wUpdDt,
                    wUpdBy
                )
                SELECT @sStartRID + sdmd.wRowNum,
                       @pMainCompNo,
                       'MDAGENTMDFOLLOWMOVEMENT',
                       'spq.GetSMSMDAgentFollowMovementDtl',
                       '@pRowID=''' + CAST(sdmd.RowID AS VARCHAR(14)) + '''',
                       'O',
                       @sNow,
                       @pUpdBy,
                       @sNow,
                       @pUpdBy
                FROM #sDs_MovementDtl AS sdmd
                WHERE sdmd.wType = 'FOLLOW';
            END;

        END;
        ELSE IF @pRecordState = 'T'
        BEGIN
            UPDATE dbo.eAgentFollowMovement
            SET wStatus = 'T',
                wUpdBy = @pUpdBy,
                wUpdDt = @sNow
            WHERE RowID = @pRowID;
        END;
        ELSE
        BEGIN
            SET @pErrCode = 1020;
            SET @pErrMsg = CONCAT(N'@pRecordState=', @pRecordState);
        END;

        --OP#16177,介紹助理
        IF
        (
            SELECT COUNT(1) FROM @sIntroduceFollowStaff
        ) > 0
        BEGIN
            DECLARE @sIntroduceFollowStaffXML XML;

            SELECT @sIntroduceFollowStaffXML =
            (
                SELECT ifs.wAgentCodeIn
                FROM @sIntroduceFollowStaff AS ifs
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            EXEC spa.GenIntroduceFollowStaffSMS @sIntroduceFollowStaffXML,
                                                @pErrCode OUTPUT,
                                                @pErrMsg OUTPUT;
            IF ISNULL(@pErrMsg, '') <> ''
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;

        --返回值
        SELECT @pRtnAgentFollowMovementRid = @pRowID;



        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
            BEGIN
                ROLLBACK;
            END;
            ELSE
            BEGIN
                COMMIT;
            END;
        END;

	    IF @pIsSyncToSUNPBX =1
		BEGIN							
				DECLARE MY_CURSOR CURSOR 
				LOCAL STATIC READ_ONLY FORWARD_ONLY
				FOR 
				SELECT DISTINCT wAgentCodeIn 
				FROM @sAgentCodeInSyncToSUNPBX

				OPEN MY_CURSOR
				FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				WHILE @@FETCH_STATUS = 0
				BEGIN 					
					EXEC [spa].[SetSyncApiToSUNPBX] @pAgentCodeIn
					FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				END
				CLOSE MY_CURSOR
				DEALLOCATE MY_CURSOR			
		END

        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowID
            FROM #sDs_Movement;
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
        --PRINT(@pErrMsg)

        IF @sBeginTranCount = 0
        BEGIN
            -- transaction created within this sp
            IF (@xstate = 1 OR @xstate = -1)
            BEGIN
                ROLLBACK;
            END;
            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;



    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDs_Movement') IS NOT NULL
        DROP TABLE #sDs_Movement;
END;









GO
