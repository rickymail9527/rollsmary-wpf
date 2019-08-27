SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CheckVLineSyncMissing]
AS
BEGIN
	SET NOCOUNT ON;

	-- Seems problem mainly ON update record, not new records
	SELECT wAgentCodeIn INTO #sAgent FROM mAgent WHERE wLineGrp = 'V'

	DECLARE @sCheckDT DATETIME2
	SET @sCheckDT = DATEADD(HOUR, -25, RollsMary.dbo.fnUTC8Now());

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sCheckDT)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sCheckDT;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	CREATE TABLE #sTran (
		RowID BIGINT,
		wUpdDt	DATETIME2,
		wType VARCHAR(100)
	)

	CREATE TABLE #sLogTmp (
		wReferRID BIGINT,
		wCurDateTime	DATETIME2,
		wApiName VARCHAR(100)
	)

	CREATE TABLE #sLog (
		wReferRID BIGINT,
		wCurDateTime	DATETIME2,
		wApiName VARCHAR(100)
	)

--	INSERT INTO #sTran (RowID, wUpdDt, wType)
--	SELECT RowID, wUpdDt, wType = 'chipTran' FROM eChipTran ct INNER JOIN #sAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn WHERE ct.wCurDateTime >= @sCheckDT
	INSERT INTO #sTran (RowID, wUpdDt, wType)
	SELECT RowID, wUpdDt, wType = 'capitalTran' FROM eCapitalTran ct INNER JOIN #sAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn WHERE ct.wCurDateTime >= @sCheckDT
	
	INSERT INTO #sTran (RowID, wUpdDt, wType)
	SELECT RowID, wUpdDt, wType = 'IOUTran' FROM eIOUTran ct INNER JOIN #sAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn WHERE ct.wCurDateTime >= @sCheckDT
	
	;WITH cteAllRollTranDtl AS (
			SELECT ertd.RowID, ertd.wUpdDt, ertd.wAgentCodeIn FROM dbo.eRollTranDtl AS ertd WHERE ertd.wRollDateTime >= @sCheckDT
			UNION
			SELECT vrtd.RowID, vrtd.wUpdDt, vrtd.wAgentCodeIn FROM arch.vwRollTranDtl AS vrtd WHERE @sUseArchRollTran = 'Y' AND vrtd.wRollDateTime >= @sCheckDT
		)
	INSERT INTO #sTran (RowID, wUpdDt, wType)
	SELECT RowID, wUpdDt, wType = 'RollTranDtl' FROM cteAllRollTranDtl ct INNER JOIN #sAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
	INSERT INTO #sTran (RowID, wUpdDt, wType)
	SELECT RowID, wUpdDt, wType = 'ExpTran' FROM eExpTran ct INNER JOIN #sAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn WHERE ct.wCurDateTime >= @sCheckDT


	INSERT INTO
		#sLogTmp (wReferRID, wApiName, wCurDateTime)
	SELECT 
		wReferRID, wApiName = REPLACE(REPLACE(wApiName, 'SMART_API_vIns', ''), 'SMART_API_vUpd', ''), wCurDateTime = MAX(wCurDateTime) 
	FROM
		RollsMary_Sync.dbo.eAPILogDoneVLine 
	WHERE 
		wCurDateTime >= @sCheckDT GROUP BY wReferRID, REPLACE(REPLACE(wApiName, 'SMART_API_vIns', ''), 'SMART_API_vUpd', '')

	INSERT INTO
		#sLogTmp (wReferRID, wApiName, wCurDateTime)
	SELECT 
		wReferRID, wApiName = REPLACE(REPLACE(wApiName, 'SMART_API_vIns', ''), 'SMART_API_vUpd', ''), wCurDateTime = MAX(wCurDateTime) 
	FROM
		RollsMary_Sync.dbo.eAPILog
	WHERE 
		wApiName LIKE 'SMART_API_%'
	AND
		wCurDateTime >= @sCheckDT GROUP BY wReferRID, REPLACE(REPLACE(wApiName, 'SMART_API_vIns', ''), 'SMART_API_vUpd', '')

	INSERT INTO
		#sLog (wReferRID, wApiName, wCurDateTime)
	SELECT wReferRID, wApiName, wCurDateTime = MAX(wCurDateTime) FROM #sLogTmp GROUP BY wReferRID, wApiName

	SELECT
		a = 'SYNC DATA: ', l.*,
		b = 'TRAN DATA: ', s.*
	FROM
		#sLog l
	INNER JOIN
		#sTran s ON l.wApiName = s.wType AND l.wReferRID = s.RowID
	WHERE
		s.wUpdDt > DATEADD(SECOND, 1, ISNULL(l.wCurDateTime, '19900101'))

	DROP TABLE #sAgent
	DROP TABLE #sTran
	DROP TABLE #sLogTmp
	DROP TABLE #sLog
END




GO
