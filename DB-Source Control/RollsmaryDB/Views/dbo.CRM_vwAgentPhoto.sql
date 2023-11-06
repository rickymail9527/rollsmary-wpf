SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [dbo].[CRM_vwAgentPhoto] 
AS
	WITH cteDocument AS (
	SELECT DISTINCT wRefRID  
	FROM RollsMary_Doc.dbo.eDocument 
	WHERE wRefTable ='magent' 
		AND  wStatus = 'A' 
		AND wType IN('PHOTO','ID','PASSPORT', 'SIGNATURE','APPLICATION') 
		AND wFileData IS  NOT  NULL
	)
	SELECT eedt.RowID, eedt.wCompNo, ecp.wFileData AS wPhoto, eid.wFileData AS wIDCopy, epp.wFileData AS wPassport, 
		esg.wFileData AS wAppForm, eaf.wFileData AS wSignature, eedt.wUpdBy, eedt.wUpdDt, a.wAgentCode
	FROM cteDocument ed
	OUTER APPLY (SELECT TOP 1 * FROM RollsMary_Doc.dbo.eDocument AS eed WHERE eed.wRefRID = ed.wRefRID AND eed.wRefTable ='magent' AND eed.wStatus = 'A'   ORDER BY eed.wUpdDt DESC ) AS eedt
	OUTER APPLY (SELECT TOP 1 * FROM RollsMary_Doc.dbo.eDocument AS cp WHERE  cp.wRefRID = ed.wRefRID AND  cp.wRefTable = 'magent' AND  cp.wSizeType = 'M' AND  cp.wStatus = 'A' AND cp.wType ='PHOTO'        ORDER BY cp.wUpdDt DESC ) AS ecp
	OUTER APPLY (SELECT TOP 1 * FROM RollsMary_Doc.dbo.eDocument AS id WHERE  id.wRefRID = ed.wRefRID AND  id.wRefTable = 'magent' AND  id.wSizeType = 'M' AND  id.wStatus = 'A' AND id.wType ='ID'           ORDER BY id.wUpdDt DESC ) AS eid
	OUTER APPLY (SELECT TOP 1 * FROM RollsMary_Doc.dbo.eDocument AS pp WHERE  pp.wRefRID = ed.wRefRID AND  pp.wRefTable = 'magent' AND  pp.wSizeType = 'M' AND  pp.wStatus = 'A' AND pp.wType ='PASSPORT'     ORDER BY pp.wUpdDt DESC ) AS epp
	OUTER APPLY (SELECT TOP 1 * FROM RollsMary_Doc.dbo.eDocument AS sg WHERE  sg.wRefRID = ed.wRefRID AND  sg.wRefTable = 'magent' AND  sg.wSizeType = 'M' AND  sg.wStatus = 'A' AND sg.wType ='SIGNATURE'    ORDER BY sg.wUpdDt DESC ) AS esg
	OUTER APPLY (SELECT TOP 1 * FROM RollsMary_Doc.dbo.eDocument AS af WHERE  af.wRefRID = ed.wRefRID AND  af.wRefTable = 'magent' AND  af.wSizeType = 'M' AND  af.wStatus = 'A' AND  af.wType ='APPLICATION' ORDER BY af.wUpdDt DESC ) AS eaf
	LEFT JOIN mAgent a ON a.wAgentCodeIn = ed.wRefRID
--SELECT 
--	ap.RowID, ap.wCompNo, ap.wPhoto, ap.wIDCopy, ap.wPassport, ap.wAppForm, ap.wSignature, ap.wUpdBy, ap.wUpdDt, 
--    a.wAgentCode
--FROM
--	mAgentPhoto ap
--LEFT JOIN
--	mAgent a ON ap.wAgentCodeIn = a.wAgentCodeIn





GO
