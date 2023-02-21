SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMapRemittanceTranBal] (
	@pInJson NVARCHAR(max)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	CREATE TABLE #sGetMapRemittanceTranBal (
		CageCodeIn			varchar(14)
		,McType				CHAR(1)
		,TranType			VARCHAR(2)
		,FromCurrCode		VARCHAR(3)
		,Amt				NUMERIC(18,4)
		,Cnt				int				
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetMapRemittanceTranBal
		(
			CageCodeIn		
			,McType			
			,TranType		
			,FromCurrCode	
			,Amt			
			,Cnt			
		)
		SELECT 
			CageCodeIn		
			,McType			
			,TranType		
			,FromCurrCode	
			,Amt			
			,Cnt			

		FROM OPENJSON (@pInJson) 
		WITH (
			CageCodeIn			VARCHAR(14)				'$.CageCodeIn'
			,McType				CHAR(1)					'$.McType'
			,TranType			VARCHAR(2)				'$.TranType'
			,FromCurrCode		VARCHAR(3)				'$.FromCurrCode'
			,Amt				NUMERIC(18,4)			'$.Amt'
			,Cnt				INT 					'$.Cnt'

		) 
	END

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate
	SELECT * FROM [RollsMary].[dbo].[fnGetCurrList_All]('', 'HKD', '', '')
	
	------------------------------------------------------

	SELECT rtb.CageCodeIn,
           rtb.McType,
           rtb.TranType,
           FLOOR(SUM(rtb.Amt * cr.wFxRate)) AS Amt,
           rtb.Cnt		   			   
	FROM #sGetMapRemittanceTranBal rtb
	INNER JOIN #tmpCurrRate cr
	ON rtb.FromCurrCode = cr.wCurrCode
	GROUP BY rtb.CageCodeIn,
             rtb.McType,
             rtb.TranType,
             rtb.Cnt
	

	IF OBJECT_ID('tempdb..#sGetMapRemittanceTranBal') IS NOT NULL
    DROP TABLE #sGetMapRemittanceTranBal;

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate

END

















GO
