SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTypeImportList] (
    @pPageNum AS  INT,
    @pPageSize AS INT
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteData AS
    (
	   SELECT DISTINCT
		  eati.wUpdDt,
		  eati.wUpdBy,
		  mu.wCName AS wUsrCName,
		  eati.wBatchNo
	   FROM dbo.eAgentTypeImport AS eati
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = eati.wUpdBy
	   UNION ALL
	   SELECT DISTINCT
		  eati.wUpdDt,
		  eati.wUpdBy,
		  mu.wCName AS wUsrCName,
		  eati.wBatchNo
	   FROM arch.vwAgentTypeImport AS eati
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = eati.wUpdBy
    ),
	    cteCnt AS
    (
	   SELECT COUNT(1) AS wRecordCount FROM cteData cd
    )
    SELECT *
    FROM cteData cd,
	    cteCnt cc
    ORDER BY cd.wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;


GO
