SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBPlayAgentProfileExt]
(
	/*
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		版面:B數-->B數管理
			 OP#24155,個人化設定Phase 1, [UI] B數設定
		
		Remark：- 封頂數 (放上封頂金額) - 最高佔成 (如果ON左，佢可以做最高佔成，閂左就唔俾, 吾洗比佢set數字...le個係帳房會睇的...) - 永遠偷食下線 (自動放個上線戶口係佔成 果條list)

		EXEC [spq].[GetBPlayAgentProfileExt] '1000050200'
	*/
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteUpLvlBPlaySecretPlay AS(
		SELECT 
			ma.wAgentCodeIn AS UpLvlAgentCodeIn, 
			ma.wAgentCode AS UpLvlAgentCode,
			ma.wCName AS UpLvlAgentCName,
			ma.wAgentCode_Display AS UpLvlAgentCode_Display,
			mal.wAgentLevel AS UpLvlAgentLevel
		FROM RollsMary.dbo.mAgentLevel mal WITH(NOLOCK)
		INNER JOIN RollsMary.dbo.mAgent ma ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.AgentProfileExt ape WITH(NOLOCK) ON ape.AgentCodeIn = mal.wLvlAgentCodeIn AND ape.IsBPlaySecretPlay = 'Y'
		WHERE mal.wAgentCodeIn = @pAgentCodeIn AND
			  mal.wType = 'AGENT' AND 
			  mal.wExpireYearMth = '' AND
			  mal.wLvlAgentCodeIn <> @pAgentCodeIn
	)
	SELECT ma.wAgentCodeIn AS AgentCodeIn, ISNULL(ape.BPlayMaxLimitMultiple,0) AS BPlayMaxLimitMultiple, ISNULL(ape.CanBPlayMaxRatio,'Y') AS CanBPlayMaxRatio,
		  culbpsp.UpLvlAgentCodeIn, culbpsp.UpLvlAgentCode, culbpsp.UpLvlAgentCName, culbpsp.UpLvlAgentCode_Display, culbpsp.UpLvlAgentLevel
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	LEFT JOIN dbo.AgentProfileExt ape WITH(NOLOCK) ON ape.AgentCodeIn = ma.wAgentCodeIn AND ape.RecStatus = 'A'
	LEFT JOIN cteUpLvlBPlaySecretPlay culbpsp ON 1 = 1
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	ORDER BY culbpsp.UpLvlAgentLevel
END
GO
