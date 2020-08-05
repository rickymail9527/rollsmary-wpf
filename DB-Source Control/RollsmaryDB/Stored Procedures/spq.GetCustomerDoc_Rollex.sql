SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerDoc_Rollex]
(
/*
版面: Rollex舊版 取圖
2020-06-22 JIRA#SUNERP-1516  Rollex舊版去掉mCustomerPhoto改爲Rollsmary_Doc.dbo.eDocument

exec  [spq].[GetCustomerDoc_Rollex] 10085, 'M'
*/
	@pRefRid BIGINT,
	@pSizeType          VARCHAR(1) = 'O'
)
AS
BEGIN

SET @pSizeType = 'M' --因爲O太大， 臨時改爲M

/*dbml
	DECLARE @sRtn AS TABLE(
		[RowID] [BIGINT] NOT NULL,
		[wRefRid] [BIGINT] NOT NULL,
		[wPhoto] [VARBINARY](MAX) NULL,
		[wIDCopy] [VARBINARY](MAX) NULL,
		[wPassport] [VARBINARY](MAX) NULL,
		[wAppForm] [VARBINARY](MAX) NULL,
		[wUpdBy] [BIGINT] NULL,
		[wUpdDt] [DATETIME2](7) NULL,
		[wPhotoDt] [DATETIME2](7) NULL,
		[wIDCopyDt] [DATETIME2](7) NULL,
		[wPassportDt] [DATETIME2](7) NULL,
		[wAppFormDt] [DATETIME2](7) NULL,
		[wImportRid] [BIGINT] NULL
	);

	SELECT * FROM @sRtn
	--*/

     CREATE TABLE #sCustomerList (
		CustomerID BIGINT		
	 );

	CREATE TABLE  #sRtn (
		[RowID] [BIGINT] NOT NULL,
		[wRefRid] [BIGINT] NOT NULL,
		[wPhoto] [VARBINARY](MAX) NULL,
		[wIDCopy] [VARBINARY](MAX) NULL,
		[wPassport] [VARBINARY](MAX) NULL,
		[wAppForm] [VARBINARY](MAX) NULL,
		[wUpdBy] [BIGINT] NULL,
		[wUpdDt] [DATETIME2](7) NULL,
		[wPhotoDt] [DATETIME2](7) NULL,
		[wIDCopyDt] [DATETIME2](7) NULL,
		[wPassportDt] [DATETIME2](7) NULL,
		[wAppFormDt] [DATETIME2](7) NULL,
		[wImportRid] [BIGINT] NULL
	);

	CREATE TABLE #sDocument (
		RowID   BIGINT,
	    CustomerID BIGINT,
		wRefRID BIGINT,
		wType   VARCHAR(20),
		wFileData [VARBINARY](MAX) NULL,
		wUpdDt [DATETIME2](7) ,
		wUpdBy  BIGINT
	);

	--Get Param

	--IF @pCustomerList LIKE '%{%'
	--BEGIN
	--		INSERT INTO #sCustomerList(CustomerID)
	--			SELECT CustomerID
	--				FROM OPENJSON(@pCustomerList) 
	--				WITH(
	--					CustomerID BIGINT
	--				);

	--		--SELECT * FROM #sCustomerList;
	--END
	--ELSE
 --   BEGIN
	  INSERT INTO #sCustomerList(CustomerID)
			VALUES(@pRefRid -- CustomerID - bigint
			    )
	--END

	--先一次取出來，寫到臨時Table， 以提高讀取速度
	;WITH cteDocList AS (
		SELECT ed.RowID, mc.RowID AS CustomerID, ed.wRefRID,ed.wType, ed.wFileData,ed.wUpdDt,ed.wUpdBy,
			RANK() OVER(PARTITION BY mc.RowID , ed.wType, ed.wSizeType  ORDER BY ed.wUpdDt DESC,ed.RowID) AS DocRank 
		FROM #sCustomerList AS sal
		INNER JOIN RollsMary.dbo.mCustomer AS mc ON mc.RowID = sal.CustomerID
		INNER JOIN RollsMary_Doc.dbo.eDocument AS ed ON ed.wRefRID = mc.RowID
		WHERE ed.wRefTable = 'mCustomer' 
				AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION') AND ed.wSizeType = @pSizeType
				AND ed.wStatus = 'A'
	)
	INSERT INTO #sDocument(RowID, CustomerID,wRefRID, wType, wFileData, wUpdDt,wUpdBy)
	 SELECT RowID,CustomerID, wRefRID, wType, wFileData, wUpdDt,wUpdBy
		FROM cteDocList d
		WHERE d.DocRank = 1;--取最新的一條出來

	;WITH cteUpd AS ( --取Customer所有類型最新的日期
		SELECT ed.RowID, ed.CustomerID, ed.wUpdDt, ed.wUpdBy, RANK() OVER(PARTITION BY ed.CustomerID  ORDER BY ed.wUpdDt DESC,ed.RowID) AS UpdRank 
			FROM #sDocument ed
			
	),cteLastUpd AS (
		SELECT u.RowID, u.CustomerID, u.wUpdDt, u.wUpdBy
		FROM cteUpd u
		WHERE u.UpdRank = 1 --取Customer所有類型最新的日期
	),
	cteDocList AS (
		SELECT ISNULL(u.RowID, mc.RowID) AS RowID,u.CustomerID, cp.wFileData AS wPhoto, id.wFileData AS wIDCopy, pp.wFileData  AS wPassport, af.wFileData AS wAppForm, 
			cp.wUpdDt AS wPhotoDt, id.wUpdDt AS wIDCopyDt, pp.wUpdDt AS wPassportDt, af.wUpdDt AS wAppFormDt, u.wUpdDt, u.wUpdBy
			FROM #sCustomerList sal
			INNER JOIN dbo.mCustomer AS mc  ON mc.RowID = sal.CustomerID
			LEFT JOIN #sDocument cp ON cp.wType = 'PHOTO' AND cp.CustomerID = sal.CustomerID --上面查詢#sDocument已經保證一個Agent一個wType 只取最新的一條出來
			LEFT JOIN #sDocument id ON id.wType = 'ID' AND  id.CustomerID = sal.CustomerID
			LEFT JOIN #sDocument pp ON pp.wType = 'PASSPORT' AND  pp.CustomerID = sal.CustomerID
			LEFT JOIN #sDocument af ON af.wType = 'APPLICATION' AND  af.CustomerID = sal.CustomerID
			LEFT JOIN cteLastUpd u ON u.CustomerID = sal.CustomerID
	)

	INSERT INTO #sRtn(RowID, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wImportRid)
		SELECT d.RowID, d.CustomerID, d.wPhoto, d.wIDCopy, d.wPassport, d.wAppForm,d.wUpdBy, d.wUpdDt,d.wPhotoDt, d.wIDCopyDt,d. wPassportDt, d.wAppFormDt, NULL
			FROM  cteDocList d;

	SELECT * FROM #sRtn AS sr;
		
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn;
	IF OBJECT_ID('tempdb..#sDocument') IS NOT NULL
		DROP TABLE #sDocument;
	IF OBJECT_ID('tempdb..#sCustomerList') IS NOT NULL
		DROP TABLE #sCustomerList;


END
GO
