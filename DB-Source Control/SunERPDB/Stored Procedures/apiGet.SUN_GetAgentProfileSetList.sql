SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileSetList]
(
        /*
	******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
	5. Get Agent Profile Set List 下線戶口設定列表
	取得下線戶口設定列表件(zeplin:Taro-個人化設定-下線戶口設定)

	exec [apiGet].[SUN_GetAgentProfileSetList] '1000010180'
*/
        @pLvlAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    --注:API的useDefaultSet與db Field的值概念有區別:
    --API:  | useDefaultSet | string | 下線預設條件 Y/N, Y用上線的預設,  N個人(即下線自己設置) |
    --db: AgentProfileOthers.UseDefaultSet 下線預設條件Y/N(Y代理預設給下線,  N上線設置給自己)

    SELECT ma.wAgentCodeIn AS AgentCodeIn,
           ma.wAgentCode AS AgentCode,
           ma.wCName AS AgentCName,
           CASE WHEN apo.RowID IS NOT NULL THEN 'N'
                ELSE 'Y'
           END AS UseDefaultSet
    FROM   RollsMary.dbo.mAgent ma
           LEFT JOIN
           dbo.AgentProfileOthers apo ON ma.wAgentCodeIn = apo.AgentCodeIn
                                         AND apo.RecStatus = 'A'
                                         AND apo.UseDefaultSet = 'N'
			WHERE ma.wUpLvlAgentCodeIn = @pLvlAgentCodeIn AND  ma.wType = 'AGENT' AND ma.wStatus = 'A'

END;
GO
