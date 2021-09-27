SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountryList]

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		RowID bigint, 
		CountryCode char(3), 
		CName nvarchar(100), 
		EName varchar(100), 
		CountryLevel int, 
		ParentRID bigint,
		CSuffix nvarchar(20)
	)
	--*/

		CREATE TABLE #sRtn(
			RowID bigint, 
			CountryCode char(3), 
			CName nvarchar(100), 
			EName varchar(100), 
			CountryLevel int, 
			ParentRID bigint,
			CSuffix nvarchar(20)
		)
		INSERT INTO #sRtn( 
			RowID ,
			CountryCode ,
			CName ,
			EName ,
			CountryLevel ,
			ParentRID ,
			CSuffix 
		)			
		SELECT 
		RowID ,
		wCountryCode ,
		wCName ,
		wEName ,
		0 ,
		0 ,
		'' FROM Rollsmary.dbo.mCountry

		INSERT INTO #sRtn ( 
			RowID ,
			CountryCode ,
			CName ,
			EName ,
			CountryLevel ,
			ParentRID ,
			CSuffix 
		)					
		SELECT 
		mcd.RowID ,
		sr.CountryCode ,
		mcd.wCName ,
		mcd.wEName ,
		mcd.wLevel ,
		mcd.wRefRID ,
		mcd.wCSuffix FROM Rollsmary.dbo.mCountryDtl mcd
		INNER JOIN #sRtn sr ON mcd.wRefRID = sr.RowID


		SELECT RowID ,
		ISNULL(CountryCode, '') AS CountryCode, 
		ISNULL(CName , N'') AS CName,
		ISNULL(EName , '') AS EName,
		CountryLevel,
		ParentRID,
		CSuffix
		FROM #sRtn


		IF object_id('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn

						
	
END

GO
