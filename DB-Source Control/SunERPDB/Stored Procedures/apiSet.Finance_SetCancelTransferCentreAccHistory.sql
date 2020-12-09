SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetCancelTransferCentreAccHistory]
(
/*
	Finance App
	8.7 Set Cancel Transfer Centre Account History 轉帳-刪除戶口歷史

	EXEC [apiSet].[Finance_SetCancelTransferCentreAccHistory]  '10000000015819',  '1000010291', 0, ''
*/
	@pAgentCodeIn		VARCHAR(14),
	@pToAgentCodeIn		VARCHAR(14),

	@pErrCode			INT = 0 OUTPUT ,
	@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn,
			@sToAgentCodeIn		VARCHAR(14) = @pToAgentCodeIn;

	SET @pErrCode = 0;
	SET @pErrMsg = '';

	-- Agent checking AgentCodeIn exist
	IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn) < 1
	BEGIN
		SET @pErrCode = 4004;
		SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
		RAISERROR(@pErrMsg,16,1);
	END	

	ELSE IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sToAgentCodeIn) < 1
	BEGIN
		SET @pErrCode = 4004;
		SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
		RAISERROR(@pErrMsg,16,1);
	END	

	ELSE IF (SELECT COUNT(fatdh.RowID) FROM [SUNERP].[dbo].[FinanceAppsTransferDtlHist] fatdh WHERE fatdh.AgentCodeIn = @sAgentCodeIn AND fatdh.ToAgentCodeIn = @sToAgentCodeIn) < 1
	BEGIN
		SET @pErrCode = 1006;
		SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
		RAISERROR(@pErrMsg,16,1);
	END	



	UPDATE  [SUNERP].[dbo].[FinanceAppsTransferDtlHist]  
	SET DisplayStatus = 'T'
	WHERE  AgentCodeIn = @sAgentCodeIn AND ToAgentCodeIn = @sToAgentCodeIn

	/* Return */
	SELECT * 
	FROM [SUNERP].[dbo].[FinanceAppsTransferDtlHist] 
	WHERE  AgentCodeIn = @sAgentCodeIn AND ToAgentCodeIn = @sToAgentCodeIn

END



GO
