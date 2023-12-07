SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentPhotoByAgentCodeIn]
(
	@pAgentCodeIn	VARCHAR(14)

	-- EXEC [spq].[GetAgentPhotoByAgentCodeIn]  '1000050316'
	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
)
AS
BEGIN
	--SELECT * FROM mAgentPhoto WHERE wAgentCodeIn = @pAgentCodeIn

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

	INSERT INTO #sAgentPhoto
	EXEC [spq].[GetAgentDoc_Rollex] @pAgentCodeIn, 'M'

	SELECT * FROM #sAgentPhoto AS sr;
	
	IF OBJECT_ID('tempdb..#sAgentPhoto') IS NOT NULL
		DROP TABLE #sAgentPhoto;


END
GO
