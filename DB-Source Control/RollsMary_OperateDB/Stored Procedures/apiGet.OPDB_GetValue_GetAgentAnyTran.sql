SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetValue_GetAgentAnyTran]
(
    /*
	版面：用戶管理 -- 編輯戶口
	Remark: RollsMary的 GetAgentAnyTran 訪問 RollsMary_Operate時用的
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pOtherCnt AS INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
    SET @pOtherCnt = 0;
	;WITH TmpOperate AS (
			SELECT COUNT(*) AS wCount FROM eOperateTranDtl WHERE wAgentCodeIn = @pAgentCodeIn Or wIntroducer = @pAgentCodeIn
		)
	SELECT @pOtherCnt = @pOtherCnt + ISNULL(wCount,0) FROM TmpOperate

END

GO
