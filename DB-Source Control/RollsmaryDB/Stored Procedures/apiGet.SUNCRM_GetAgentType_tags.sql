SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentType_tags] (
    /*
		SUN CRM 1.2.3 GetAgentType_tags

		EXEC [apiGet].[SUNCRM_GetAgentType_tags] '1000010180'
	*/
    @pAgentCodeIn AS VARCHAR(14),
	@pType varchar(10) = 'ALL'
)
AS
BEGIN

    --DECLARE	@sAgentTypeLable TABLE (
    --	 [wAgentCodeIn] VARCHAR(14),
    --	 [wLabel] NVARCHAR(20),
    --	 [wSeq] INT,
    --	 [wColorA] VARCHAR(20),
    --	 [wColorB] VARCHAR(20),
    --	 [wTitle] NVARCHAR(100),
    --	 [wTextColor] VARCHAR(20)
    --	);

    --INSERT INTO @sAgentTypeLable
    --		( wAgentCodeIn,
    --		  wLabel,
    --		  wSeq,
    --		  wColorA,
    --		  wColorB,
    --		  wTitle,
    --		  wTextColor )
    --EXEC spq.GetAgentTypeLabel @pAgentCodeIn = @pAgentCodeIn, -- varchar(14)
    --	@pType = 'CRM' -- varchar(20)

    DECLARE @sAgentTypeLable TABLE (
	   wLabel	    VARCHAR(30),
	   wSeq	    INT,
	   wColorA    VARCHAR(20),
	   wColorB    VARCHAR(20),
	   wTitle	    NVARCHAR(100),
	   wTextColor VARCHAR(20)
    );

	IF (@pType = 'ALL') 
	BEGIN
		INSERT INTO @sAgentTypeLable (	  wLabel,
								  wSeq,
								  wColorA,
								  wColorB,
								  wTitle,
								  wTextColor
							   )
		EXEC [spq].[GetAgentLabel_MD] @pAgentCodeIn, 'CRMBAR_AGENTTYPE', 'zh-TW';
	END
	ELSE
	BEGIN
		INSERT INTO @sAgentTypeLable (	  wLabel,
								  wSeq,
								  wColorA,
								  wColorB,
								  wTitle,
								  wTextColor
							   )
		EXEC [spq].[GetAgentLabel_MD] @pAgentCodeIn, 'AGENT_TOP_CRM_BAR', 'zh-TW';
	END
	;WITH cteAgentIdentityRemark AS (
		SELECT ai.wType AS wLabel, ai.wRemark  FROM 
			dbo.mAgentIdentity AS ai WHERE	 ai.wAgentCodeIn = @pAgentCodeIn  AND ai.wValue = 'Y' AND  ISNULL(ai.wRemark,'') <> ''
	)
    SELECT satl.wTitle AS wTitle, satl.wTextColor AS wTextColor, satl.wColorA AS wBGColor,air.wRemark
		FROM @sAgentTypeLable AS satl LEFT OUTER JOIN
			 cteAgentIdentityRemark AS air ON air.wLabel = satl.wLabel
			

END;

GO
