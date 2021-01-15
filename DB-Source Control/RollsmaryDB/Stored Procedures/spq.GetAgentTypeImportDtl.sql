SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTypeImportDtl] (
    @pBatchNo		VARCHAR(30),
    @pAgentCodeIn	VARCHAR(14),
    @pAgentType_New VARCHAR(15),
    @pPageNum AS	INT,
    @pPageSize AS	INT
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteData AS
    (
	   SELECT
		  eati.RowID,
		  eati.wAgentCodeIn,
		  eati.wAgentCode_Old,
		  eati.wCName,
		  eati.wAgentType_Org,
		  eati.wAgentType_New,
		  eati.wUpdDt,
		  eati.wUpdBy,
		  eati.wBatchNo,
		  mu.wCName AS wUsrCName
	   FROM dbo.eAgentTypeImport AS eati
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = eati.wUpdBy
	   WHERE (   ISNULL(@pBatchNo, '') = ''
			   OR @pBatchNo = eati.wBatchNo
		    )
		    AND (	  ISNULL(@pAgentCodeIn, '') = ''
				  OR @pAgentCodeIn = eati.wAgentCodeIn
			   )
		    AND (	  ISNULL(@pAgentType_New, '') = ''
				  OR @pAgentType_New = eati.wAgentType_New
			   )
	   UNION ALL
	   SELECT
		  eati.RowID,
		  eati.wAgentCodeIn,
		  eati.wAgentCode_Old,
		  eati.wCName,
		  eati.wAgentType_Org,
		  eati.wAgentType_New,
		  eati.wUpdDt,
		  eati.wUpdBy,
		  eati.wBatchNo,
		  mu.wCName AS wUsrCName
	   FROM arch.vwAgentTypeImport AS eati
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = eati.wUpdBy
	   WHERE (   ISNULL(@pBatchNo, '') = ''
			   OR @pBatchNo = eati.wBatchNo
		    )
		    AND (	  ISNULL(@pAgentCodeIn, '') = ''
				  OR @pAgentCodeIn = eati.wAgentCodeIn
			   )
		    AND (	  ISNULL(@pAgentType_New, '') = ''
				  OR @pAgentType_New = eati.wAgentType_New
			   )
    ),
	    cteCnt AS
    (
	   SELECT COUNT(1) AS wRecordCount FROM cteData cd
    )
    SELECT *
    FROM cteData cd,
	    cteCnt cc
    ORDER BY cd.wBatchNo DESC, cd.wAgentCodeIn OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;



GO
