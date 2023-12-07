SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMAgentPhotoByAgentCode]
(
	@pAgentCode		AS nvarchar(20)

	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
	-- EXEC [spq].[GetCRMAgentPhotoByAgentCode] N'001組 1'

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
			SELECT ma.wAgentCodeIn 
			FROM  mAgent ma 
			WHERE ma.wAgentCode = @pAgentCode
			FOR JSON PATH  
	)

	INSERT INTO #sAgentPhoto
	EXEC  [spq].[GetAgentDoc_Rollex] @sAgentList, 'M'

	SELECT ap.RowID, ap.wCompNo, ap.wPhoto, ap.wIDCopy, ap.wPassport, ap.wAppForm, ap.wSignature, ap.wUpdBy, ap.wUpdDt, a.wAgentCode
	FROM #sAgentPhoto ap
			LEFT JOIN mAgent a ON ap.wAgentCodeIn = a.wAgentCodeIn
	WHERE ap.wAppForm IS NOT NULL 
		  AND ap.wIDCopy IS NOT NULL 
		  AND ap.wPassport IS NOT NULL 
		  AND ap.wPhoto IS NOT NULL 
		  AND ap.wSignature IS NOT NULL 
		  AND a.wAgentCode IS NOT NULL ;

	IF OBJECT_ID('tempdb..#sAgentPhoto') IS NOT NULL
		DROP TABLE #sAgentPhoto;
END

GO
