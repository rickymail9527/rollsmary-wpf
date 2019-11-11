SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPAgentFollowMovementDtl_Import]
(
    /*
	版面:新代理跟進管理Dtl
	EXEC [spq].[GetMDAgentFollowMovementDtl_Import] @pXML, 0, ''
*/
    @pImportXML XML,          -- Import From Excel
    @pUsrRid    BIGINT,       --預留, 用於Check是否有權限
    @pLineGrp   NVARCHAR(10), --預留, 用於Check是否有權限Get
    @pErrCode   INT           = 0 OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
)
AS
--DECLARE @pImportXML XML = CONVERT(
--                 XML,
--                 N'<DataSet><Record wAgentCode_Old="AA9999" wTeamName="VIP Team" wUsrId="01030007" wActionCode="CANCELMAIN" bActionType="0" bRowID="0" IsDirty="False" bCompNo="0"/><Record wAgentCode_Old="AA9999" wTeamName="VIP Team" wUsrId="01030001" wActionCode="SETMAIN" bActionType="0" bRowID="0" IsDirty="False" bCompNo="0"/></DataSet>'
--             ),          -- Import From Excel
--    @pUsrRid    BIGINT = 10000000010007,       --預留, 用於Check是否有權限
--    @pLineGrp   NVARCHAR(10) = '', --預留, 用於Check是否有權限Get
--    @pErrCode   INT           = 0 ,
--    @pErrMsg    NVARCHAR(200) 

BEGIN
    SET NOCOUNT ON;
    DECLARE @sDocHandle INT;

    -- for dbml
    --戶口編號,  戶口名稱,  跟進組別(現), 跟進員工(現),  主/副跟進(現)  改/新/刪,  跟進組別(新), 跟進員工(新),  主/副跟進(新) 
    --DECLARE @sRtnFollowMovementDtl AS TABLE(
    --	wIndex  INT IDENTITY( 1,1 ),--自增,不會保存到Db,因為RowID不一定有值,所以加了 wIndex 用於方便處理.
    --	wFromTable  VARCHAR(30),--eAgentFollowMovementDtl/mAgentFollowDtl/mAgent
    --	RowID  BIGINT,--eAgentFollowMovementDtl.RowID,默認為0
    --	wAgentCode_Display  NVARCHAR(30), --戶口編號 *Join Later*
    --	wAgentCName  NVARCHAR(50),--戶口名稱   *Join Later*
    --	wTeamName_org NVARCHAR(40),-- 跟進組別(現) *Join Later*
    --	wUsrCName_org NVARCHAR(30),--跟進員工(現), *Join Later*
    --	wIsMainInCharge_org CHAR(1),-- 主/副跟進(現)  
    --	wAction CHAR(1),-- U/I/D =改/新/刪,
    --	wTeamName NVARCHAR(40),-- 跟進組別(新)  *Join Later*
    --	wUsrCName NVARCHAR(30),--跟進員工(新), *Join Later*
    --	wIsMainInCharge CHAR(1),-- 主/副跟進(新),
    --	wAgentFollowMovementRid BIGINT,--eAgentFollowMovement.RowID
    --	wAgentFollowDtlRid BIGINT NULL,
    --	wAgentCodeIn VARCHAR(14),
    --	wTeamRid_org  BIGINT NULL,
    --	wUsrRid_org BIGINT NULL,
    --	wTeamRid  BIGINT NULL,
    --	wUsrRid BIGINT NULL,
    --	wCheckingStatus VARCHAR(1), -- Y/N
    --	wCheckingRemark NVARCHAR(50), -- 找不到AGENT
    --	wUpdDt  DATETIME2(7),
    --	wUpdBy  BIGINT,
    --	wIsCommOrg CHAR(1),
    --	wIsCommNew CHAR(1),
    --	wActionCode VARCHAR(15), 
    --	wActionDesc VARCHAR(20), 
    --	wActionRemark NVARCHAR(50),
    --	wImportTeamName NVARCHAR(50),
    --	wImportUsrId VARCHAR(50)
    --);
    --RETURN SELECT * FROM @sRtnFollowMovementDtl;


    --戶口編號,  戶口名稱,  跟進組別(現), 跟進員工(現),  主/副跟進(現)  改/新/刪,  跟進組別(新), 跟進員工(新),  主/副跟進(新) 
    CREATE TABLE #TmpMDAgentFollowMovementDtl
    (
        wIndex                  INT          IDENTITY(1, 1), --自增,不會保存到Db,因為RowID不一定有值,所以加了 wIndex 用於方便處理.
        wFromTable              VARCHAR(30),                 --eAgentFollowMovementDtl/mAgentFollowDtl/mAgent
        RowID                   BIGINT,                      --eAgentFollowMovementDtl.RowID,默認為0
        wAgentCode_Display      NVARCHAR(30),                --戶口編號 *Join Later*
        wAgentCName             NVARCHAR(50),                --戶口名稱   *Join Later*
        wTeamName_org           NVARCHAR(40),                -- 跟進組別(現) *Join Later*
        wUsrCName_org           NVARCHAR(30),                --跟進員工(現), *Join Later*
        wIsMainInCharge_org     CHAR(1),                     -- 主/副跟進(現)  
        wAction                 CHAR(1),                     -- U/I/D =改/新/刪,
        wTeamName               NVARCHAR(40),                -- 跟進組別(新)  *Join Later*
        wUsrCName               NVARCHAR(30),                --跟進員工(新), *Join Later*
        wIsMainInCharge         CHAR(1),                     -- 主/副跟進(新),
        wAgentFollowMovementRid BIGINT,                      --eAgentFollowMovement.RowID
        wAgentFollowDtlRid      BIGINT       NULL,
        wAgentCodeIn            VARCHAR(14),
        wTeamRid_org            BIGINT       NULL,
        wUsrRid_org             BIGINT       NULL,
        wTeamRid                BIGINT       NULL,
        wUsrRid                 BIGINT       NULL,
        wCheckingStatus         VARCHAR(1),                  -- Y/N
        wCheckingRemark         NVARCHAR(200),               -- 找不到AGENT
        wUpdDt                  DATETIME2(7),
        wUpdBy                  BIGINT,
        wIsCommOrg              CHAR(1),
        wIsCommNew              CHAR(1),
        wActionCode             VARCHAR(15),
        wActionDesc             VARCHAR(20),
        wActionRemark           NVARCHAR(50),
        wImportTeamName         NVARCHAR(50),
        wImportUsrId            VARCHAR(50)
    );

    CREATE TABLE #sTmpImportMDAGentMovement
    (
        wAgentCodeIn        NVARCHAR(20),
        wAgentCode          NVARCHAR(20),
        wAgentName          NVARCHAR(50),
        wTeamName_Org       NVARCHAR(40),
        wUsrId_Org          VARCHAR(15),
        wUsrCName_Org       NVARCHAR(30),
        wTeamName_New       NVARCHAR(40),
        wUsrId_New          VARCHAR(15),
        wUsrCName_New       NVARCHAR(30),
        wIsMainInCharge_New CHAR(1),
        wActionCode         VARCHAR(15),
        wActionDesc         VARCHAR(20),
        wActionRemark       NVARCHAR(50),
        wImportTeamName     NVARCHAR(50),
        wImportUsrId        VARCHAR(50)
    );


    SELECT @pErrCode = 0,
           @pErrMsg = '';

    --  Import XML to Temp Table    
    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pImportXML;

    SELECT *
    INTO #sExcelData
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            wAgentCode_Old NVARCHAR(20),
            wTeamName NVARCHAR(40),
            wUsrId VARCHAR(15),
            wActionCode VARCHAR(20)
        )
    -- GET AGENT ALL FOLLOW DATA
    ;
    WITH cteAgentFollow AS
    (
        SELECT ag.wAgentCodeIn,
               ag.wAgentCode,
               ag.wCName AS wAgentName,
               ag.wAgentCode_Old,
               t.wName AS wTeamName,
               u.wCName AS wUsrName,
               u.wUsrId,
               fd.wAgentFollowRid,
               fd.RowID
        FROM #sExcelData AS ed
        INNER JOIN dbo.mAgent AS ag
            ON ed.wAgentCode_Old = ag.wAgentCode_Old
               AND ag.wType = 'AGENT'
        INNER JOIN dbo.mAgentFollow AS af
            ON af.wAgentCodeIn = ag.wAgentCodeIn
               AND af.wYearMth = ''
               AND af.wStatus = 'A'
        INNER JOIN dbo.mAgentFollowDtl AS fd
            ON af.RowID = fd.wAgentFollowRid
               AND fd.wYearMth = ''
               AND fd.wStatus = 'A'
        INNER JOIN dbo.mTeam AS t
            ON t.RowID = af.wTeamRid AND t.wStatus = 'A' AND t.wYearMth = ''
        INNER JOIN dbo.mUsr AS u
            ON u.RowID = fd.wUsrRid
		INNER JOIN dbo.mDepartment AS md ON md.RowID = af.wDeptRid
		WHERE md.wCode = 'HOUSEKEEPER'
    )
    SELECT DISTINCT *
    INTO #AgentFollowData
    FROM cteAgentFollow
    WHERE cteAgentFollow.wAgentFollowRid IS NOT NULL;


    --select * from #AgentFollowData
    --DELGRP
    INSERT INTO #sTmpImportMDAGentMovement
    (
        wAgentCodeIn,
        wAgentCode,
        wAgentName,
        wTeamName_Org,
        wUsrId_Org,
        wUsrCName_Org,
        wTeamName_New,
        wUsrId_New,
        wUsrCName_New,
        wIsMainInCharge_New,
        wActionCode,
        wActionDesc,
        wActionRemark,
        wImportTeamName,
        wImportUsrId
    )
    SELECT DISTINCT
           af.wAgentCodeIn,
           af.wAgentCode,
           af.wAgentName,
           af.wTeamName,
           af.wUsrId,
           af.wUsrName,
           '',
           '',
           '',
           '',
           'DELGRP',
           'DELETE GROUP',
           N'删除戶口下所有VIP Group and Codng',
           ed.wTeamName,
           ed.wUsrId
    FROM #sExcelData AS ed
    INNER JOIN #AgentFollowData AS af
        ON ed.wAgentCode_Old = af.wAgentCode_Old
    WHERE ed.wActionCode = 'DELGRP';

    --DELALLMEM
    INSERT INTO #sTmpImportMDAGentMovement
    (
        wAgentCodeIn,
        wAgentCode,
        wAgentName,
        wTeamName_Org,
        wUsrId_Org,
        wUsrCName_Org,
        wTeamName_New,
        wUsrId_New,
        wUsrCName_New,
        wIsMainInCharge_New,
        wActionCode,
        wActionDesc,
        wActionRemark,
        wImportTeamName,
        wImportUsrId
    )
    SELECT af.wAgentCodeIn,
           af.wAgentCode,
           af.wAgentName,
           af.wTeamName,
           af.wUsrId,
           af.wUsrName,
           '',
           '',
           '',
           '',
           'DELALLMEM',
           'DELETE ALL MEMBER',
           N'删除戶口下該Group的所有VIP Group and Codng',
           ed.wTeamName,
           ed.wUsrId
    FROM #sExcelData AS ed
    INNER JOIN #AgentFollowData AS af
        ON ed.wAgentCode_Old = af.wAgentCode_Old
           AND ed.wTeamName = af.wTeamName
    WHERE ed.wActionCode = 'DELALLMEM';

    --DELMEM
    INSERT INTO #sTmpImportMDAGentMovement
    (
        wAgentCodeIn,
        wAgentCode,
        wAgentName,
        wTeamName_Org,
        wUsrId_Org,
        wUsrCName_Org,
        wTeamName_New,
        wUsrId_New,
        wUsrCName_New,
        wIsMainInCharge_New,
        wActionCode,
        wActionDesc,
        wActionRemark,
        wImportTeamName,
        wImportUsrId
    )
    SELECT af.wAgentCodeIn,
           af.wAgentCode,
           af.wAgentName,
           af.wTeamName,
           af.wUsrId,
           af.wUsrName,
           '',
           '',
           '',
           '',
           'DELMEM',
           'DELETE MEMBER',
           N'删除戶口下該Group的那個跟進人',
           ed.wTeamName,
           ed.wUsrId
    FROM #sExcelData AS ed
    INNER JOIN #AgentFollowData AS af
        ON ed.wAgentCode_Old = af.wAgentCode_Old
           AND ed.wTeamName = af.wTeamName
           AND af.wUsrId = ed.wUsrId
    WHERE ed.wActionCode = 'DELMEM';


    --ADD, ADDMAIN
    INSERT INTO #sTmpImportMDAGentMovement
    (
        wAgentCodeIn,
        wAgentCode,
        wAgentName,
        wTeamName_Org,
        wUsrId_Org,
        wUsrCName_Org,
        wTeamName_New,
        wUsrId_New,
        wUsrCName_New,
        wIsMainInCharge_New,
        wActionCode,
        wActionDesc,
        wActionRemark,
        wImportTeamName,
        wImportUsrId
    )
    SELECT DISTINCT
           af.wAgentCodeIn,
           af.wAgentCode,
           af.wCName,
           '',
           '',
           '',
           ed.wTeamName,
           ed.wUsrId,
           u.wCName,
           CASE WHEN ed.wActionCode = 'ADDMAIN' THEN 'Y' ELSE 'N' END,
           UPPER(ed.wActionCode),
           CASE WHEN ed.wActionCode = 'ADDMAIN' THEN 'ADD AND SET MAIN' ELSE 'ADD' END,
           CASE
               WHEN ed.wActionCode = 'ADDMAIN' THEN N'新增戶口下的Group 及 跟進人+更新該跟進人為主要負責人'
               ELSE N'新增戶口下的Group 及 跟進人'
           END,
           ed.wTeamName,
           ed.wUsrId
    FROM #sExcelData AS ed
    INNER JOIN dbo.mAgent AS af
        ON ed.wAgentCode_Old = af.wAgentCode_Old
           AND af.wType = 'AGENT'
    INNER JOIN dbo.mTeam AS t
        ON t.wName = ed.wTeamName
    INNER JOIN dbo.mUsr AS u
        ON u.wUsrId = ed.wUsrId
    WHERE ed.wActionCode IN ( 'ADD', 'ADDMAIN' );

    --SETMAIN, CANCELMAIN
    INSERT INTO #sTmpImportMDAGentMovement
    (
        wAgentCodeIn,
        wAgentCode,
        wAgentName,
        wTeamName_Org,
        wUsrId_Org,
        wUsrCName_Org,
        wTeamName_New,
        wUsrId_New,
        wUsrCName_New,
        wIsMainInCharge_New,
        wActionCode,
        wActionDesc,
        wActionRemark,
        wImportTeamName,
        wImportUsrId
    )
    SELECT af.wAgentCodeIn,
           af.wAgentCode,
           af.wAgentName,
           af.wTeamName,
           af.wUsrId,
           af.wUsrName,
           af.wTeamName,
           af.wUsrId,
           af.wUsrName,
           CASE WHEN ed.wActionCode = 'SETMAIN' THEN 'Y' ELSE 'N' END,
           UPPER(ed.wActionCode),
           CASE WHEN ed.wActionCode = 'SETMAIN' THEN 'SET MAIN' ELSE 'CANCEL MAIN' END,
           CASE WHEN ed.wActionCode = 'SETMAIN' THEN N'更新該跟進人為主要負責人' ELSE N'取消該跟進人為主要負責人' END,
           ed.wTeamName,
           ed.wUsrId
    FROM #sExcelData AS ed
    LEFT JOIN #AgentFollowData AS af
        ON ed.wAgentCode_Old = af.wAgentCode_Old
           AND ed.wTeamName = af.wTeamName
           AND af.wUsrId = ed.wUsrId
    WHERE ed.wActionCode IN ( 'SETMAIN', 'CANCELMAIN' );






    /* for testing
	INSERT INTO #sTmpImportMDAGentMovement 
			(wAgentCode, wAgentName, wTeamName_Org, wUsrId_Org, wUsrCName_Org, wTeamName_New, wUsrId_New, wUsrCName_New, wIsMainInCharge_New)
		SELECT N'AA9999', N'戶口姓名AA9999', N'T44', N'mark.yau', N'mark.yau', 'test1', 'lego', '', 'Y'
		UNION all
		SELECT N'AA0109', N'戶口姓名AA0109', N'CageIII', N'lego', N'lego', '', '', '', ''
	*/
    -- SELECT * FROM #sTmpImportMDAGentMovement

    ---------------------------------------------
    /*************************************
	主要Logic:
	Relate: mAgentFollow, mAgentFollowDtl, mAgent, mUsr, mTeam
	Step 1: Find Relate AgentCodeIn, TeamRId, UserID And update Checking Status
	Step 2: Find Relate magentFollowDtl Record
	Step 3: Insert record to #TmpMDAgentFollowMovementDtl
	**********************************************/




    -- Step 1: Find Relate AgentCodeIn, TeamRId, UserID And update Checking Status
    SELECT
        --a.wAgentCodeIn AS wAgentCodeIn, 
        am.wAgentCodeIn,
        CASE WHEN a.wAgentCode = am.wAgentCode THEN a.wAgentCode ELSE NULL END AS wAgentCode,
        a.wAgentCode_Display AS wAgentCode_Display,
        a.wCName AS wAgentCName,
        CAST(NULL AS BIGINT) AS wAgentFollowRid_Org,
        CAST(NULL AS BIGINT) AS wAgentFollowDtlRid_Org,
        t1.RowID AS wTeamRid_Org,
        am.wTeamName_Org,
        u1.RowID AS wUsrRid_Org,
        u1.wCName AS wUsrCName_Org,
        am.wUsrId_Org,
        CAST(' ' AS CHAR(1)) AS wIsMainInCharge_Org,
        t2.RowID AS wTeamRid_New,
        am.wTeamName_New,
        u2.RowID AS wUsrRid_New,
        u2.wCName AS wUsrCName_New,
        am.wUsrId_New,
        ISNULL(am.wIsMainInCharge_New, 'Y') AS wIsMainInCharge_New,
        CAST('Y' AS VARCHAR(1)) AS wCheckingStatus,
        CAST('' AS NVARCHAR(200)) AS wCheckingRemark,
        am.wActionCode,
        am.wActionDesc,
        am.wActionRemark,
        am.wImportTeamName,
        am.wImportUsrId
    INTO #sTmpImportMDAGentMovement_CHECK
    FROM #sTmpImportMDAGentMovement AS am
    LEFT JOIN dbo.mAgent AS a
        ON a.wType = 'AGENT'
           AND am.wAgentCodeIn = a.wAgentCodeIn --AND am.wAgentCode = a.wAgentCode_Old
    LEFT JOIN dbo.mTeam AS t1
        ON t1.wStatus = 'A'
           AND t1.wYearMth = ''
           AND am.wTeamName_Org = t1.wName
    LEFT JOIN dbo.mTeam AS t2
        ON t2.wStatus = 'A'
           AND t2.wYearMth = ''
           AND am.wTeamName_New = t2.wName
    LEFT JOIN dbo.mUsr AS u1
        ON u1.wStatus = 'ACTIVE'
           AND u1.wUsrId != ''
           AND am.wUsrId_Org = u1.wUsrId
    LEFT JOIN dbo.mUsr AS u2
        ON u2.wStatus = 'ACTIVE'
           AND u2.wUsrId != ''
           AND am.wUsrId_New = u2.wUsrId;


    -- 
    UPDATE mac
    SET mac.wCheckingStatus = (CASE
                                   WHEN
        --(wAgentCode !='' AND wAgentCodeIn IS NULL) 
        (
            mac.wAgentCodeIn != ''
            AND mac.wAgentCode IS NULL
        )
        OR
        (
            mac.wTeamName_Org != ''
            AND mac.wTeamRid_Org IS NULL
        )
        OR
        (
            mac.wUsrId_Org != ''
            AND mac.wUsrRid_Org IS NULL
        )
        OR
        (
            mac.wTeamName_New != ''
            AND mac.wTeamRid_New IS NULL
        )
        OR
        (
            mac.wUsrId_New != ''
            AND mac.wUsrRid_New IS NULL
        )
        OR
        (
            mac.wTeamName_Org != ''
            AND mac.wUsrId_Org = ''
        )
        OR
        (
            mac.wTeamName_Org = ''
            AND mac.wUsrId_Org != ''
        )
        OR
        (
            mac.wTeamName_New != ''
            AND mac.wUsrId_New = ''
        )
        OR
        (
            mac.wTeamName_New = ''
            AND mac.wUsrId_New != ''
        ) THEN                         'N'
                                   ELSE 'Y'
                               END
                              ),
        mac.wCheckingRemark = (CASE WHEN mac.wAgentCode IS NULL THEN N'戶口不存在, ' ELSE N'' END)
                              + (CASE
                                     WHEN mac.wTeamRid_Org IS NULL
                                          AND ISNULL(mac.wTeamName_Org, '') != '' THEN N'跟進組(原)不存在, '
                                     ELSE N''
                                 END
                                ) + (CASE
                                         WHEN mac.wUsrRid_Org IS NULL
                                              AND ISNULL(mac.wUsrId_Org, '') != '' THEN N'跟進員工(原)不存在, '
                                         ELSE N''
                                     END
                                    ) + (CASE
                                             WHEN mac.wTeamRid_New IS NULL
                                                  AND ISNULL(mac.wTeamName_New, '') != '' THEN N'跟進組(新)不存在, '
                                             ELSE N''
                                         END
                                        ) + (CASE
                                                 WHEN mac.wUsrRid_New IS NULL
                                                      AND ISNULL(mac.wUsrId_New, '') != '' THEN N'跟進員工(新)不存在, '
                                                 ELSE N''
                                             END
                                            ) + (CASE
                                                     WHEN (
                                                              mac.wTeamName_Org != ''
                                                              AND mac.wUsrId_Org = ''
                                                          )
                                                          OR
                                                          (
                                                              mac.wTeamName_Org = ''
                                                              AND mac.wUsrId_Org != ''
                                                          ) THEN N'更改(原)不完整, '
                                                     ELSE N''
                                                 END
                                                ) + (CASE
                                                         WHEN (
                                                                  mac.wTeamName_New != ''
                                                                  AND mac.wUsrId_New = ''
                                                              )
                                                              OR
                                                              (
                                                                  mac.wTeamName_New = ''
                                                                  AND mac.wUsrId_New != ''
                                                              ) THEN N'更改(新)不完整, '
                                                         ELSE N''
                                                     END
                                                    )
    FROM #sTmpImportMDAGentMovement_CHECK AS mac

    -- Step 2: Find Relate magentFollowDtl Record
    ;
    WITH cteAgentFollowDtl AS
    (
        SELECT maf.RowID AS wAgentFollowRid,
               mafd.RowID AS wAgentFollowDtlRid,
               maf.wAgentCodeIn,
               maf.wTeamRid,
               mafd.wUsrRid,
               mafd.wIsMainInCharge AS wIsMainInCharge
        FROM dbo.mAgentFollowDtl AS mafd
        INNER JOIN dbo.mAgentFollow AS maf
            ON mafd.wAgentFollowRid = maf.RowID
               AND ISNULL(maf.wYearMth, '') = ''
               AND ISNULL(mafd.wYearMth, '') = ''
        WHERE mafd.wStatus = 'A'
              AND maf.wStatus = 'A'
    )
    UPDATE mac
    SET mac.wAgentFollowRid_Org = af.wAgentFollowRid,
        mac.wAgentFollowDtlRid_Org = af.wAgentFollowDtlRid,
        mac.wIsMainInCharge_Org = af.wIsMainInCharge,
        mac.wCheckingStatus = (CASE
                                   WHEN ISNULL(mac.wTeamRid_New, '') = ''
                                        AND af.wAgentFollowDtlRid IS NULL THEN 'N'
                                   ELSE mac.wCheckingStatus
                               END
                              ), -- Delete record but can't find mAgentFollowDtl record
        mac.wCheckingRemark = mac.wCheckingRemark
                              + (CASE
                                     WHEN ISNULL(mac.wTeamRid_New, '') = ''
                                          AND af.wAgentFollowDtlRid IS NULL THEN N'跟進記錄不存在, ' -- Delete record but can't find mAgentFollowDtl record
                                     ELSE ''
                                 END
                                )
    FROM #sTmpImportMDAGentMovement_CHECK AS mac
    LEFT JOIN cteAgentFollowDtl AS af
        ON mac.wAgentCodeIn = af.wAgentCodeIn
           AND mac.wTeamRid_Org = af.wTeamRid
           AND mac.wUsrRid_Org = af.wUsrRid

    -- when Insert new record, need to check the agent exit or not at mAgentFollow
    ;
    WITH cteAgentFollowDtl AS
    (
        SELECT maf.RowID AS wAgentFollowRid,
               mafd.RowID AS wAgentFollowDtlRid,
               maf.wAgentCodeIn,
               maf.wTeamRid,
               mafd.wUsrRid,
               mafd.wIsMainInCharge AS wIsMainInCharge,
               mu.wUsrId
        FROM dbo.mAgentFollowDtl AS mafd
        INNER JOIN dbo.mAgentFollow AS maf
            ON mafd.wAgentFollowRid = maf.RowID
               AND ISNULL(maf.wYearMth, '') = ''
               AND ISNULL(mafd.wYearMth, '') = ''
        INNER JOIN dbo.mUsr AS mu
            ON mafd.wUsrRid = mu.RowID
        WHERE mafd.wStatus = 'A'
              AND maf.wStatus = 'A'
    )
    UPDATE mac
    SET mac.wCheckingStatus = 'N',
        mac.wCheckingRemark = mac.wCheckingRemark + N'跟進員工(新)已存在'
    FROM #sTmpImportMDAGentMovement_CHECK AS mac
    INNER JOIN cteAgentFollowDtl AS af
        ON mac.wAgentCodeIn = af.wAgentCodeIn
           AND af.wUsrId = mac.wUsrId_New
    WHERE mac.wTeamName_Org = ''
          AND mac.wUsrId_Org = ''
          AND mac.wTeamName_New != ''
          AND mac.wUsrId_New != '';

    --;WITH cteAgentFollow AS (
    --	SELECT DISTINCT maf.wAgentCodeIn
    --	FROM dbo.mAgentFollow maf
    --	WHERE maf.wStatus = 'A' AND ISNULL(maf.wYearMth, '') = '' 
    --)
    --UPDATE mac SET
    --		wCheckingStatus = 'N'
    --		, wCheckingRemark = wCheckingRemark + N'戶口已有跟進組別'
    --	FROM #sTmpImportMDAGentMovement_CHECK mac
    --	INNER JOIN cteAgentFollow af ON mac.wAgentCodeIn = af.wAgentCodeIn
    --	WHERE mac.wTeamName_Org ='' AND mac.wUsrId_Org = '' AND mac.wTeamName_New !='' AND mac.wUsrId_New != ''	

    -- Step 3: Insert record to #TmpMDAgentFollowMovementDtl
    DECLARE @sNow DATETIME2 = GETDATE();
    INSERT INTO #TmpMDAgentFollowMovementDtl
    (
        wFromTable,
        RowID,
        wAgentCode_Display,
        wAgentCName,
        wTeamName_org,
        wUsrCName_org,
        wIsMainInCharge_org,
        wAction,
        wTeamName,
        wUsrCName,
        wIsMainInCharge,
        wAgentFollowMovementRid,
        wAgentFollowDtlRid,
        wAgentCodeIn,
        wTeamRid_org,
        wUsrRid_org,
        wTeamRid,
        wUsrRid,
        wCheckingStatus,
        wCheckingRemark,
        wUpdDt,
        wUpdBy,
        wIsCommOrg,
        wIsCommNew,
        wActionCode,
        wActionDesc,
        wActionRemark,
        wImportTeamName,
        wImportUsrId
    )
    SELECT 'eAgentFollowMovementDtl' AS wFromTable,
           0 AS RowID,
           mac.wAgentCode_Display,
           mac.wAgentCName,
           mac.wTeamName_Org,
           mac.wUsrCName_Org,
           mac.wIsMainInCharge_Org,
           (CASE
                WHEN ISNULL(mac.wTeamName_New, '') = '' THEN 'D'
                WHEN mac.wAgentFollowDtlRid_Org IS NOT NULL THEN 'U'
                ELSE 'I'
            END
           ) AS wAction,
           mac.wTeamName_New,
           mac.wUsrCName_New,
           (CASE WHEN ISNULL(mac.wIsMainInCharge_New, '') = '' THEN 'Y' ELSE mac.wIsMainInCharge_New END) AS wIsMainInCharge,
           0 AS wAgentFollowMovementRid,
           mac.wAgentFollowDtlRid_Org,
           mac.wAgentCodeIn,
           mac.wTeamRid_Org,
           mac.wUsrRid_Org,
           IIF(ISNULL(mac.wTeamName_New, '') = '', mac.wTeamRid_Org, mac.wTeamRid_New),
           IIF(ISNULL(mac.wTeamName_New, '') = '', mac.wUsrRid_Org, mac.wUsrRid_New),
           mac.wCheckingStatus,
           mac.wCheckingRemark,
           @sNow AS wUpdDt,
           @pUsrRid AS wUpdBy,
           'N',
           'N',
           mac.wActionCode,
           mac.wActionDesc,
           mac.wActionRemark,
           IIF(mac.wActionCode IN ('DELGRP', 'DELALLMEM', 'DELMEM'), mac.wTeamName_Org, mac.wImportTeamName),
           IIF(mac.wActionCode IN ('DELGRP', 'DELALLMEM', 'DELMEM'), mac.wUsrId_Org, mac.wImportUsrId)
    FROM #sTmpImportMDAGentMovement_CHECK AS mac;

    ---------------------------------------------
    EXEC sys.sp_xml_removedocument @sDocHandle;

    SELECT *
    FROM #TmpMDAgentFollowMovementDtl AS dt
    ORDER BY dt.wAgentCode_Display,
             dt.wTeamName_org,
             dt.wUsrCName_org,
             dt.wTeamName,
             dt.wUsrCName;

    IF OBJECT_ID('tempdb..#TmpMDAgentFollowMovementDtl') IS NOT NULL
        DROP TABLE #TmpMDAgentFollowMovementDtl;

    IF OBJECT_ID('tempdb..#sTmpImportMDAGentMovement') IS NOT NULL
        DROP TABLE #sTmpImportMDAGentMovement;

    IF OBJECT_ID('tempdb..#sTmpImportMDAGentMovement_CHECK') IS NOT NULL
        DROP TABLE #sTmpImportMDAGentMovement_CHECK;

    IF OBJECT_ID('tempdb..#sExcelData') IS NOT NULL
        DROP TABLE #sExcelData;
    IF OBJECT_ID('tempdb..#AgentFollowData') IS NOT NULL
        DROP TABLE #AgentFollowData;

END;





GO
