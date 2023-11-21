SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMAgentPhoto]
(
	@pPageNum		AS int,
	@pPageSize		AS INT
    
	--EXEC [spq].[GetCRMAgentPhoto]  1,999
	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
)
AS
BEGIN

	CREATE TABLE  #sAgentPhoto (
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

	DECLARE @sAgentList NVARCHAR(max);

	SET  @sAgentList = (
			SELECT DISTINCT wRefRID AS wAgentCodeIn
			FROM  RollsMary_Doc.dbo.eDocument
			WHERE wRefTable ='magent' 
				AND wStatus = 'A' 
				AND wType IN ('PHOTO','ID','PASSPORT','SIGNATURE', 'APPLICATION')
				AND wFileData IS NOT NULL 
			FOR JSON PATH  
	)

	INSERT INTO #sAgentPhoto
	EXEC  [spq].[GetAgentDoc_Rollex] @sAgentList, 'M'

	;WITH cteData AS (
		SELECT ap.RowID, ap.wCompNo, ap.wPhoto, ap.wIDCopy, ap.wPassport, ap.wAppForm, ap.wSignature, ap.wUpdBy, ap.wUpdDt, a.wAgentCode
		FROM #sAgentPhoto ap
			 LEFT JOIN mAgent a ON ap.wAgentCodeIn = a.wAgentCodeIn
	), cteCnt AS (
		SELECT COUNT(RowID) AS wRecordCount FROM cteData
	)
	SELECT *
		FROM cteData cd, cteCnt cc
		ORDER BY cd.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY;

	IF OBJECT_ID('tempdb..#sAgentPhoto') IS NOT NULL
		DROP TABLE #sAgentPhoto;

END

GO
