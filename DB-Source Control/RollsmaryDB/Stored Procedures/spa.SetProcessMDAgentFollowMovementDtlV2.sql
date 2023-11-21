SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMDAgentFollowMovementDtlV2]
(
    /*
	版面:新代理跟進管理Dtl Update

	DECLARE @dtlXML XML, @pDtlErrMsg nvarchar(200),@pAgentFollowMovementRid BIGINT = 10000000010002;
	SET @dtlXML = CONVERT(XML,N'<DataSet>
	<Record wIndex="1" wFromTable="mAgentFollowDtl" RowID="0" wAgentCodeIn="5000031407"  wAgentFollowDtlRid="10000000010087" wTeamRid_org="99000000010030" wUsrRid_org="1000000357" wIsMainInCharge_org="Y" wAction="U" wIsMainInCharge="N"    wTeamRid="99000000010030" wUsrRid="1000000357" wUpdBy="1"/>
	<Record wIndex="2" wFromTable="mAgentFollowDtl" RowID="0" wAgentCodeIn="1000010180" wAgentFollowDtlRid="10000000010105"  wTeamRid_org="10000000010004" wUsrRid_org="1000000251" wIsMainInCharge_org="N" wAction="U" wIsMainInCharge="Y"  wTeamRid="10000000010001" wUsrRid="1000001580" wUpdBy="1"/>
	<Record wIndex="3" wFromTable="eAgentFollowMovementDtl" RowID="0" wAgentCodeIn="1000048718" wAgentFollowDtlRid="10000000010131"   wTeamRid_org="10000000010001" wUsrRid_org="1000002507" wIsMainInCharge_org="Y" wAction="U" wIsMainInCharge=""  wTeamRid="" wUsrRid="" wUpdBy="1"/>
	<Record wIndex="4" wFromTable="mAgent" RowID="0" wAgentCodeIn="9000018680" wAgentFollowDtlRid=""  wTeamRid_org=""  wUsrRid_org="" wIsMainInCharge_org="" wAction="I" wIsMainInCharge="N"   wTeamRid="10000000010001" wUsrRid="1000000357" wUpdBy="1"/>
	<Record wIndex="5" wFromTable="mAgent" RowID="0" wAgentCodeIn="9000018681" wAgentFollowDtlRid=""  wTeamRid_org=""  wUsrRid_org="" wIsMainInCharge_org="" wAction="I" wIsMainInCharge="N"  wTeamRid="10000000010001" wUsrRid="1000001580" wUpdBy="1"/>
	</DataSet>');

	EXEC [spa].[SetProcessMDAgentFollowMovementDtl] @dtlXML,@pAgentFollowMovementRid,10,0,'','Y','',@pDtlErrMsg OUTPUT
	SELECT @pDtlErrMsg AS ErrMsg
	SELECT *  FROM dbo.eAgentFollowMovementDtl where wAgentFollowMovementRid = @pAgentFollowMovementRid
	

*/
    @pMainXML                   XML,                  --eAgentFollowMovement xml
    @pXML                       XML,                  --eAgentFollowMovementDtl xml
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

    DECLARE @sThisTableName VARCHAR(50) = 'eAgentFollowMovementDtl',
            @sBeginTranCount INT = 0,
            @sDocMainHandle INT,
            @sDocHandle INT,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT,
                                             --FROM xml
            @pRowID BIGINT,
            @pAction CHAR(1),
                                             --end From xml
            @sNow DATETIME2 = dbo.fnUTC8Now(),

                                             --eAgentFollowMovement  Param
            @pAgentFollowMovementRid BIGINT, --eAgentFollowMovement.RowID
            @pStatus CHAR(1),
            @pApproveStatus CHAR(1),
            @pOrgStatus CHAR(1),
            @pOrgApproveStatus CHAR(1);

	DECLARE
		@sSyncUrl nvarchar(3000),
		@sApiName varchar(50) = '',
        @sDataStr nvarchar(max) = '',
		@sSyncRefRowID BIGINT 


    DECLARE @rtnRidTable AS TABLE
    (
        RowID BIGINT
    );

	--SELECT * FROM @rtnRidTable AS rrt; RETURN;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

	/* Api info */
	SET @sApiName = 'RemoveAgentFollow'	
	SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SunFinance_RemoveAgentFollow_URL'), ''));

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;


    EXEC sys.sp_xml_preparedocument @sDocMainHandle OUTPUT, @pMainXML;

    SELECT *
    INTO #sDs_MovementMain
    FROM
        OPENXML(@sDocMainHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wStatus CHAR(1),
            wApproveStatus CHAR(1),
            RecordState VARCHAR(1)
        );

    SELECT @pAgentFollowMovementRid = RowID,
           @pStatus = wStatus,
           @pApproveStatus = wApproveStatus
    FROM #sDs_MovementMain;

    SELECT ROW_NUMBER() OVER (ORDER BY wUpdDt) AS wRowNum,
           'U' AS RecordSet,
           *
    INTO #sDs_MovementDtl
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            wIndex INT,                     --自增,不會保存到Db,因為RowID不一定有值,所以加了 wIndex 用於方便處理.
            wFromTable VARCHAR(30),         --eAgentFollowMovementDtl/mAgentFollowDtl/mAgent
            RowID BIGINT,                   --eAgentFollowMovementDtl.RowID,默認為0
            wIsMainInCharge_org CHAR(1),    -- 主/副跟進(現)  
            wAction CHAR(1),                -- U/I/D =改/新/刪,
            wIsMainInCharge CHAR(1),        -- 主/副跟進(新),
            wAgentFollowMovementRid BIGINT, --eAgentFollowMovement.RowID
            wAgentFollowDtlRid BIGINT,
            wAgentCodeIn VARCHAR(14),
            wTeamRid_org BIGINT,
            wUsrRid_org BIGINT,
            wTeamRid BIGINT,
            wUsrRid BIGINT,
            wUpdDt DATETIME2(7),
            wUpdBy BIGINT,
            wIsCommOrg CHAR(1),
            wIsCommNew CHAR(1),
            wActionCode VARCHAR(15),
            wActionDesc VARCHAR(20),
            wActionRemark NVARCHAR(50),
            wType VARCHAR(10)
        );

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF (ISNULL(@pAgentFollowMovementRid, 0) > 0)
        BEGIN
            SELECT @pOrgStatus = wStatus,
                   @pOrgApproveStatus = wApproveStatus
            FROM dbo.eAgentFollowMovement
            WHERE RowID = @pAgentFollowMovementRid;

            IF @pOrgStatus IN ( 'T', 'C' ) --狀態= 停用 / 完成 不能修改任何內容.
            BEGIN

                SET @pErrCode = 1020;
                SET @pErrMsg = N'狀態= 停用 / 完成 不能修改任何內容';
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;

        PRINT ('@pOrgStatus');
        PRINT (@pOrgStatus);

     EXEC spa.SetProcessMDAgentFollowMovementV2 @pMainXML,
                                                   @pMainCompNo,
                                                   @pTestMode,
                                                   @pNonceToken,
                                                   'N',
                                                   @pRtnAgentFollowMovementRid OUTPUT,
                                                   @pErrCode OUTPUT,
                                                   @pErrMsg OUTPUT;
												 
        SET @pAgentFollowMovementRid = @pRtnAgentFollowMovementRid;

        PRINT ('@pOrgStatus2');

        IF ISNULL(@pErrMsg, '') <> ''
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDs_MovementDtl
            WHERE ISNULL(wAgentFollowMovementRid, 0) <> 0
                  AND wAgentFollowMovementRid <> @pAgentFollowMovementRid
        )
        BEGIN
            SET @pErrCode = 1001;
            SET @pErrMsg = N'@pAgentFollowMovementRid的參數與@pXMl的wAgentFollowMovementRid不一致';
            RAISERROR(@pErrMsg, 16, 1);
        END;
        ELSE IF (NOT EXISTS
             (
                 SELECT 1
                 FROM dbo.eAgentFollowMovement
                 WHERE RowID = @pAgentFollowMovementRid
             )
                )
        BEGIN
            SET @pErrCode = 1002;
            SET @pErrMsg = CONCAT(N'@pAgentFollowMovementRid=', @pAgentFollowMovementRid, N' 不存在');
            RAISERROR(@pErrMsg, 16, 1);
        END;
        --ELSE IF (SELECT TOP 1 wStatus FROM dbo.eAgentFollowMovement WHERE RowID = @pAgentFollowMovementRid) IN('T') --狀態= 停用 / 完成 不能修改任何內容.
        --BEGIN
        --	SET @pErrCode = 1020;
        --	SET @pErrMsg = N'狀態= 停用 / 等待批准 / 完成,  不能修改任何內容';
        --	RAISERROR(@pErrMsg,16,1);
        --END

        PRINT ('@pOrgStatus');
        PRINT (@pOrgStatus);
        PRINT ('@pAgentFollowMovementRid');
        PRINT (@pAgentFollowMovementRid);
        IF ISNULL(@pOrgStatus, '') NOT IN ( 'T', 'P', 'C' ) --原本狀態= 停用 / 等待確認 / 完成 不會修改任何Dtl內容,所以,不處理MovementDtl.
        BEGIN
            SELECT @sRecCount = COUNT(1)
            FROM #sDs_MovementDtl;
            SET @sRuningIndex = 1;
            WHILE (@sRuningIndex <= @sRecCount)
            BEGIN
                SET @pRowID = 0;
                SET @pAction = NULL;
                SET @sRowID = 0;

                SELECT @pRowID = RowID,
                       @pAction = wAction
                FROM #sDs_MovementDtl
                WHERE wRowNum = @sRuningIndex;
                IF ISNULL(@pRowID, 0) = 0
                   AND @pAction IN ( 'U', 'I', 'D' )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    UPDATE #sDs_MovementDtl
                    SET RowID = @sRowID,
                        RecordSet = 'I'
                    WHERE wRowNum = @sRuningIndex;
                END;
                SET @sRuningIndex = @sRuningIndex + 1;
            END;


            --Insert
            IF EXISTS (SELECT 1 FROM #sDs_MovementDtl WHERE RecordSet = 'I')
            BEGIN
                INSERT INTO dbo.eAgentFollowMovementDtl
                (
                    RowID,
                    wAgentFollowMovementRid,
                    wAgentFollowDtlRid,
                    wAgentCodeIn,
                    wTeamRid,
                    wUsrRid,
                    wIsMainInCharge,
                    wTeamRid_org,
                    wUsrRid_org,
                    wIsMainInCharge_org,
                    wAction,
                    wUpdDt,
                    wUpdBy,
                    wIsCommOrg,
                    wIsCommNew,
                    wActionCode,
                    wActionDesc,
                    wActionRemark,
					wType
                )
                SELECT RowID,
                       @pAgentFollowMovementRid,
                       wAgentFollowDtlRid,
                       wAgentCodeIn,
                       wTeamRid,
                       wUsrRid,
                       wIsMainInCharge,
                       wTeamRid_org,
                       wUsrRid_org,
                       wIsMainInCharge_org,
                       wAction,
                       @sNow,
                       wUpdBy,
                       ISNULL(wIsCommOrg, 'N'),
                       wIsCommNew,
                       ISNULL(wActionCode, ''),
                       ISNULL(wActionDesc, ''),
                       ISNULL(wActionRemark, ''),
					   wType
                FROM #sDs_MovementDtl
                WHERE RecordSet = 'I';
            END;

            --Update 
            IF EXISTS (SELECT 1 FROM #sDs_MovementDtl WHERE RecordSet = 'U')
            BEGIN
                UPDATE afmd
                SET afmd.wTeamRid = ds.wTeamRid,
                    afmd.wUsrRid = ds.wUsrRid,
                    afmd.wIsMainInCharge = ds.wIsMainInCharge,
                    afmd.wAction = ds.wAction,
                    afmd.wUpdBy = ds.wUpdBy,
                    afmd.wUpdDt = @sNow,
                    afmd.wIsCommOrg = ds.wIsCommOrg,
                    afmd.wIsCommNew = ds.wIsCommNew,
                    afmd.wActionCode = ISNULL(ds.wActionCode, ''),
                    afmd.wActionDesc = ISNULL(ds.wActionDesc, ''),
                    afmd.wActionRemark = ISNULL(ds.wActionRemark, ''),
					afmd.wType = ISNULL(wType, '')
                FROM dbo.eAgentFollowMovementDtl AS afmd
                INNER JOIN #sDs_MovementDtl AS ds
                    ON afmd.RowID = ds.RowID
                WHERE ds.RecordSet = 'U';
            END;

            DECLARE @sCntSameAgentTeamUsr INT,
                    @sCntSameAgentTeamMain INT;

            ;WITH cteSameAgentTeamUsr AS
            (
                SELECT dtl.wAgentCodeIn,
                       dtl.wTeamRid,
                       dtl.wUsrRid,
					   dtl.wType,
                       COUNT(*) AS wCntSame
                FROM dbo.eAgentFollowMovementDtl AS dtl
                WHERE dtl.wAgentFollowMovementRid = @pAgentFollowMovementRid
                      AND ISNULL(dtl.wTeamRid, 0) <> 0
                      AND dtl.wAction IN ( 'U', 'I' )
                GROUP BY dtl.wAgentCodeIn,
                         dtl.wTeamRid,
                         dtl.wUsrRid,
						 dtl.wType
            )
            SELECT @sCntSameAgentTeamUsr = COUNT(*)
            FROM cteSameAgentTeamUsr AS sm
            WHERE sm.wCntSame > 1;

            ;WITH cteSameAgentTeamMain AS
            (
                SELECT dtl.wAgentCodeIn,
                       dtl.wTeamRid,
					   dtl.wType,
                       COUNT(*) AS wCntSame
                FROM dbo.eAgentFollowMovementDtl AS dtl
                LEFT JOIN dbo.mTeam AS t
                    ON t.RowID = dtl.wTeamRid
                LEFT JOIN dbo.mDepartment AS dp
                    ON dp.RowID = t.wDeptRID
                WHERE dtl.wAgentFollowMovementRid = @pAgentFollowMovementRid
                      AND ISNULL(dtl.wTeamRid, 0) <> 0
                      AND dtl.wAction IN ( 'U', 'I' )
                      AND dtl.wIsMainInCharge = 'Y'
                      AND dp.wCode <> 'HOUSEKEEPER'
                GROUP BY dtl.wAgentCodeIn,
                         dtl.wTeamRid,
                         dtl.wUsrRid,
					     dtl.wType

            )
            SELECT @sCntSameAgentTeamMain = COUNT(*)
            FROM cteSameAgentTeamMain AS sm
            WHERE sm.wCntSame > 1;

            IF @sCntSameAgentTeamUsr > 0
            BEGIN
                SET @pErrCode = 1021;
                SET @pErrMsg = N'同一個戶口,同一個跟進組別,不能有相同的跟進員工';
                RAISERROR(@pErrMsg, 16, 1);
            END;
            ELSE IF @sCntSameAgentTeamMain > 0
            BEGIN
                SET @pErrCode = 1021;
                SET @pErrMsg = N'同一個戶口,同一個跟進組別,不能有兩個主跟進';
                RAISERROR(@pErrMsg, 16, 1);
            END;

            DECLARE @tmpxml NVARCHAR(MAX) = CONVERT(NVARCHAR(MAX), @pMainXML);
            SET @tmpxml = REPLACE(@tmpxml, 'RecordState="I"', 'RecordState="U"');
            SET @pMainXML = REPLACE(@tmpxml, 'RowID="0"', 'RowID="' + CONVERT(VARCHAR(20), @pAgentFollowMovementRid) + '"');

            EXEC spa.SetProcessMDAgentFollowMovementV2 @pMainXML,
                                                       @pMainCompNo,
                                                       @pTestMode,
                                                       @pNonceToken,
                                                       'N',
                                                       @pRtnAgentFollowMovementRid OUTPUT,
                                                       @pErrCode OUTPUT,
                                                       @pErrMsg OUTPUT;
        END;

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

	   		---------------------------------------------------------------------
			-- #ApiLog . Write
			CREATE TABLE #tmpApiTelList(
				wDialCode VARCHAR(5),
				wTel VARCHAR(20),
				wUsrRID BIGINT 
			) 

			DECLARE @cAgentCodeIn VARCHAR(14), @sUsrRidStr VARCHAR(MAX), @cSyncRefRowID BIGINT, @cDailCode VARCHAR(5), @cTel VARCHAR(20)
			
			DECLARE curDtlDataSet CURSOR FOR
			SELECT maf.wAgentCodeIn, mafd.wAgentFollowRid
			FROM #sDs_MovementDtl afmd
			INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.RowID = afmd.wAgentFollowDtlRid
			INNER JOIN dbo.mAgentFollow maf ON mafd.wAgentFollowRid = maf.wOrgRID AND maf.wYearMth = mafd.wYearMth 
			WHERE afmd.wAction = 'D'
			GROUP BY maf.wAgentCodeIn, mafd.wAgentFollowRid

			OPEN curDtlDataSet
			FETCH NEXT FROM curDtlDataSet INTO @cAgentCodeIn, @cSyncRefRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
				
				-- UsrRidStr
				SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(afmd.wUsrRid_org, '","') WITHIN GROUP (ORDER BY afmd.wUsrRid_org) ,'"')
				FROM #sDs_MovementDtl afmd 
				INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.RowID = afmd.wAgentFollowDtlRid
				INNER JOIN dbo.mAgentFollow maf ON mafd.wAgentFollowRid = maf.RowID 
				WHERE maf.wAgentCodeIn = @cAgentCodeIn AND mafd.wAgentFollowRid = @cSyncRefRowID AND afmd.wAction= 'D'
				GROUP BY maf.wAgentCodeIn, mafd.wAgentFollowRid


				-- Tel, DialCode
				DECLARE curUsrSMSTel CURSOR	FOR
				SELECT ust.wDialCode, ust.wTel
				FROM dbo.mAgent AS ma 
				INNER JOIN dbo.mAgent AS mauth ON ((mauth.wAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AGENT') OR (mauth.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AUTH'))
				INNER JOIN dbo.eUsrSMSTel ust ON ust.wAgentCodeIn = mauth.wAgentCodeIn AND ust.wSMSGrp = 'TEL_GRP_APP' AND ust.wStatus='A'
				WHERE ma.wAgentCodeIn = @cAgentCodeIn
				ORDER BY ust.wDialCode, ust.wTel

				OPEN curUsrSMSTel
				FETCH NEXT FROM curUsrSMSTel INTO @cDailCode, @cTel
				
				WHILE @@FETCH_STATUS = 0 BEGIN
				
					SET @sUsrRidStr = ''
					--Check Tel not in other agent with this Follow User
					IF (SELECT COUNT(1) 
						FROM dbo.eUsrSMSTel AS eust 
						INNER JOIN dbo.mAgent AS mauth ON eust.wAgentCodeIn = mauth.wAgentCodeIn AND ((mauth.wType = 'AGENT' AND mauth.wAgentCodeIn <> @cAgentCodeIn) OR (mauth.wType = 'AUTH' AND mauth.wUpLvlAgentCodeIn <> @cAgentCodeIn))
						--INNER JOIN dbo.mAgent AS ma ON ((mauth.wAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AGENT') OR (mauth.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AUTH'))
						WHERE eust.wTel = @cTel AND eust.wDialCode = @cDailCode 
						AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus = 'A' AND eust.wType IN ('AGENT','AUTH')) > 0 BEGIN
						
						-- UsrRidStr
						;WITH cteOtherAgentFollow AS (
							SELECT mafd.wUsrRid
							FROM dbo.eUsrSMSTel AS eust 
							INNER JOIN dbo.mAgent AS mauth ON eust.wAgentCodeIn = mauth.wAgentCodeIn AND mauth.wType IN ('AGENT','AUTH') AND ((mauth.wType = 'AGENT' AND mauth.wAgentCodeIn <> @cAgentCodeIn) OR (mauth.wType = 'AUTH' AND mauth.wUpLvlAgentCodeIn <> @cAgentCodeIn))
							INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = IIF(mauth.wType = 'AGENT', mauth.wAgentCodeIn, mauth.wUpLvlAgentCodeIn)
							INNER JOIN dbo.mAgentFollow AS maf ON ma.wAgentCodeIn = maf.wAgentCodeIn AND maf.wYearMth = '' AND maf.wStatus = 'A'
							INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.wOrgRID AND mafd.wYearMth = maf.wYearMth AND mafd.wStatus = maf.wStatus
							WHERE eust.wTel = @cTel AND eust.wDialCode = @cDailCode 
							AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus = 'A' AND eust.wType IN ('AGENT','AUTH')
							GROUP BY mafd.wUsrRid
						)
						--INSERT INTO #tmpApiTelList
						--(
						--    wDialCode,
						--    wTel,
						--    wUsrRID
						--)
						--SELECT @cDailCode, @cTel, afmd.wUsrRid_org
						--FROM #sDs_MovementDtl afmd 
						--INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.RowID = afmd.wAgentFollowDtlRid
						--INNER JOIN dbo.mAgentFollow maf ON mafd.wAgentFollowRid = maf.RowID 
						--LEFT JOIN cteOtherAgentFollow caf ON caf.wUsrRid = afmd.wUsrRid_org
						--WHERE maf.wAgentCodeIn = @cAgentCodeIn AND mafd.wAgentFollowRid = @cSyncRefRowID AND afmd.wAction= 'D' 
						--AND caf.wUsrRid IS NULL
						--GROUP BY maf.wAgentCodeIn, mafd.wAgentFollowRid, afmd.wUsrRid_org

						SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(afmd.wUsrRid_org, '","') WITHIN GROUP (ORDER BY afmd.wUsrRid_org) ,'"')
						FROM #sDs_MovementDtl afmd 
						INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.RowID = afmd.wAgentFollowDtlRid
						INNER JOIN dbo.mAgentFollow maf ON mafd.wAgentFollowRid = maf.RowID 
						LEFT JOIN cteOtherAgentFollow caf ON caf.wUsrRid = afmd.wUsrRid_org
						WHERE maf.wAgentCodeIn = @cAgentCodeIn AND mafd.wAgentFollowRid = @cSyncRefRowID AND afmd.wAction= 'D' 
						AND caf.wUsrRid IS NULL
						GROUP BY maf.wAgentCodeIn, mafd.wAgentFollowRid, afmd.wUsrRid_org

					END ELSE BEGIN
						SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(afmd.wUsrRid_org, '","') WITHIN GROUP (ORDER BY afmd.wUsrRid_org) ,'"')
						FROM #sDs_MovementDtl afmd 
						INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.RowID = afmd.wAgentFollowDtlRid
						INNER JOIN dbo.mAgentFollow maf ON mafd.wAgentFollowRid = maf.RowID 
						WHERE maf.wAgentCodeIn = @cAgentCodeIn AND mafd.wAgentFollowRid = @cSyncRefRowID AND afmd.wAction= 'D' 
						GROUP BY maf.wAgentCodeIn, mafd.wAgentFollowRid, afmd.wUsrRid_org
					END
							
					IF ISNULL(@sUsrRidStr, '') <> '' BEGIN
						SET @sDataStr = '{"countryDialingCd": "' + ISNULL(@cDailCode,'') + '","phoneNo": "' + ISNULL(@cTel,'') + '","agentFollows": [' + ISNULL(@sUsrRidStr,'') + ']}';
						--SET @sDataStr = '{"agentExternalId": "'+ ISNULL(@cAgentCodeIn,'') + '","agentFollows": [' + ISNULL(@sUsrRidStr,'') + ']}';

						EXEC [spa].[WriteApiLog] 
							@pCompNo = @pMainCompNo,
							@pApiName = @sApiName,
							@pQueryStr = @sSyncUrl,
							@pPostData = @sDataStr,
							@pTranType = 'O',
							@pSrc = 'RollsMary',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = @cSyncRefRowID,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = '',
							@pRtnCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT          
					END	
					FETCH NEXT FROM curUsrSMSTel INTO @cDailCode, @cTel
				END 
				CLOSE curUsrSMSTel
				DEALLOCATE curUsrSMSTel

				FETCH NEXT FROM curDtlDataSet INTO @cAgentCodeIn, @cSyncRefRowID
			END
			CLOSE curDtlDataSet
			DEALLOCATE curDtlDataSet
			-----------------------------------


        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowID
            FROM #sDs_MovementDtl;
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

    IF OBJECT_ID('tempdb..#sDs_MovementDtl') IS NOT NULL
        DROP TABLE #sDs_MovementDtl;
END;





GO
