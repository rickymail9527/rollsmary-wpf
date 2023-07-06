SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCodeIn]
(
	/*
		SUN CRM 1.1 GetAgentCodeIn

		 exec [apiGet].[SUNCRM_GetAgentCodeIn] 'AA12', ''
	*/

	@pSearchParam AS		NVARCHAR(20),
	@pUsrId AS VARCHAR(15),
	@pIsAllowWildcardSearch  VARCHAR(1) = 'Y'   --OP#15851 API : apisuncrm/V1/GetAgentListForSMS 修改 Phase 2 再加一個 input parameter : isAllowWildcardSearch : "Y" /"N"  這個值是用來判斷這次search 時, 是否允使用 "*" 作為 widecard 符號來做search.

)
AS
BEGIN

	DECLARE @sSearchMode INT = '0' --0 = 100% match | 1 = '%XXX' | 2 = 'XXX%' | 3 = '%XXX%'
	DECLARE @sSearchName CHAR(1) = 'N' -- Y 唔洗搵股東 | N + LEVEL 1/2 就搵股東

	/*
	DECLARE @rtn AS TABLE (
	   wAgentCodeIn VARCHAR(14),
	   wAgentCode_Display  NVARCHAR(30),
	   wCName	 NVARCHAR(50),
	   wMDBOSS_CName   NVARCHAR(30),
	   wIsResponsibleAgent CHAR(1) NOT NULL
	)
	SELECT * FROM @rtn;
	--*/

	--Check Saerch Mode
	IF @pIsAllowWildcardSearch = 'Y'
	BEGIN
		SELECT @sSearchMode = CASE 
			WHEN LEFT(@pSearchParam,1) = '*' AND RIGHT(@pSearchParam,1) = '*' THEN 3 
			WHEN LEFT(@pSearchParam,1) = '*' THEN 1 
			WHEN RIGHT(@pSearchParam,1) = '*' THEN 2
		ELSE 0 END 
	END

	DECLARE @pSearchParamForTel VARCHAR(20) = @pSearchParam;

	DECLARE @sAgentLstSearch TABLE (
		wAgentCodeIn VARCHAR(14)
	)

	IF (@pSearchParam != '')
	BEGIN

		IF (@sSearchMode = 0)
		BEGIN
			INSERT INTO @sAgentLstSearch
			SELECT TOP 1 wAgentCodeIn FROM dbo.mAgent ma WITH (NOLOCK) 
			WHERE ma.wStatus IN ('A', 'I') AND ma.wType ='AGENT' AND (ma.wAgentCode = @pSearchParam OR ma.wAgentCode_Old = @pSearchParam OR ma.wAgentCode_Src = @pSearchParam )
			
			IF (SELECT COUNT(*) FROM @sAgentLstSearch) = 0
			BEGIN
				SET @sSearchName = 'Y'

				INSERT INTO @sAgentLstSearch
				SELECT TOP 20 CASE WHEN ma.wAuthIdentity = 'MDBOSS' THEN ma.wUpLvlAgentCodeIn ELSE ma.wAgentCodeIn END 
				FROM dbo.mAgent ma WITH (NOLOCK) 
				WHERE ma.wStatus IN ('A', 'I')
				AND (ma.wType = 'AGENT' OR ma.wAuthIdentity = 'MDBOSS')
				AND (ma.wNickName = @pSearchParam OR ma.wCName = @pSearchParam)  
				ORDER BY ma.wAgentCode_Old
 
			END
			
			IF (SELECT COUNT(*) FROM @sAgentLstSearch) = 0
			BEGIN
				SET @sSearchName = 'Y'
				
				INSERT INTO @sAgentLstSearch
				SELECT TOP 20 ma.wAgentCodeIn 
				FROM eUsrSMSTel eust WITH (NOLOCK)
				INNER JOIN dbo.mAgent ma WITH (NOLOCK)
				ON eust.wAgentCodeIn = ma.wAgentCodeIn
				WHERE eust.wSMSGrp = 'TEL_GRP_TEL' AND (eust.wDialCode + eust.wTel) = @pSearchParamForTel
				AND ma.wType = 'AGENT' AND ma.wStatus IN ('A', 'I')
				AND eust.wStatus <> 'T'
				ORDER BY ma.wAgentCode_Old
			END

		END
		ELSE
		BEGIN			
			SET @sSearchName = 'Y'
			SET @pSearchParam = REPLACE(@pSearchParam,'*','')
			SET @pSearchParamForTel = REPLACE(@pSearchParamForTel,'*','')

			IF (SELECT COUNT(*) FROM @sAgentLstSearch) = 0
			BEGIN
				INSERT INTO @sAgentLstSearch
				SELECT TOP 20 CASE WHEN ma.wAuthIdentity = 'MDBOSS' THEN ma.wUpLvlAgentCodeIn ELSE ma.wAgentCodeIn END 
				FROM dbo.mAgent ma WITH (NOLOCK) 
				WHERE ma.wStatus IN ('A', 'I')
				AND (ma.wType = 'AGENT' OR ma.wAuthIdentity = 'MDBOSS')  
				AND (ma.wNickName LIKE CASE WHEN @sSearchMode IN (1,3) THEN '%' ELSE '' END + @pSearchParam + CASE WHEN @sSearchMode IN (2,3) THEN '%' ELSE '' END 
				OR ma.wCName LIKE CASE WHEN @sSearchMode IN (1,3) THEN '%' ELSE '' END + @pSearchParam + CASE WHEN @sSearchMode IN (2,3) THEN '%' ELSE '' END )
				ORDER BY ma.wAgentCode_Old
				
 
			END

			IF(SELECT COUNT(*) FROM @sAgentLstSearch) = 0
			BEGIN
				INSERT INTO @sAgentLstSearch
				SELECT TOP 20 ma.wAgentCodeIn 
				FROM eUsrSMSTel eust WITH (NOLOCK)
				INNER JOIN dbo.mAgent ma WITH (NOLOCK)
				ON eust.wAgentCodeIn = ma.wAgentCodeIn
				WHERE ma.wType = 'AGENT' AND ma.wStatus IN ('A', 'I')
				AND eust.wSMSGrp = 'TEL_GRP_TEL' AND (eust.wDialCode + eust.wTel) 
				LIKE CASE WHEN @sSearchMode IN (1,3) THEN '%' ELSE '' END + @pSearchParamForTel + CASE WHEN @sSearchMode IN (2,3) THEN '%' ELSE '' END 
			    AND eust.wStatus <> 'T'
				ORDER BY ma.wAgentCode_Old
			END

		END


	END
	
	DECLARE @sAgentLst TABLE (
		wAgentCodeIn VARCHAR(14)
	)

	IF @sSearchName = 'Y'
	BEGIN
		INSERT INTO @sAgentLst
		SELECT als.wAgentCodeIn FROM @sAgentLstSearch als
		INNER JOIN mAgent ma WITH (NOLOCK)
		ON als.wAgentCodeIn = ma.wAgentCodeIn
	END
	ELSE
	BEGIN
		IF((SELECT COUNT(*) FROM dbo.mAgent ma WITH (NOLOCK) 
			INNER JOIN @sAgentLstSearch als
			ON ma.wAgentCodeIn = als.wAgentCodeIn
			WHERE ma.wAgentLevel < 3 ) = 0 OR @sSearchMode > 0)
		BEGIN
			INSERT INTO @sAgentLst ( wAgentCodeIn )	
			SELECT * FROM @sAgentLstSearch
		END
		ELSE
		BEGIN		

			WITH cteLevel12 AS (
				SELECT als.wAgentCodeIn FROM @sAgentLstSearch als
				INNER JOIN mAgent ma WITH (NOLOCK)
				ON als.wAgentCodeIn = ma.wAgentCodeIn
				AND ma.wAgentLevel < 3
			), cteStoreAgent AS (
				SELECT mal.wAgentCodeIn 
				FROM cteLevel12 cl 
				INNER JOIN dbo.mAgentLevel mal
				ON cl.wAgentCodeIn = mal.wLvlAgentCodeIn
				INNER JOIN dbo.mAgent ma WITH (NOLOCK)
				ON mal.wAgentCodeIn = ma.wAgentCodeIn
				INNER JOIN dbo.mAgentBal mab
				ON mal.wAgentCodeIn = mab.wAgentCodeIn			
				WHERE mab.wCapitalAmt + mab.wForeignCapitalAmt > 0
				GROUP BY mal.wAgentCodeIn
			)

			INSERT INTO @sAgentLst
			SELECT TOP 20 ma.wAgentCodeIn 
			FROM cteStoreAgent ca
			INNER JOIN dbo.mAgent ma WITH (NOLOCK)
			ON ca.wAgentCodeIn = ma.wAgentCodeIn
			ORDER BY ma.wAgentCode_Old

			IF (SELECT COUNT(*) FROM @sAgentLst) = 0
			BEGIN

				INSERT INTO @sAgentLst
				SELECT als.wAgentCodeIn FROM @sAgentLstSearch als
				INNER JOIN mAgent ma WITH (NOLOCK)
				ON als.wAgentCodeIn = ma.wAgentCodeIn

			END 		
		END
	END
	

	;WITH cteAgentFollow AS (
	   SELECT DISTINCT maf.wAgentCodeIn 
	   FROM dbo.mAgentFollow AS maf
	   INNER JOIN dbo.mAgentFollowDtl AS mafd
	   ON mafd.wAgentFollowRid = maf.RowID
	   LEFT JOIN dbo.mUsr AS mu ON mu.RowID = mafd.wUsrRid
	   WHERE maf.wStatus = 'A' AND ISNULL(maf.wYearMth, '') = ''
	   AND mafd.wStatus = 'A' AND ISNULL(mafd.wYearMth, '') = ''
	   AND mu.wUsrId = @pUsrId
	), 
	cteResult AS (
		SELECT 
			ma.wAgentCodeIn,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			ma.wCName,
			ISNULL(maa.wCName,'') AS wMDBOSS_CName,
			ma.wLineGrp,
			ma.wShareGrp,
			@pUsrId AS wUsrId,
			CASE WHEN caf.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END AS wIsResponsibleAgent
		FROM @sAgentLst al
		INNER JOIN dbo.mAgent ma WITH (NOLOCK)
			ON al.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN mAgent maa WITH (NOLOCK)
			ON maa.wType = 'AUTH'
			AND maa.wAuthIdentity = 'MDBOSS'
			AND ma.wAgentCodeIn = maa.wUpLvlAgentCodeIn
			AND maa.wStatus = 'A'
		LEFT JOIN cteAgentFollow AS caf
			ON caf.wAgentCodeIn = al.wAgentCodeIn
		WHERE 
			ma.wAgentLevel > 2
	), 
	cteChecking AS (
		SELECT DISTINCT
			   cr.wAgentCodeIn,
               cr.wAgentCode_Display,
			   cr.wAgentCode_Old,
               cr.wCName,
               cr.wMDBOSS_CName,
               cr.wIsResponsibleAgent,
               CASE 
			   WHEN cr.wAgentCodeIn IN ('1000010180') AND ISNULL(mrf.wFunctionCd,'') != 'SUNPPL_SPECIALAGENTVIEW' THEN 'N'
			   WHEN cr.wAgentCodeIn IN ('1000010180') AND ISNULL(mrf.wFunctionCd,'') = 'SUNPPL_SPECIALAGENTVIEW' AND ISNULL(mrf.wStatus,'N') != 'A' THEN 'N'
			   WHEN ISNULL(mu.wDept, '') = 'DEVELOP' AND cr.wLineGrp IN ('F', 'Q','V') AND ISNULL(mrf.wFunctionCd,'') != 'SUNPPL_MDVIEW' THEN 'N'
			   WHEN ISNULL(mu.wDept, '') = 'DEVELOP' AND cr.wLineGrp IN ('F', 'Q','V') AND ISNULL(mrf.wFunctionCd,'') = 'SUNPPL_MDVIEW' AND ISNULL(mrf.wStatus,'N') != 'A' THEN 'N'
			   WHEN ISNULL(mu.wDept, '') = 'DEVELOP' AND cr.wLineGrp = 'O' AND cr.wShareGrp = 'OJ' AND ISNULL(mrf.wFunctionCd,'') != 'SUNPPL_MDVIEW'  THEN 'N'
			   WHEN ISNULL(mu.wDept, '') = 'DEVELOP' AND cr.wLineGrp = 'O' AND cr.wShareGrp = 'OJ' AND ISNULL(mrf.wFunctionCd,'') = 'SUNPPL_MDVIEW' AND ISNULL(mrf.wStatus,'N') != 'A' THEN 'N'
			   ELSE 'Y' 
			   END AS wHasRight
		FROM cteResult cr
		LEFT JOIN RollsMary.dbo.mUsr mu
			ON cr.wUsrId = mu.wUsrId
		LEFT JOIN RollsMary.dbo.mRoleFunction mrf
			ON mu.wRoleCd = mrf.wRoleCd
			AND mrf.wFunctionCd IN ('SUNPPL_MDVIEW','SUNPPL_SPECIALAGENTVIEW')
	)
	SELECT	
		cc.wAgentCodeIn,
        cc.wAgentCode_Display,
        cc.wCName,
        cc.wMDBOSS_CName,
        cc.wIsResponsibleAgent
	FROM cteChecking cc
	WHERE cc.wHasRight = 'Y'
	ORDER BY cc.wAgentCode_Old

END


GO
