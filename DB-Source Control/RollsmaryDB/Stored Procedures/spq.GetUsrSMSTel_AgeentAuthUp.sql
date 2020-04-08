SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrSMSTel_AgeentAuthUp] (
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
	AND ma.wAgentCodeIn = @pAgentCodeIn

	--SELECT eus.wAgentCodeIn, eus.wCustomerRid, eus.wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	SELECT @pAgentCodeIn as wAgentCodeIn, @pCustomerRid as wCustomerRid, @pType as wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	FROM dbo.eUsrSMSTel eus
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
	AND
    eus.wStatus <> 'T'
	GROUP BY wDialCode,eus.wTel,eus.wSMSGrp,wUserLineGrp
	OPTION  ( RECOMPILE )
END
GO
