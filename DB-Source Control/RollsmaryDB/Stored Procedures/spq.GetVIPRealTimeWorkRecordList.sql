SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/*
	exec [spq].[GetVIPRealTimeWorkRecordList] null,null,0,0,'macau',10
*/
CREATE PROCEDURE [spq].[GetVIPRealTimeWorkRecordList]
(
    @pFromDate DATETIME2,
    @pToDate   DATETIME2,
    @pUsrRid   BIGINT = 0,
    @pTeamRid  BIGINT = 0,
	@pLocation NVARCHAR(20) = null,
	@pCompNo INT
)
AS
BEGIN
    SET NOCOUNT ON;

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
        SELECT wDtl.RowID,
               w.wCurDateTime,
               wDtl.wRecordDatetime,
               w.RowID AS wVIPRealTimeWorkRid,
               wDtl.wType,
               m.wTitle AS wTypeCName,
               wDtl.wWorkType,
               m2.wTitle AS wSubTypeName,
               wDtl.wRemark,
               wDtl.wCompNo,
               IIF(wDtl.wType <> 'NONAGENTJOB', wDtl.wLocationType, '') AS wLocationType,
               IIF(wDtl.wType <> 'NONAGENTJOB', wDtl.wLocationCompNo, '') AS wLocationCompNo,
               IIF(wDtl.wType <> 'NONAGENTJOB', wDtl.wLocationName, '') AS wLocationName,
               wDtl.wToLocationType,
               wDtl.wToLocationCompNo,
               wDtl.wToLocationName,
               IIF(wDtl.wType = 'NONAGENTJOB', wDtl.wLocationType, '') AS wNonAgentJobLocationType,
               IIF(wDtl.wType = 'NONAGENTJOB', wDtl.wLocationCompNo, '') AS wNonAgentJobLocationCompNo,
               IIF(wDtl.wType = 'NONAGENTJOB', wDtl.wLocationName, '') AS wNonAgentJobLocationName,
               wDtl.wAgentCodeIn,
               --ag.wAgentCode,
               --ag.wAgentCode_Old,
               --ag.wAgentCode_Display,
               --ag.wCName AS wAgentCName,
               w.wUpdDt,
               ISNULL(evss.wUsrRID, 0) AS wUpdUsrId,
               ISNULL(evss.wUsrRID, 0) AS wUsrRID,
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
        WHERE (
                  Convert(date,wRecordDatetime) >= Convert(date,@pFromDate)
                  OR @pFromDate IS NULL
              )
              AND
              (
                  CONVERT(date, wRecordDatetime) < CONVERT(DATE,DATEADD(DAY, 1, @pToDate))
                  OR @pToDate IS NULL
              )
              AND
              (
                  evss.wUsrRid = @pUsrRid
                  OR @pUsrRid = 0
              )
			  AND
			  (
			       ISNULL(@pLocation,'') = '' OR c.wLocation =@pLocation
			  )
			  AND
			  (
			       ISNULL(@pCompNo,'') = '' OR c.wCompNo =@pCompNo
			  ) 
    ),
         cteStaff AS
    (
        SELECT Results.RowID,
               STUFF(
                        (
                            SELECT DISTINCT
                                   ', ' + u.wCName
                            FROM cteWorkLst AS w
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
        FROM cteWorkLst AS Results
        GROUP BY Results.RowID
    ),
         cteAgent AS
    (
        SELECT Results.RowID,
               STUFF(
                        (
                            SELECT DISTINCT
                                   ', ' + ag.wAgentCode_Old + ' | ' + ag.wCName
                            FROM cteWorkLst AS w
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
        FROM cteWorkLst AS Results
        GROUP BY Results.RowID
    )
,
         cteTeam AS
   (
       SELECT w.wUsrRID,
               MIN(tm.wTeamRID) AS wTeamRid --, t.wName AS wTeamName
        FROM cteWorkLst AS w
        INNER JOIN dbo.eTeamMembers AS tm
            ON w.wUsrRID = tm.wUsrRID
        INNER JOIN dbo.mSettlePeriod AS sp
            ON IIF(tm.wYearMth = '', @curYearMth, tm.wYearMth) = (sp.wYear + sp.wMonth)
               AND w.wRecordDatetime >= sp.wStartDateTime
               AND sp.wEndDateTime >= w.wRecordDatetime
               AND sp.wCompNo = 95
        INNER JOIN mTeam t 
        ON tm.wTeamRID = t.RowID
        WHERE (
				 tm.wTeamRID = @pTeamRid
                  OR @pTeamRid = 0
              )
              AND tm.wStatus = 'A'
        GROUP BY w.wUsrRID
    )
    SELECT w.*,
           ISNULL(cs.wUsrName, '-') AS wUserLst,
           ISNULL(tm.wTeamRid, 0) AS wTeamRid,
		   --CAST(0 AS BIGINT) AS wTeamRid,
           --ISNULL(t.wName, '') AS wTeamName,
		   CAST('' AS NVARCHAR(40)) AS wTeamName,
           ISNULL(ag.wAgentList, '-') AS wAgentList
    FROM cteWorkLst AS w
    LEFT JOIN cteStaff AS cs
        ON w.RowID = cs.RowID
    LEFT JOIN cteTeam AS tm
        ON tm.wUsrRID = w.wUsrRID
    LEFT JOIN cteAgent AS ag
        ON ag.RowID = w.RowID
 --   LEFT JOIN dbo.mTeam AS t
 --       ON tm.wTeamRid = t.RowID
    ORDER BY w.wRecordDatetime DESC;




END;






GO
