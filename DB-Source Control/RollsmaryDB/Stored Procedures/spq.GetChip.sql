SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetChip] (
	@pCompNo INT,
	--@pCageCodeIn varchar(14),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sCompNo INT = @pCompNo,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	WITH cteData
	AS (
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wChipCode,
			wCName,
			wEName,
			wStatus,
			wTerminateDate,
			wUpdBy,
			wUpdDt,
			wCurrCodeRelate,
			wSecretPlayGrpChip,
			wRollingRounding
		FROM mChip
		WHERE (wCompNo = @sCompNo
			OR @sCompNo = 0)
			--AND (wCageCodeIn = @sCageCodeIn
			--OR @sCageCodeIn = ''
			--)
			AND wStatus = 'A'
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wChipCode OFFSET @sPageSize * (@sPageNum - 1) ROWS

	FETCH NEXT @sPageSize ROWS ONLY
END




GO
