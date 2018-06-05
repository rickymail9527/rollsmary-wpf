SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwMDContactNotesDtl]
AS
SELECT
	  mdcnd.RowID,
      mdcnd.wMDContactNotesRid,
      mdcnd.wCategory,
      mdcnd.wOption,
      mdcnd.wValue
FROM [RollsMary].[dbo].eMDContactNotesDtl AS mdcnd
WHERE 1 = 0;









GO
