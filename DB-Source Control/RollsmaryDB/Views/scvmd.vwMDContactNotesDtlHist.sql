SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvmd].[vwMDContactNotesDtlHist]
AS
(SELECT 
RowID, wMDContactNotesHistRid, wCategory, wOption, wValue
FROM
eMDContactNotesDtlHist with (nolock)
where
wValue = 'Y')
GO
