SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetAgentDefaultChatUserList]
(
/*
	EXEC [apiGet].[FinApp_GetAgentDefaultChatUserList] @pDialCode = '86', @pTel = '88660001234'
	EXEC [apiGet].[FinApp_GetAgentDefaultChatUserList] @pDialCode = '852', @pTel = '12345678'

	-- 2021-03-05, remove sub query
*/
	@pDialCode VARCHAR(5),
	@pTel      VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTempTable_Result TABLE (
		wAgentCode        NVARCHAR(MAX),
		wAgentCode_Old    NVARCHAR(MAX),
		wUserRid			BIGINT,
		wDialCode		  VARCHAR(5),
		wTel			  VARCHAR(20),
		wCName            NVARCHAR(50),
		wEName            NVARCHAR(40),
		wAgentCode_Src	  NVARCHAR(20),
		wDeptCode_Display NVARCHAR(50),
		wIsMainInCharge   CHAR(1),
		wType             VARCHAR(50),
		wADAccount        VARCHAR(40)
	)

	-- DBML
	IF 1 = 0 BEGIN
		SELECT * FROM @sTempTable_Result
		RETURN;
	END

	DECLARE @sTempTable_RelatedAgent TABLE (
		wAgentCodeIn      VARCHAR(50),
		wUpLvlAgentCodeIn VARCHAR(50),
		wType             VARCHAR(50),
		wAuthIdentity     VARCHAR(50)
	)
	DECLARE @sTempTable_RelatedAgentPhoneNo TABLE (
		wDialCode		  VARCHAR(5),
		wTel			  VARCHAR(20),
		wAgentCodeIn      VARCHAR(50)
	)

	---------------------------------------------

	INSERT INTO @sTempTable_RelatedAgent (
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
	FROM Rollsmary.dbo.eUsrSMSTel eust
	INNER JOIN RollsMary.dbo.mAgent ma ON eust.wAgentCodeIn = ma.wAgentCodeIn AND ma.wStatus IN ('A', 'I')
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	WHERE eust.wDialCode = @pDialCode
	AND eust.wTel = @pTel
	AND eust.wSMSGrp = 'TEL_GRP_APP' 
	AND eust.wStatus <> 'T'
	
	
	---------------------------------------------

	;WITH cteTempAgentCodeIn AS (
		SELECT 
			wAgentCodeIn  AS wAgentCodeIn
		FROM @sTempTable_RelatedAgent
		UNION
		SELECT 
			ma.wAgentCodeIn  AS wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma 
		WHERE ma.wAgentCodeIn IN (
			SELECT wUpLvlAgentCodeIn AS wAgentCodeIn FROM @sTempTable_RelatedAgent WHERE wType = 'AUTH'
		) AND ma.wStatus IN ('A', 'I')
		UNION
		SELECT 
			ma.wAgentCodeIn  AS wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma 
		WHERE ma.wUpLvlAgentCodeIn IN (
			SELECT wAgentCodeIn FROM @sTempTable_RelatedAgent WHERE wType = 'AGENT'
		) AND ma.wStatus IN ('A', 'I')
	)
	INSERT INTO @sTempTable_RelatedAgentPhoneNo (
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
	INNER JOIN cteTempAgentCodeIn cta ON cta.wAgentCodeIn = eust.wAgentCodeIn
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' 
	AND eust.wStatus <> 'T'
	---------------------------------------------

	;WITH cteTtrapn_d AS (
		SELECT
			wDialCode,
			wTel,
			MIN(wAgentCodeIn) AS wAgentCodeInForCName
		FROM @sTempTable_RelatedAgentPhoneNo 
		GROUP BY
			wDialCode,
			wTel
	)
	INSERT INTO @sTempTable_Result (
		wAgentCode,
		wAgentCode_Old,
		wUserRid,
		wDialCode,
		wTel,
		wCName,
		wEName,
		wAgentCode_Src,
		wDeptCode_Display,
		wIsMainInCharge,
		wType,
		wADAccount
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
			FROM @sTempTable_RelatedAgentPhoneNo ttrapn
			INNER JOIN Rollsmary.dbo.mAgent ma2 ON ma2.wAgentCodeIn = ttrapn.wAgentCodeIn AND ma2.wStatus IN ('A', 'I')
			WHERE ttrapn.wDialCode = ttrapn_d.wDialCode AND ttrapn.wTel = ttrapn_d.wTel
			FOR XML PATH('')
		), 1, 1, '') AS wAgentCode,
		STUFF((
			SELECT DISTINCT
				',' + ma2.wAgentCode_Old
			FROM @sTempTable_RelatedAgentPhoneNo ttrapn
			INNER JOIN Rollsmary.dbo.mAgent ma2 ON ma2.wAgentCodeIn = ttrapn.wAgentCodeIn AND ma2.wStatus IN ('A', 'I')
			WHERE ttrapn.wDialCode = ttrapn_d.wDialCode AND ttrapn.wTel = ttrapn_d.wTel
			FOR XML PATH('')
		), 1, 1, '') AS wAgentCode_Old,
		0 AS wUserRid,
		ttrapn_d.wDialCode,
		ttrapn_d.wTel,
		ma.wCName,
		ISNULL(ma.wEName,'') AS wEName,
		ma.wAgentCode_Src, 
		'' AS wDeptCode_Display,
		'N' AS wIsMainInCharge,
		'AGENT' AS wType,
		'' AS wADAccount
	FROM cteTtrapn_d ttrapn_d 
	INNER JOIN Rollsmary.dbo.mAgent ma ON ttrapn_d.wAgentCodeInForCName = ma.wAgentCodeIn AND ma.wStatus IN ('A', 'I')
	WHERE NOT (ttrapn_d.wDialCode = @pDialCode AND ttrapn_d.wTel = @pTel)

	---------------------------------------------

	;WITH cteTempAgentDT AS (
		SELECT wAgentCodeIn FROM @sTempTable_RelatedAgent WHERE wType = 'AGENT' OR (wType = 'AUTH' AND wAuthIdentity = 'OWNER') 
		UNION
		SELECT wUpLvlAgentCodeIn AS wAgentCodeIn FROM @sTempTable_RelatedAgent WHERE wType = 'AUTH' AND wAuthIdentity <> 'OWNER'
	), ctetempAgentFollow AS (
		SELECT
			usr.RowID,
			usr.wCName,
			ISNULL(usr.wName,'') AS wEName,
			mD.wDeptCode_Display,
			MAX(afd.wIsMainInCharge) AS wIsMainInCharge, -- use MAX() to choose Y instead of N
			usr.wADAccount
		FROM Rollsmary.dbo.mAgentFollow af
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON af.RowID = afd.wAgentFollowRid AND afd.wYearMth = '' -- Empty = current following
		INNER JOIN Rollsmary.dbo.mUsr usr ON afd.wUsrRid = usr.RowID
		INNER JOIN Rollsmary.dbo.mDepartment mD ON usr.wDept = mD.wCode AND usr.wLineGrp = md.wUserLineGrp AND mD.wActive = 'A'
		INNER JOIN RollsMary.dbo.mRole AS mr ON usr.wRoleCd = mr.wRoleCd
		INNER JOIN RollsMary.dbo.mRoleFunction AS mrf ON mr.RowID = mrf.wRoleRid AND mrf.wStatus = 'A'
		INNER JOIN RollsMary.dbo.mFunction AS mf ON mf.wFunctionCd = 'SUNPPL_SUNCHAT' AND mrf.wFunctionCd = mf.wFunctionCd AND mf.wActionType = 'MENU' AND mrf.wActionType = mf.wActionType AND mf.wStatus = 'A'
		INNER JOIN cteTempAgentDT ctd  ON ctd.wAgentCodeIn = af.wAgentCodeIn
		WHERE af.wStatus = 'A' 
			AND afd.wStatus = 'A' 
			AND usr.wStatus = 'ACTIVE'
			AND afd.wYearMth = '' -- Empty = current following
		GROUP BY
			usr.RowID,
			usr.wCName,
			mD.wDeptCode_Display,
			usr.wADAccount,
			usr.wName
	)
	INSERT INTO @sTempTable_Result (
		wAgentCode_Old,
		wUserRid,
		wDialCode,
		wTel,
		wCName,
		wEName,
		wAgentCode_Src,
		wDeptCode_Display,
		wIsMainInCharge,
		wType,
		wADAccount
	)
	SELECT
		'' AS wAgentCode_Old,
		RowID AS wUserRid, 
		'' AS wDialCode,
		'' AS wTel,
		wCName, 
		wEName,
		'' AS wAgentCode_Src,
		wDeptCode_Display,
		wIsMainInCharge,
		'AGENTFOLLOW' AS wType,
		wADAccount
	FROM ctetempAgentFollow
	ORDER BY wDeptCode_Display 

	---------------------------------------------

	SELECT * FROM @sTempTable_Result
END
GO
