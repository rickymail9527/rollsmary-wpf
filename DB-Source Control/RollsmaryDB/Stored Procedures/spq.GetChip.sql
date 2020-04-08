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
		WHERE (wCompNo = @pCompNo
			OR @pCompNo = 0)
			--AND (wCageCodeIn = @pCageCodeIn
			--OR @pCageCodeIn = ''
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
	ORDER BY wChipCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END



GO
