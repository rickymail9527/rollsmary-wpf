SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrSMSTel_ForManage]
	@pUserLineGrp nvarchar(10) = '',
	@pSMSType varchar(50) = '',
	@pLvlAgentCodeIn varchar(14) = '',
	@pCompNo int = 0
AS
BEGIN
	SET NOCOUNT ON;
	;WITH cteAgentLevel AS (
		SELECT mal.wLvlAgentCodeIn, mal.wAgentCodeIn FROM mAgentLevel mal WHERE mal.wAgentLevel = 1 AND mal.wAgentCodeIn = @pLvlAgentCodeIn AND mal.wExpireYearMth = ''
	), cteAllUsrSMSTel AS (
		SELECT RowID, wDialCode, wTel, wSMSGrp, wType, wUserLineGrp, wManageLvlAgentCodeIn FROM dbo.eUsrSMSTel AS eust WITH (nolock)
		WHERE eust.wStatus <> 'T'
		-- UNION ALL
		-- SELECT RowID, wDialCode, wTel, wSMSGrp, wType, wUserLineGrp, wManageLvlAgentCodeIn FROM arch.vwUsrSMSTel AS vust WITH (nolock)
	), cteAllUsrSMSGroupSet AS (
		SELECT RowID, wStatus, wSMSGrp, wOutputType FROM dbo.eUsrSMSGroupSet AS eusgs WITH (nolock)
		--UNION ALL
		--SELECT RowID, wStatus, wSMSGrp, wOutputType FROM arch.vwUsrSMSGroupSet AS vusgs WITH (nolock)
	)
	SELECT '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp,
	ISNULL(euss1.wStatus,'T') AS wIsIntApp, ISNULL(euss2.wStatus,'T') AS wIsUOApp,ISNULL(euss3.wStatus,'T') AS wIsUOSMS,
    CASE WHEN eus.wSMSGrp='SMS_GRP_VIP_BIRTHDAY_MANAGE' THEN IIF(eus.wTel='Alvin','T','A') ELSE ISNULL(euss4.wStatus,'T') END AS wIsSunPeople,
	CASE WHEN eus.wSMSGrp='SMS_GRP_VIP_BIRTHDAY_MANAGE' THEN IIF(eus.wTel='Alvin','A','T') ELSE ISNULL(euss5.wStatus,'T') END AS wIsSunPeopleID
	--FROM dbo.eUsrSMSTel eus
	--INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = eus.wType
	FROM mUsrSMSGroup mus
	LEFT JOIN cteAllUsrSMSGroupSet euss1 ON euss1.wSMSGrp = mus.wSMSGrp AND euss1.wOutputType = 'APP_SC'
	LEFT JOIN cteAllUsrSMSGroupSet euss2 ON euss2.wSMSGrp = mus.wSMSGrp AND euss2.wOutputType = 'APP_UO'
	LEFT JOIN cteAllUsrSMSGroupSet euss3 ON euss3.wSMSGrp = mus.wSMSGrp AND euss3.wOutputType = 'SMS_UO'
	LEFT JOIN cteAllUsrSMSGroupSet euss4 ON euss4.wSMSGrp = mus.wSMSGrp AND euss4.wOutputType = 'SUNPEOPLE'
	LEFT JOIN cteAllUsrSMSGroupSet euss5 ON euss5.wSMSGrp = mus.wSMSGrp AND euss5.wOutputType = 'SUNPPL_ID'
	INNER JOIN cteAllUsrSMSTel eus ON mus.wSMSGrp = eus.wSMSGrp AND eus.wType = 'MANAGE' AND (ISNULL(eus.wUserLineGrp,'') = @pUserLineGrp)
	LEFT JOIN cteAgentLevel cteal ON cteal.wLvlAgentCodeIn = eus.wManageLvlAgentCodeIn
	--LEFT JOIN mAgentLevel mal ON mal.wAgentLevel = 1 AND mal.wAgentCodeIn = @pLvlAgentCodeIn AND mal.wExpireYearMth = '' AND mal.wLvlAgentCodeIn = eus.wManageLvlAgentCodeIn
	WHERE 
	mus.wType = 'MANAGE'
	AND
	@pSMSType = mus.wSMSType
	AND
	(ISNULL(eus.wManageLvlAgentCodeIn,'') = @pLvlAgentCodeIn OR ISNULL(eus.wManageLvlAgentCodeIn,'') = '' OR cteal.wAgentCodeIn = @pLvlAgentCodeIn)
	AND (mus.wCompNo = @pCompNo OR mus.wCompNo = 0)
	GROUP BY eus.wDialCode, eus.wTel,eus.wSMSGrp, euss1.wStatus, euss2.wStatus, euss3.wStatus, euss4.wStatus, euss5.wStatus
END

GO
