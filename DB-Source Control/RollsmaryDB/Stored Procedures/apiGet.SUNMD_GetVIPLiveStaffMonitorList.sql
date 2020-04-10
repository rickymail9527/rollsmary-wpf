SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--USE [RollsMary]
--GO
--/****** Object:  StoredProcedure [apiGet].[SUNMD_GetCurActiveRollTranV2]    Script Date: 26/6/2018 12:15:28 ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO

CREATE PROCEDURE [apiGet].[SUNMD_GetVIPLiveStaffMonitorList]
(@pUsrRid BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    WITH cteManager AS
    (
        SELECT *
        FROM dbo.eTeamMembers
        WHERE wStatus = 'A'
              AND wYearMth = ''
              AND wRole <> 'LEADER'
              AND wRole <> 'MEMBER'
              AND wUsrRID = @pUsrRid
    ),
         cteData AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY tm.wUsrRID ORDER BY rd.wRecordDatetime DESC) AS RN,
               rt.RowID,
               ISNULL(rd.wRecordDatetime, rt.wCurDateTime) AS wCurDateTime,
               tm.wUsrRID,
               us.wUsrId,
               us.wName,
               us.wCName,
               CASE WHEN rd.wType = 'OFFDUTY' THEN 'N' ELSE 'Y' END AS wIsOnDuty,
               rd.wType,
               ml.wTitle AS wTypeName,
               mc.wCName AS wCompCName,
               ag.wAgentCode_Display,
               ag.wCName AS wAgentCName,
               ag.wNickName,
               rd.RowID AS RowID1,
               rd.wVIPRealTimeWorkRid,
               rd.wWorkType,
               rd.wRemark,
               rd.wCompNo,
               rd.wLocationType,
               rd.wLocationCompNo,
               rd.wLocationName,
               rd.wToLocationType,
               rd.wToLocationCompNo,
               rd.wToLocationName,
               rd.wAgentCodeIn,
               rd.wRecordDatetime
        FROM cteManager AS cm
        INNER JOIN dbo.eTeamMembers AS tm
            ON tm.wStatus = 'A'
               AND tm.wYearMth = ''
               AND cm.wTeamRID = tm.wTeamRID
               AND
               (
                   tm.wRole = 'LEADER'
                   OR tm.wRole = 'MEMBER'
               )
        INNER JOIN dbo.mUsr AS us
            ON us.RowID = tm.wUsrRID
        INNER JOIN dbo.eVIPServiceStaff AS ss
            ON ss.wUsrRID = tm.wUsrRID
        INNER JOIN dbo.eVIPRealTimeWork AS rt
            ON ss.wTableRid = rt.RowID
               AND ss.wTableName = 'eVIPRealTimeWork'
        LEFT JOIN dbo.eVIPRealTimeWorkDtl AS rd
            ON rt.RowID = rd.wVIPRealTimeWorkRid
        INNER JOIN dbo.mLookUp AS ml
            ON ml.wType = 'WORK_TYPE'
               AND ml.wCode = rd.wType
        LEFT JOIN dbo.mCompany AS mc
            ON mc.wCompNo = rd.wCompNo
        LEFT JOIN dbo.mAgent AS ag
            ON ag.wAgentCodeIn = rd.wAgentCodeIn
    )
    SELECT *
    FROM cteData AS d
    WHERE d.RN = 1
    ORDER BY d.wCurDateTime DESC;








END;


GO
