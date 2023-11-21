SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCurrFxRateList] (

	@pType VARCHAR(10) = ''
	,@pYearMth VARCHAR(6) = ''
	,@pDate DATe

	)
AS	

--DECLARE @pType VARCHAR(10) 
--	,@pYearMth VARCHAR(6) 
--	,@pDate DATE	

	
    
BEGIN
	SET NOCOUNT ON;

		 SET @pType= CASE WHEN ISNULL(@pType,'')='' THEN 'MONTH' ELSE @pType END

	IF  @pType='MONTH' BEGIN			 
			WITH  lastestMth AS  (				  
					SELECT ROW_NUMBER() OVER(ORDER BY disYearMth.wYearMth DESC)RowNum ,disYearMth.wYearMth  FROM (SELECT DISTINCT wYearMth FROM RollsMary.dbo.mCurrencyPeriod ) disYearMth		 
				)						  	  SELECT mcp.wCurrCode CurrCode,
					 mcp.wToCurrCode ToCurrCode,
					 mcp.wFxRate FxRate ,
					 mcp.wFxRateDivide FxRateDivide
			FROM RollsMary.dbo.mCurrencyPeriod	 mcp															
			LEFT JOIN 	 lastestMth lm ON lm.wYearMth=	mcp.wYearMth 	AND lm.RowNum=1  -- AND CASE WHEN ISNULL(@pType,'')='' THEN 'MONTH' ELSE @pType END='MONTH'
			WHERE (lm.wYearMth IS NOT NULL AND ISNULL(@pYearMth,'') ='')	OR (@pYearMth !='' AND mcp.wYearMth=@pYearMth)	   
		
	END ELSE IF @pType='DATE' BEGIN
	 									  
			WITH lastestDate AS (										  		
				SELECT ROW_NUMBER() OVER(ORDER BY disDate.wDate DESC)RowNum ,disDate.wDate	 FROM (SELECT DISTINCT wDate FROM RollsMary.dbo.mCurrencyPeriod ) disDate	
			)	   	  SELECT mcp.wCurrCode CurrCode,
							 mcp.wToCurrCode ToCurrCode,
							 mcp.wFxRate FxRate ,
							 mcp.wFxRateDivide FxRateDivide
			FROM RollsMary.dbo.mCurrencyPeriod	 mcp													
			LEFT JOIN 	 lastestDate ld ON ld.wDate=mcp.wDate  AND LD.RowNum=1   --AND CASE WHEN ISNULL(@pType,'')='' THEN 'MONTH' ELSE @pType END='DATE'	
			WHERE (ld.wDate IS NOT NULL AND ISNULL(@pDate,'') ='')	OR (@pDate !='' AND mcp.wDate=@pDate)	   
		--	WHERE  mcp.wDate=@pDate 	

	  	END
	END

GO
