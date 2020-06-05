SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SC_GetCallerInfo] (
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20)
	)

-- Sample Call:
-- EXEC [apiGet].[SC_GetCallerInfo] '1','393738393';
-- EXEC [apiGet].[SC_GetCallerInfo] '234','12345678';
-- EXEC [apiGet].[SC_GetCallerInfo] '86','878945612';	
	
AS
--DECLARE
--	@pDialCode VARCHAR(5) = '853',
--	@pTel VARCHAR(20) = '62522286'
BEGIN
	SET NOCOUNT ON;
	DECLARE 
		@vAgentCodeIn		VARCHAR(14) = '',
		@vAccountType		VARCHAR(20) = '',
		@vLvlAgentCodeIn	VARCHAR(14) = '', -- 俾授權人記番戶口既 agentcodein
		@vAuthIdentity		VARCHAR(10) = '',
		@vIsAuCar			VARCHAR(1) = 'N',  -- 'AU_FREE_CAR', 'AU_CHARGED_CAR'
		@vFreezeService		VARCHAR(1) = 'N', -- 特批凍結服務
		@vDeFreezeService	VARCHAR(1) = 'N', -- 特批解凍服務
		@vIsFreezeService	VARCHAR(1) = 'N'; -- 有否凍結服務

	IF ISNULL(@pDialCode, '') = '' AND LEN(@pTel) = 13 BEGIN
		-- PRINT 'SIP_NUMBER'
		-- wSipNumber找 AgentCodeIn
		SELECT
			@vAgentCodeIn = mas.wAgentCodeIn 
		FROM
			mAppSip mas (NOLOCK) 
		WHERE 
			mas.wDialCode = @pDialCode AND mas.wTel = @pTel;

		-- 睇下係咪活躍的
		SELECT
			@vLvlAgentCodeIn = IIF(ma.wType = 'AUTH', ma.wUpLvlAgentCodeIn, ma.wAgentCodeIn),
			@vAccountType = ma.wAccountType
		FROM
			dbo.mAgent ma
		WHERE
			ma.wStatus = 'A'
		AND
			ma.wAgentCodeIn = @vAgentCodeIn;
	END
	ELSE IF LEN(CONCAT(@pDialCode, @pTel)) >= 6 BEGIN
		-- PRINT 'TEL_NUMBER'
		-- AS Only return 1 record

		;WITH cteAgent AS (
			SELECT
				 eust.wAgentCodeIn,
				 ma.wAccountType,
				 IIF(ma.wType = 'AUTH', ma.wUpLvlAgentCodeIn, ma.wAgentCodeIn) AS wLvlAgentCodeIn,
				 ma.wAuthIdentity,
				 ma.wType
			FROM
				dbo.eUsrSMSTel eust (NOLOCK)
			INNER JOIN 
				dbo.mAgent AS ma ON ma.wAgentCodeIn = eust.wAgentCodeIn AND ma.wStatus <> 'T'
			WHERE 
				((eust.wDialCode = @pDialCode AND eust.wTel = @pTel))
			AND 
				eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')
			AND 
			    eust.wStatus <> 'T'
		)

		SELECT TOP 1
			@vAgentCodeIn = ca.wAgentCodeIn,
               @vAccountType = ca.wAccountType,
               @vLvlAgentCodeIn = ca.wLvlAgentCodeIn,
			   @vAuthIdentity = ca.wAuthIdentity 
		FROM cteAgent ca
		INNER JOIN dbo.mAgent ma
		ON ca.wLvlAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mAgentIdentity mi 
		ON ca.wLvlAgentCodeIn = mi.wAgentCodeIn 
		AND mi.wType = 'HIGHLY_VALUED'
		ORDER BY 
			CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 1
			WHEN ma.wAccountType IN ('A04', 'G06', 'S02') THEN 2
			WHEN ca.wAuthIdentity IN ('BOSS','OWNER') THEN 3
			ELSE 4 END 
			, ca.wType
			, ca.wAgentCodeIn


	END
	ELSE
	BEGIN
		SET @vAgentCodeIn = ''
	END
		
	--戶主 有否凍結服務
	SELECT @vFreezeService = IIF(SUM(CASE WHEN (mai.wType = 'FREEZE_SERVICE' AND mai.wValue = 'Y') THEN 1 ELSE 0 END) > 0, 'Y', 'N'),
		   @vDeFreezeService = IIF(SUM(CASE WHEN (mai.wType = 'DE_FREEZE_SERVICE' AND mai.wValue = 'Y') THEN 1 ELSE 0 END) > 0, 'Y', 'N')
	FROM dbo.mAgentIdentity mai
	WHERE mai.wType IN ('FREEZE_SERVICE', 'DE_FREEZE_SERVICE')
	AND mai.wAgentCodeIn = @vLvlAgentCodeIn
	GROUP BY mai.wAgentCodeIn

	IF ((SELECT COUNT(1) FROM SUNERP.dbo.AgentLabelSnapshot als WHERE als.AgentCodeIn = @vLvlAgentCodeIn AND als.LabelCode = 'IOU_OVER100DAYS') > 0 AND @vDeFreezeService = 'N') OR (@vFreezeService = 'Y')
	BEGIN
		SET @vIsFreezeService = 'Y'
	END

	-- 係授權人, 搵番 agent 的身份
	IF @vAgentCodeIn <> '' AND @vAgentCodeIn <> @vLvlAgentCodeIn 
	BEGIN
		-- PRINT 'AUTH';
		SELECT
			@vAgentCodeIn = IIF(ma.wStatus <> 'T', @vAgentCodeIn, ''),
			@vAccountType = IIF(ma.wStatus <> 'T', ma.wAccountType, ''),
			@vLvlAgentCodeIn = IIF(ma.wStatus <> 'T', @vLvlAgentCodeIn, '')
		FROM
			dbo.mAgent ma
		WHERE
			ma.wAgentCodeIn = @vLvlAgentCodeIn;

		-- IF 授權人 has 'AU_FREE_CAR', 'AU_CHARGED_CAR'
		IF(@vIsFreezeService = 'N')
		BEGIN
			IF (ISNULL(@vAuthIdentity, '') IN ('BOSS','OWNER'))
			BEGIN
				SET @vIsAuCar = 'Y'
			END
			ELSE 
			BEGIN
				SELECT @vIsAuCar = 'Y'
				FROM dbo.mAgentAuthAccess AS maaa
				WHERE maaa.wAgentCodeIn = @vAgentCodeIn
					  AND maaa.wAuTypeCode IN ( 'AU_FREE_CAR', 'AU_CHARGED_CAR' )
					  AND maaa.wValue = 'Y';
			END
		END
	END


	SELECT 
		TOP 1 
		ma.wType, ma.wTel, ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wAgentCode, ma.wCName, 
		ma.wNickName, CASE WHEN ma.wShareLevel = 2 AND cap.wAgentCodeIn IS NOT NULL THEN 'S2' WHEN cap.wAgentCodeIn IS NOT NULL THEN 'S' ELSE ISNULL(ma.wIsDirectCreditAcc,'N') END	AS wAgent_identity, 
		ma.wSex, lu.wTitle as wLang, '' AS wAgentIdentityRemark, 
		wAccountType = @vAccountType, 
		wAccountTypeName = ISNULL((SELECT TOP 1 wTitle FROM dbo.mLookUp WHERE wCode = @vAccountType AND wType = 'AGENT_ACCT_TYPE'), ''),
		wIsHighlyValued = IIF(EXISTS(SELECT 1 FROM dbo.mAgentIdentity WHERE wType = 'HIGHLY_VALUED' AND wValue = 'Y' AND wAgentCodeIn = @vLvlAgentCodeIn), 'Y', 'N'),
		wIsAuCar = ISNULL(@vIsAuCar, 'N'),
		wIsFreezeService = ISNULL(@vIsFreezeService, 'N')
	FROM 
		dbo.mAgent ma (NOLOCK)
	LEFT JOIN 
		dbo.mLookUp lu (NOLOCK) ON lu.wCode = ma.wLang1 AND lu.wType='ACCT_SPOKEN'
	LEFT JOIN 
		dbo.mAgentBal cap (NOLOCK) ON ma.wAgentCodeIn = cap.wAgentCodeIn AND (cap.wCapitalAmt > 0 OR cap.wForeignCapitalAmt > 0)
	WHERE 
		ma.wAgentCodeIn = @vAgentCodeIn

END


GO
