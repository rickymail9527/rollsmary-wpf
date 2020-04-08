SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/*
	exec [spq].[GetRptVIPRealTimeWorkRecordList] '1/9/2018 14:18:31','10/9/2018 23:59:59',0,0	
*/
CREATE PROCEDURE [spq].[GetRptVIPRealTimeWorkRecordList]
(
    @pFromDate DATETIME2,
    @pToDate   DATETIME2,
    @pUsrRid   BIGINT = 0,
    @pTeamRid  BIGINT = 0,
	@pLocation NVARCHAR(20) = null,
	@pCompNo BIGINT = 0
)
AS
--DECLARE @pFromDate DATETIME2 = '2018-09-01 14:20:21',
--    @pToDate   DATETIME2 = '2018-09-26 23:20:21',
--    @pUsrRid   BIGINT = 0,
--    @pTeamRid  BIGINT = 0
BEGIN
    SET NOCOUNT ON;

     --edmx
/*	DECLARE @sRtnList TABLE
    (	
    RowID BigInt NOT NULL,
    wCurDateTime DateTime2 NOT NULL,
    wRecordDatetime DateTime2 NOT NULL,
    wVIPRealTimeWorkRid BigInt NOT NULL,
    wType VarChar(50) NOT NULL,
    wTypeCName NVarChar(50),
    wWorkType VarChar(50),
    wSubTypeName NVarChar(50),
    wRemark NVarChar(200) NOT NULL,
    wCompNo Int NOT NULL,
    wLocationType VarChar(50) NOT NULL,
	wLocationTypeCName NVarChar(50),
    wLocationCompNo int,
    wLocationName NVarChar(50) NOT NULL,
	wToLocationType VarChar(50) NOT NULL,
	wToLocationTypeCName NVarChar(50) NOT NULL,
    wToLocationCompNo Int NOT NULL,
    wToLocationName NVarChar(50) NOT NULL,
    wNonAgentJobLocationType VarChar(50) NOT NULL,
	wNonAgentJobLocationTypeCName NVarChar(50),
    wNonAgentJobLocationCompNo int,
    wNonAgentJobLocationName NVarChar(50) NOT NULL,
    wAgentCodeIn VarChar(14) NOT NULL,
    wUpdDt DateTime2 NOT NULL,
    wUpdUsrId BigInt NOT NULL,
    wUpdUsrRowID BigInt NOT NULL,
	wUpdUsrRID BigInt NOT NULL,
    wUpdUsrEmpNo VarChar(15) NOT NULL,
    wUpdUsrCName NVarChar(30) NOT NULL,
    wUpdUsrEName NVarChar(40) NOT NULL,
    wCompCName NVarChar(30) NOT NULL,
    wWorkTypeDisplay NVarChar(103),
    wFromLocatDisplay NVarChar(103),
    wToLocatDisplay NVarChar(103),
    wNonAgentJobLocatDisplay NVarChar(103),
    wNonAgentJobTypeDisplay NVarChar(50),
	wUserLst NVarChar(MAX) NOT NULL,
	wTeamRid BigInt,
    wTeamName  NVarChar(40),
    wAgentList NVarChar(MAX) NOT NULL
	)
	 SELECT * from @sRtnList RETURN; */

    DECLARE @Mth VARCHAR(2);

    IF MONTH(GETDATE()) < 10
    BEGIN
        SET @Mth = '0' + CAST(MONTH(GETDATE()) AS VARCHAR(2));
    END;
    ELSE
    BEGIN
        SET @Mth = CAST(MONTH(GETDATE()) AS VARCHAR(2));
    END;

    DECLARE @curYearMth VARCHAR(6) = CAST(YEAR(GETDATE()) AS VARCHAR(4)) + @Mth;
    WITH cteWorkLst AS
    (
	--SELECT * FROM dbo.mLookUp WHERE wType = 'LOCATIONTYPE'

        SELECT 
				wDtl.RowID,
               w.wCurDateTime,
               wDtl.wRecordDatetime,
               w.RowID AS wVIPRealTimeWorkRid,
               wDtl.wType,
               m.wTitle AS wTypeCName,
               wDtl.wWorkType,
               m2.wTitle AS wSubTypeName,
               ISNULL(wDtl.wRemark,'') AS wRemark,
               wDtl.wCompNo,
               IIF(wDtl.wType <> 'NONAGENTJOB', wDtl.wLocationType, '') AS wLocationType,
			   lookupLocationType.wTitle AS wLocationTypeCName,
               IIF(wDtl.wType <> 'NONAGENTJOB', wDtl.wLocationCompNo, '') AS wLocationCompNo,
               IIF(wDtl.wType <> 'NONAGENTJOB', wDtl.wLocationName, '') AS wLocationName,
			   wDtl.wToLocationType,
			   ISNULL(lookupToLocationType.wTitle,'-') AS wToLocationTypeCName,
               wDtl.wToLocationCompNo,
               wDtl.wToLocationName,
               IIF(wDtl.wType = 'NONAGENTJOB', wDtl.wLocationType, '') AS wNonAgentJobLocationType,
			   lookupNONAGENTJOBLocationType.wTitle AS wNonAgentJobLocationTypeCName,
               IIF(wDtl.wType = 'NONAGENTJOB', wDtl.wLocationCompNo, '') AS wNonAgentJobLocationCompNo,
               IIF(wDtl.wType = 'NONAGENTJOB', wDtl.wLocationName, '') AS wNonAgentJobLocationName,
               wDtl.wAgentCodeIn,
               --ag.wAgentCode,
               --ag.wAgentCode_Old,
               --ag.wAgentCode_Display,
               --ag.wCName AS wAgentCName,
               w.wUpdDt,
               ISNULL(evss.wUsrRID, 0) AS wUpdUsrId,
               ISNULL(evss.RowID, 0) AS wUpdUsrRowID,
			   ISNULL(evss.wUsrRID, 0) AS wUpdUsrRID,
               ISNULL(u.wUsrId, '') AS wUpdUsrEmpNo,
               ISNULL(u.wCName, '') AS wUpdUsrCName,
               ISNULL(u.wName, '') AS wUpdUsrEName,
               ISNULL(c.wCName, '-') AS wCompCName,
               --CASE WHEN ISNULL(wDtl.wAgentCodeIn,'') ='' THEN '-' 
               --ELSE ag.wAgentCode_Old + ' | ' + ag.wCName END AS wAgentDisplay,
               CASE WHEN ISNULL(wDtl.wType, '') <> 'BREAK' THEN m.wTitle ELSE m.wTitle + ' | ' + m2.wTitle END AS wWorkTypeDisplay,
               IIF(wDtl.wType <> 'NONAGENTJOB',
                   CASE
                       WHEN ISNULL(wDtl.wLocationName, '') = ''
                            AND wDtl.wLocationType <> 'COMPNO' THEN '-'
                       ELSE m3.wTitle + ' | ' + IIF(wDtl.wLocationType = 'COMPNO', fc.wCName, wDtl.wLocationName)
                   END,
                   '-') AS wFromLocatDisplay,
               CASE
                   WHEN ISNULL(wDtl.wToLocationName, '') = ''
                        AND wDtl.wLocationType <> 'COMPNO' THEN '-'
                   ELSE m4.wTitle + ' | ' + IIF(wDtl.wToLocationType = 'COMPNO', tc.wCName, wDtl.wToLocationName)
               END AS wToLocatDisplay,
               IIF(wDtl.wType = 'NONAGENTJOB',
                   CASE
                       WHEN ISNULL(wDtl.wLocationName, '') = ''
                            AND wDtl.wLocationType <> 'COMPNO' THEN '-'
                       ELSE m3.wTitle + ' | ' + IIF(wDtl.wLocationType = 'COMPNO', fc.wCName, wDtl.wLocationName)
                   END,
                   '-') AS wNonAgentJobLocatDisplay,
               IIF(wDtl.wType = 'NONAGENTJOB', m2.wTitle, '-') AS wNonAgentJobTypeDisplay
        FROM dbo.eVIPRealTimeWork AS w
        INNER JOIN dbo.eVIPRealTimeWorkDtl AS wDtl
            ON w.RowID = wDtl.wVIPRealTimeWorkRid
        LEFT JOIN dbo.eVIPServiceStaff AS evss
            ON evss.wTableName = 'eVIPRealTimeWork'
               AND evss.wTableRid = w.RowID
        LEFT JOIN dbo.mUsr AS u
            ON evss.wUsrRID = u.RowID
        INNER JOIN dbo.mLookUp AS m
            ON m.wCode = wDtl.wType
               AND m.wType = 'Work_Type'
        LEFT JOIN dbo.mLookUp AS m2
            ON m2.wCode = wDtl.wWorkType
               AND m2.wCode <> ''
               AND m2.wType IN ( 'BREAK_TYPE', 'NON_JOB_TYPE' )
        LEFT JOIN dbo.mLookUp AS m3
            ON m3.wType = 'LOCATIONTYPE'
               AND wDtl.wLocationType = m3.wCode
        LEFT JOIN dbo.mLookUp AS m4
            ON m4.wType = 'LOCATIONTYPE'
               AND wDtl.wToLocationType = m4.wCode
        --LEFT JOIN mAgent ag 
        --ON ag.wAgentCodeIn = wDtl.wAgentCodeIn
        LEFT JOIN dbo.mCompany AS c
            ON c.wCompNo = wDtl.wCompNo
        LEFT JOIN dbo.mCompany AS fc
            ON fc.wCompNo = wDtl.wLocationCompNo
        LEFT JOIN dbo.mCompany AS tc
            ON tc.wCompNo = wDtl.wToLocationCompNo
		LEFT JOIN dbo.mLookUp AS lookupLocationType ON wDtl.wLocationType = lookupLocationType.wCode AND lookupLocationType.wType = 'LOCATIONTYPE'
		LEFT JOIN dbo.mLookUp AS lookupToLocationType ON wDtl.wToLocationType = lookupToLocationType.wCode AND lookupToLocationType.wType = 'LOCATIONTYPE'
		LEFT JOIN dbo.mLookUp AS lookupNONAGENTJOBLocationType ON wDtl.wLocationType = lookupNONAGENTJOBLocationType.wCode AND lookupNONAGENTJOBLocationType.wType = 'LOCATIONTYPE'
        WHERE (
                  wRecordDatetime >= @pFromDate
                  OR @pFromDate IS NULL
              )
              AND
              (
                  wRecordDatetime < DATEADD(DAY, 1, @pToDate)
                  OR @pToDate IS NULL
              )
              AND
              (
                  w.wUsrRid = @pUsrRid
                  OR @pUsrRid = 0
              )
			   AND
			  (
			       ISNULL(@pLocation,'') = '' OR c.wLocation =@pLocation
			  )
			  AND
			  (
			       c.wCompNo =@pCompNo OR
				     @pCompNo = 0
			  ) 
    )
	SELECT * INTO #sTmpResult FROM cteWorkLst;

    WITH cteStaff AS
    (
        SELECT Results.RowID,
               STUFF(
                        (
                            SELECT DISTINCT
                                   ', ' + u.wCName
                            FROM #sTmpResult AS w
                            INNER JOIN dbo.eVIPServiceStaff AS rs
                                ON w.wVIPRealTimeWorkRid = rs.wTableRid
                                   AND rs.wTableName = 'eVIPRealTimeWork'
                            INNER JOIN dbo.mUsr AS u
                                ON rs.wUsrRID = u.RowID
                            WHERE (w.RowID = Results.RowID)
                            FOR XML PATH(''), TYPE
                        ).value('(./text())[1]', 'NVARCHAR(MAX)'),
                        1,
                        2,
                        ''
                    ) AS wUsrName
        FROM #sTmpResult AS Results
        GROUP BY Results.RowID
    ),
         cteAgent AS
    (
        SELECT Results.RowID,
               STUFF(
                        (
                            SELECT DISTINCT
                                   ', ' + ag.wAgentCode_Old + ' | ' + ag.wCName
                            FROM #sTmpResult AS w
                            INNER JOIN dbo.eVIPServiceAgent AS rs
                                ON w.RowID = rs.wTableRid
                                   AND rs.wTableName = 'eVIPRealTimeWorkDtl'
                            INNER JOIN dbo.mAgent AS ag
                                ON ag.wAgentCodeIn = rs.wAgentCodeIn
                            WHERE (w.RowID = Results.RowID)
                            FOR XML PATH(''), TYPE
                        ).value('(./text())[1]', 'NVARCHAR(MAX)'),
                        1,
                        2,
                        ''
                    ) AS wAgentList
        FROM #sTmpResult AS Results
        GROUP BY Results.RowID
    ),
	cteTeam AS
    (
        SELECT DISTINCT w.wUpdUsrRID,
               tm.wTeamRID AS wTeamRid, 
			   t.wName AS wTeamName
        FROM #sTmpResult AS w
        INNER JOIN dbo.eTeamMembers AS tm ON w.wUpdUsrRID = tm.wUsrRID AND tm.wStatus = 'A' AND tm.wYearMth = ''
        INNER JOIN dbo.mSettlePeriod AS sp
            ON IIF(tm.wYearMth = '', @curYearMth, tm.wYearMth) = (sp.wYear + sp.wMonth)
               AND w.wRecordDatetime >= sp.wStartDateTime
               AND sp.wEndDateTime >= w.wRecordDatetime
               AND sp.wCompNo = 95
        INNER JOIN mTeam t ON tm.wTeamRID = t.RowID
        WHERE (
                  tm.wTeamRID = @pTeamRid
                  OR @pTeamRid = 0
              )
              AND tm.wStatus = 'A'
       -- GROUP BY w.wUpdUsrRID
    ),
	cteTeamCombine AS
    (
		SELECT t2.wUpdUsrRID,  
		wTeamRid = STUFF(
				 (SELECT ',' + CONVERT(VARCHAR,t1.wTeamRid)
				  FROM cteTeam t1
				  WHERE t1.wUpdUsrRID = t2.wUpdUsrRID
				  FOR XML PATH (''))
				 , 1, 1, ''),
		wTeamName = STUFF(
				 (SELECT ',' + CONVERT(NVARCHAR,t1.wTeamName)
				  FROM cteTeam t1
				  WHERE t1.wUpdUsrRID = t2.wUpdUsrRID
				  FOR XML PATH (''))
				 , 1, 1, '') 
		FROM cteTeam t2
		GROUP by t2.wUpdUsrRID
	)
    SELECT w.*,
           ISNULL(cs.wUsrName, '-') AS wUserLst,
           --ISNULL(tm.wTeamRid, 0) AS wTeamRid
		   CAST(0 AS BIGINT) AS wTeamRid,
           CAST(ISNULL(tm.wTeamName, '') AS NVARCHAR(40)) AS wTeamName,
           ISNULL(ag.wAgentList, '-') AS wAgentList
    FROM #sTmpResult AS w 
	LEFT JOIN cteStaff AS cs ON w.RowID = cs.RowID
    LEFT JOIN cteTeamCombine AS tm ON tm.wUpdUsrRID = w.wUpdUsrRID
    LEFT JOIN cteAgent AS ag ON ag.RowID = w.RowID
    ORDER BY w.wRecordDatetime DESC;

	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult;


END;






GO
