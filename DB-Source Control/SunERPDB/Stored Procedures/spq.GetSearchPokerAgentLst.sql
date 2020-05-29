SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSearchPokerAgentLst]
   (
		@pPokerAgentRID BIGINT,
		@pPokerNickName NVARCHAR(50),
		@pIsAgent CHAR(1),
		@pLanguage VARCHAR(10) = 'zh-TW',
		@pPageSize INT,
		@pPageNo INT,
		@pSort VARCHAR(200)
    )
AS 
    BEGIN


	;WITH cte_countTotal AS (
		SELECT COUNT(*) TotalPokerAgent
		FROM dbo.PokerAgent
		WHERE (PokerNickName LIKE '%' + @pPokerNickName + '%' OR ISNULL(@pPokerNickName, '')='')
		AND (IsActivatePoker = @pIsAgent OR ISNULL(@pIsAgent, '') = '')
		AND (RowID = @pPokerAgentRID OR ISNULL(@pPokerAgentRID, 0)=0)
	),
	 cteAgentLevel AS(
		SELECT DISTINCT al.wLvlAgentCodeIn ,al.wAgentLevel AS AgentLevel 
		FROM RollsMary.dbo.mAgentLevel al
	)
		SELECT pa.RowID,			
			   CASE WHEN ISNULL(pa.AgentCodeIn,'')='' THEN pa.RowID ELSE  pa.AgentCodeIn end AS AgentCodeIn,
		       ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
			   ISNULL( ma.wCName,'') AS Agent_CName,
			   ISNULL( ma.wEName,'') AS Agent_EName,
			   ISNULL(ma.wNickName,'') AS AgentNickName,
			   pa.PokerNickName,
			   pa.IsActivatePoker,
			   pa.IsInsurePoker,
			   pa.IsPokerMNotic,
			   pa.ExcludePokerComm,
			   pa.PokerShowWinPercent,
			   pa.ProfilePic,
			   pa.PreferLang,
			   pa.ChatID,
			   pa.ChatPW,
			   pa.ChatToken,
			   pa.ChatAuth,
		       pa.IsActivateAgent,
			   pa.UserId,
			   pa.Password,
			   pa.Tel,
			   pa.PassportName,
			   pa.PassportId,
			   pa.BirthDate,
			   mu.wCName AS CName,
			   pa.UpdDT,
			   ma.wCreateDate AS CreateDate,
			   ISNULL(pl.RecExp, 0) AS RecExp,
			   ISNULL(pl.RecLevel, 0) AS RecLevel,
			   ISNULL(pl.Ranking,0) AS Ranking,
			   ISNULL(pl.RowID, 0) AS PokerLevelRID,
			   ISNULL(pel.FromExp,0) AS FromExp,
			   ISNULL(pel.ToExp,0) AS ToExp,
			   pa.PokerShowWinPercent,
			   cteal.AgentLevel,
			   ma.wAgentCode AS AgentCode,
			   ISNULL(pl.TotalGame, 0) AS TotalGame,
			   ISNULL(pl.TotalCompetition, 0) AS TotalCompetition,
			   ISNULL(pl.TotalWin, 0) AS TotalWin,
			   pa.RecStatus,
			   pa.CrtTimestamp,
			   total.TotalPokerAgent
	FROM cte_countTotal total, dbo.PokerAgent pa
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pa.AgentCodeIn 
	LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pa.AgentCodeIn
	LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)
	LEFT JOIN RollsMary.dbo.mUsr mu ON pa.UpdBy = mu.RowID 
	LEFT JOIN cteAgentLevel cteal ON cteal.wLvlAgentCodeIn = pa.AgentCodeIn
	WHERE (pa.PokerNickName LIKE '%' + @pPokerNickName + '%' OR ISNULL(@pPokerNickName, '')='')
		AND (pa.IsActivatePoker = @pIsAgent OR ISNULL(@pIsAgent, '') = '')
		AND (pa.RowID = @pPokerAgentRID OR ISNULL(@pPokerAgentRID, 0)=0)
	ORDER BY CASE WHEN CHARINDEX('|CreateDate_DESC|', @pSort) = 1
				THEN ma.wCreateDate END DESC,
			CASE WHEN CHARINDEX('|CreateDate|', @pSort) = 1
				THEN ma.wCreateDate END,
			CASE WHEN CHARINDEX('|PokerNickName_DESC|', @pSort) = 1
				THEN pa.PokerNickName END DESC,
			CASE WHEN CHARINDEX('|PokerNickName|', @pSort) = 1
				THEN pa.PokerNickName END,
			CASE WHEN CHARINDEX('|CreateDate_DESC|', @pSort) > 1
				THEN ma.wCreateDate END DESC,
			CASE WHEN CHARINDEX('|CreateDate|', @pSort) > 1
				THEN ma.wCreateDate END,
			CASE WHEN CHARINDEX('|PokerNickName_DESC|', @pSort) > 1
				THEN pa.PokerNickName END DESC,
			CASE WHEN CHARINDEX('|PokerNickName|', @pSort) > 1
				THEN pa.PokerNickName END
	OFFSET @pPageNo * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY OPTION  ( RECOMPILE );

    END;				

GO
