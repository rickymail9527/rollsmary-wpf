SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrSMSTel_AgentAuthUp] (
	@pAgentCodeIn VARCHAR(14) = '',
	@pCustomerRid BIGINT = 0,
	@pType VARCHAR(10) = '',
	@pUserLineGrp NVARCHAR(10) = '',
	@pSMSType VARCHAR(50) = ''
	/*
		exec spq.GetUsrSMSTel '1000010180', 0, 'AGENT', '', 'SMS_STORE'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #tmpAgent(
		wAgentCodeIn varchar(14),
		wUpAgentCodeIn varchar(14),
		wType varchar(50),
		wAuthIdentity varchar(10)
	)

	--SELECT eus.wAgentCodeIn, eus.wCustomerRid, eus.wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	--FROM dbo.eUsrSMSTel eus
	--INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = eus.wType
	--WHERE 
	--@pType = eus.wType
	--AND 
	--(eus.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	--AND 
	--(eus.wCustomerRid = @pCustomerRid OR @pCustomerRid = 0)
	--AND 
	--(eus.wUserLineGrp = @pUserLineGrp OR @pUserLineGrp = '')
	--AND
	--(@pSMSType = mus.wSMSType OR @pSMSType = '')

	--INSERT INTO #tmpAgent
	--SELECT wAgentCodeIn, CASE WHEN @pAgentCodeIn = wAgentCodeIn THEN wAgentCodeIn ELSE wUpLvlAgentCodeIn END, ma.wType
	--FROM dbo.mAgent ma
	--WHERE @pType = 'AUTH' 
	--AND ((ma.wAgentCodeIn = @pAgentCodeIn) OR (ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH'))

	INSERT INTO #tmpAgent
	SELECT ma2.wAgentCodeIn,ma2.wUpLvlAgentCodeIn, ma2.wType, ma2.wAuthIdentity
	FROM dbo.mAgent ma
	INNER JOIN dbo.mAgent ma2 ON ma.wUpLvlAgentCodeIn = ma2.wUpLvlAgentCodeIn AND ma2.wType = 'AUTH'
	WHERE ma2.wType = 'AUTH' AND (ma2.wAuthIdentity = 'OWNER' OR ma2.wAgentCodeIn = ma.wAgentCodeIn)
	AND ma.wAgentCodeIn = @pAgentCodeIn AND ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS' AND ISNULL(ma2.wAuthIdentity,'') <> 'MDBOSS'

	INSERT INTO #tmpAgent
	SELECT ma2.wAgentCodeIn,ma2.wAgentCodeIn, ma2.wType, ma2.wAuthIdentity
	FROM dbo.mAgent ma
	INNER JOIN dbo.mAgent ma2 ON ma.wUpLvlAgentCodeIn = ma2.wAgentCodeIn AND ma2.wType = 'AGENT'
	WHERE ma2.wType = 'AGENT'
	AND ma.wAgentCodeIn = @pAgentCodeIn
	 AND ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS' AND ISNULL(ma2.wAuthIdentity,'') <> 'MDBOSS'

	--SELECT eus.wAgentCodeIn, eus.wCustomerRid, eus.wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	;WITH cteAllUsrSMSTel AS (
		SELECT RowID, wAgentCodeIn, wUserLineGrp, wDialCode, wTel, wSMSGrp, wType FROM dbo.eUsrSMSTel AS eust WITH (nolock)
		WHERE eust.wStatus <> 'T'
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wUserLineGrp, wDialCode, wTel, wSMSGrp, wType FROM arch.vwUsrSMSTel AS vust WITH (nolock)
	)
	SELECT
		ta.wUpAgentCodeIn, @pCustomerRid as wCustomerRid, @pType as wType, eus.wUserLineGrp, ('+'+ eus.wDialCode +'-'+ eus.wTel) AS wTel, eus.wSMSGrp
	FROM 
		cteAllUsrSMSTel eus
	INNER JOIN 
		dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = @pType
	INNER JOIN 
		#tmpAgent ta ON eus.wAgentCodeIn = ta.wAgentCodeIn AND @pType = 'AGENT'
	WHERE 
		(@pType = eus.wType OR (@pType = 'AGENT' AND (eus.wType = 'AUTH' OR eus.wType = 'STORE')))
	AND 
		(eus.wUserLineGrp = @pUserLineGrp OR @pUserLineGrp = '')
	AND
		@pSMSType = mus.wSMSType
	GROUP BY 
		wDialCode,eus.wTel,eus.wSMSGrp,wUserLineGrp,ta.wUpAgentCodeIn
	OPTION  ( RECOMPILE )
END
GO
