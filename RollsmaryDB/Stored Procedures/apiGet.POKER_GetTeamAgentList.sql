SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[POKER_GetTeamAgentList] 
(
	/*
		SUN POKER GetTeamAgentList

		exec [apiGet].[SUNPOKER_GetTeamAgentList] '1000010180'
	*/
	@pAgentCodeIn AS		VARCHAR(14)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    DECLARE @sCurYearMth varchar(6) = RIGHT(REPLICATE('0', 4) + CAST(YEAR(GETDATE()) as VARCHAR), 4) +
								      RIGHT(REPLICATE('0', 2) + CAST(MONTH(GETDATE()) as VARCHAR), 2)
	
    ;WITH cteTeamAgentIn AS(
		          SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn FROM dbo.mAgentLevel mal
	              INNER JOIN dbo.mAgent ma
	              ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	              WHERE mal.wEffectYearMth <= @sCurYearMth
                  AND
                  (
                      mal.wExpireYearMth = '' 
                      OR mal.wExpireYearMth >= @sCurYearMth
                  )
				  AND mal.wAgentLevel=3
				  AND mal.wLvlAgentCodeIn = @pAgentCodeIn
				  AND mal.wAgentCodeIn != mal.wLvlAgentCodeIn
			 )
	SELECT 
	       ma.wAgentCodeIn,
	       ma.wCName,
	       ma.wEName,
	       pa.PokerNickName,
		   ma.wAgentLevel
	FROM dbo.mAgent ma
	INNER JOIN cteTeamAgentIn ctai WITH(NOLOCK) ON ma.wAgentCodeIn = ctai.wAgentCodeIn
	INNER JOIN SUNERP.dbo.PokerAgent pa WITH(NOLOCK) ON pa.AgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wStatus='A' AND pa.IsActivatePoker='Y';
END;

GO
