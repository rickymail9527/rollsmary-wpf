SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMD_AgentSpecialIdentityDataAnalysis]
/*
    EXEC [spq].[GetMD_AgentSpecialIdentityDataAnalysis]
*/
-- Add the parameters for the stored procedure here
AS
BEGIN
    SET NOCOUNT ON;

    --DECLARE @sRtn TABLE (
	   --wLabelTitle		 NVARCHAR(50),
	   --wBackGroundColorA VARCHAR(20),
	   --wForeGroundColor	 VARCHAR(20),
	   --wType			 VARCHAR(30),
	   --wActive_Cnt		 INT,
	   --wInactive_Cnt	 INT,
	   --wBlacklist_Cnt	 INT
    --);
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    DECLARE
	   @sLoopStart INT = 1,
	   @sRecordCnt INT = 0,
	   @sType		VARCHAR(30);

    CREATE TABLE #sAllAgentLabel (
	   wAgentCodeIn VARCHAR(14),
	   wLabel		 VARCHAR(30),
	   wSeq		 INT,
	   wColorA	 VARCHAR(20),
	   wColorB	 VARCHAR(20),
	   wTitle		 NVARCHAR(100),
	   wTextColor	 VARCHAR(20)
    );

    CREATE TABLE #sAllSpecailLabel (
	   wAgentCodeIn VARCHAR(14),
	   wLabel		 VARCHAR(30)
    );

    CREATE TABLE #sLabelSummary (
	   wType		   VARCHAR(30),
	   wActive_Cnt	   INT,
	   wInactive_Cnt  INT,
	   wBlacklist_Cnt INT
    );

    CREATE TABLE #sToDoLabelLst (
	   RowNum INT IDENTITY,
	   wType	VARCHAR(30)
    );

    CREATE TABLE #sAllMDAgent (
	   wAgentCodeIn VARCHAR(14),
	   wUpdDt	  DATETIME2(7)
    );

    INSERT INTO #sToDoLabelLst (wType)
    VALUES
    ('STATUS_RECOVER'),
    ('HIGHLY_VALUED'),
    ('STAR'),
    ('BOSS_SPECIAL'),
    ('DONT_CONTACT'),
    ('CELEBRITY'),
    ('CONTACT_FAIL'),
    ('CHG_LINE_SUSPEND'),
    ('LOW_CREDIT'),
    ('HEAD'),
    ('NO_FOLLOW'),
    ('BLACK_LIST'),
    ('RELATED_USE');

    SELECT @sRecordCnt = COUNT(1)FROM #sToDoLabelLst AS stdll;

    INSERT INTO #sAllMDAgent (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

    -- 復甦×
    INSERT INTO #sAllSpecailLabel (   wAgentCodeIn,
							   wLabel
						    )
    SELECT
	   mae.wAgentCodeIn,
	   'STATUS_RECOVER'
    FROM dbo.mAgentExt AS mae
    INNER JOIN #sAllMDAgent AS sama ON sama.wAgentCodeIn = mae.wAgentCodeIn
    WHERE mae.wStatusRecoverCount > 0;

    -- 壞賬 wBlacklist_Cnt
    INSERT INTO #sAllSpecailLabel (   wAgentCodeIn,
							   wLabel
						    )
    SELECT
	   mae.wAgentCodeIn,
	   'BLACKLIST'
    FROM dbo.mAgentExt AS mae
    INNER JOIN #sAllMDAgent AS sama ON sama.wAgentCodeIn = mae.wAgentCodeIn
    WHERE mae.wCreditBlackList = 'Y';

    -- 不活躍 wInactive_Cnt
    INSERT INTO #sAllSpecailLabel (   wAgentCodeIn,
							   wLabel
						    )
    SELECT
	   ma.wAgentCodeIn,
	   'INACTIVE'
    FROM dbo.mAgent AS ma
    INNER JOIN #sAllMDAgent AS sama ON sama.wAgentCodeIn = ma.wAgentCodeIn
    WHERE ma.wStatus = 'I';

    -- 新開戶未開工
    INSERT INTO #sAllSpecailLabel (   wAgentCodeIn,
							   wLabel
						    )
    SELECT
	   sama.wAgentCodeIn,
	   'NO_FOLLOW'
    FROM #sAllMDAgent AS sama
    LEFT JOIN
	    (   SELECT DISTINCT
			  maf.wAgentCodeIn
		   FROM dbo.mAgentFollow AS maf
		   WHERE maf.wStatus = 'A'
			    AND maf.wYearMth = ''
	    ) AS f ON f.wAgentCodeIn = sama.wAgentCodeIn
    WHERE f.wAgentCodeIn IS NULL;

    -- From mAgentIdentity
    INSERT INTO #sAllSpecailLabel (   wAgentCodeIn,
							   wLabel
						    )
    SELECT
	   mai.wAgentCodeIn,
	   mai.wType
    FROM dbo.mAgentIdentity mai
    INNER JOIN #sAllMDAgent AS sama ON sama.wAgentCodeIn = mai.wAgentCodeIn
    INNER JOIN dbo.mDepartment md ON md.RowID = mai.wDeptRid
    WHERE md.wCode = 'DEVELOP'
		AND mai.wValue = 'Y';

    --SELECT DISTINCT t.wLabel, COUNT(1) AS wCnt FROM #sAllSpecailLabel AS t GROUP BY t.wLabel;

    WHILE (@sLoopStart <= @sRecordCnt)
    BEGIN
	   SELECT @sType = stdll.wType FROM #sToDoLabelLst AS stdll WHERE stdll.RowNum = @sLoopStart;

	   WITH cteLabelCnt AS
	   (
		  SELECT
			 SUM(CASE WHEN t.wLabel = @sType THEN 1 ELSE 0 END) AS wCnt,
			 SUM(CASE WHEN t.wLabel = 'INACTIVE' THEN 1 ELSE 0 END) AS wINACTIVE_Cnt,
			 SUM(CASE WHEN t.wLabel = 'BLACKLIST' THEN 1 ELSE 0 END) AS wBLACKLIST_Cnt
		  FROM #sAllSpecailLabel AS t
		  GROUP BY t.wAgentCodeIn
		  HAVING SUM(CASE WHEN t.wLabel = @sType THEN 1 ELSE 0 END) > 0
	   )
	   INSERT INTO #sLabelSummary
	   SELECT
		  @sType AS wType,
		  ISNULL(SUM(cnt.wCnt) - SUM(cnt.wINACTIVE_Cnt) - SUM(cnt.wBLACKLIST_Cnt), 0) AS wActive_Cnt,
		  ISNULL(SUM(cnt.wINACTIVE_Cnt), 0) AS wInactive_Cnt,
		  ISNULL(SUM(cnt.wBLACKLIST_Cnt), 0) AS wBlacklist_Cnt
	   FROM cteLabelCnt AS cnt;

	   SET @sLoopStart = @sLoopStart + 1;
    END;

    SELECT
	   mal.wLabelTitle,
	   mal.wBackGroundColorA,
	   mal.wForeGroundColor,
	   sls.*
    FROM #sLabelSummary AS sls
    LEFT JOIN dbo.mAgentLabel AS mal ON mal.wLabelCode = sls.wType
								AND mal.wDepartmentCD = 'DEVELOP';

    IF OBJECT_ID('tempdb..#sAllAgentLabel') IS NOT NULL
	   DROP TABLE #sAllAgentLabel;
    IF OBJECT_ID('tempdb..#sAllSpecailLabel') IS NOT NULL
	   DROP TABLE #sAllSpecailLabel;
    IF OBJECT_ID('tempdb..#sLabelSummary') IS NOT NULL
	   DROP TABLE #sLabelSummary;
    IF OBJECT_ID('tempdb..#sToDoLabelLst') IS NOT NULL
	   DROP TABLE #sToDoLabelLst;
    IF OBJECT_ID('tempdb..#sAllMDAgent') IS NOT NULL
	   DROP TABLE #sAllMDAgent;


END;


GO
