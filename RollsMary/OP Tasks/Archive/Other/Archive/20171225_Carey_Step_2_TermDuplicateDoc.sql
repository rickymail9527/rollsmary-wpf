CREATE TABLE #tmpDocDuplicateCount(
	wRefTable varchar(50),
	wRefRID bigint,
	wDocName nvarchar(100),
	wDocExt varchar(5),
	wType varchar(20),
	wCategory varchar(20),
	wStatus char(1),
	wMaxUpdDt datetime2(7)
)

INSERT INTO #tmpDocDuplicateCount
(
    wRefTable,
	wRefRID,
    wDocName,
    wDocExt,
    wType,
    wCategory,
    wStatus,
    wMaxUpdDt
)
SELECT wRefTable, ed.wRefRID, wDocName, wDocExt, wType, wCategory, wStatus, MAX(ed.wUpdDt)
FROM dbo.eDocument ed
WHERE ed.wCategory = 'CUSTOMER' AND ed.wType = 'ID' AND ed.wStatus = 'A'
GROUP BY wRefTable, ed.wRefRID, wDocName, wDocExt, wType, wCategory, wStatus
HAVING count(1) > 1

SELECT wRefRID 
INTO #tmpCustomer
FROM #tmpDocDuplicateCount tddc
GROUP BY wRefRID

SELECT count(1) from #tmpCustomer

SELECT tddc.*,'||', ed.* FROM #tmpDocDuplicateCount tddc
INNER JOIN dbo.eDocument ed ON tddc.wRefTable = ed.wRefTable AND ed.wRefRID = tddc.wRefRID AND ISNULL(ed.wDocName,'') = ISNULL(tddc.wDocName,'') AND 
								ISNULL(ed.wDocExt,'') = ISNULL(tddc.wDocExt,'') AND ed.wType = tddc.wType AND ed.wCategory = tddc.wCategory AND ed.wStatus = tddc.wStatus
ORDER BY tddc.wRefTable, tddc.wRefRID, tddc.wDocName, tddc.wDocExt, tddc.wType, tddc.wCategory, tddc.wStatus, ed.wUpdDt

SELECT ed.RowID,ed.wRefTable, ed.wRefRID, ed.wDocName, ed.wDocExt, ed.wType, ed.wCategory, ed.wStatus,ed.wUpdDt
INTO #tmpKeepDoc
FROM #tmpDocDuplicateCount tddc
INNER JOIN dbo.eDocument ed ON tddc.wRefTable = ed.wRefTable AND ed.wRefRID = tddc.wRefRID AND ISNULL(ed.wDocName,'') = ISNULL(tddc.wDocName,'') AND 
								ISNULL(ed.wDocExt,'') = ISNULL(tddc.wDocExt,'') AND ed.wType = tddc.wType AND ed.wCategory = tddc.wCategory AND ed.wStatus = tddc.wStatus
								AND ed.wUpdDt = tddc.wMaxUpdDt
GROUP BY ed.RowID,ed.wRefTable, ed.wRefRID, ed.wDocName, ed.wDocExt, ed.wType, ed.wCategory, ed.wStatus,ed.wUpdDt

SELECT count(1) FROM #tmpDocDuplicateCount tddc
SELECT count(1) FROM #tmpKeepDoc

SELECT ed.RowID,ed.wRefTable, ed.wRefRID, ed.wDocName, ed.wDocExt, ed.wType, ed.wCategory, ed.wStatus,ed.wUpdDt
INTO #tmpTermDoc
FROM #tmpDocDuplicateCount tddc
INNER JOIN dbo.eDocument ed ON tddc.wRefTable = ed.wRefTable AND ed.wRefRID = tddc.wRefRID AND ISNULL(ed.wDocName,'') = ISNULL(tddc.wDocName,'') AND 
								ISNULL(ed.wDocExt,'') = ISNULL(tddc.wDocExt,'') AND ed.wType = tddc.wType AND ed.wCategory = tddc.wCategory AND ed.wStatus = tddc.wStatus
								AND ed.wUpdDt <> tddc.wMaxUpdDt
LEFT JOIN #tmpKeepDoc tkd ON tkd.RowID = ed.RowID
WHERE tkd.RowID IS NULL
GROUP BY ed.RowID,ed.wRefTable, ed.wRefRID, ed.wDocName, ed.wDocExt, ed.wType, ed.wCategory, ed.wStatus,ed.wUpdDt

SELECT count(1) FROM #tmpTermDoc
----------------REAL TERM---------------------------------------------------------------------------------------
DECLARE @wCustRID bigint

DECLARE cuCust CURSOR FORWARD_ONLY
FOR
SELECT wRefRID
FROM #tmpCustomer

OPEN cuCust

FETCH NEXT
FROM cuCust
INTO @wCustRID

WHILE (@@FETCH_STATUS = 0)
BEGIN

	SELECT ed.RowID,ed.wRefTable, ed.wRefRID, ed.wDocName, ed.wDocExt, ed.wType, ed.wCategory, ed.wStatus,ed.wUpdDt
	--UPDATE ed SET ed.wStatus = 'T'
	FROM #tmpTermDoc tddc
	INNER JOIN dbo.eDocument ed ON ed.RowID = tddc.RowID AND 
									tddc.wRefTable = ed.wRefTable AND ed.wRefRID = tddc.wRefRID AND ISNULL(ed.wDocName,'') = ISNULL(tddc.wDocName,'') AND 
									ISNULL(ed.wDocExt,'') = ISNULL(tddc.wDocExt,'') AND ed.wType = tddc.wType AND ed.wCategory = tddc.wCategory AND ed.wStatus = tddc.wStatus
									AND tddc.wUpdDt = ed.wUpdDt
	LEFT JOIN #tmpKeepDoc tkd ON tkd.RowID = ed.RowID
	WHERE tkd.RowID IS NULL AND tddc.wRefRID = @wCustRID

	fetch next from cuCust into @wCustRID
END

CLOSE cuCust

DEALLOCATE cuCust

---------END TERM-----------------------------------------------------------------------------------------------------------
--DROP TABLE #tmpDocDuplicateCount

--DROP TABLE #tmpKeepDoc

--DROP TABLE #tmpTermDoc

--DROP TABLE #tmpCustomer