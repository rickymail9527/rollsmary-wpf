SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetInterestRate]
	@pUserLineGrp VARCHAR(10)
AS
BEGIN
	SELECT 
	   [RowId]
      ,[wYear]
      ,[wMonth]
      ,[wInterestRate]
      ,[wUpdBy]
      ,[wUpdDt]
      ,[wCanModify]
      ,[wLastCalcDt]
      ,[wCurrCode]
      ,[wLocation]
      ,[wUserLineGrp]
      ,[wLocationGrp]
  FROM [dbo].[mInterestRate] WHERE wUserLineGrp = @pUserLineGrp
END
GO
