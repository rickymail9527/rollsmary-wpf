SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentLevel_PitPad] 
	@pAgentCodeIn VARCHAR(14)
	, @sYearMth VARCHAR(6)	-- N = 相關戶口 | Y = 其他戶口
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--exec [spq].[GetAgentLevel_PitPad] '1000010180', '201806'

	SELECT ma.wAgentCode_Old, mal.* FROM dbo.mAgentLevel mal
	INNER JOIN dbo.mAgent ma
	 ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE mal.wAgentCodeIn = @pAgentCodeIn
	AND mal.wEffectYearMth <= @sYearMth
	AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)
	ORDER BY mal.wAgentLevel

END
GO
