SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetAgentFollowTeamChatUserList]
(
/*
	--SUNERP-7205 , SunPeople (OP#43042 [sunchat] 加一頁提供給同Team 下的 Management , Leader 身份人士, 可以查看下級的對話記錄)

	EXEC [apiGet].[FinApp_GetAgentFollowTeamChatUserList] @pRowID = 1000002284
	EXEC [apiGet].[FinApp_GetAgentFollowTeamChatUserList] @pRowID = 50000000010000
	EXEC [apiGet].[FinApp_GetAgentFollowTeamChatUserList] @pRowID = 10000000010060
	EXEC [apiGet].[FinApp_GetAgentFollowTeamChatUserList] @pRowID = 0

*/
	@pRowID    BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	
	
	/*
		SELECT * FROM Rollsmary.dbo.mTeam mt WHERE mt.RowID = '10000000010036'
		SELECT * FROM Rollsmary.dbo.eTeamMembers etm WHERE etm.wTeamRID = '10000000010036'

		UPDATE RollsMary.dbo.mRoleFunction
		SET wStatus = 'T'
		WHERE wFunctionCd = 'SUNPPL_SUNCHATTEAM'

		SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '92060001'
		SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '01030157'
		SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '02060001'
		SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = 'teresa'
		SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '01080015'

		SELECT  *	FROM Rollsmary.dbo.eTeamMembers etm 
		WHERE  (etm.wUsrRID = 10000000010060
		OR etm.wTeamRID = '10000000010039'
		OR etm.wTeamRID = '10000000010046'
		OR etm.wTeamRID = '10000000010048')
		AND etm.wStatus = 'A'
		AND etm.wYearMth = '' 
		ORDER BY etm.wTeamRID ASC

	*/
	

	DECLARE @sTable AS TABLE (
		wAgentCode        NVARCHAR(MAX),
		wAgentCode_Old    NVARCHAR(MAX),
		wUserRid		  BIGINT,
		wDialCode         VARCHAR(5),
		wTel              VARCHAR(20),
		wCName            NVARCHAR(50),
		wEName            NVARCHAR(40),
		wAgentCode_Src	  NVARCHAR(20),
		wDeptCode_Display NVARCHAR(50),
		wType             VARCHAR(50)
	)

	IF 1 = 0
	BEGIN 
		--INSERT INTO @sTable
		--(
		--    wAgentCode,
		--    wAgentCode_Old,
		--    wUserRid,
		--    wDialCode,
		--    wTel,
		--    wCName,
		--    wEName,
		--    wAgentCode_Src,
		--    wDeptCode_Display,
		--    wType
		--)
		--VALUES
		--( N'', N'', 1, '', '', N'Lily', N'Chan', N'', N'IT', 'AGENTFOLLOW' ), 
		--( N'', N'', 1000002503, '', '', N'jacky', N'jacky', N'', N'賬房', 'AGENTFOLLOW' ), 
		--( N'', N'', 1000002506, '', '', N'mark.yau', N'mark.yau', N'', N'賬房', 'AGENTFOLLOW' ), 
		--( N'', N'', 1000002600, '', '', N'TestUsr', N'TestUsr', N'', N'賬房', 'AGENTFOLLOW' ), 
		--( N'', N'', 100000010009, '', '', N'Rickson Lo', N'Rickson Lo', N'', N'賬房', 'AGENTFOLLOW' ), 
		--( N'', N'', 100000010010, '', '', N'lego', N'lego', N'', N'賬房', 'AGENTFOLLOW' ), 
		--( N'', N'', 10000000019755, '', '', N'bon.lai', N'bon.lai', N'', N'IT', 'AGENTFOLLOW' ), 
		--( N'', N'', 10000000019795, '', '', N'Benjamin Tang', N'Benjamin Tang', N'', N'IT', 'AGENTFOLLOW' ), 
		--( N'', N'', 27000000010000, '', '', N'carey op 01', N'', N'', N'MD', 'AGENTFOLLOW' ), 
		--( N'', N'', 27000000010001, '', '', N'carey op 02', N'', N'', N'MD', 'AGENTFOLLOW' )

		SELECT * FROM @sTable
		RETURN
	END
	
	-----------------------------------------
	CREATE TABLE #sRoleLvlTable (
		wRole		VARCHAR(30),
		wLevel		INT
	)

	INSERT INTO #sRoleLvlTable
	(
	    wRole,
	    wLevel
	)
	VALUES
	( 'MANAGEMENT' , 5 ),
	( 'SR.MANAGER1' , 4 ),
	( 'SR_MANAGER1' , 4 ),
	( 'SR.MANAGER2' , 4 ),
	( 'SR_MANAGER2' , 4 ),
	( 'MANAGER' , 3 ),
	( 'LEADER' , 2 ),
	( 'MEMBER' , 1 )
	-----------------------------------------
	CREATE TABLE #sCurMemberTable (
		wRole			VARCHAR(30),
		wLevel			INT,
		wTeamRID		BIGINT,
		wRoleStatus		VARCHAR(1)
	)

	INSERT INTO #sCurMemberTable
	(
	    wRole,
	    wLevel,
		wTeamRID,
		wRoleStatus
	)
	SELECT 
		etm.wRole, 
		rlt.wLevel,
		etm.wTeamRID,
		mrf.wStatus
	FROM Rollsmary.dbo.eTeamMembers etm 
	INNER JOIN #sRoleLvlTable rlt 
		ON rlt.wRole = etm.wRole
	INNER JOIN Rollsmary.dbo.mUsr mu
		ON mu.RowID = etm.wUsrRID
	INNER JOIN RollsMary.dbo.mRole mr 
		ON mu.wRoleCd = mr.wRoleCd
	LEFT JOIN RollsMary.dbo.mRoleFunction mrf 
		ON mr.RowID = mrf.wRoleRid 
		AND mrf.wFunctionCd = 'SUNPPL_SUNCHATTEAM'
	WHERE 
		etm.wUsrRID = @pRowID 
		AND etm.wStatus = 'A' 
		AND etm.wYearMth = ''

	--SELECT * FROM #sCurMemberTable scmt
	-----------------------------------------

	;WITH cteTempResult AS (
		SELECT DISTINCT
			'' AS wAgentCode,
			'' AS wAgentCode_Old,
			mu.RowID AS wUserRid,  
			'' AS wDialCode,
			'' AS wTel,
			ISNULL(mu.wCName,'') AS wCName, 
			ISNULL(mu.wName,'') AS wEName,
			'' AS wAgentCode_Src,
			CASE WHEN mD.wDeptCode_Display = '' THEN mD.wCName ELSE mD.wDeptCode_Display END AS wDeptCode_Display,
			'AGENTFOLLOW' AS wType
		FROM #sCurMemberTable scmt
		INNER JOIN Rollsmary.dbo.eTeamMembers etm 
			ON etm.wTeamRID = scmt.wTeamRID
		INNER JOIN Rollsmary.dbo.mUsr mu 
			ON etm.wUsrRID = mu.RowID
		INNER JOIN Rollsmary.dbo.mDepartment mD 
			ON mu.wDept = mD.wCode 
			AND mu.wLineGrp = md.wUserLineGrp 
			AND mD.wActive = 'A'
		INNER JOIN #sRoleLvlTable tt 
			ON tt.wRole = etm.wRole
		INNER JOIN RollsMary.dbo.mRole AS mr 
			ON mu.wRoleCd = mr.wRoleCd
		LEFT JOIN RollsMary.dbo.mRoleFunction AS mrf 
			ON mr.RowID = mrf.wRoleRid 
			AND mrf.wFunctionCd = 'SUNPPL_SUNCHATTEAM' 
		WHERE 
		(
				(scmt.wLevel > tt.wLevel AND scmt.wRoleStatus = 'T') OR -- SUNPPL_SUNCHATTEAM deny
				(scmt.wLevel >= tt.wLevel AND scmt.wRoleStatus = 'A') OR -- SUNPPL_SUNCHATTEAM alow
				(scmt.wLevel = tt.wLevel AND scmt.wRoleStatus <> ISNULL(mrf.wStatus, 'T') AND scmt.wRoleStatus = 'A')
			  ) AND
			  mu.wStatus = 'ACTIVE' AND
			  etm.wStatus = 'A' AND
			  etm.wYearMth = '' 
	)
	INSERT INTO @sTable
	SELECT * FROM cteTempResult ctr
	WHERE ctr.wUserRid <> @pRowID



	SELECT * FROM @sTable

	-----------------------------------------

	DROP TABLE IF EXISTS #sRoleLvlTable
	DROP TABLE IF EXISTS #sCurMemberTable
	DROP TABLE IF EXISTS #sTempTable_Result
END
GO
