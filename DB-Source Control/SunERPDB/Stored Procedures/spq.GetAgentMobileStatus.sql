SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentMobileStatus]
		@pAgentCodeIn VARCHAR(14)
AS
BEGIN
	;WITH  cteAuth AS(
		SELECT ma.wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wStatus = 'A' AND ((ma.wType ='AUTH' AND ma.wUpLvlAgentCodeIn = @pAgentCodeIn) OR (ma.wType ='AGENT' AND ma.wAgentCodeIn = @pAgentCodeIn))
	) 

	SELECT ma.wAgentCodeIn AS agent_code_in, ma.wCName AS wCName, mlu.wTitle AS wType, eust.wDialCode AS tel_code, eust.wTel AS tel, IIF(fali.IsActive = 'Y', 'A', 'I') AS status
	FROM RollsMary.dbo.eUsrSMSTel eust
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = eust.wAgentCodeIn
	INNER JOIN cteAuth aul
		ON aul.wAgentCodeIn = eust.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.FinAppLoginInfo fali
		ON fali.Tel = eust.wTel
	    AND	fali.DialCode = eust.wDialCode
    LEFT JOIN RollsMary.dbo.mLookUp mlu
        ON mlu.wCode = CASE WHEN ma.wType = 'AGENT' THEN ma.wType ELSE ma.wAuthIdentity END
        AND mlu.wType = 'AUTH_IDENT'
	WHERE eust.wSMSGrp = 'TEL_GRP_APP'
	AND eust.wStatus = 'A'
	GROUP BY ma.wAgentCodeIn, ma.wCName, mlu.wTitle, eust.wDialCode, eust.wTel, IIF(fali.IsActive = 'Y', 'A', 'I')
END

GO
