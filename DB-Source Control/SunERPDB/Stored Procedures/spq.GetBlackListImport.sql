SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBlackListImport] (
	/*
	   版面：黑名單管理-黑名單匯入 OP#35169  新增黑名單匯入功能
	   2020-04-23 CREATE SP
	   2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)

	   exec [spq].[GetBlackListImport]  '','','',1,20
	 */
	@pBatchNo VARCHAR(20),
    @pBlackListName	NVARCHAR(50),
    @pIDNo	  VARCHAR(100),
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
		  bli.TotalClearData,
		  bl.BlackListName,
		  bl.BlackListTransliterate,
		  bl.Nationality,
		  bl.IDTypeName,
		  bl.IDNo,
		  bl.BlackListType,
		  mc.wCName As wCompCName,
		  bl.ProhibitEndDate,
		  bl.Remark
	   FROM dbo.BlackListImport AS bli
	   INNER JOIN dbo.BlackList bl ON bl.BatchNo = bli.BatchNo
	   LEFT OUTER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = bl.BlackListCompNo
	   LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = bli.UpdBy
	   WHERE ( ISNULL(@pBatchNo, '') = ''OR bli.BatchNo LIKE '%' + ISNULL(@pBatchNo,'') + '%')  
	         AND ( ISNULL(@pBlackListName,'') = ''  OR  bl.BlackListName LIKE '%' + ISNULL(@pBlackListName,'') + '%') 
			 AND ( ISNULL(@pIDNo, '') = '' OR bl.IDNo LIKE '%' + ISNULL(@pIDNo, '') + '%' )
	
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

