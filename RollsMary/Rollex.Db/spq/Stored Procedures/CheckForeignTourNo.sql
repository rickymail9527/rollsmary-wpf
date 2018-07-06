CREATE PROCEDURE [spq].[CheckForeignTourNo]
	@pAgentCodeIn varchar(14),
	@pLocation varchar(15),
	@pForeignTourNo varchar(20)
AS
BEGIN
	DECLARE @count INT;
	SELECT @count = COUNT(*) 
	From eForeignTran AS ot LEFT OUTER JOIN
         dbo.mLookUp AS lu ON lu.wType = 'F_GAMESITE' AND lu.wCode = ot.wGameSiteCode
	WHERE (ot.wAgentCodeIn = @pAgentCodeIn)
		AND ((lu.wParentCode = @pLocation) OR (lu.wCode = @pLocation))
		AND (ot.wForeignTourNo = @pForeignTourNo)

	RETURN @count;
END
