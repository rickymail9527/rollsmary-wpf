SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerTranPlayerLst]
	(	
		@pPokerTranRID BIGINT=0,
		@pAgentCodeIn VARCHAR(14)=''
    )
AS
BEGIN
	
	CREATE TABLE #tmpRtn (
		PokerTranRID BIGINT NOT NULL,
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCodeDisplay NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentNickName NVARCHAR(40),
		PokerNickName NVARCHAR(50) NOT NULL,
		RecStage VARCHAR(10) NOT NULL,
		PokerTranAgentRollStatus CHAR(1) NOT NULL,
		IsOwner CHAR(1),
		ProfilePic VARCHAR(50),
		IsInvited CHAR(1) NOT NULL,
		RecLevel INT,
		RecExp BIGINT,
		FromExp BIGINT,
		ToExp BIGINT,
		JoinedAt DATETIME2(7) 
	)

	;WITH cteLatestPtar AS (
		SELECT	AgentCodeIn,
				MAX(UpdDT) AS LastUpdate
		FROM dbo.PokerTranAgentRoll
		WHERE PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0) = 0
		GROUP BY AgentCodeIn
	),
	cteLatestPr AS (
		SELECT	AgentCodeIn,
				MAX(UpdDT) AS LastUpdate
		FROM dbo.PokerReserve
		WHERE	(PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0) = 0) AND 
				RecStatus = 'A'
		GROUP BY AgentCodeIn
	),
	cteCombin AS(
		SELECT	ptar.PokerTranRID AS PokerTranRID,
				ptar.AgentCodeIn AS AgentCodeIn,
				ma.wAgentCode_Display AS AgentCodeDisplay,
				ma.wCName AS AgentCName,
				ma.wNickName AS AgentNickName,
				ISNULL(pa.PokerNickName, '') AS PokerNickName,
				par.RecStage AS RecStage,
				ptar.RecStatus AS PokerTranAgentRollStatus,
				par.IsOwner AS IsOwner,
				pa.ProfilePic AS ProfilePic,
				'N' AS IsInvited,
				pl.RecLevel AS RecLevel,
				pl.RecExp AS RecExp,
				pel.FromExp AS FromExp,
				pel.ToExp AS ToExp,
				NULL AS JoinedAt,
				ptar.UpdDT AS UpdateAt
		FROM dbo.PokerTranAgentRoll ptar
		INNER JOIN cteLatestPtar lptar ON lptar.AgentCodeIn = ptar.AgentCodeIn AND lptar.LastUpdate = ptar.UpdDT 
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ptar.AgentCodeIn
		LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn = ptar.AgentCodeIn
		LEFT JOIN dbo.PokerAgentRoll par ON par.RowID = ptar.PokerAgentRollRID
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = ptar.AgentCodeIn
		LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel = pl.RecLevel
		WHERE	(ptar.PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0) = 0) AND
				(ptar.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
		UNION
		SELECT	pr.PokerTranRID AS PokerTranRID,
				pr.AgentCodeIn AS AgentCodeIn,
				ma.wAgentCode_Display AS AgentCodeDisplay,
				ma.wCName AS AgentCName,
				ma.wNickName AS AgentNickName,
				ISNULL(pa.PokerNickName, '') AS PokerNickName,
				ISNULL(par.RecStage, pr.RecStage) AS RecStage,
				'' AS PokerTranAgentRollStatus,
				par.IsOwner AS IsOwner,
				pa.ProfilePic AS ProfilePic,
				(CASE WHEN pr.RecStage = 'INVITE' THEN 'Y' ELSE 'N' END) AS IsInvited,
				pl.RecLevel AS RecLevel,
				pl.RecExp AS RecExp,
				pel.FromExp AS FromExp,
				pel.ToExp AS ToExp,
				pr.ReservedDT,
				pr.UpdDT AS UpdateAt
		FROM dbo.PokerReserve pr
		INNER JOIN cteLatestPr lpr ON lpr.AgentCodeIn = pr.AgentCodeIn AND lpr.LastUpdate = pr.UpdDT
		left JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pr.AgentCodeIn
		left JOIN dbo.PokerAgent pa ON pa.AgentCodeIn = pr.AgentCodeIn
		LEFT JOIN dbo.PokerAgentRoll par ON par.RowID = pr.PokerAgentRollRID AND par.AgentCodeIn = pr.AgentCodeIn
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pr.AgentCodeIn
		LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel = pl.RecLevel
		WHERE	(pr.PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0) = 0) AND
				(pr.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '') AND 
				pr.RecStatus = 'A'
	),
	cteLastUpd AS (
		SELECT	AgentCodeIn,
				MAX(UpdateAt) AS LastUpdate
		FROM cteCombin
		WHERE PokerTranRID = @pPokerTranRID
		GROUP BY AgentCodeIn
	)

	INSERT INTO #tmpRtn
	SELECT	cte.PokerTranRID,
			cte.AgentCodeIn,
			cte.AgentCodeDisplay,
			cte.AgentCName,
			cte.AgentNickName,
			cte.PokerNickName,
			cte.RecStage,
			cte.PokerTranAgentRollStatus,
			cte.IsOwner,
			cte.ProfilePic,
			cte.IsInvited,
			cte.RecLevel,
			cte.RecExp,
			cte.FromExp,
			cte.ToExp,
			cte.JoinedAt
	FROM cteCombin cte
	INNER JOIN cteLastUpd clu ON clu.AgentCodeIn = cte.AgentCodeIn AND cte.UpdateAt = clu.LastUpdate
	WHERE cte.PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0)=0
	
	SELECT PokerTranRID,
           AgentCodeIn,
           AgentCodeDisplay,
           AgentCName,
           AgentNickName,
           PokerNickName,
           RecStage,
           PokerTranAgentRollStatus,
           IsOwner,
           ProfilePic,
           IsInvited,
           RecLevel,
           RecExp,
           FromExp,
           ToExp,
           JoinedAt
	FROM #tmpRtn
	ORDER BY PokerTranRID, AgentCodeIn
END
GO
