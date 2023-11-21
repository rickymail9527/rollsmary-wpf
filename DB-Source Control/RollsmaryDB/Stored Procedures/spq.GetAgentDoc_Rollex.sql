SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentDoc_Rollex]
(
/*
版面: Rollex舊版 取圖
2020-06-19 JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto 改爲Rollsmary_Doc.dbo.eDocument
2020-06-22_16:52:09 加上UpdateDt等

exec  [spq].[GetAgentDoc_Rollex] '1000010180', 'M'
exec  [spq].[GetAgentDoc_Rollex] '[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000010182"}]', 'M'
*/
	@pAgentList NVARCHAR(max),--可以傳Json或一個Agent
	@pSizeType          VARCHAR(1) = 'M'  --O/M/S  原始，M, S小, Default 取 M  
)
AS
BEGIN
	
   SET @pSizeType = ISNULL(@pSizeType, 'M') --Default 取 M 

/*
dbml
	DECLARE @sRtn AS TABLE(
		[RowID] [BIGINT] NOT NULL,
		[wCompNo] [INT] NOT NULL,
		[wCageCodeIn] [VARCHAR](14) NOT NULL,
		[wAgentCodeIn] [VARCHAR](14) NOT NULL,
		[wPhoto] [VARBINARY](MAX) NULL,
		[wIDCopy] [VARBINARY](MAX) NULL,
		[wPassport] [VARBINARY](MAX) NULL,
		[wAppForm] [VARBINARY](MAX) NULL,
		[wSignature] [VARBINARY](MAX) NULL,
		[wUpdBy] [BIGINT] NULL,
		[wUpdDt] [DATETIME2](7) NULL,
		[wPhotoDt] [DATETIME2](7) NULL,
		[wIDCopyDt] [DATETIME2](7) NULL,
		[wPassportDt] [DATETIME2](7) NULL,
		[wAppFormDt] [DATETIME2](7) NULL,
		[wSignatureDt] [DATETIME2](7) NULL
	);

	SELECT * FROM @sRtn

	*/

     CREATE TABLE #sAgentList (
		wAgentCodeIn VARCHAR(14)		
	 );

	CREATE TABLE  #sRtn (
			[RowID] [BIGINT] NOT NULL,
			[wCompNo] [INT] NOT NULL,
			[wCageCodeIn] [VARCHAR](14) NOT NULL,
			[wAgentCodeIn] [VARCHAR](14) NOT NULL,
			[wPhoto] [VARBINARY](MAX) NULL,
			[wIDCopy] [VARBINARY](MAX) NULL,
			[wPassport] [VARBINARY](MAX) NULL,
			[wAppForm] [VARBINARY](MAX) NULL,
			[wSignature] [VARBINARY](MAX) NULL,
			[wUpdBy] [BIGINT] NULL,
			[wUpdDt] [DATETIME2](7) NULL,
			[wPhotoDt] [DATETIME2](7) NULL,
			[wIDCopyDt] [DATETIME2](7) NULL,
			[wPassportDt] [DATETIME2](7) NULL,
			[wAppFormDt] [DATETIME2](7) NULL,
			[wSignatureDt] [DATETIME2](7) NULL
	);

	CREATE TABLE #sDocument (
		RowID   BIGINT,
	    wAgentCodeIn VARCHAR(14),
		wRefRID BIGINT,
		wType   VARCHAR(20),
		wFileData [VARBINARY](MAX) NULL,
		wUpdDt DATETIME2(7), 
		wUpdBy  BIGINT

	);

	--Get Param

	IF @pAgentList LIKE '%{%'
	BEGIN
			INSERT INTO #sAgentList(wAgentCodeIn)
				SELECT wAgentCodeIn
					FROM OPENJSON(@pAgentList) 
					WITH(
						wAgentCodeIn VARCHAR(14)
					);

			--SELECT * FROM #sAgentList;
	END
	ELSE
    BEGIN
	  INSERT INTO #sAgentList(wAgentCodeIn)
			VALUES(@pAgentList -- wAgentCodeIn - varchar(14)
			    )
	END

	--先一次取出來，寫到臨時Table， 以提高讀取速度
	;WITH cteDocList AS (
		SELECT ed.RowID, ma.wAgentCodeIn, ed.wRefRID,ed.wType, ed.wFileData, ed.wUpdDt, ed.wUpdBy,
			RANK() OVER(PARTITION BY sal.wAgentCodeIn, ed.wType, ed.wSizeType  ORDER BY ed.wUpdDt DESC,ed.RowID) AS DocRank 
		FROM #sAgentList AS sal
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = sal.wAgentCodeIn
		INNER JOIN RollsMary_Doc.dbo.eDocument AS ed ON ed.wRefRID = ma.RowID
		WHERE ed.wRefTable = 'mAgent' 
				AND ed.wType IN('PHOTO','ID','PASSPORT','SIGNATURE', 'APPLICATION') AND ed.wSizeType = @pSizeType
				AND ed.wStatus = 'A'
	)
	INSERT INTO #sDocument(RowID, wAgentCodeIn, wRefRID, wType, wFileData, wUpdDt, wUpdBy)
	 SELECT d.RowID, wAgentCodeIn, wRefRID, wType, wFileData, wUpdDt, wUpdBy
		FROM cteDocList d
		WHERE d.DocRank = 1;--取最新的一條出來
	
	
	;WITH cteUpd AS ( --取Agent所有類型最新的日期
		SELECT ed.RowID, ed.wAgentCodeIn, ed.wUpdDt, ed.wUpdBy, RANK() OVER(PARTITION BY ed.wAgentCodeIn  ORDER BY ed.wUpdDt DESC,ed.RowID) AS UpdRank 
			FROM #sDocument ed
			
	),cteLastUpd AS (
		SELECT u.RowID, u.wAgentCodeIn, u.wUpdDt, u.wUpdBy
		FROM cteUpd u
		WHERE u.UpdRank = 1 --取Agent所有類型最新的日期
	),
	cteDocList AS (
		SELECT ISNULL(u.RowID, ma.RowID) AS RowID,ma.wCompNo, ma.wCageCodeIn, sal.wAgentCodeIn, cp.wFileData AS wPhoto, id.wFileData AS wIDCopy, pp.wFileData  AS wPassport, sg.wFileData AS wSignature, af.wFileData AS wAppForm, 
				cp.wUpdDt AS wPhotoUpdDt, id.wUpdDt AS wIDCopyUpdDt, pp.wUpdDt AS wPassportUpdDt, sg.wUpdDt AS wSignatureUpdDt,af.wUpdDt AS wAppFormUpdDt, u.wUpdDt, u.wUpdBy
			FROM #sAgentList sal
			INNER JOIN dbo.mAgent AS ma  ON ma.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sDocument cp ON cp.wType = 'PHOTO' AND cp.wAgentCodeIn = sal.wAgentCodeIn --上面查詢#sDocument已經保證一個Agent一個wType 只取最新的一條出來
			LEFT JOIN #sDocument id ON id.wType = 'ID' AND  id.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sDocument pp ON pp.wType = 'PASSPORT' AND  pp.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sDocument sg ON sg.wType = 'SIGNATURE' AND  sg.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sDocument af ON af.wType = 'APPLICATION' AND  af.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN cteLastUpd u ON u.wAgentCodeIn = sal.wAgentCodeIn
	)

	INSERT INTO #sRtn(RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wPhoto, wIDCopy, wPassport, wAppForm, wSignature, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wSignatureDt)
		SELECT d.RowID, d.wCompNo, d.wCageCodeIn, d.wAgentCodeIn, d.wPhoto, d.wIDCopy, d.wPassport, d.wAppForm, d.wSignature, d.wUpdBy, d.wUpdDt, d.wPhotoUpdDt, d.wIDCopyUpdDt, d.wPassportUpdDt, d.wAppFormUpdDt, d.wSignatureUpdDt
			FROM  cteDocList d;



	SELECT * FROM #sRtn AS sr;

		
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn;
	IF OBJECT_ID('tempdb..#sDocument') IS NOT NULL
		DROP TABLE #sDocument;
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList;


END
GO
