SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetRptCRMContactTran]
    @pXMLFilter XML,
    @pLangCd    VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
        
        -- dbml
        --------------------------------------------------------------------------------------
        --DECLARE @vResult TABLE(
        --    wRefNo            VARCHAR(30),
        --    wContactTitle     NVARCHAR(500),
        --    wParticipator     NVARCHAR(1000),
        --    wParticipatorID   VARCHAR(1000),
        --    wParticipatorName NVARCHAR(1000),
        --    wStaffName        NVARCHAR(1000),
        --    wStaffID          VARCHAR(1000),
        --    wCategory         NVARCHAR(500),
        --    wSubCategory      NVARCHAR(500),
        --    wContactPurpose   NVARCHAR(50),
        --    wAdviceRefNo      VARCHAR(30),
        --    wCurrCode         VARCHAR(5),
        --    wTotalCost        NUMERIC(18,4),
        --    wRegion           NVARCHAR(50),
        --    wAssistantDt      VARCHAR(20),
        --    wApproverDt       VARCHAR(20),
        --    wFromDt           VARCHAR(20),
        --    wToDt             VARCHAR(20),
        --    wLocation         NVARCHAR(50),
        --    wRemark           NVARCHAR(4000),
        --    wContactStatus    NVARCHAR(30),
        --    wDept             NVARCHAR(30),
        --    wUpdDt            VARCHAR(20),
        --    wUpdBy            NVARCHAR(30)
        --);

        --SELECT * FROM @vResult;
        --------------------------------------------------------------------------------------

        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        DECLARE @pStaffNo       NVARCHAR(100), -- 員工號碼
                @pStaffName     NVARCHAR(100), -- 員工名稱
                @pCategoryCd    NVARCHAR(200), -- 類別
                @pSubCategoryCd NVARCHAR(200), -- 副類別
                @pFromDt        DATE,          -- 日期 From
                @pToDt          DATE,          -- 日期 To
                @pUpdBy         NVARCHAR(100), -- 經手人
                @pAgentCodeIn   VARCHAR(14),   -- 戶口
                @pFollowDeptCd  VARCHAR(50),   -- 跟進部門
                @pContactStatus VARCHAR(50);   -- 狀態
        
        DECLARE @vXML XML;

        -- 類型
        DECLARE @vCategory TABLE(wCode VARCHAR(30) PRIMARY KEY);
        -- 副類型
        DECLARE @vSubCategory TABLE(wCode VARCHAR(30) PRIMARY KEY);

        IF @pXMLFilter IS NOT NULL
        BEGIN
            SET @pStaffNo       = @pXMLFilter.value('(Filter/@pStaffNo)[1]',        'NVARCHAR(100)');
            SET @pStaffName     = @pXMLFilter.value('(Filter/@pStaffName)[1]',      'NVARCHAR(100)');
            SET @pCategoryCd    = @pXMLFilter.value('(Filter/@pCategoryCd)[1]',     'NVARCHAR(200)');
            SET @pSubCategoryCd = @pXMLFilter.value('(Filter/@pSubCategoryCd)[1]',  'NVARCHAR(200)');
            SET @pFromDt        = @pXMLFilter.value('(Filter/@pFromDt)[1]',         'DATE');
            SET @pToDt          = @pXMLFilter.value('(Filter/@pToDt)[1]',           'DATE');
            SET @pUpdBy         = @pXMLFilter.value('(Filter/@pUpdBy)[1]',          'NVARCHAR(100)');
            SET @pAgentCodeIn   = @pXMLFilter.value('(Filter/@pAgentCodeIn)[1]',    'VARCHAR(14)');
            SET @pFollowDeptCd  = @pXMLFilter.value('(Filter/@pFollowDeptCd)[1]',   'VARCHAR(50)');
            SET @pContactStatus = @pXMLFilter.value('(Filter/@pContactStatus)[1]',  'VARCHAR(50)');
        END;

        SET @pStaffNo       = NULLIF(@pStaffNo, '');   
        SET @pStaffName     = NULLIF(@pStaffName, '');
        SET @pCategoryCd    = NULLIF(@pCategoryCd, '');
        SET @pSubCategoryCd = NULLIF(@pSubCategoryCd, '');
        SET @pFromDt        = ISNULL(@pFromDt, '0001-01-01');
        SET @pToDt          = ISNULL(@pToDt, '9999-12-31');
        SET @pUpdBy         = NULLIF(@pUpdBy, '');
        SET @pAgentCodeIn   = NULLIF(@pAgentCodeIn, '');
        SET @pFollowDeptCd  = NULLIF(@pFollowDeptCd, '');
        SET @pContactStatus = NULLIF(@pContactStatus, '');

        IF @pCategoryCd IS NOT NULL
        BEGIN
            SET @vXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(@pCategoryCd, ',', '</Record><Record>') + '</Record></DataSet>');

            INSERT INTO @vCategory(wCode)
            SELECT tmp.wCode FROM (
                SELECT wCode = LTRIM(RTRIM(T.tmp.value('.', 'VARCHAR(30)')))
                FROM @vXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wCode, '') IS NOT NULL
            GROUP BY tmp.wCode;
        END;

        IF @pSubCategoryCd IS NOT NULL
        BEGIN
            SET @vXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(@pSubCategoryCd, ',', '</Record><Record>') + '</Record></DataSet>');

            INSERT INTO @vSubCategory(wCode)
            SELECT tmp.wCode FROM (
                SELECT wCode = LTRIM(RTRIM(T.tmp.value('.', 'VARCHAR(30)')))
                FROM @vXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wCode, '') IS NOT NULL
            GROUP BY tmp.wCode;
        END;

        CREATE TABLE #vResult (wContactTranRid BIGINT PRIMARY KEY, wStatus CHAR(1));
        CREATE TABLE #vCategory (wCode VARCHAR(30) PRIMARY KEY, wTitle NVARCHAR(50));
        CREATE TABLE #vSubCategory(wCode VARCHAR(30) PRIMARY KEY, wTitle NVARCHAR(50));
        CREATE TABLE #vContactStatus(wCode VARCHAR(30) PRIMARY KEY, wTitle NVARCHAR(50));
        CREATE TABLE #vContactPurpose(wCode VARCHAR(30) PRIMARY KEY, wTitle NVARCHAR(50));
        CREATE TABLE #vRegion(wCode VARCHAR(30) PRIMARY KEY, wTitle NVARCHAR(50));
        CREATE TABLE #vDept (wCode VARCHAR(30) PRIMARY KEY, wCode_CRM VARCHAR(30), wName VARCHAR(50));
        CREATE TABLE #vContactCategory(wContactTranRid BIGINT, wCode VARCHAR(30) PRIMARY KEY(wContactTranRid, wCode));
        CREATE TABLE #vContactSubCategory(wContactTranRid BIGINT, wCode VARCHAR(30) PRIMARY KEY(wContactTranRid, wCode));

        INSERT INTO #vCategory(wCode, wTitle)
        SELECT wCode, wTitle
        FROM CRM.dbo.mLookUp
        WHERE wType = 'CONTACT_CATEGORY' AND @pLangCd = wLangCd;

        INSERT INTO #vSubCategory(wCode, wTitle)
        SELECT wCode, wTitle
        FROM CRM.dbo.mLookUp
        WHERE wType = 'CONTACT_SUB_CATEGORY' AND @pLangCd = wLangCd;

        INSERT INTO #vContactStatus(wCode, wTitle)
        SELECT wCode, wTitle
        FROM CRM.dbo.mLookUp
        WHERE wType = 'CONTACT_TRAN_STATUS' AND @pLangCd = wLangCd;

        INSERT INTO #vContactPurpose(wCode, wTitle)
        SELECT wCode, wTitle
        FROM CRM.dbo.mLookUp
        WHERE wType = 'CONTACT_PURPOSE' AND @pLangCd = wLangCd;

        INSERT INTO #vRegion(wCode, wTitle)
        SELECT wCode, wTitle
        FROM CRM.dbo.mLookUp
        WHERE wType = 'REGION' AND @pLangCd = wLangCd;

        INSERT INTO #vDept(wCode, wCode_CRM, wName)
        SELECT wCode, wDeptCode_CRM, wName = IIF(@pLangCd = 'en-GB', wEName, wCName)
        FROM dbo.mDepartment
        WHERE NULLIF(wUserLineGrp, '') IS NULL AND wIsRealDept = 'Y';

        INSERT INTO #vResult(wContactTranRid)
        SELECT ct.RowID
        FROM CRM.dbo.eContactTran ct
        LEFT JOIN CRM.dbo.eContactTranUsr ctu ON ctu.wContactTranRid = ct.RowID AND ctu.wStatus = 'A'
        LEFT JOIN CRM.dbo.eContactTranParticipant ctp ON ctp.wContactTranRid = ct.RowID AND ctp.wStatus = 'A'
        LEFT JOIN dbo.mUsr ctusr ON ctusr.RowID = ctu.wUsrRid
        LEFT JOIN dbo.mUsr uusr ON uusr.RowID = ct.wUpdBy
        WHERE ct.wStatus = 'A'
            AND (@pStaffNo IS NULL OR @pStaffNo = ctusr.wUsrId)
            AND (@pStaffName IS NULL OR @pStaffName = ctusr.wCName OR @pStaffName = ctusr.wName)
            AND (@pUpdBy IS NULL OR @pUpdBy = uusr.wCName OR @pUpdBy = uusr.wName)
            AND (@pAgentCodeIn IS NULL OR @pAgentCodeIn = ctp.wAgentCodeIn)
            AND (@pFollowDeptCd IS NULL OR @pFollowDeptCd = ct.wDeptCd)
            AND (@pContactStatus IS NULL OR @pContactStatus = ct.wContactStatus)
            AND (  (ct.wDateFrom BETWEEN @pFromDt AND @pToDt) 
                OR (ct.wDateTo BETWEEN @pFromDt AND @pToDt) 
                OR (@pFromDt BETWEEN ct.wDateFrom AND ct.wDateTo) 
                OR (@pToDt BETWEEN ct.wDateFrom AND ct.wDateTo)
            )
        GROUP BY ct.RowID
        OPTION(RECOMPILE);
        
        INSERT INTO #vContactCategory(wContactTranRid, wCode)
        SELECT A.wContactTranRid, B.wCode
        FROM (SELECT wContactTranRid = RowID,
                     wXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(ct.wCategoryCd, ',', '</Record><Record>') + '</Record></DataSet>') 
            FROM #vResult r
            INNER JOIN CRM.dbo.eContactTran ct ON ct.RowID = r.wContactTranRid
            WHERE NULLIF(ct.wCategoryCd, '') IS NOT NULL
        ) A
        OUTER APPLY (
            SELECT wCode = T.tmp.value('.', 'NVARCHAR(30)')
            FROM A.wXML.nodes('/DataSet/Record') T(tmp)
        ) B
        GROUP BY A.wContactTranRid, B.wCode;

       INSERT INTO #vContactSubCategory(wContactTranRid, wCode)
       SELECT A.wContactTranRid, B.wCode
        FROM (SELECT wContactTranRid = RowID,
                     wXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(ct.wSubCategoryCd, ',', '</Record><Record>') + '</Record></DataSet>') 
            FROM #vResult r
            INNER JOIN CRM.dbo.eContactTran ct ON ct.RowID = r.wContactTranRid
            WHERE NULLIF(ct.wSubCategoryCd, '') IS NOT NULL
        ) A
        OUTER APPLY (
            SELECT wCode = T.tmp.value('.', 'NVARCHAR(30)')
            FROM A.wXML.nodes('/DataSet/Record') T(tmp)
        ) B
        GROUP BY A.wContactTranRid, B.wCode;

        UPDATE r
        SET r.wStatus = 'A'
        FROM #vResult r
        LEFT JOIN #vContactCategory tcc ON tcc.wContactTranRid = r.wContactTranRid
        LEFT JOIN #vContactSubCategory tcsc ON tcsc.wContactTranRid = r.wContactTranRid
        LEFT JOIN @vCategory vcc ON vcc.wCode = tcc.wCode
        LEFT JOIN @vSubCategory vcsc ON vcsc.wCode = tcsc.wCode
        WHERE (@pCategoryCd IS NULL OR vcc.wCode IS NOT NULL)
            AND (@pSubCategoryCd IS NULL OR vcc.wCode <> '09' OR vcsc.wCode IS NOT NULL)
        OPTION(RECOMPILE);

        SELECT ct.wRefNo,
               wContactTitle   = ct.wContactTypeName,
               
               wParticipator   = STUFF((SELECT CONCAT(',', ma.wAgentCode_Old) 
                                        FROM CRM.dbo.eContactTranParticipant ctp 
                                        INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ctp.wAgentCodeIn 
                                        WHERE ctp.wContactTranRid = ct.RowID AND ctp.wStatus = 'A'
                                        FOR XML PATH('')), 1, 1, N''),

               wParticipatorID = STUFF((SELECT CONCAT(',', wAgentCodeIn) 
                                        FROM CRM.dbo.eContactTranParticipant 
                                        WHERE wContactTranRid = ct.RowID AND wStatus = 'A'
                                        FOR XML PATH('')), 1, 1, N''),

              wParticipatorName = STUFF((SELECT CONCAT(',', IIF(@pLangCd = 'en-GB', ma.wEName, ma.wCName)) 
                                        FROM CRM.dbo.eContactTranParticipant ctp 
                                        INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ctp.wAgentCodeIn 
                                        WHERE ctp.wContactTranRid = ct.RowID AND ctp.wStatus = 'A'
                                        FOR XML PATH('')), 1, 1, N''),

               wStaffName      = STUFF((SELECT CONCAT(',', IIF(@pLangCd = 'en-GB', usr.wName, usr.wCName)) 
                                        FROM CRM.dbo.eContactTranUsr ctu 
                                        INNER JOIN dbo.mUsr usr ON usr.RowID = ctu.wUsrRid
                                        WHERE ctu.wContactTranRid = ct.RowID AND ctu.wStatus = 'A'
                                        FOR XML PATH('')), 1, 1, N''),

               wStaffID        = STUFF((SELECT CONCAT(',', usr.wUsrId) 
                                        FROM CRM.dbo.eContactTranUsr ctu 
                                        INNER JOIN dbo.mUsr usr ON usr.RowID = ctu.wUsrRid
                                        WHERE ctu.wContactTranRid = ct.RowID AND ctu.wStatus = 'A'
                                        FOR XML PATH('')), 1, 1, N''),

               wCategory       = STUFF((SELECT CONCAT(',', vc.wTitle )
                                        FROM #vContactCategory vcc 
                                        INNER JOIN #vCategory vc ON vc.wCode = vcc.wCode
                                        WHERE vcc.wContactTranRid = ct.RowID
                                        FOR XML PATH('')), 1, 1, N''),

               wSubCategory    = STUFF((SELECT CONCAT(',', vsc.wTitle )
                                        FROM #vContactSubCategory vcsc 
                                        INNER JOIN #vSubCategory vsc ON vsc.wCode = vcsc.wCode
                                        WHERE vcsc.wContactTranRid = ct.RowID
                                        FOR XML PATH('')), 1, 1, N''),
               wContactPurpose = ISNULL(cp.wTitle, ''),
               wAdviceRefNo    = ISNULL(a.wRefNo, ''),
               wCurrCode       = ct.wExpAmountCurrCode,
               wTotalCost      = ct.wExpAmount,
               wRegion         = region.wTitle,
               wAssistantDt    = IIF(ct.wAssistantDt = '0001-01-01', '', FORMAT(ct.wAssistantDt, 'yyyy-MM-dd HH:mm')),
               wApproverDt     = IIF(ct.wApproverDt = '0001-01-01', '', FORMAT(ct.wApproverDt, 'yyyy-MM-dd HH:mm')),
               wFromDt         = IIF(ct.wDateFrom = '0001-01-01', '', FORMAT(ct.wDateFrom, 'yyyy-MM-dd HH:mm')),
               wToDt           = IIF(ct.wDateTo = '0001-01-01', '', FORMAT(ct.wDateTo, 'yyyy-MM-dd HH:mm')),
               wLocation       = ct.wLocation,
               wRemark         = ct.wRemark,
               wContactStatus  = cs.wTitle,
               wDept           = ISNULL(NULLIF(dept.wCode_CRM, ''), dept.wCode),
               wUpdDt          = FORMAT(ct.wUpdDt, 'yyyy-MM-dd HH:mm:ss'),
               wUpdBy          = IIF(@pLangCd = 'en-GB', uusr.wName, uusr.wCName)
        FROM #vResult r
        INNER JOIN CRM.dbo.eContactTran ct ON ct.RowID = r.wContactTranRid
        LEFT JOIN CRM.dbo.eAdvice a ON a.RowID = ct.wAdviceRid
        LEFT JOIN #vContactStatus cs ON cs.wCode = ct.wContactStatus
        LEFT JOIN #vContactPurpose cp ON cp.wCode = ct.wPurpose
        LEFT JOIN #vRegion region ON region.wCode = ct.wRegion
        LEFT JOIN #vDept dept ON dept.wCode = ct.wDeptCd
        LEFT JOIN dbo.mUsr uusr ON uusr.RowID = ct.wUpdBy
        WHERE r.wStatus = 'A'
        OPTION(RECOMPILE);
        
        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;

        IF OBJECT_ID('tempdb..#vCategory') IS NOT NULL
            DROP TABLE #vCategory;

        IF OBJECT_ID('tempdb..#vSubCategory') IS NOT NULL
            DROP TABLE #vSubCategory;

        IF OBJECT_ID('tempdb..#vContactStatus') IS NOT NULL
            DROP TABLE #vContactStatus;

        IF OBJECT_ID('tempdb..#vContactPurpose') IS NOT NULL
            DROP TABLE #vContactPurpose;

        IF OBJECT_ID('tempdb..#vRegion') IS NOT NULL
            DROP TABLE #vRegion;

        IF OBJECT_ID('tempdb..#vDept') IS NOT NULL
            DROP TABLE #vDept;

        IF OBJECT_ID('tempdb..#vContactCategory') IS NOT NULL
            DROP TABLE #vContactCategory;

        IF OBJECT_ID('tempdb..#vContactSubCategory') IS NOT NULL
            DROP TABLE #vContactSubCategory;
    END;
GO
