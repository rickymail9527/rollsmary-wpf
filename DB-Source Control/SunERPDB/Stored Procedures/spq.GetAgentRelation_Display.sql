SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentRelation_Display] 

	--exec [spq].[GetAgentRelation_Display] '1000010180', 'A'
	@pAgentCodeIn VARCHAR(14)
	, @pOtherAgent CHAR(1) = 'N'	-- N = 相關戶口 | Y = 其他戶口
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
			@sOtherAgent CHAR(1) = @pOtherAgent
	

	/*  
		CREATE TABLE @resultTable (
			AgentCodeIn varchar(14),
			AgentCode_Display nvarchar(30),
		    CName nvarchar(50)

		)
	*/
	;
	WITH cteAgentRelation AS (
	   SELECT wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus FROM RollsMary.dbo.eAgentRelation AS ear WHERE
			ear.wAgentCodeIn = @sAgentCodeIn
		AND
			ear.wStatus = 'A'  
		AND
			(
			@sOtherAgent = 'A'
			OR
			(@sOtherAgent = 'N' AND ear.wRelation = 'AGENT')
			OR
			(@sOtherAgent = 'Y' AND ear.wRelation != 'AGENT'))   
	), cteSys_RelateAgent AS(
		SELECT CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn
			,ag_Relate.wAgentCode
			,ag_Relate.wAgentCode_Display
			,wRelation = 'AGENT'
			,ag.wCName
		FROM RollsMary.dbo.mAgent ag
		INNER JOIN RollsMary.dbo.mAgent ag_Relate
			ON ag.wAgentCodeIn != ag_Relate.wAgentCodeIn
				AND ag.wCName = ag_Relate.wCName
				AND (
					ag.wIDNo = ag_Relate.wIDNo
					OR ag.wBirthDate = ag_Relate.wBirthDate
					)
				AND (ag_Relate.wUpLvlAgentCodeIn != ag.wAgentCodeIn)
		INNER JOIN RollsMary.dbo.mAgent ag_Relate_Agent
			ON ag_Relate.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn 
		WHERE ag.wAgentCodeIn = @sAgentCodeIn
		AND @sOtherAgent = 'N'
		AND ag_Relate.wStatus != 'T'
		--如果唔係AGENT 要CHECK 對應AGENT 係咪停用
		AND (ag_Relate_Agent.wStatus != 'T' OR ag_Relate.wType = 'AGENT')
	), cteUsr_RelateAgent AS(
		SELECT ag.wAgentCodeIn AS AgentCodeIn
			,ag.wAgentCode AS AgentCode
			,ag.wAgentCode_Display AS AgentCode_Display
			,ar.wRelation AS Relation
			,ag.wCName AS CName
		FROM cteAgentRelation ar
		INNER JOIN RollsMary.dbo.mAgent ag
			ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mAgent arag
			ON ar.wAgentCodeIn = arag.wAgentCodeIn
		WHERE
			ag.wStatus != 'T'
		AND
			arag.wStatus != 'T'
		
		UNION ALL
		SELECT * FROM cteSys_RelateAgent      
	),cte_RelateAgent AS(
		SELECT *
		FROM cteUsr_RelateAgent
		GROUP BY AgentCodeIn 
			,AgentCode
			,AgentCode_Display
			,Relation
			,CName
	)
	select 
		AgentCodeIn, 
		CName, 
		AgentCode_Display
	 
	FROM cte_RelateAgent
	

END
GO
