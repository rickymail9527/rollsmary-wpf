SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckAgentIsCategoryInActiveWhiteList] (
	@pAgentCodeIn VARCHAR(14)
	/*
		版面: 戶口管理-->編輯/新增戶口
		exec [spq].[CheckAgentIsCategoryInActiveWhiteList] '1000013003'

		Remark:OP#33146-->2.加入"不活躍戶口" whitelist功能 (不會變不活躍的list),即是WhiteList不需要check
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT mac.RowID,mac.wType,mac.wValue
	FROM RollsMary.dbo.mAgentCategory mac WITH(NOLOCK)
	WHERE mac.wValue = @pAgentCodeIn AND
		  mac.wType = 'INACTIVE_WHITELST_ACC'
END

GO
