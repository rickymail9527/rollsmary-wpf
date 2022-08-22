SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAccTypeLog]
(
/*
	SUNERP-7059 OP#35351, [新會籍] 在編輯資訊內計算會籍/轉換身份需要在新查易內新增記錄

	exec SUNERP.spq.[GetAgentAccTypeLog] '',1,'Y','', null, null, '202102'

	exec SUNERP.spq.[GetAgentAccTypeLog] '10000000015857',1,null,null, null, null, '202002'


*/
	@pAgentCodeIn		VARCHAR(14),
	@pTop				INT = 1,
	@pHasUpdate			CHAR(1) = '',	--Y/N/''
	@pUpdDataAction     VARCHAR(50) = '',
	@pFromDT			DATETIME2(7) = '1900-01-01',
	@pToDT				DATETIME2(7) = '9999-12-31',
	@pYearMth			VARCHAR(6) = ''
)
AS
BEGIN
	SELECT TOP(@pTop) 
			FORMAT(aatl.CrtTimestamp,'yyyyMM') AS wYearMth, 
			* 
	FROM SUNERP.dbo.AgentAccTypeLog aatl 
	WHERE (aatl.HasUpdate = @pHasUpdate OR ISNULL(@pHasUpdate,'') = '') 
		AND (aatl.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') 
		AND (aatl.UpdDataAction = @pUpdDataAction OR ISNULL(@pUpdDataAction,'') = '') 
		AND	(ISNULL(@pFromDT, '') = '' OR  @pFromDT <= aatl.CrtTimestamp) 
		AND (ISNULL(@pToDT, '') = '' OR @pToDT >= aatl.CrtTimestamp) 
		AND (FORMAT(aatl.CrtTimestamp,'yyyyMM') = @pYearMth OR @pYearMth ='')
	ORDER BY aatl.CrtTimestamp desc
END
GO
