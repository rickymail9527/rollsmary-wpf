SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditGroupAgentList]
	-- EXEC spq.GetCreditGroupAgentList

	/*
	例會討論分類 LIST
	*/
AS
BEGIN
	
	SET NOCOUNT ON;
	/*
		Create @result Table(
			GroupRID BIGINT,
			GroupName nvarchar(100),
			AgentCodeIn	varchar(14),
			AgentCName nvarchar(50),
			AgentFollowCName  nvarchar(30),
			UpdByCName nvarchar(30),
			CrtTimestamp	datetime2(7),
			GroupAgentRID	BIGINT,
			AgentCodeDisplay	NVARCHAR(30)

		)
	*/

	CREATE TABLE #sTmpRtn (
		GroupRID		BIGINT,
		GroupName		NVARCHAR(100),
		AgentCodeIn		VARCHAR(14),
		AgentCName		NVARCHAR(50),
		AgentFollowCName  nvarchar(30),
		UpdByCName		nvarchar(30),
		CrtTimestamp	datetime2(7),
		GroupAgentRID	BIGINT,
		AgentCodeDisplay	NVARCHAR(30)
	)
	INSERT INTO #sTmpRtn
	(
	    GroupRID,
	    GroupName,
	    AgentCodeIn,
	    AgentCName,
		AgentFollowCName,
	    UpdByCName,
	    CrtTimestamp,
		GroupAgentRID,
		AgentCodeDisplay
	)
	SELECT cg.RowID AS GroupRID,
	cg.GroupName,
	ISNULL(cga.AgentCodeIn, ''),
	ISNULL(ma.wCName, '') AS AgentCName,
	'',
	ISNULL(mu.wCName,'') AS UpdByCName,
	cga.CrtTimestamp,
	ISNULL(cga.RowID, 0),
	ISNULL(ma.wAgentCode_Display, '')
	FROM dbo.CreditGroup AS cg
	LEFT JOIN dbo.CreditGroupAgent AS cga
	ON cg.RowID = cga.GroupRID AND cga.RecStatus = 'A'
	LEFT JOIN RollsMary.dbo.mAgent AS ma
	ON ma.wAgentCodeIn = cga.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr AS mu
	ON mu.RowID = cga.UpdBy
	WHERE cg.RecStatus = 'A'
	
	

	UPDATE  st
	SET st.AgentFollowCName = mu.wCName 
	FROM #sTmpRtn st
	INNER JOIN dbo.AgentFollow AS af
		ON af.AgentCodeIn = st.AgentCodeIn
	INNER JOIN RollsMary.dbo.mDepartment md
		ON md.wUserLineGrp = ''
		AND md.wCode = 'CENTRALCREDIT'
		AND af.DeptRid = md.RowID
	INNER JOIN dbo.AgentFollowDtl afd
		ON afd.AgentFollowRid = af.OrgRID
		AND afd.YearMth = ''
		AND afd.[Status] = 'A'
		AND afd.IsMainInCharge = 'Y'
	INNER JOIN RollsMary.dbo.mUsr mu
		ON afd.UsrRid = mu.RowID
	INNER JOIN dbo.CreditTeamMember ctm
		ON ctm.UserRID = mu.RowID
		AND ctm.RecStatus = 'A'
	INNER JOIN dbo.CreditTeam ct
		ON ctm.TeamRid = ct.RowID
		AND ct.RecStatus = 'A'
	WHERE 
		af.YearMth = ''
		AND af.[Status] = 'A'

	SELECT st.GroupRID,
           st.GroupName,
           st.AgentCodeIn,
           st.AgentCName,
           st.AgentFollowCName,
           st.UpdByCName,
           st.CrtTimestamp,
		   st.GroupAgentRID,
		   st.AgentCodeDisplay
		   FROM #sTmpRtn AS st
		   ORDER BY st.GroupRID


	
	IF OBJECT_ID('tempdb..#sTmpRtn') IS NOT NULL
        DROP TABLE #sTmpRtn;	
END				
GO
