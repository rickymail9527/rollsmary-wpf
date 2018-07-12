SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMAgentPhoto]
(
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN
	;WITH cteData AS (
		SELECT ap.RowID, ap.wCompNo, ap.wPhoto, ap.wIDCopy, ap.wPassport, ap.wAppForm, ap.wSignature, ap.wUpdBy, ap.wUpdDt, a.wAgentCode
		FROM mAgentPhoto ap
			 LEFT JOIN mAgent a ON ap.wAgentCodeIn = a.wAgentCodeIn
	), cteCnt AS (
		SELECT COUNT(RowID) AS wRecordCount FROM cteData
	)
	SELECT *
		FROM cteData cd, cteCnt cc
		ORDER BY cd.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END

GO
