SELECT mu.wDept, ed.RowID,ed.wCompNo,ed.wCageCodeIn,ed.wRefTable,ed.wRefRID,ed.wFileDataStreamID,ed.wDocName,ed.wDocExt,ed.wType,ed.wCategory,ed.wDesc,ed.wStatus,ed.wUpdBy,ed.wUpdDt,ed.wSysRemark 
--UPDATE ed SET ed.wType = 'CC_DOC'
FROM dbo.eDocument ed
INNER JOIN Rollsmary.dbo.mUsr mu ON mu.RowID = ed.wUpdBy 
WHERE mu.wDept = 'CENTRALCREDIT' AND ed.wType = 'DOC'
