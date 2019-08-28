SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwMDContactNotesDtlHist]
AS
SELECT
	  mdcnd.RowID,
      mdcnd.wMDContactNotesHistRid,
      mdcnd.wCategory,
      mdcnd.wOption,
      mdcnd.wValue
FROM [RollsMary].[dbo].eMDContactNotesDtlHist AS mdcnd
WHERE 1 = 0;










GO
