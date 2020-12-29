SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAgentFollowMovementDtl_ImportV2]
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
--DECLARE @pImportXML XML
--    = CONVERT(
--                 XML,
--                 N'<DataSet><Record wAgentCodeIn="1000010580" wAgentCode="XX3" wAgentName="戶口姓名XX3" wTeamName_New="A-千" wUsrId_New="02060003" wUsrCName_New="梁樹榮" wTeamName_Comm="Alfred2" wUsrId_Comm="Alfred.Hon" wUsrCName_Comm="Alfred" bActionType="0" bRowID="0" IsDirty="False" bCompNo="0"/></DataSet>'
--             ),                           -- Import From Excel
--        @pUsrRid BIGINT = 10000000010007, --預留, 用於Check是否有權限
--        @pLineGrp NVARCHAR(10) = N'',     --預留, 用於Check是否有權限Get
--        @pErrCode INT = 0,
--        @pErrMsg NVARCHAR(200) = 0;
BEGIN
    SET NOCOUNT ON;
    DECLARE @sDocHandle INT;

    /*-- for dbml
	--戶口編號,  戶口名稱,  跟進組別(現), 跟進員工(現),  主/副跟進(現)  改/新/刪,  跟進組別(新), 跟進員工(新),  主/副跟進(新) 
	DECLARE @sRtnFollowMovementDtl AS TABLE(
		wIndex  INT IDENTITY( 1,1 ),--自增,不會保存到Db,因為RowID不一定有值,所以加了 wIndex 用於方便處理.
		wFromTable  VARCHAR(30),--eAgentFollowMovementDtl/mAgentFollowDtl/mAgent
		RowID  BIGINT,--eAgentFollowMovementDtl.RowID,默認為0
		wAgentCode_Display  NVARCHAR(30), --戶口編號 *Join Later*
		wAgentCName  NVARCHAR(50),--戶口名稱   *Join Later*
		wTeamName_org NVARCHAR(40),-- 跟進組別(現) *Join Later*
		wUsrCName_org NVARCHAR(30),--跟進員工(現), *Join Later*
		wIsMainInCharge_org CHAR(1),-- 主/副跟進(現)  
		wAction CHAR(1),-- U/I/D =改/新/刪,
		wTeamName NVARCHAR(40),-- 跟進組別(新)  *Join Later*
		wUsrCName NVARCHAR(30),--跟進員工(新), *Join Later*
		wIsMainInCharge CHAR(1),-- 主/副跟進(新),
		wAgentFollowMovementRid BIGINT,--eAgentFollowMovement.RowID
		wAgentFollowDtlRid BIGINT NULL,
		wAgentCodeIn VARCHAR(14),
		wTeamRid_org  BIGINT NULL,
		wUsrRid_org BIGINT NULL,
		wTeamRid  BIGINT NULL,
		wUsrRid BIGINT NULL,
		wCheckingStatus VARCHAR(1), -- Y/N
		wCheckingRemark NVARCHAR(50), -- 找不到AGENT
		wUpdDt  DATETIME2(7),
		wUpdBy  BIGINT,
		wIsCommOrg CHAR(1),
		wIsCommNew CHAR(1),
		wType VARCHAR(10)
	);
	SELECT * FROM @sRtnFollowMovementDtl
	RETURN;
	--*/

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
        wType                   VARCHAR(10)
    );

    SELECT @pErrCode = 0,
           @pErrMsg = N'';

    --  Import XML to Temp Table    
    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pImportXML;

    SELECT *
    INTO #sTmpImportMDAGentMovement
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            wAgentCodeIn NVARCHAR(20),
            wAgentCode NVARCHAR(20),
            wAgentName NVARCHAR(50),
            wTeamName_New NVARCHAR(40),
            wUsrId_New VARCHAR(15),
            wUsrCName_New NVARCHAR(30),
            wTeamName_Comm NVARCHAR(40),
            wUsrId_Comm VARCHAR(15),
            wUsrCName_Comm NVARCHAR(30)
        );

    -- for testing
    /*
    BEGIN
        CREATE TABLE #sTmpImportMDAGentMovement
        (
            wAgentCodeIn   NVARCHAR(20),
            wAgentCode     NVARCHAR(20),
            wAgentName     NVARCHAR(50),
            wTeamName_New  NVARCHAR(40),
            wUsrId_New     VARCHAR(15),
            wUsrCName_New  NVARCHAR(30),
            wTeamName_Comm NVARCHAR(40),
            wUsrId_Comm    VARCHAR(15),
            wUsrCName_Comm NVARCHAR(30)
        );

        INSERT INTO #sTmpImportMDAGentMovement
        (
            wAgentCodeIn,
            wAgentCode,
            wAgentName,
            wTeamName_New,
            wUsrId_New,
            wUsrCName_New,
            wTeamName_Comm,
            wUsrId_Comm,
            wUsrCName_Comm
        )
        SELECT ma.wAgentCodeIn,
               ma.wAgentCode_Old,
               ma.wCName,
               N'MD柬埔寨-DAVID',
               N'01020033',
               N'Takico Choi',
                             --'','','',
				N'MD柬埔寨-DAVID',
               N'01020033',
               N'Takico Choi'
               --N'P-LENG',
               --N'02060049',
               --N'洪佳玲'
        FROM dbo.mAgent AS ma
        INNER JOIN
        (SELECT TOP 1000 * FROM dbo.fnGetMDAgentLst() AS fgmal ) AS d
            ON d.wAgentCodeIn = ma.wAgentCodeIn
        --UNION
        --SELECT ma.wAgentCodeIn,
        --       ma.wAgentCode_Old,
        --       ma.wCName,
        --       N'MD柬埔寨-DAVID',
        --       N'01020033',
        --       N'Takico Choi',
        --                     --'','','',
        --       N'P-LENG',
        --       N'02060049',
        --       N'洪佳玲'
        --FROM dbo.mAgent AS ma
        --WHERE ma.wAgentCode_Old = 'aa1'
        --      AND ma.wType = 'agent';
    END;
	*/

    -- Logic here

    -- Get all necessary Data
    WITH cteDevelopAgentFollow AS
    (
        SELECT maf.RowID,
               maf.wCurDateTime,
               maf.wAgentCodeIn,
               maf.wDeptRid,
               maf.wTeamRid,
               maf.wUpdBy,
               maf.wUpdDt,
               maf.wStatus,
               maf.wYearMth,
               maf.wOrgRID
        FROM dbo.mAgentFollow AS maf
        LEFT JOIN dbo.mDepartment AS md
            ON md.RowID = maf.wDeptRid
        WHERE maf.wStatus = 'A'
              AND maf.wYearMth = ''
              AND md.wCode = 'DEVELOP'
    ),
         cteCurrFollow AS
    (
        SELECT stimgm.wAgentCodeIn,
               stimgm.wAgentCode,
               stimgm.wAgentName,
               maf.wTeamRid AS wTeamRID_Org,
               mafd.wUsrRid AS wUsrRID_Org,
               omt.wName AS wTeamName_Org,
               omu.wCName AS wUsrName_Org,
               mafd.wIsMainInCharge,
               mafd.wIsComm,
               mafd.wStatus,
               maf.RowID AS wAgentFollowRID,
               mafd.RowID AS wAgentFollowDtlRID
        FROM #sTmpImportMDAGentMovement AS stimgm
        INNER JOIN cteDevelopAgentFollow AS maf
            ON maf.wAgentCodeIn = stimgm.wAgentCodeIn
               AND maf.wYearMth = ''
               AND maf.wStatus = 'A'
        INNER JOIN dbo.mAgentFollowDtl AS mafd
            ON mafd.wYearMth = ''
               AND mafd.wAgentFollowRid = maf.RowID
               AND mafd.wStatus = 'A'
        INNER JOIN dbo.mTeam AS omt
            ON omt.RowID = maf.wTeamRid
               AND omt.wStatus = 'A'
               AND omt.wYearMth = ''
        INNER JOIN dbo.mUsr AS omu
            ON omu.RowID = mafd.wUsrRid
               AND omu.wStatus = 'ACTIVE'
    ),
         cteCurrIsComm AS
    (
        SELECT stimgm.wAgentCodeIn,
               stimgm.wAgentCode,
               stimgm.wAgentName,
               maf.wTeamRid AS wTeamRID_Org,
               mafd.wUsrRid AS wUsrRID_Org,
               omt.wName AS wTeamName_Org,
               omu.wCName AS wUsrName_Org,
               mafd.wIsMainInCharge,
               mafd.wIsComm,
               mafd.wStatus,
               maf.RowID AS wAgentFollowRID,
               mafd.RowID AS wAgentFollowDtlRID
        FROM #sTmpImportMDAGentMovement AS stimgm
        INNER JOIN cteDevelopAgentFollow AS maf
            ON maf.wAgentCodeIn = stimgm.wAgentCodeIn
               AND maf.wYearMth = ''
               AND maf.wStatus = 'A'
        INNER JOIN dbo.mAgentFollowDtl AS mafd
            ON mafd.wYearMth = ''
               AND mafd.wAgentFollowRid = maf.RowID
               AND mafd.wIsComm = 'Y'
        INNER JOIN dbo.mTeam AS omt
            ON omt.RowID = maf.wTeamRid
               AND omt.wStatus = 'A'
               AND omt.wYearMth = ''
        INNER JOIN dbo.mUsr AS omu
            ON omu.RowID = mafd.wUsrRid
               AND omu.wStatus = 'ACTIVE'
    ),	
         cteData AS
    (
        SELECT stimgm.wAgentCodeIn,
               stimgm.wAgentCode,
               stimgm.wAgentName,
			   stimgm.wUsrId_New,
			   stimgm.wUsrId_Comm,
               cf.wTeamRID_Org,
               cf.wUsrRID_Org,
               mt.RowID AS wTeamRID_New,
               mu.RowID AS wUsrRID_New,
               mt.wName AS wTeamName_New,
               mu.wCName AS wUsrName_New,
               cf.wTeamName_Org,
               cf.wUsrName_Org,
               cf.wIsMainInCharge,
               cf.wIsComm,
               cf.wStatus,
               cf.wAgentFollowRID,
               cf.wAgentFollowDtlRID,
               etm.RowID AS wTeamMemberRID_New,
               'FOLLOW' AS wType
        FROM #sTmpImportMDAGentMovement AS stimgm
        LEFT JOIN cteCurrFollow AS cf
            ON cf.wAgentCodeIn = stimgm.wAgentCodeIn
        LEFT JOIN dbo.mTeam AS mt
            ON mt.wName = stimgm.wTeamName_New 
               AND mt.wStatus = 'A'
               AND mt.wYearMth = ''
        LEFT JOIN dbo.mUsr AS mu
            ON mu.wUsrId = stimgm.wUsrId_New 
               AND mu.wStatus = 'ACTIVE'
        LEFT JOIN dbo.eTeamMembers AS etm
            ON etm.wTeamRID = mt.RowID
               AND etm.wStatus = 'A'
               AND etm.wYearMth = ''
               AND etm.wUsrRID = mu.RowID
        WHERE ISNULL(stimgm.wUsrId_New, '') <> '' or (ISNULL(stimgm.wUsrId_New, '') = '' AND ISNULL(stimgm.wUsrId_Comm, '') = '')
        UNION
        SELECT stimgm.wAgentCodeIn,
               stimgm.wAgentCode,
               stimgm.wAgentName,
			   stimgm.wUsrId_New,
			   stimgm.wUsrId_Comm,
               cic.wTeamRID_Org,
               cic.wUsrRID_Org,
               mt.RowID AS wTeamRID_New,
               mu.RowID AS wUsrRID_New,
               mt.wName AS wTeamName_New,
               mu.wCName AS wUsrName_New,
               cic.wTeamName_Org,
               cic.wUsrName_Org,
               cic.wIsMainInCharge,
               cic.wIsComm,
               cic.wStatus,
               cic.wAgentFollowRID,
               cic.wAgentFollowDtlRID,
               etm.RowID AS wTeamMemberRID_New,
               'ISCOMM' AS wType
        FROM #sTmpImportMDAGentMovement AS stimgm
        LEFT JOIN cteCurrIsComm AS cic
            ON cic.wAgentCodeIn = stimgm.wAgentCodeIn
        LEFT JOIN dbo.mTeam AS mt
            ON mt.wName = stimgm.wTeamName_Comm 
               AND mt.wStatus = 'A'
               AND mt.wYearMth = ''
        LEFT JOIN dbo.mUsr AS mu
            ON mu.wUsrId = stimgm.wUsrId_Comm
               AND mu.wStatus = 'ACTIVE'
        LEFT JOIN dbo.eTeamMembers AS etm
            ON etm.wTeamRID = mt.RowID
               AND etm.wStatus = 'A'
               AND etm.wYearMth = ''
               AND etm.wUsrRID = mu.RowID
        WHERE ISNULL(stimgm.wUsrId_Comm, '') <> ''  or (ISNULL(stimgm.wUsrId_Comm, '') = '' AND ISNULL(stimgm.wUsrId_New, '') = '')
    )
    SELECT ma.wAgentCode_Display,
           d.wAgentCodeIn,
           d.wAgentCode,
           d.wAgentName,
           d.wTeamRID_Org,
           d.wUsrRID_Org,
           d.wTeamName_Org,
           d.wUsrName_Org,
           d.wTeamRID_New,
           d.wUsrRID_New,
           d.wTeamName_New,
           d.wUsrName_New,
           d.wIsMainInCharge AS wIsMainInCharge_Org,
           IIF(ISNULL(d.wTeamName_New, '') <> '' AND ISNULL(d.wUsrName_New, '') <> '' AND d.wType = 'ISCOMM', 'N', 'Y') AS wIsMainInCharge_New,
           d.wIsComm AS wIsComm_Org,
           IIF(ISNULL(d.wTeamName_New, '') <> '' AND ISNULL(d.wUsrName_New, '') <> '' AND d.wType = 'ISCOMM', 'Y', 'N') AS wIsComm_New,
           d.wStatus,
           d.wAgentFollowRID,
           d.wAgentFollowDtlRID,
           d.wTeamMemberRID_New,
           d.wType,
           IIF(ISNULL(d.wUsrId_New, '') = '' AND ISNULL(d.wUsrId_Comm, '') = '','D',IIF(d.wAgentFollowDtlRID IS NULL , 'I', 'U')) AS wAction,
           CAST('Y' AS VARCHAR(1)) AS wCheckingStatus,
           CAST('' AS NVARCHAR(200)) AS wCheckingRemark
    INTO #sTmpImportMDAGentMovement_CHECK
    FROM cteData AS d
    LEFT JOIN dbo.mAgent AS ma
        ON ma.wAgentCodeIn = d.wAgentCodeIn
           AND ma.wType = 'AGENT'
    ORDER BY d.wAgentCodeIn,
             d.wType DESC;

    -- Checking
    WITH cteChecking AS
    (
        SELECT stimgmc.wAgentCodeIn,
               stimgmc.wType,
               (IIF(stimgmc.wAgentCode_Display IS NULL, N', 戶口不存在', '')) + (IIF(stimgmc.wTeamMemberRID_New IS NULL AND stimgmc.wAction<>'D', N', 跟進員工(新)不存在', ''))
               + (IIF(stimgmc.wUsrRID_Org = stimgmc.wUsrRID_New, N', 跟進員工(新)已存在', '')) AS wError
        FROM #sTmpImportMDAGentMovement_CHECK AS stimgmc
    )
    UPDATE stimgmc
    SET stimgmc.wCheckingRemark = ISNULL(STUFF(cc.wError, 1, 2, ''), ''),
        stimgmc.wCheckingStatus = IIF(ISNULL(cc.wError, '') <> '', 'N', 'Y')
    FROM #sTmpImportMDAGentMovement_CHECK AS stimgmc
    INNER JOIN cteChecking AS cc
        ON cc.wAgentCodeIn = stimgmc.wAgentCodeIn
           AND cc.wType = stimgmc.wType;

    --SELECT *
    --FROM #sTmpImportMDAGentMovement_CHECK AS stimgmc
    --ORDER BY stimgmc.wAgentCodeIn;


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
        wType
    )
    SELECT 'eAgentFollowMovementDtl' AS wFromTable,
           0 AS RowID,
           mac.wAgentCode_Display,
           mac.wAgentName,
           mac.wTeamName_Org,
           mac.wUsrName_Org,
           mac.wIsMainInCharge_Org,
           mac.wAction,
           mac.wTeamName_New,
           mac.wUsrName_New,
           mac.wIsMainInCharge_New,
           0,
           mac.wAgentFollowDtlRID,
           mac.wAgentCodeIn,
           mac.wTeamRID_Org,
           mac.wUsrRID_Org,
           mac.wTeamRID_New,
           mac.wUsrRID_New,
           mac.wCheckingStatus,
           mac.wCheckingRemark,
           @sNow,
           @pUsrRid,
           mac.wIsComm_Org,
           mac.wIsComm_New,
           mac.wType
    FROM #sTmpImportMDAGentMovement_CHECK AS mac;

    ---------------------------------------------
    EXEC sys.sp_xml_removedocument @sDocHandle;

    SELECT *
    FROM #TmpMDAgentFollowMovementDtl
    ORDER BY wAgentCode_Display,
             wType,
             wTeamName_org,
             wUsrCName_org,
             wTeamName,
             wUsrCName;

    IF OBJECT_ID('tempdb..#TmpMDAgentFollowMovementDtl') IS NOT NULL
        DROP TABLE #TmpMDAgentFollowMovementDtl;

    IF OBJECT_ID('tempdb..#sTmpImportMDAGentMovement') IS NOT NULL
        DROP TABLE #sTmpImportMDAGentMovement;

    IF OBJECT_ID('tempdb..#sTmpImportMDAGentMovement_CHECK') IS NOT NULL
        DROP TABLE #sTmpImportMDAGentMovement_CHECK;

END;





GO
