SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeam_MDMonthlyReport]
(
    @pYearMth VARCHAR(6) = '201510'
	--@pXMLOperate XML = N'<DataSet><Record wAgentCodeIn="1000048719" wCurrCode="HKD" wRolling="1000000" wRollingHKD="1000000"></Record></DataSet>'
)
AS
BEGIN

SET NOCOUNT ON;
SET FMTONLY OFF;

DECLARE
	@sYear VARCHAR(4),
	@sMth VARCHAR(2),
	@sDate DATETIME2,
	@sDept INT = 22,
	@sDocHandle INT;

SELECT
	@sYear = LEFT(@pYearMth, 4),
	@sMth = RIGHT(@pYearMth, 2),
	@sDate = LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-01';
SET @sDate = DATEADD(MONTH, 1, @sDate);

--SELECT * FROM dbo.mDepartment md WHERE md.wUserLineGrp = '' AND md.wCode = 'DEVELOP'

--Load Operate Table---------------------------------------------------

--EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLOperate;

--SELECT
--	wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ),
--	*
--INTO
--	#sDataSet_Operate
--FROM
--	OPENXML (@sDocHandle, 'DataSet/Record', 1)
--WITH (
--	wAgentCodeIn VARCHAR(14), wCurrCode VARCHAR(3), wRolling DECIMAL(18,6), wRollingHKD DECIMAL(18,6)
--);

--SELECT * FROM #sDataSet_Operate

------------------------------------------------------------------------------------------------
--Clone Table------------------------------------------------

DECLARE	@sTableYearMth VARCHAR(6) = @pYearMth;

--Check Table
IF (
	 SELECT
		COUNT(*)
	 FROM
		mTeam WITH ( NOLOCK )
	 WHERE
		wYearMth = @sTableYearMth
   ) = 0
	BEGIN
		SET @sTableYearMth = '';
	END;

--SELECT @sTableYearMth

SELECT
	*
INTO
	#stmpTeam
FROM
	dbo.mTeam mt WITH ( NOLOCK )
WHERE
	1 = 2;
SELECT
	*
INTO
	#stmpTeamMembers
FROM
	dbo.eTeamMembers etm WITH ( NOLOCK )
WHERE
	1 = 2;

INSERT	INTO #stmpTeam
		SELECT
			*
		FROM
			mTeam WITH ( NOLOCK )
		WHERE
			wYearMth = @sTableYearMth
			AND wStatus = 'A'
			AND wDeptRID = @sDept;

--DECLARE @sUseArch VARCHAR(1)
--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sTableYearMth, '01'))


		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1);

		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@sTableYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchTeamMembers OUTPUT;	--varchar(1)


;WITH cteAllTeamMembers AS (
	SELECT RowID, wTeamRID, wUsrRID, wCreateDt, wStatus, wYearMth, wOrgRID, wRole FROM dbo.eTeamMembers AS etm WITH (nolock)
	UNION ALL
	SELECT RowID, wTeamRID, wUsrRID, wCreateDt, wStatus, wYearMth, wOrgRID, wRole FROM arch.vwTeamMembers AS vtm WITH (nolock) WHERE @sUseArchTeamMembers = 'Y'
)
INSERT	INTO #stmpTeamMembers
		SELECT
			tm.*
		FROM
			cteAllTeamMembers tm WITH ( NOLOCK )
			INNER JOIN #stmpTeam tt
			ON tm.wTeamRID = tt.wOrgRID
		WHERE tm.wYearMth = @sTableYearMth
			AND tm.wStatus = 'A';

SELECT
	*
INTO
	#stmpAgentFollow
FROM
	dbo.mAgentFollow maf WITH ( NOLOCK )
WHERE
	1 = 2;
SELECT
	*
INTO
	#stmpAgentFollowDtl
FROM
	dbo.mAgentFollowDtl mafd WITH ( NOLOCK )
WHERE
	1 = 2;

INSERT	INTO #stmpAgentFollow
		SELECT
			maf.*
		FROM
			dbo.mAgentFollow maf WITH ( NOLOCK )
			INNER JOIN #stmpTeam tt
			ON maf.wYearMth = @sTableYearMth
			   AND maf.wStatus = 'A'
			   AND maf.wTeamRid = tt.wOrgRID;

INSERT	INTO #stmpAgentFollowDtl
		SELECT
			mafd.*
		FROM
			dbo.mAgentFollowDtl mafd WITH ( NOLOCK )
			INNER JOIN #stmpAgentFollow maf
			ON mafd.wYearMth = @sTableYearMth
			   AND mafd.wStatus = 'A'
			   AND mafd.wAgentFollowRid = maf.wOrgRID;
WITH	cteFollowAgentHead
		  AS (
			   SELECT
				wTeamRid,
				st.wName,
				wAgentCodeIn
			   FROM
				#stmpAgentFollow af
				INNER JOIN #stmpTeam st
				ON af.wTeamRid = st.wOrgRID
			 )
	--Get Follow Agent Down level
SELECT
	ah.wTeamRid,
	ah.wName,
	mal.wAgentCodeIn
INTO
	#sTeamFollowAgent
FROM
	dbo.mAgentLevel mal WITH ( NOLOCK )
	INNER JOIN cteFollowAgentHead ah
	ON mal.wLvlAgentCodeIn = ah.wAgentCodeIn
	   AND mal.wEffectYearMth <= @pYearMth
	   AND CASE	WHEN mal.wExpireYearMth = '' THEN @pYearMth + 1
				ELSE mal.wExpireYearMth
		   END > @pYearMth;

--SELECT * FROM #stmpTeam
--SELECT * FROM #stmpTeamMembers
--SELECT * FROM #stmpAgentFollow
--SELECT * FROM #stmpAgentFollowDtl
--SELECT * FROM #sTeamFollowAgent

------------------------------------------------------------------------------------------------
--Team HeadCount------------------------------------------------
SELECT
	tt.wOrgRID AS wTeamRid,
	tt.wName,
	COUNT(ttm.wUsrRID) AS wMemberCount,
    tt.wGroupID
FROM
	#stmpTeam tt
	INNER JOIN #stmpTeamMembers ttm
	ON tt.wOrgRID = ttm.wTeamRID
GROUP BY
	tt.wOrgRID,
	tt.wName,
    tt.wGroupID

    ------------------------------------------------------------------------------------------------

--IF OBJECT_ID('tempdb..#sDataSet_Operate') IS NOT NULL
--	DROP TABLE #sDataSet_Operate;
IF OBJECT_ID('tempdb..#stmpTeam') IS NOT NULL
	DROP TABLE #stmpTeam;
IF OBJECT_ID('tempdb..#stmpTeamMembers') IS NOT NULL
	DROP TABLE #stmpTeamMembers;
IF OBJECT_ID('tempdb..#stmpAgentFollow') IS NOT NULL
	DROP TABLE #stmpAgentFollow;
IF OBJECT_ID('tempdb..#stmpAgentFollowDtl') IS NOT NULL
	DROP TABLE #stmpAgentFollowDtl;
IF OBJECT_ID('tempdb..#sTeamFollowAgent') IS NOT NULL
	DROP TABLE #sTeamFollowAgent;
IF OBJECT_ID('tempdb..#tmpTeamTarget') IS NOT NULL
	DROP TABLE #tmpTeamTarget;
IF OBJECT_ID('tempdb..#stmpAgentType') IS NOT NULL
	DROP TABLE #stmpAgentType;
IF OBJECT_ID('tempdb..#sCountAgent') IS NOT NULL
	DROP TABLE #sCountAgent;
IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
	DROP TABLE #sAgentList;
IF OBJECT_ID('tempdb..#sTypeMapping') IS NOT NULL
	DROP TABLE #sTypeMapping;
IF OBJECT_ID('tempdb..#sRollingSource') IS NOT NULL
	DROP TABLE #sRollingSource;
END

GO
