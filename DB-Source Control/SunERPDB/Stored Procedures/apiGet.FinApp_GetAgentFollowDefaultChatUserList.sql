SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetAgentFollowDefaultChatUserList]
(
/*
	EXEC [apiGet].[FinApp_GetAgentFollowDefaultChatUserList] @pRowID = 1000002284
	EXEC [apiGet].[FinApp_GetAgentFollowDefaultChatUserList] @pRowID = 10000000019793

	SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '92060001'
	SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '01030157'
	SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '02060001'
	SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = 'teresa'
	SELECT * FROM [Rollsmary].[dbo].[mUsr] WHERE wUsrId = '01080015'
*/
	@pRowID    BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sIsGetAllAgent BIT = 0
	DECLARE @sIsGetAll BIT = 0

	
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
		SELECT * FROM @sTable
		RETURN
	END

	/* SUNERP-7154 想老闆ACC(Alvin)可以係SP既通訊錄度見到哂所有客(戶口, 戶主) */
	-- different environment may be different
	--IF @pRowID IN (1000002284, 10000000019793, 1000002230) BEGIN
	--	SET @sIsGetAllAgent = 1
	--END
	DECLARE @tags NVARCHAR(400) = (SELECT st.ItemValue FROM SUNERP.dbo.SysTable st WHERE st.ItemCode = 'SF_API_GET_ALL_AGENT');
	
	IF (SELECT COUNT(*) 
		FROM STRING_SPLIT(@tags, ',')  
		WHERE RTRIM(value) <> '' AND TRIM(value) = @pRowID) > 0 
	BEGIN 
		SET @sIsGetAllAgent = 1;
	END;
	IF (   SELECT        COUNT( 1 )
			   FROM          RollsMary.dbo.mUsr u
				   LEFT JOIN RollsMary.dbo.mRoleFunction rf
							 ON rf.wRoleCd = u.wRoleCd
			   WHERE         u.RowID = @pRowID
						 AND rf.wFunctionCd = 'SUNPPL_SUNCHAT'
						 AND rf.wActionType = 'ALL_CONTACT' --OP#43049,加一個Flag來在rollsmary 用來control contact List 頁面可否show 所有客人的記錄
						 AND rf.wStatus = 'A') > 0
		SET @sIsGetAll = 1;
	/* SUNERP-7154 想老闆ACC(Alvin)可以係SP既通訊錄度見到哂所有客(戶口, 戶主) END*/

	CREATE TABLE #sTempTable_FollowAgentCodeIn (
		wAgentCodeIn VARCHAR(50)
	)
	CREATE TABLE #sTempTable_FollowPhoneNo (
		wDialCode VARCHAR(5),
		wTel VARCHAR(20),
		wAgentCodeIn VARCHAR(50)
	)
	CREATE TABLE #sTempTable_FollowPhoneNoRelatedAgent (
		wAgentCodeIn      VARCHAR(50),
		wUpLvlAgentCodeIn VARCHAR(50),
		wType             VARCHAR(50),
		wAuthIdentity     VARCHAR(50)
	)
	CREATE TABLE #sTempTable_FollowPhoneNoRelatedAgentPhoneNo (
		wDialCode		  VARCHAR(5),
		wTel			  VARCHAR(20),
		wAgentCodeIn      VARCHAR(50)
	)


	CREATE TABLE #sTempTable_Result (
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
	
	IF @sIsGetAll = 1 --OP#43049,加一個Flag來在rollsmary 用來control contact List 頁面可否show 所有客人的記錄
	BEGIN
		INSERT INTO #sTempTable_FollowAgentCodeIn (
				wAgentCodeIn
			)
		SELECT DISTINCT
			ma.wAgentCodeIn
		FROM Rollsmary.dbo.mAgent ma 
		WHERE ma.wType = 'AGENT' AND ma.wStatus IN ('A', 'I')
	END ELSE
	IF @sIsGetAllAgent = 0 BEGIN
		INSERT INTO #sTempTable_FollowAgentCodeIn (
			wAgentCodeIn
		)
		--SELECT DISTINCT
		--	ma.wAgentCodeIn
		--FROM Rollsmary.dbo.mUsr usr 
		--INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
		--INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
		--INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wAgentCodeIn OR (af.wAgentCodeIn = ma.wUpLvlAgentCodeIn AND ma.wType = 'AUTH')) AND ma.wStatus = 'A'
		--WHERE usr.wStatus = 'ACTIVE' AND usr.RowID = @pRowID
		SELECT ma.wAgentCodeIn
		FROM Rollsmary.dbo.mUsr usr 
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
		INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
		INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wAgentCodeIn) AND ma.wStatus IN ('A', 'I')
		WHERE usr.wStatus = 'ACTIVE' AND usr.RowID = @pRowID
		UNION
		SELECT ma.wAgentCodeIn
		FROM Rollsmary.dbo.mUsr usr 
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
		INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
		INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wUpLvlAgentCodeIn AND ma.wType = 'AUTH') AND ma.wStatus IN ('A', 'I')
		WHERE usr.wStatus = 'ACTIVE' AND usr.RowID = @pRowID

	END
	ELSE BEGIN
		INSERT INTO #sTempTable_FollowAgentCodeIn (
			wAgentCodeIn
		)
		--SELECT DISTINCT
		--	ma.wAgentCodeIn
		--FROM Rollsmary.dbo.mUsr usr 
		--INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
		--INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
		--INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' OR (af.wAgentCodeIn = ma.wUpLvlAgentCodeIn AND ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER')) AND ma.wStatus = 'A'
		--WHERE usr.wStatus = 'ACTIVE' 
		SELECT DISTINCT
			ma.wAgentCodeIn
		FROM Rollsmary.dbo.mUsr usr 
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
		INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
		INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT') AND ma.wStatus IN ('A', 'I')
		WHERE usr.wStatus = 'ACTIVE' 
		UNION
		SELECT DISTINCT
			ma.wAgentCodeIn
		FROM Rollsmary.dbo.mUsr usr 
		INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
		INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A'
		INNER JOIN Rollsmary.dbo.mAgent ma ON (af.wAgentCodeIn = ma.wUpLvlAgentCodeIn AND ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER') AND ma.wStatus IN ('A', 'I')
		WHERE usr.wStatus = 'ACTIVE' 

	END

	--SELECT * FROM @sTempTable_FollowAgentCodeIn
	
	INSERT INTO #sTempTable_FollowPhoneNo (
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
	INNER JOIN #sTempTable_FollowAgentCodeIn fac ON eust.wAgentCodeIn = fac.wAgentCodeIn
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
	--AND eust.wAgentCodeIn IN (
	--	SELECT
	--		wAgentCodeIn
	--	FROM #sTempTable_FollowAgentCodeIn
	--)
	
	--SELECT * FROM @sTempTable_FollowPhoneNo


	INSERT INTO #sTempTable_FollowPhoneNoRelatedAgent (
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
	FROM #sTempTable_FollowPhoneNo fpn
	INNER JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wDialCode = fpn.wDialCode AND eust.wTel = fpn.wTel AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
	INNER JOIN RollsMary.dbo.mAgent ma ON eust.wAgentCodeIn = ma.wAgentCodeIn AND ma.wStatus IN ('A', 'I')
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	
	;WITH cteFollowPhoneNoRelatedAgent AS (
		SELECT 
			wAgentCodeIn 
		FROM #sTempTable_FollowPhoneNoRelatedAgent
		UNION
		SELECT 
			ma.wAgentCodeIn 
		FROM RollsMary.dbo.mAgent ma
		INNER JOIN #sTempTable_FollowPhoneNoRelatedAgent fpnra ON fpnra.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND fpnra.wType = 'AUTH' AND ma.wStatus IN ('A', 'I')
		--WHERE ma.wAgentCodeIn IN (
		--	SELECT wUpLvlAgentCodeIn AS wAgentCodeIn FROM #sTempTable_FollowPhoneNoRelatedAgent WHERE wType = 'AUTH'
		--) AND ma.wStatus = 'A'
		UNION
		SELECT 
			ma.wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma 
		INNER JOIN #sTempTable_FollowPhoneNoRelatedAgent fpnra ON fpnra.wAgentCodeIn = ma.wUpLvlAgentCodeIn AND fpnra.wType = 'AGENT' AND ma.wStatus IN ('A', 'I')
		--WHERE ma.wUpLvlAgentCodeIn IN (
		--	SELECT wAgentCodeIn FROM #sTempTable_FollowPhoneNoRelatedAgent WHERE wType = 'AGENT'
		--) AND ma.wStatus = 'A'
	)
	INSERT INTO #sTempTable_FollowPhoneNoRelatedAgentPhoneNo (
		wDialCode,
		wTel,
		wAgentCodeIn
	)
	SELECT 
		eust.wDialCode,
		eust.wTel,
		eust.wAgentCodeIn
	FROM RollsMary.dbo.eUsrSMSTel eust
	INNER JOIN cteFollowPhoneNoRelatedAgent cfpnra ON cfpnra.wAgentCodeIn = eust.wAgentCodeIn
	INNER JOIN SUNERP.dbo.FinAppLoginInfo ali ON ali.DialCode = eust.wDialCode AND ali.Tel = eust.wTel AND ali.IsActive = 'Y'
	WHERE eust.wSMSGrp = 'TEL_GRP_APP' 
	AND eust.wStatus <> 'T'
	--AND eust.wAgentCodeIn IN ()

	---------------------------------------------------------------
	-- #sTempTable_Result

	;WITH cteTmpFollowPhoneNo
		 AS (SELECT wDialCode,
					wTel,
					Min(wAgentCodeIn) AS wAgentCodeInForCName
			 FROM   #sTempTable_FollowPhoneNo
			 GROUP  BY wDialCode,
					   wTel)
	INSERT INTO #sTempTable_Result
				(wAgentCode,
				 wAgentCode_Old,
				 wUserRid,
				 wDialCode,
				 wTel,
				 wCName,
				 wEName,
				 wAgentCode_Src,
				 wDeptCode_Display,
				 wType)
	SELECT Stuff((SELECT ',' + ma2.wAgentCode_Display + N' | '
						 + (SELECT TOP(1) wTitle
							FROM   RollsMary.dbo.mLookUp pmlu
							WHERE  pmlu.wType = 'AUTH_IDENT'
								   AND ISNULL(pmlu.wCode, '') <> ''
								   AND CASE
										 WHEN wCode = 'AGENT' THEN wCode
										 ELSE 'AUTH'
									   END = ma2.wType
								   AND CASE
										 WHEN wCode = 'AGENT' THEN ''
										 ELSE wCode
									   END = ISNULL(ma2.wAuthIdentity, ''))
				  FROM   #sTempTable_FollowPhoneNoRelatedAgentPhoneNo ttfp
						 INNER JOIN Rollsmary.dbo.mAgent ma2
								 ON ma2.wAgentCodeIn = ttfp.wAgentCodeIn
									AND ma2.wStatus IN ('A', 'I')
				  WHERE  ttfp.wDialCode = ttfp_d.wDialCode
						 AND ttfp.wTel = ttfp_d.wTel
				  FOR XML PATH('')), 1, 1, '') AS wAgentCode,
		   Stuff((SELECT DISTINCT ',' + ma2.wAgentCode_Old
				  FROM   #sTempTable_FollowPhoneNoRelatedAgentPhoneNo ttfp
						 INNER JOIN Rollsmary.dbo.mAgent ma2
								 ON ma2.wAgentCodeIn = ttfp.wAgentCodeIn
									AND ma2.wStatus IN ('A', 'I')
				  WHERE  ttfp.wDialCode = ttfp_d.wDialCode
						 AND ttfp.wTel = ttfp_d.wTel
				  FOR XML PATH('')), 1, 1, '') AS wAgentCode_Old,
		   0                                  AS wUserRid,
		   ttfp_d.wDialCode,
		   ttfp_d.wTel,
		   ma.wCName,
		   ma.wEName,
		   ma.wAgentCode_Src,
		   ''                                  AS wDeptCode_Display,
		   'AGENT'                             AS wType
	FROM   cteTmpFollowPhoneNo ttfp_d
		   INNER JOIN Rollsmary.dbo.mAgent ma
				   ON ttfp_d.wAgentCodeInForCName = ma.wAgentCodeIn
					  AND ma.wStatus IN ('A', 'I')

	INSERT INTO #sTempTable_Result (
		wAgentCode,
		wAgentCode_Old,
		wUserRid,
		wDialCode,
		wTel,
		wCName,
		wEName,
		wAgentCode_Src,
		wDeptCode_Display,
		wType
	)
	SELECT DISTINCT
		'' AS wAgentCode,
		'' AS wAgentCode_Old,
		usr.RowID AS wUserRid, 
		'' AS wDialCode,
		'' AS wTel,
		usr.wCName AS wCName, 
		usr.wName AS wEName,
		'' AS wAgentCode_Src,
		CASE WHEN mD.wDeptCode_Display = '' THEN mD.wCName ELSE mD.wDeptCode_Display END AS wDeptCode_Display,
		'AGENTFOLLOW' AS wType
	FROM Rollsmary.dbo.mUsr usr 
	INNER JOIN Rollsmary.dbo.mDepartment mD ON usr.wDept = mD.wCode AND usr.wLineGrp = md.wUserLineGrp AND mD.wActive = 'A'
	INNER JOIN RollsMary.dbo.mRole AS mr ON usr.wRoleCd = mr.wRoleCd
	INNER JOIN RollsMary.dbo.mRoleFunction AS mrf ON mr.RowID = mrf.wRoleRid AND mrf.wStatus = 'A'
	INNER JOIN RollsMary.dbo.mFunction AS mf ON mf.wFunctionCd = 'SUNPPL_SUNCHAT' AND mrf.wFunctionCd = mf.wFunctionCd AND mf.wActionType = 'MENU' AND mrf.wActionType = mf.wActionType AND mf.wStatus = 'A'
	WHERE usr.wStatus = 'ACTIVE'
	AND usr.RowID <> @pRowID

	---------------------------------------------------------------

	SELECT * FROM #sTempTable_Result

	DROP TABLE IF EXISTS #sTempTable_FollowAgentCodeIn
	DROP TABLE IF EXISTS #sTempTable_FollowPhoneNo
	DROP TABLE IF EXISTS #sTempTable_FollowPhoneNoRelatedAgent
	DROP TABLE IF EXISTS #sTempTable_FollowPhoneNoRelatedAgentPhoneNo
	DROP TABLE IF EXISTS #sTempTable_Result
END
GO
