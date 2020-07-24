SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBlackListImportList] (
	/*
	   版面：黑名單管理-黑名單匯入 OP#35169  新增黑名單匯入功能
	   2020-06-09 CREATE SP

	   exec [spq].[GetBlackListImportList]  '',1,20
	 */
	@pBatchNo VARCHAR(20),
    @pPageNum 	INT,
    @pPageSize 	INT
)
AS
BEGIN
    SET NOCOUNT ON;
	-------------------CREATE TABLE--------------------
    WITH cteData AS
    (
	   SELECT
		  bli.RowID,
		  bli.CrtTimestamp,
		  mu.wCName AS wUpdByCName,
		  bli.BatchNo,
		  bli.TotalImportData,	
		  bli.TotalClearData
	   FROM dbo.BlackListImport AS bli
	   LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = bli.UpdBy
	   WHERE ( ISNULL(@pBatchNo, '') = ''OR bli.BatchNo LIKE '%' + ISNULL(@pBatchNo,'') + '%')
	
	),
	    cteCnt AS
    (
	   SELECT COUNT(1) AS wRecordCount FROM cteData cd
    )
    SELECT *
    FROM cteData cd,
	    cteCnt cc
    ORDER BY  cd.CrtTimestamp DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;



GO
