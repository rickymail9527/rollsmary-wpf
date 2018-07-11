CREATE View [dbo].[vwDistinctChips] 
AS
  SELECT 
	wChipCode, wCName, wEName
  FROM
  	mChip
  GROUP BY
  	wChipCode, wCName, wEName