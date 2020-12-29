SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvmd].[vwMDContactNotesDtl]
AS
(SELECT 
RowID, wMDContactNotesRid, wCategory, wOption, wValue
FROM
eMDContactNotesDtl with (nolock)
where
wValue = 'Y')
GO
