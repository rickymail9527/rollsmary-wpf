SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetJunket_ByRowID]
(
	@pRowID Bigint
)
AS
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT j.RowID, j.wCompNo,j.wJunketCode, j.wCName, j.wEName, j.wStatus,j.wUpdBy,j.wUpdDt
		FROM dbo.mJunket AS j
		WHERE j.RowID = @pRowID;
RETURN 0
GO
