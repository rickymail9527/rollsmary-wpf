SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[POKER_GetTeam] 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here 
	DECLARE @sCurYearMth varchar(6) = RIGHT(REPLICATE('0', 4) + CAST(YEAR(GETDATE()) as VARCHAR), 4) +
								      RIGHT(REPLICATE('0', 2) + CAST(MONTH(GETDATE()) as VARCHAR), 2)
	DECLARE @sPokerShareGrp nvarchar(20) = (SELECT wValue FROM dbo.mSysTable WHERE wItemCode='POKER_SHARE_GRP')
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
				  AND mal.wAgentLevel=2
				  AND ma.wShareGrp=@sPokerShareGrp
				  AND mal.wAgentCodeIn != mal.wLvlAgentCodeIn
			 )
    SELECT 
	      m.wAgentCodeIn AS wTeamAgentCodeIn,
	      m.wCName,
	      m.wEName,
	      ISNULL(pa.PokerNickName,'') AS wPokerNickName,
		  '' AS wPhoto
	FROM cteTeamAgentIn AS ctai
    INNER JOIN dbo.mAgent m ON ctai.wAgentCodeIn = m.wAgentCodeIn 
	left JOIN SUNERP.dbo.PokerAgent pa WITH(NOLOCK) ON pa.AgentCodeIn = m.wAgentCodeIn
    WHERE m.wAgentLevel =3 AND m.wStatus = 'A';

END;
GO
