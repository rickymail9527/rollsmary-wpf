SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNKPI_GetTeamMemberList_byUsrIdV2] (@pUsrId BIGINT = 0,@pYearMth VARCHAR(6) ='')
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
		

 SET @pYearMth=ISNULL((SELECT CASE WHEN (msp.wYear+msp.wMonth)=@pYearMth THEN '' ELSE @pYearMth END    FROM dbo.mSettlePeriod AS msp WHERE msp.wCompNo = 95 AND GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime),'')
	
		;WITH cteAllTeamMembers AS (
			SELECT RowID, wTeamRID, wUsrRID, wStatus, wYearMth, wRole FROM dbo.eTeamMembers AS etm WITH (nolock)
			UNION ALL
			SELECT RowID, wTeamRID, wUsrRID, wStatus, wYearMth, wRole FROM arch.vwTeamMembers AS vtm WITH (nolock)
		),cteTeamRole AS(	
		SELECT  DISTINCT etm.wTeamRID,
					mt.wName,
					 etm.wRole,
					 etm.wUsrRID ,
					 wDeptRID
		FROM dbo.eTeamMembers etm 
		INNER JOIN dbo.mTeam mt ON etm.wTeamRID=mt.RowId AND mt.wStatus='A'
		INNER JOIN dbo.mDepartment md ON md.RowID=mt.wDeptRID AND  md.wCode='DEVELOP' AND wExcludeMDKPI='N'
		WHERE etm.wStatus='A' 
			  AND etm.wUsrRID=	@pUsrId 
			  AND etm.wYearMth=@pYearMth
			  )
        SELECT  t.RowID AS eTeamMemberRID,
				t.wTeamRID,
				ctetr.wName AS wTeamName,
				t.wUsrRID ,
                ISNULL(u.wName,'') AS wName ,
                u.wCName ,
				u.wADAccount,
                u.wUsrId ,
                u.wDept,
				t.wRole
        FROM    cteAllTeamMembers t
				INNER JOIN cteTeamRole ctetr ON t.wTeamRID= ctetr.wTeamRID AND (ctetr.wRole <> 'MEMBER' OR ctetr.wUsrRID = t.wUsrRID)
			    left JOIN dbo.mUsr u ON t.wUsrRID = u.RowID	 
        WHERE	 t.wStatus = 'A' 
				AND t.wYearMth=@pYearMth     
				AND u.wStatus = 'ACTIVE'	
				AND t.wRole NOT IN ('MANAGEMENT')
		ORDER BY ctetr.wTeamRID;

    END;



GO
