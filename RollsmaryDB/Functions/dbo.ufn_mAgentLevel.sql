SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[ufn_mAgentLevel](@dummy INT)
RETURNS @retTblMAgentLevel TABLE
(
    [RowID] [bigint] NOT NULL,
	[wAgentCodeIn] [varchar](14) NOT NULL,
	[wAgentLevel] [int] NOT NULL,
	[wLvlAgentCodeIn] [varchar](14) NOT NULL,
	[wType] [varchar](10) NULL,
	[wEffectYearMth] [varchar](6) NULL,
	[wExpireYearMth] [varchar](6) NULL,
	[wIsShareGrp] [varchar](1) NULL,
	[wShareLevel] [int] NULL,
	[wGroupHasCapital] [bit] NULL
)
AS
BEGIN
	INSERT INTO @retTblMAgentLevel
	SELECT *
	FROM   [dbo].[mAgentLevel];

	RETURN;
END


GO
