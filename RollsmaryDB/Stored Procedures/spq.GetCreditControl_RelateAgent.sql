SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCreditControl_RelateAgent] @pAgentCodeIn VARCHAR(14)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ag_Relate.wAgentCodeIn
		,ag_Relate.wAgentCode
		,ag_Relate.wAgentCode_Display
	FROM mAgent ag
	INNER JOIN mAgent ag_Relate
		ON ag.wAgentCodeIn != ag_Relate.wAgentCodeIn
			AND ag.wCName = ag_Relate.wCName
			AND (
				ag.wIDNo = ag_Relate.wIDNo
				OR ag.wBirthDate = ag_Relate.wBirthDate
				)
	WHERE ag.wAgentCodeIn = @pAgentCodeIn
END
GO
