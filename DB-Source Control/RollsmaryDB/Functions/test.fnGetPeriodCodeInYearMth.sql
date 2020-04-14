SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [test].[fnGetPeriodCodeInYearMth] (
	@pPeriodCodeIn	VARCHAR(14),
    @pYearOnly	CHAR(1) = 'N',
    @pMonthOnly CHAR(1) = 'N'
)
RETURNS VARCHAR(6)
AS
BEGIN
	DECLARE @sRtn AS VARCHAR(6)
	
	SET @sRtn =(CASE WHEN (LEN(@pPeriodCodeIn)-LEN(REPLACE(@pPeriodCodeIn,'_','')))/LEN('_') >=2 AND LEN(@pPeriodCodeIn) >=10
					THEN ''
					ELSE
						SUBSTRING(@pPeriodCodeIn, CHARINDEX('_', @pPeriodCodeIn) + 1, 6)
					END
				)


	--IF (LEN(@pPeriodCodeIn)-LEN(REPLACE(@pPeriodCodeIn,'_','')))/LEN('_') >=2 AND LEN(@pPeriodCodeIn) >=10 BEGIN
	----IF dbo.fnCountOccurancesOfString(@pPeriodCodeIn, '_') >= 2 AND LEN(@pPeriodCodeIn) >= 10 BEGIN
 --   	SET @sRtn = SUBSTRING(@pPeriodCodeIn, CHARINDEX('_', @pPeriodCodeIn) + 1, 6);
 --       IF @pYearOnly = 'Y' BEGIN
 --       	SET @sRtn = SUBSTRING(@sRtn, 1, 4);
 --       END
 --       ELSE IF @pMonthOnly = 'Y' BEGIN
 --       	SET @sRtn = SUBSTRING(@sRtn, 5, 2);
 --       END        
 --   END
 --   ELSE BEGIN
 --   	SET @sRtn = '';
 --   END
    
    RETURN @sRtn;
END

GO
