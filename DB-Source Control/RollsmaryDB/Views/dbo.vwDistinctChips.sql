SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE View [dbo].[vwDistinctChips] 
AS
  SELECT 
	wChipCode, wCName, wEName
  FROM
  	mChip
  GROUP BY
  	wChipCode, wCName, wEName


GO
