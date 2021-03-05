SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetAgentFollowDefaultChatUserList]
(
/*
	EXEC [apiGet].[FinApp_GetAgentFollowDefaultChatUserList] @pRowID = 10000000019793
*/
	@pRowID    BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sTempTable_FollowAgentCodeIn TABLE (
		wAgentCodeIn VARCHAR(50)
	)
	DECLARE @sTempTable_FollowPhoneNo TABLE (
		wDialCode VARCHAR(5),
		wTel VARCHAR(20),
		wAgentCodeIn VARCHAR(50)
	)
	DECLARE @sTempTable_FollowPhoneNoRelatedAgent TABLE (
		wAgentCodeIn      VARCHAR(50),
		wUpLvlAgentCodeIn VARCHAR(50),
		wType             VARCHAR(50),
		wAuthIdentity     VARCHAR(50)
	)
	DECLARE @sTempTable_FollowPhoneNoRelatedAgentPhoneNo TABLE (
		wDialCode		  VARCHAR(5),
		wTel			  VARCHAR(20),
		wAgentCodeIn      VARCHAR(50)
	)


	DECLARE @sTempTable_Result TABLE (
		wAgentCode        NVARCHAR(MAX),
		wAgentCode_Old    NVARCHAR(MAX),
		wUserCodeIn       VARCHAR(50),
		wDialCode         VARCHAR(5),
		wTel              VARCHAR(20),
		wCName            NVARCHAR(50),
		wDeptCode_Display NVARCHAR(50),
		wType             VARCHAR(50)
	)

	INSERT INTO @sTempTable_FollowAgentCodeIn (
		wAgentCodeIn
	)
	SELECT DISTINCT
		ma.wAgentCodeIn
	FROM Rollsmary.dbo.mUsr usr 
	INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
	INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
	INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wAgentCodeIn OR af.wAgentCodeIn = ma.wUpLvlAgentCodeIn) AND ma.wStatus = 'A'
	WHERE usr.wStatus = 'ACTIVE' AND usr.RowID = @pRowID


	--SELECT * FROM @sTempTable_FollowAgentCodeIn
	
	INSERT INTO @sTempTable_FollowPhoneNo (
		wDialCode,
		wTel,
		wAgentCodeIn
	)
	SELECT DISTINCT
		eust.wDialCode,
		eust.wTel,
		eust.wAgentCodeIn
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T' AND eust.wAgentCodeIn IN (
		SELECT
			wAgentCodeIn
		FROM @sTempTable_FollowAgentCodeIn
	)
	
	--SELECT * FROM @sTempTable_FollowPhoneNo


	INSERT INTO @sTempTable_FollowPhoneNoRelatedAgent (
		wAgentCodeIn,
		wUpLvlAgentCodeIn,
		wType,
		wAuthIdentity
	)
	SELECT
		ma.wAgentCodeIn,
		ma.wUpLvlAgentCodeIn,
		ma.wType,
		ma.wAuthIdentity
	FROM @sTempTable_FollowPhoneNo fpn
	INNER JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wDialCode = fpn.wDialCode AND eust.wTel = fpn.wTel AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
	INNER JOIN RollsMary.dbo.mAgent ma ON eust.wAgentCodeIn = ma.wAgentCodeIn AND ma.wStatus = 'A'
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	
	
	INSERT INTO @sTempTable_FollowPhoneNoRelatedAgentPhoneNo (
		wDialCode,
		wTel,
		wAgentCodeIn
	)
	SELECT 
		eust.wDialCode,
		eust.wTel,
		eust.wAgentCodeIn
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' 
	AND eust.wStatus <> 'T'
	AND eust.wAgentCodeIn IN (
		SELECT 
			wAgentCodeIn 
		FROM @sTempTable_FollowPhoneNoRelatedAgent
		UNION
		SELECT 
			ma.wAgentCodeIn 
		FROM RollsMary.dbo.mAgent ma 
		WHERE ma.wAgentCodeIn IN (
			SELECT wUpLvlAgentCodeIn AS wAgentCodeIn FROM @sTempTable_FollowPhoneNoRelatedAgent WHERE wType = 'AUTH'
		) AND ma.wStatus = 'A'
		UNION
		SELECT 
			ma.wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma 
		WHERE ma.wUpLvlAgentCodeIn IN (
			SELECT wAgentCodeIn FROM @sTempTable_FollowPhoneNoRelatedAgent WHERE wType = 'AGENT'
		) AND ma.wStatus = 'A'
	)

	INSERT INTO @sTempTable_Result (
		wAgentCode,
		wAgentCode_Old,
		wUserCodeIn,
		wDialCode,
		wTel,
		wCName,
		wDeptCode_Display,
		wType
	)
	SELECT 
		STUFF((
			SELECT 
				',' + ma2.wAgentCode_Display + N' | ' + (
					SELECT TOP(1)
						wTitle
					FROM RollsMary.dbo.mLookUp pmlu 
					WHERE pmlu.wType = 'AUTH_IDENT'
					AND ISNULL(pmlu.wCode, '') <> ''
					AND CASE WHEN wCode = 'AGENT' THEN wCode ELSE 'AUTH' END = ma2.wType AND CASE WHEN wCode = 'AGENT' THEN '' ELSE wCode END = ISNULL(ma2.wAuthIdentity, '')
				)
			FROM @sTempTable_FollowPhoneNoRelatedAgentPhoneNo ttfp
			INNER JOIN Rollsmary.dbo.mAgent ma2 ON ma2.wAgentCodeIn = ttfp.wAgentCodeIn AND ma2.wStatus = 'A'
			WHERE ttfp.wDialCode = ttfp_d.wDialCode AND ttfp.wTel = ttfp_d.wTel
			FOR XML PATH('')
		), 1, 1, '') AS wAgentCode,
		STUFF((
			SELECT DISTINCT
				',' + ma2.wAgentCode_Old
			FROM @sTempTable_FollowPhoneNoRelatedAgentPhoneNo ttfp
			INNER JOIN Rollsmary.dbo.mAgent ma2 ON ma2.wAgentCodeIn = ttfp.wAgentCodeIn AND ma2.wStatus = 'A'
			WHERE ttfp.wDialCode = ttfp_d.wDialCode AND ttfp.wTel = ttfp_d.wTel
			FOR XML PATH('')
		), 1, 1, '') AS wAgentCode_Old,
		'' AS wUserCodeIn,
		ttfp_d.wDialCode,
		ttfp_d.wTel,
		ma.wCName,
		'' AS wDeptCode_Display,
		'AGENT' AS wType
	FROM (
		SELECT
			wDialCode,
			wTel,
			MIN(wAgentCodeIn) AS wAgentCodeInForCName
		FROM @sTempTable_FollowPhoneNo 
		GROUP BY
			wDialCode,
			wTel
	) ttfp_d
	INNER JOIN Rollsmary.dbo.mAgent ma ON ttfp_d.wAgentCodeInForCName = ma.wAgentCodeIn AND ma.wStatus = 'A'
	
	INSERT INTO @sTempTable_Result (
		wAgentCode,
		wAgentCode_Old,
		wUserCodeIn,
		wDialCode,
		wTel,
		wCName,
		wDeptCode_Display,
		wType
	)
	SELECT DISTINCT
		'' AS wAgentCode,
		'' AS wAgentCode_Old,
		CONVERT(varchar(50), usr.RowID) AS wUserCodeIn, 
		'' AS wDialCode,
		'' AS wTel,
		usr.wCName AS wCName, 
		CASE WHEN mD.wDeptCode_Display = '' THEN mD.wCName ELSE mD.wDeptCode_Display END AS wDeptCode_Display,
		'AGENTFOLLOW' AS wType
	FROM Rollsmary.dbo.mUsr usr 
	INNER JOIN Rollsmary.dbo.mDepartment mD ON usr.wDept = mD.wCode AND usr.wLineGrp = md.wUserLineGrp AND mD.wActive = 'A'
	INNER JOIN RollsMary.dbo.mRole AS mr ON usr.wRoleCd = mr.wRoleCd
	INNER JOIN RollsMary.dbo.mRoleFunction AS mrf ON mr.RowID = mrf.wRoleRid AND mrf.wStatus = 'A'
	INNER JOIN RollsMary.dbo.mFunction AS mf ON mf.wFunctionCd = 'SUNPPL_SUNCHAT' AND mrf.wFunctionCd = mf.wFunctionCd AND mf.wActionType = 'MENU' AND mrf.wActionType = mf.wActionType AND mf.wStatus = 'A'
	WHERE usr.wStatus = 'ACTIVE'
	AND usr.RowID <> @pRowID

	SELECT * FROM @sTempTable_Result

	/*
	  
	-- agent/auth following
	SELECT
		wAgentCode_Old,
		wUserCodeIn,
		wDialCode,
		wTel,
		wCName,
		wDeptCode_Display,
		wType,
		wAuthIdentity
	FROM (
		SELECT 
			ma.wAgentCode_Old,
			ma.wAgentCodeIn AS wUserCodeIn,
			eust.wDialCode,
			eust.wTel,
			ma.wCName,
			ma.wAgentCode_Display AS wDeptCode_Display,
			ma.wType,
			ISNULL(ma.wAuthIdentity, '') AS wAuthIdentity,
			DENSE_RANK() OVER(PARTITION BY eust.wDialCode, eust.wTel ORDER BY ma.wType, ma.wCreateDate) AS wAgentOrder
		FROM Rollsmary.dbo.mUsr usr 
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
		INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
		INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wAgentCodeIn OR af.wAgentCodeIn = ma.wUpLvlAgentCodeIn) AND ma.wStatus = 'A'
		INNER JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
		INNER JOIN SUNERP.dbo.FinanceAppsLoginInfo ali ON ali.AgentCodeIn = ma.wAgentCodeIn AND ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
		WHERE usr.wStatus = 'ACTIVE' AND usr.RowID = 34000000010004 
	) A
	WHERE wAgentOrder = 1 
	
	UNION ALL

	-- staffs with permission
	SELECT DISTINCT
		'' AS wAgentCode_Old,
		CONVERT(varchar(50), usr.RowID) AS wUserCodeIn, 
		'' AS wDialCode,
		'' AS wTel,
		usr.wCName AS wCName, 
		CASE WHEN mD.wDeptCode_Display = '' THEN mD.wCName ELSE mD.wDeptCode_Display END AS wDeptCode_Display,
		'' AS wType,
		'' AS wAuthIdentity
	FROM Rollsmary.dbo.mAgentFollow af
	INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON af.RowID = afd.wAgentFollowRid AND afd.wYearMth = '' -- Empty = current following
	INNER JOIN Rollsmary.dbo.mUsr usr ON afd.wUsrRid = usr.RowID
	INNER JOIN Rollsmary.dbo.mDepartment mD ON usr.wDept = mD.wCode AND usr.wLineGrp = md.wUserLineGrp AND mD.wActive = 'A'
	INNER JOIN RollsMary.dbo.mRole AS mr ON usr.wRoleCd = mr.wRoleCd
	INNER JOIN RollsMary.dbo.mRoleFunction AS mrf ON mr.RowID = mrf.wRoleRid AND mrf.wStatus = 'A'
	INNER JOIN RollsMary.dbo.mFunction AS mf ON mf.wFunctionCd = 'SUNPPL_SUNCHAT' AND mrf.wFunctionCd = mf.wFunctionCd AND mf.wActionType = 'MENU' AND mrf.wActionType = mf.wActionType AND mf.wStatus = 'A'
	WHERE af.wStatus = 'A' AND afd.wStatus = 'A' AND usr.wStatus = 'ACTIVE'
	AND usr.RowID <> @pRowID
	ORDER BY wType, wUserCodeIn
	*/
END
GO
