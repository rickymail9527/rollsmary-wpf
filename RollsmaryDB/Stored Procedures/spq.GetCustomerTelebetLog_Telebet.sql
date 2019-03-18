SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerTelebetLog_Telebet] (
	/*
EXEC spq.GetCustomerTelebetLog_Telebet 41, ''
*/
	@pCompNo INT,
	@pLineGrp NVARCHAR(10)
	)
WITH RECOMPILE
AS
	
;WITH cteFirstTelebetRequest
AS (
	SELECT mctl.wSessionID,
		MIN(mctl.wCurDateTime) AS wFirstCurDateTime,
		mctl.wExtNo
	FROM dbo.mCustomerTelebetLog mctl
	WHERE 
		mctl.wCompNo = @pCompNo
		AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND ISNULL(mctl.wTelSMS, '') <> ''
		AND mctl.wExtNo <> 0
	GROUP BY mctl.wSessionID,
		mctl.wExtNo
	),
cteTelebetRequest
AS (
	SELECT cftr.wSessionID,
		cftr.wExtNo,
		mctl.wTelSMS
	FROM dbo.mCustomerTelebetLog mctl
	INNER JOIN cteFirstTelebetRequest cftr
		ON cftr.wSessionID = mctl.wSessionID
			AND cftr.wExtNo = mctl.wExtNo
			AND cftr.wFirstCurDateTime = mctl.wCurDateTime
	WHERE 
		mctl.wCompNo = @pCompNo
		AND	mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND ISNULL(mctl.wTelSMS, '') <> ''
		AND mctl.wExtNo <> 0
	)
SELECT mctl.RowID,
	(mc.wTelbCustomerID + (CASE WHEN mctl.wRollingStatus = 3 THEN + N' (未登入)' ELSE '' END)) AS wTelbCustomerID,
	mc.wCustCName,
	mctl.wExtNo,
	ctr.wTelSMS,
	ma.wAgentCode,
	ma.wAgentCode_Display,
	mctl.wReservedBy
FROM dbo.mCustomerTelebetLog mctl
LEFT JOIN cteTelebetRequest ctr
	ON ctr.wExtNo = mctl.wExtNo
		AND ctr.wSessionID = mctl.wSessionID
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mctl.wAgentCodeIn
INNER JOIN dbo.mCustomer mc
	ON mc.RowID = mctl.wCustomerRid
WHERE mctl.wCompNo = @pCompNo
	AND mctl.wType = 'CUSTLOG'
	AND mctl.wRollingStatus NOT IN ('2', '9')
	AND (
		ma.wLineGrp = @pLineGrp
		OR @pLineGrp = ''
		)
	AND ISNULL(mctl.wExtNo, '0') <> '0'
	AND mctl.wRollTranID <> -1
ORDER BY mctl.wCurDateTime DESC



GO
