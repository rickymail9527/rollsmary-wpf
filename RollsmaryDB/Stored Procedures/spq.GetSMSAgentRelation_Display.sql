SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetSMSAgentRelation_Display] 
	@pAgentCodeIn VARCHAR(14)
	, @pOtherAgent CHAR(1) = 'N'	-- N = 相關戶口 | Y = 其他戶口
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--exec [spq].[GetAgentRelation_Display] '1000010180', 'A'

	WITH cteAllAgentRelation AS (
	   SELECT wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus FROM dbo.eAgentRelation AS ear
	   UNION ALL
	   SELECT wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus FROM arch.vwAgentRelation AS vwar
	), cteSys_RelateAgent AS(
		SELECT CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn
			,ag_Relate.wAgentCode
			,ag_Relate.wAgentCode_Display
			,wRelation = 'AGENT'
		FROM mAgent ag
		INNER JOIN mAgent ag_Relate
			ON ag.wAgentCodeIn != ag_Relate.wAgentCodeIn
				AND ag.wCName = ag_Relate.wCName
				AND (
					ag.wIDNo = ag_Relate.wIDNo
					OR ag.wBirthDate = ag_Relate.wBirthDate
					)
				AND (ag_Relate.wUpLvlAgentCodeIn != ag.wAgentCodeIn)
		INNER JOIN mAgent ag_Relate_Agent
			ON ag_Relate.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn 
		WHERE ag.wAgentCodeIn = @pAgentCodeIn
		AND @pOtherAgent = 'N'
		AND ag_Relate.wStatus != 'T'
		--如果唔係AGENT 要CHECK 對應AGENT 係咪停用
		AND (ag_Relate_Agent.wStatus != 'T' OR ag_Relate.wType = 'AGENT')
	), cteUsr_RelateAgent AS(
		SELECT ag.wAgentCodeIn
			,ag.wAgentCode
			,ag.wAgentCode_Display
			,ar.wRelation
		FROM cteAllAgentRelation ar
		INNER JOIN dbo.mAgent ag
			ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN dbo.mAgent arag
			ON ar.wAgentCodeIn = arag.wAgentCodeIn
		WHERE
			ar.wAgentCodeIn = @pAgentCodeIn
		AND
			ar.wStatus = 'A'  
		AND
			ag.wStatus != 'T'
		AND
			arag.wStatus != 'T'
		AND
			(
			@pOtherAgent = 'A'
			OR
			(@pOtherAgent = 'N' AND ar.wRelation = 'AGENT')
			OR
			(@pOtherAgent = 'Y' AND ar.wRelation != 'AGENT'))   
		UNION ALL
		SELECT * FROM cteSys_RelateAgent      
	),cte_RelateAgent AS(
		SELECT *
		FROM cteUsr_RelateAgent
		GROUP BY wAgentCodeIn
			,wAgentCode
			,wAgentCode_Display
			,wRelation
	)
	
	SELECT * FROM cte_RelateAgent

END
GO
