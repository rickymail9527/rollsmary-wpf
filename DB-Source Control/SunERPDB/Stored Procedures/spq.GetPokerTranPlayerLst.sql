SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerTranPlayerLst]
	(	
		@pPokerTranRID BIGINT=0
		--@pPokerAgentRID BIGINT=0
    )
AS
BEGIN

	DECLARE @sAgentCodeIn VARCHAR(50) = '',
			@sIsOwner CHAR(1) = 'N';

	/*
	IF @pPokerAgentRID<>0
	BEGIN
		SELECT @sAgentCodeIn = (CASE WHEN IsActivateAgent='Y' THEN AgentCodeIn ELSE RowID END)
		FROM dbo.PokerAgent
		WHERE RowID=@pPokerAgentRID
	end
	*/

	CREATE TABLE #tmpRtn (
		PokerTranRID BIGINT NOT NULL,
		PokerAgentRID BIGINT NOT NULL,
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCodeDisplay NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentNickName NVARCHAR(40),
		PokerNickName NVARCHAR(50) NOT NULL,
		CustNickName NVARCHAR(50) NOT NULL,
		CustPhoto VARCHAR(50) NOT NULL,
		RecStage VARCHAR(10) NOT NULL,
		RecStatus CHAR(1) NOT NULL,
		PokerTranAgentRollStatus CHAR(1) NOT NULL,
		IsOwner CHAR(1),
		ProfilePic VARCHAR(50),
		IsInvited CHAR(1) NOT NULL,
		RecLevel INT,
		RecExp BIGINT,
		FromExp BIGINT,
		ToExp BIGINT,
		JoinedAt DATETIME2(7),
		PokerReserveRID BIGINT NOT NULL,
		IsAgent CHAR(1),
		CrtTimestamp DATETIME2(7),
		PokerTranAgentRollRid BIGINT 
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
				pa.RowID AS PokerAgentRID,
				ptar.AgentCodeIn AS AgentCodeIn,
				ma.wAgentCode_Display AS AgentCodeDisplay,
				ma.wCName AS AgentCName,
				ma.wNickName AS AgentNickName,
				ISNULL(pa.PokerNickName, '') AS PokerNickName,
				par.RecStatus AS RecStatus,
				par.RecStage AS RecStage,
				ptar.RecStatus AS PokerTranAgentRollStatus,
				(CASE WHEN pt.OwnerAgentCodeIn=ptar.AgentCodeIn THEN 'Y' ELSE 'N' END) AS IsOwner,
				pa.ProfilePic AS ProfilePic,
				'N' AS IsInvited,
				pl.RecLevel AS RecLevel,
				pl.RecExp AS RecExp,
				pel.FromExp AS FromExp,
				pel.ToExp AS ToExp,
				NULL AS JoinedAt,
				ptar.UpdDT AS UpdateAt,
				ptar.CustNickName,
				'' AS CustPhoto,
				0 AS PokerReserveRID,
				pa.IsActivateAgent AS IsAgent,
				ptar.CrtTimestamp,
				ptar.RowID AS PokerTranAgentRollRid
		FROM dbo.PokerTranAgentRoll ptar
		--INNER JOIN cteLatestPtar lptar ON lptar.AgentCodeIn = ptar.AgentCodeIn AND lptar.LastUpdate = ptar.UpdDT
		INNER JOIN dbo.PokerTran pt ON pt.RowID=ptar.PokerTranRID
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ptar.AgentCodeIn
		INNER JOIN dbo.PokerAgent pa ON pa.AgentCodeIn = ptar.AgentCodeIn OR (ptar.AgentCodeIn = CAST(pa.RowID AS VARCHAR(14))AND pa.AgentCodeIn='')
		LEFT JOIN dbo.PokerAgentRoll par ON par.RowID = ptar.PokerAgentRollRID
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = ptar.AgentCodeIn
		LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel = pl.RecLevel
		WHERE	(ptar.PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0) = 0) AND
				--(ISNULL(@pPokerAgentRID, 0) = 0 OR ptar.AgentCodeIn = @sAgentCodeIn OR ptar.AgentCodeIn=CAST(@pPokerAgentRID AS VARCHAR(max))) AND 
				ptar.RecStatus = 'A'
		UNION
		SELECT	pr.PokerTranRID AS PokerTranRID,
				pa.RowID AS PokerAgentRID,
				pr.AgentCodeIn AS AgentCodeIn,
				ma.wAgentCode_Display AS AgentCodeDisplay,
				ma.wCName AS AgentCName,
				ma.wNickName AS AgentNickName,
				ISNULL(pa.PokerNickName, '') AS PokerNickName,
				ISNULL(par.RecStatus, pr.RecStatus) AS RecStatus,
				ISNULL(par.RecStage, pr.RecStage) AS RecStage,	
				'' AS PokerTranAgentRollStatus,
				(CASE WHEN pt.OwnerAgentCodeIn=pr.AgentCodeIn THEN 'Y' ELSE 'N' END) AS IsOwner,
				pa.ProfilePic AS ProfilePic,
				(CASE WHEN pr.RecStage = 'INVITE' THEN 'Y' ELSE 'N' END) AS IsInvited,
				pl.RecLevel AS RecLevel,
				pl.RecExp AS RecExp,
				pel.FromExp AS FromExp,
				pel.ToExp AS ToExp,
				pr.ReservedDT,
				pr.UpdDT AS UpdateAt,
				pr.CustNickName,
				pr.CustPhoto,
				pr.RowID AS PokerReserveRID,
				pa.IsActivateAgent AS IsAgent,
				pr.CrtTimestamp,
				0  AS PokerTranAgentRollRid
		FROM dbo.PokerReserve pr
	--	INNER JOIN cteLatestPr lpr ON lpr.AgentCodeIn = pr.AgentCodeIn AND lpr.LastUpdate = pr.UpdDT
		INNER JOIN dbo.PokerTran pt ON pt.RowID=pr.PokerTranRID
		left JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pr.AgentCodeIn
		INNER JOIN dbo.PokerAgent pa ON pa.AgentCodeIn = pr.AgentCodeIn OR (pr.AgentCodeIn = CAST(pa.RowID AS VARCHAR(14)) AND pa.AgentCodeIn='')
		LEFT JOIN dbo.PokerAgentRoll par ON par.RowID = pr.PokerAgentRollRID AND par.AgentCodeIn = pr.AgentCodeIn
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pr.AgentCodeIn
		LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel = pl.RecLevel
		WHERE	(pr.PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0) = 0) AND
				--(ISNULL(@pPokerAgentRID, 0) = 0 OR pr.AgentCodeIn = @sAgentCodeIn OR pr.AgentCodeIn=CAST(@pPokerAgentRID AS VARCHAR(max))) AND 
				pr.RecStatus = 'A' or (PR.RecStage='ACTIVE' AND pr.RecStatus='T')
	),
	cteLastUpd AS (
		SELECT	AgentCodeIn,
				MAX(UpdateAt) AS LastUpdate
		FROM cteCombin
		WHERE PokerTranRID = @pPokerTranRID
		GROUP BY AgentCodeIn
	)

	INSERT INTO #tmpRtn
	(
	    PokerTranRID,
	    PokerAgentRID,
	    AgentCodeIn,
	    AgentCodeDisplay,
	    AgentCName,
	    AgentNickName,
	    PokerNickName,
	    CustNickName,
	    CustPhoto,
	    RecStage,
	    RecStatus,
	    PokerTranAgentRollStatus,
	    IsOwner,
	    ProfilePic,
	    IsInvited,
	    RecLevel,
	    RecExp,
	    FromExp,
	    ToExp,
	    JoinedAt,
	    PokerReserveRID,
	    IsAgent,
	    CrtTimestamp,
	    PokerTranAgentRollRid
	)	
	SELECT	cte.PokerTranRID,
			cte.PokerAgentRID,
			cte.AgentCodeIn,
			cte.AgentCodeDisplay,
			cte.AgentCName,
			cte.AgentNickName,
			cte.PokerNickName,
			cte.CustNickName,
			cte.CustPhoto,
			cte.RecStage,
			cte.RecStatus,
			cte.PokerTranAgentRollStatus,
			cte.IsOwner,
			cte.ProfilePic,
			cte.IsInvited,
			cte.RecLevel,
			cte.RecExp,
			cte.FromExp,
			cte.ToExp,
			cte.JoinedAt,
			cte.PokerReserveRID,
			cte.IsAgent,
			cte.CrtTimestamp,
			cte.PokerTranAgentRollRid
	FROM cteCombin cte
--	INNER JOIN cteLastUpd clu ON clu.AgentCodeIn = cte.AgentCodeIn AND cte.UpdateAt = clu.LastUpdate
	WHERE cte.PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID, 0)=0
	
	SELECT PokerTranRID,
			PokerAgentRID,
           AgentCodeIn,
           AgentCodeDisplay,
           AgentCName,
           AgentNickName,
           PokerNickName,
		   CustNickName,
		   CustPhoto,
           RecStage,
		   RecStatus,
           PokerTranAgentRollStatus,
           IsOwner,
           ProfilePic,
           IsInvited,
           RecLevel,
           RecExp,
           FromExp,
           ToExp,
           JoinedAt,
		   PokerReserveRID,
		   IsAgent,
		   CrtTimestamp,
		   PokerTranAgentRollRid
	FROM #tmpRtn
	ORDER BY PokerTranRID, AgentCodeIn


	    IF OBJECT_ID('tempdb..#tmpRtn') IS NOT NULL
        DROP TABLE #tmpRtn;
END
GO
