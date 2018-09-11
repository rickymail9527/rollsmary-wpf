SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGameType]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--SELECT RowID,wCName,wName,wStatus,wCreateTime,wUpdDt,wUpdBy
	--FROM dbo.mGame game WHERE game.wStatus = 'A'
		SELECT wSeqNo AS RowID,wTitle AS wCName,wCode AS wName,wActive AS wStatus,wUpdDt AS wCreateTime,wUpdDt,wUpdBy
		FROM dbo.mLookUp WHERE wType = 'GameType' AND wActive = 'Y' ORDER BY wSeqNo
END

GO
