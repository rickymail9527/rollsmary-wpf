SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBlackListImportDtl] 
(
	/*
	   版面：黑名單管理-黑名單匯入管理詳情 OP#35169  新增黑名單匯入功能
	   2020-06-09 CREATE SP

	   exec [spq].[GetBlackListImportDtl]  'BLK00064','','',1,20
	 */
	@pBatchNo	NVARCHAR(50),
    @pBlackListName	NVARCHAR(50),
    @pIDNo	  VARCHAR(100),
    @pPageNum 	INT = 1,
    @pPageSize 	INT = 20
)
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResultSet TABLE (
		RowID  BIGINT NOT NULL,
		CrtTimestamp DATETIME2(7) NOT NULL,
		UpdByCName NVARCHAR(30),
		BatchNo VARCHAR(14),
		TotalImportData INT,	
		TotalClearData INT,
		BlackListType VARCHAR(10),
		CompCName NVARCHAR(30),
		BlackListName NVARCHAR(50),
		BlackListTransliterate NVARCHAR(50) ,
		BirthDate DATE,
		IDTypeName NVARCHAR(30) ,
		IDNo VARCHAR(100) ,
		ProhibitEndDate DATE,
		Remark NVARCHAR(200),
		ImportType VARCHAR(20)
		)     
		SELECT * FROM @sResultSet; RETURN
	--*/
	---------end result set--------

	DECLARE  @sImportDataJson	NVARCHAR(MAX),
	         @sClearDataJson	NVARCHAR(MAX),
			 @sTotalImportData  INT ,
			 @sTotalClearData  INT ,
			 @sBatchNo   VARCHAR(14);

	-----Get Data-----
    SELECT @sImportDataJson =  bli.ImportData,
		@sClearDataJson = bli.ClearData,
		@sTotalImportData = bli.TotalImportData,
		@sTotalClearData = bli.TotalClearData,
		@sBatchNo = bli.BatchNo
    FROM dbo.BlackListImport AS bli  
    WHERE ( ISNULL(@pBatchNo, '') = '' OR bli.BatchNo LIKE '%' + ISNULL(@pBatchNo, '') + '%' )

	-------------------CREATE TABLE--------------------
	CREATE TABLE #sResultSet_BlackListImport (
		RowID  BIGINT,
		CrtTimestamp DATETIME2(7),
		UpdBy BIGINT,
		BatchNo VARCHAR(14),
		TotalImportData INT,	
		TotalClearData INT,
		BlackListType VARCHAR(10),
		BlackListCompNo INT,
		BlackListName NVARCHAR(50),
		BlackListTransliterate NVARCHAR(50) ,
		BirthDate DATE,
		IDTypeName NVARCHAR(30) ,
		IDNo VARCHAR(100) ,
		ProhibitEndDate DATE,
		Remark NVARCHAR(200),
		ImportType VARCHAR(20)     --IMPORT/CLEAR 
		)  
	-------------------CREATE TABLE END--------------------
	INSERT INTO #sResultSet_BlackListImport( RowID, CrtTimestamp,UpdBy, BatchNo, TotalImportData, TotalClearData, BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,ImportType)
			SELECT RowID, CrtTimestamp,UpdBy, @sBatchNo, @sTotalImportData, @sTotalClearData, BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,'IMPORT'
			FROM    
				OPENJSON(@sImportDataJson)		
			WITH (
				RowID  BIGINT,CrtTimestamp DATETIME2(7),UpdBy BIGINT,BatchNo VARCHAR(14),TotalImportData INT,	
				TotalClearData INT,BlackListType VARCHAR(10),BlackListCompNo INT,BlackListName NVARCHAR(50),BlackListTransliterate NVARCHAR(50),
				BirthDate DATE,IDTypeName NVARCHAR(30) ,IDNo VARCHAR(100) ,ProhibitEndDate DATE,Remark NVARCHAR(200),ImportType VARCHAR(20) 
				); 

	INSERT INTO #sResultSet_BlackListImport( RowID, CrtTimestamp,UpdBy, BatchNo, TotalImportData, TotalClearData, BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,ImportType)
			SELECT RowID, CrtTimestamp,UpdBy, @sBatchNo, @sTotalImportData, @sTotalClearData,  BlackListType,
				BlackListCompNo, BlackListName,BlackListTransliterate,BirthDate,IDTypeName,IDNo,ProhibitEndDate,Remark,'CLEAR'
			FROM    
				OPENJSON(@sClearDataJson)		
			WITH (
				RowID  BIGINT,CrtTimestamp DATETIME2(7),UpdBy BIGINT,BatchNo VARCHAR(14),TotalImportData INT,	
				TotalClearData INT,BlackListType VARCHAR(10),BlackListCompNo INT,BlackListName NVARCHAR(50),BlackListTransliterate NVARCHAR(50),
				BirthDate DATE,IDTypeName NVARCHAR(30) ,IDNo VARCHAR(100) ,ProhibitEndDate DATE,Remark NVARCHAR(200),ImportType VARCHAR(20) 
				 ); 

    ;WITH cteData AS
    (
		SELECT rbi.RowID, 
			rbi.CrtTimestamp,mu.wCName AS UpdByCName, rbi.BatchNo, rbi.TotalImportData, rbi.TotalClearData, rbi.BlackListType,
			mc.wCName As CompCName, rbi.BlackListName,rbi.BlackListTransliterate,rbi.BirthDate,rbi.IDTypeName,rbi.IDNo,
			rbi.ProhibitEndDate,rbi.Remark,rbi.ImportType
	    FROM  #sResultSet_BlackListImport  rbi
		LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = rbi.BlackListCompNo
		LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = rbi.UpdBy
		WHERE ( ISNULL(@pBlackListName,'') = ''  OR  rbi.BlackListName LIKE '%' + ISNULL(@pBlackListName,'') + '%') 
			 AND ( ISNULL(@pIDNo, '') = '' OR rbi.IDNo LIKE '%' + ISNULL(@pIDNo, '') + '%' )
	),
	    cteCnt AS
    (
	   SELECT COUNT(1) AS wRecordCount FROM cteData cd
    )
    SELECT *
    FROM cteData cd,
	    cteCnt cc
    ORDER BY  cd.CrtTimestamp DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;


    IF OBJECT_ID('tempdb..#sResultSet_BlackListImport') IS NOT NULL
	   DROP TABLE #sResultSet_BlackListImport; 
END;





GO

