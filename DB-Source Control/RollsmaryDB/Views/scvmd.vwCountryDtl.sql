SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvmd].[vwCountryDtl]
AS 
SELECT
RowID, wCountryDtlCode, wRefRID, wCName, wEName, wLevel, wCSuffix 
FROM
mCountryDtl with (nolock)
GO
