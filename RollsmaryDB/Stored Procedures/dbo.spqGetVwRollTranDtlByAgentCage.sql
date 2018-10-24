SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetVwRollTranDtlByAgentCage]
(
	@pAgentCodeIn varchar(14) = '',
	@pCageCodeIn varchar(14) = '',
	@pYearMth varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dAgentCodeIn varchar(14);
	
	--SELECT * FROM vwRollTranDtl	WHERE wAgentCodeIn = @pAgentCodeIn AND wCageCodeIn = @pCageCodeIn AND wYearMth = @pYearMth;
	SELECT * FROM vwRollTranDtl	WHERE wAgentCodeIn = @pAgentCodeIn AND wCageCodeIn = @pCageCodeIn;
END



GO
