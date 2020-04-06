SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwDistinctChips] 
AS
  SELECT 
	wChipCode, wCName, wEName
  FROM
  	mChip
  GROUP BY
  	wChipCode, wCName, wEName




GO
