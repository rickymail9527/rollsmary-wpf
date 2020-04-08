SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[CRM_vwAgentPhoto] 
AS
SELECT 
	ap.RowID, ap.wCompNo, ap.wPhoto, ap.wIDCopy, ap.wPassport, ap.wAppForm, ap.wSignature, ap.wUpdBy, ap.wUpdDt, 
    a.wAgentCode
FROM
	mAgentPhoto ap
LEFT JOIN
	mAgent a ON ap.wAgentCodeIn = a.wAgentCodeIn





GO
