SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckForeignTourNo]
	@pAgentCodeIn varchar(14),
	@pLocation varchar(15),
	@pForeignTourNo varchar(20)
AS
BEGIN
	DECLARE @count INT;
	WITH cteAllForeignTran AS (
	   SELECT wGameSiteCode, wAgentCodeIn, wForeignTourNo FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT wGameSiteCode, wAgentCodeIn, wForeignTourNo FROM arch.vwForeignTran AS vft
	)
	SELECT @count = COUNT(*) 
	From cteAllForeignTran AS ot LEFT OUTER JOIN
         dbo.mLookUp AS lu ON lu.wType = 'F_GAMESITE' AND lu.wCode = ot.wGameSiteCode
	WHERE (ot.wAgentCodeIn = @pAgentCodeIn)
		AND ((lu.wParentCode = @pLocation) OR (lu.wCode = @pLocation))
		AND (ot.wForeignTourNo = @pForeignTourNo)

	RETURN @count;
END
GO
