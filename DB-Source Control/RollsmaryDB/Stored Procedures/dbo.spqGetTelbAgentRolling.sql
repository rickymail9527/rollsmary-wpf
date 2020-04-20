SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetTelbAgentRolling] (
	/* 
		exec spqGetTelbAgentRolling '2015', '08,09'		
	*/
	@pYear AS VARCHAR(4),
	@pMonthList AS VARCHAR(50)
	)
AS
BEGIN
	SET NOCOUNT ON;

	--------------------------------------------------------------------------------------
	WITH AgentInfo
	AS (
		SELECT er.wAgentCodeIn,
			er.wTranNo,
			er.wYear,
			er.wMonth,
			CAST(SUM(er.wRollingHKD / 10000) AS numeric(18,4)) AS wRollAmt
		FROM dbo.eRollTranDtl er
		WHERE er.wTranNo IN (
				SELECT wRollTranNo
				FROM dbo.eCustWinLossTran
				WHERE wPlayType = 'TEL'
					AND wCompNo IN (
						SELECT wCompNo
						FROM dbo.mCompany
						WHERE wLocation = N'Macau'
						)
				)
			AND er.wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM dbo.mAgent
				WHERE wLineGrp NOT IN (
						SELECT DISTINCT (wLineGrp)
						FROM dbo.mCompanyLineGrp
						WHERE wExpireYearMth = ''
						)
					AND wStatus = 'A'
					AND wType = 'AGENT'
				)
		GROUP BY er.wAgentCodeIn,
			er.wTranNo,
			er.wYear,
			er.wMonth
		)
	SELECT ROW_NUMBER() OVER (
			ORDER BY a.wAgentCodeIn
			) AS RowID,
		a.wAgentCodeIn,
		CASE WHEN (isnull(m.wAgentCode_Old, '') = '') THEN m.wAgentCode ELSE m.wAgentCode_Old END AS 
		wAgentCode_Display,
		m.wCName,
		SUM(CASE WHEN (a.wYear + a.wMonth = '201508') THEN a.wRollAmt ELSE 0 END) AS wAgentRollingAmtPrevMth,
		SUM(CASE WHEN (a.wYear + a.wMonth = '201509') THEN a.wRollAmt ELSE 0 END) AS wAgentRollingAmtCurrMth
	FROM AgentInfo a
	LEFT JOIN dbo.mAgent m
		ON a.wAgentCodeIn = m.wAgentCodeIn
	WHERE a.wYear = @pYear
		AND a.wMonth IN (
			SELECT item
			FROM dbo.fnSplit(@pMonthList, ',')
			)
		AND a.wRollAmt > 0
	GROUP BY a.wAgentCodeIn,
		CASE WHEN (isnull(m.wAgentCode_Old, '') = '') THEN m.wAgentCode ELSE m.wAgentCode_Old END,
		m.wCName
	HAVING COUNT(a.wTranNo) > 1
		--------------------------------------------------------------------------------------
END
GO
