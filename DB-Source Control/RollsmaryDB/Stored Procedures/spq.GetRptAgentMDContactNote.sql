SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	exec [spq].[GetRptAgentMDContactNote] '201601',22,0,''
*/
CREATE PROCEDURE [spq].[GetRptAgentMDContactNote] (
    @pYearMth AS VARCHAR(6),
    @pDeptRID AS BIGINT,
    @pTeamRID AS BIGINT,
    @pIsValid AS VARCHAR(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    /*DBML*/
 --   DECLARE @sRtn TABLE (
 --   wAgentCodeIn	  VARCHAR(14),
 --   wAgentCode_Display NVARCHAR(30),
 --   wAgentCode_Old	  NVARCHAR(20),
 --   wCName			  NVARCHAR(50),
 --   wAgentType		  NVARCHAR(50),
 --   wMarketLevelType	  NVARCHAR(50),
 --   wInDateTime		  DATETIME2(7),
 --   wOutDateTime		  DATETIME2(7),
 --   wFollowDt		  DATETIME2(7),
 --   wRecordTime		  INT,
 --   wRollingKey		  DECIMAL(22, 4),
 --   wLocation		  NVARCHAR(50),
 --   wCompCName		  NVARCHAR(30),
 --   wContactCompCName  NVARCHAR(30),
	--wContactNoteCompCName  NVARCHAR(30),
 --   wIsValid		  VARCHAR(3),
 --   wTeamName		  NVARCHAR(40),
 --   wFollowByCName	  NVARCHAR(30)
 --   );
 --   SELECT * FROM @sRtn AS sr;
 --   RETURN;

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2,
	   @sCurMonthStartDateTime DATETIME2,
	   @sCurMonthEndDateTime	  DATETIME2,
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1);

    CREATE TABLE #sRtn (
	--RowID	bigint,
	   wAgentCodeIn	  VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wAgentCode_Old	  NVARCHAR(20),
	   wCName			  NVARCHAR(50),
	   wAgentType		  NVARCHAR(50),
	   wMarketLevelType	  NVARCHAR(50),
	   wInDateTime		  DATETIME2(7),
	   wOutDateTime	  DATETIME2(7),
	   wFollowDt		  DATETIME2(7),
	   wRecordTime		  INT,
	   wRollingKey		  DECIMAL(22, 4),
	   wLocation		  NVARCHAR(50),
	   wCompCName		  NVARCHAR(30),
	   wContactCompCName  NVARCHAR(30),
	   wContactNoteCompCName NVARCHAR(30),
	   wIsValid		  VARCHAR(3),
	   wTeamName		  NVARCHAR(40),
	   wFollowByCName	  NVARCHAR(30)
    );

    SELECT
	   @sCurYearMth = fgmmp.wCurYearMth,
	   @sCurDateTime = fgmmp.wCurDateTime,
	   @sCurMonthStartDateTime = fgmmp.wCurMonthStartDateTime,
	   @sCurMonthEndDateTime = fgmmp.wCurMonthEndDateTime,
	   @sCurMonthStartDate = fgmmp.wCurMonthStartDate,
	   @sCurMonthEndDate = fgmmp.wCurMonthEndDate,
	   @sIsCurrent = fgmmp.wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@pYearMth) AS fgmmp;

    CREATE TABLE #sMDAgentLst (
	   wAgentCodeIn VARCHAR(14),
	   wUpdDt	  DATETIME2(7)
    );

    INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

    SELECT * INTO #sAllCurrLst FROM dbo.fnGetCurrList_All('', 'HKD', @pYearMth, '') AS fgcla;

    WITH cteMDFollow AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY maf.wAgentCodeIn ORDER BY maf.RowID) AS RN,
		  maf.wAgentCodeIn,
		  maf.wDeptRid,
		  maf.wTeamRid,
		  mt.wName AS wTeamName,
		  mafd.wUsrRid,
		  mu.wCName AS wFollowByCName,
		  maf.wYearMth
	   FROM dbo.mAgentFollow AS maf
	   INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.wOrgRID
	   INNER JOIN dbo.mTeam AS mt ON mt.wOrgRID = maf.wTeamRid
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = mafd.wUsrRid
	   WHERE maf.wStatus = 'A'
		    AND (	  ISNULL(@pYearMth, '') = ''
				  OR maf.wYearMth = @pYearMth
				  OR (   @sIsCurrent = 'Y'
					    AND maf.wYearMth = ''
			    )
			   )
		    AND mafd.wStatus = 'A'
		    AND (	  ISNULL(@pYearMth, '') = ''
				  OR mafd.wYearMth = @pYearMth
				  OR (   @sIsCurrent = 'Y'
					    AND mafd.wYearMth = ''
			    )
			   )
		    AND mt.wStatus = 'A'
		    AND (	  ISNULL(@pYearMth, '') = ''
				  OR mt.wYearMth = @pYearMth
				  OR (   @sIsCurrent = 'Y'
					    AND mt.wYearMth = ''
			    )
			   )
		    AND (	  ISNULL(@pDeptRID, 0) = 0
				  OR maf.wDeptRid = @pDeptRID
			   )
		    AND (	  ISNULL(@pTeamRID, 0) = 0
				  OR maf.wTeamRid = @pTeamRID
			   )
    )
    SELECT
	   mf.wAgentCodeIn,
	   mf.wDeptRid,
	   mf.wTeamRid,
	   mf.wTeamName,
	   mf.wUsrRid,
	   mf.wFollowByCName
    INTO #sMDFollowList
    FROM cteMDFollow AS mf
    WHERE mf.RN = 1;

	;WITH cteRollingSum AS (
		SELECT ert.wAgentCodeIn, ert.wTranNo,ert.wCurrCode,ert.wCompNo, SUM(ertd.wRolling) AS wRollingKey
		FROM #sMDAgentLst AS smal
		INNER JOIN dbo.eRollTran AS ert ON ert.wAgentCodeIn = smal.wAgentCodeIn
		INNER JOIN dbo.eRollTranDtl ertd ON ertd.wTranNo = ert.wTranNo
		WHERE ert.wDate
		BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate
		AND ISNULL(ertd.wSettleInstantTranNo,'') = ''
		AND ertd.wSetType = 'KEY'
		GROUP BY ert.wAgentCodeIn, ert.wTranNo,ert.wCurrCode,ert.wCompNo
	)
    INSERT INTO #sRtn
    SELECT
	--ert2.RowID,
	   ma.wAgentCodeIn,
	   ma.wAgentCode_Display,
	   ma.wAgentCode_Old,
	   ma.wCName,
	   --mlu3.wTitle AS wAgentType,
	   (SELECT mlu2.wTitle FROM dbo.fnGetAgentIdentity(ma.wAgentCodeIn) LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wCode = wAgentIdentity AND mlu2.wType = 'AGENTIDENTITY'),
	   mlu2.wTitle AS wMarketLevelType,
	   ert2.wInDateTime,
	   ert2.wOutDateTime,
	   emcn.wFollowDt,
	   IIF(emcn.wFollowDt IS NOT NULL, DATEDIFF(MINUTE, ert2.wInDateTime, emcn.wFollowDt), NULL) AS wRecordTime,
	   (ert.wRollingKey * sacl.wFxRate) AS wRollingKey,
	   mlu.wTitle AS wLocation,
	   mc.wCName AS wCompCName,
	   IIF(ISNULL(emcn.wFollowBy, 0) <> 0, mc.wCName, '') AS wContactCompCName,
	   mc_cn.wCName AS wContactNoteCompCName,
	   IIF(emcn.wIsValid = 'Y', 'YES', 'NO') AS wIsValid,
	   smfl.wTeamName,
	   smfl.wFollowByCName
    FROM #sMDAgentLst AS smal
    INNER JOIN cteRollingSum AS ert ON ert.wAgentCodeIn = smal.wAgentCodeIn
	INNER JOIN dbo.eRollTran ert2 ON ert.wTranNo = ert2.wTranNo
    INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = smal.wAgentCodeIn
    INNER JOIN dbo.mAgentExt AS mae ON mae.wAgentCodeIn = smal.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = smal.wAgentCodeIn AND mi.wType = 'STAR'
    LEFT JOIN dbo.eMDContactNotes AS emcn ON emcn.wRollTranNo = ert.wTranNo
    LEFT JOIN #sMDFollowList AS smfl ON smfl.wAgentCodeIn = smal.wAgentCodeIn
    LEFT JOIN #sAllCurrLst AS sacl ON sacl.wCurrCode = ert.wCurrCode
    LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ert.wCompNo
	LEFT JOIN dbo.mCompany AS mc_cn ON emcn.wCompNo = mc_cn.wCompNo
    LEFT JOIN dbo.mLookUp AS mlu ON mlu.wType = 'COUNTRY'
							 AND mlu.wCode = mc.wLocation
    LEFT JOIN dbo.mLookUp AS mlu2 ON mlu2.wType = 'MarketLevelType'
							  AND mlu2.wCode = (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) 
    --LEFT JOIN dbo.mLookUp AS mlu3 ON mlu3.wType = 'AGENTTYPE'
				--			  AND mlu3.wCode = ma.wAgentType
    WHERE (   ISNULL(@pDeptRID, 0) = 0
			   OR smfl.wDeptRid = @pDeptRID
		    )
		AND (   ISNULL(@pTeamRID, 0) = 0
			   OR smfl.wTeamRid = @pTeamRID
		    )
		AND (   ISNULL(@pIsValid, '') = ''
			   OR ISNULL(emcn.wIsValid, 'N') = @pIsValid
		    )
		AND ert.wRollingKey >= 0

    SELECT * FROM #sRtn AS sr;

    IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	   DROP TABLE #sMDAgentLst;
    IF OBJECT_ID('tempdb..#sMDFollowList') IS NOT NULL
	   DROP TABLE #sMDFollowList;
    IF OBJECT_ID('tempdb..#sAllCurrLst') IS NOT NULL
	   DROP TABLE #sAllCurrLst;
    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
	   DROP TABLE #sRtn;
END;

GO
