SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrSMSTel_BASE]
	@pAgentCodeIn varchar(14) = '',
	@pCustomerRid bigint = 0,
	@pType varchar(10) = '',
	@pUserLineGrp nvarchar(10) = '',
	@pSMSType varchar(50) = ''
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #tmpAgent(
		wAgentCodeIn varchar(14),
		wUpAgentCodeIn varchar(14),
		wType varchar(50)
	)

	INSERT INTO #tmpAgent
	SELECT wAgentCodeIn, CASE WHEN @pAgentCodeIn = wAgentCodeIn THEN wAgentCodeIn ELSE wUpLvlAgentCodeIn END, ma.wType
	FROM dbo.mAgent ma
	WHERE @pType = 'AGENT' AND ma.wStatus = 'A'
	AND ((ma.wAgentCodeIn = @pAgentCodeIn) OR (ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH' AND (@pSMSType != 'SMS_AGENTUPD' OR ma.wAuthIdentity = 'OWNER')))
	AND ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS'

	--SELECT eus.wAgentCodeIn, eus.wCustomerRid, eus.wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	;WITH cteAllUsrSMSTel AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wUserLineGrp, wDialCode, wTel, wSMSGrp, wType FROM dbo.eUsrSMSTel AS eust WITH (nolock)
		WHERE eust.wStatus <> 'T'
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wUserLineGrp, wDialCode, wTel, wSMSGrp, wType FROM arch.vwUsrSMSTel AS vust WITH (nolock)
	)
	SELECT @pAgentCodeIn as wAgentCodeIn, @pCustomerRid as wCustomerRid, @pType as wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	FROM cteAllUsrSMSTel eus
	INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = @pType
	LEFT JOIN #tmpAgent ta ON eus.wAgentCodeIn = ta.wAgentCodeIn AND @pType = 'AGENT'
	WHERE 
	(@pType = eus.wType OR (@pType = 'AGENT' AND (eus.wType = 'AUTH' OR eus.wType = 'STORE')))
	AND 
	(ta.wUpAgentCodeIn = @pAgentCodeIn OR (@pAgentCodeIn = '' AND @pType <> 'AGENT'))
	AND 
	(eus.wCustomerRid = @pCustomerRid OR (@pCustomerRid = 0 AND @pType <> 'CUST'))
	AND 
	(eus.wUserLineGrp = @pUserLineGrp OR @pUserLineGrp = '')
	AND
	@pSMSType = mus.wSMSType
	GROUP BY wDialCode,eus.wTel,eus.wSMSGrp,wUserLineGrp
	OPTION  ( RECOMPILE )
END

GO
