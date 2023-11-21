SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[schCheckTempDBSize]

AS
BEGIN

DECLARE 
	@vEmailContent NVARCHAR(MAX) = '',
	@vDummyTable XML = '';

SELECT 
	DB_NAME() AS DbName, 
	name AS FileName, 
	size/128.0 AS CurrentSizeMB,  
	max_size/128.0 AS MaxSizeMB,  
	tbl.physical_name,
	size/128.0 - CAST(FILEPROPERTY(name, 'SpaceUsed') AS INT)/128.0 AS FreeSpaceMB,
	size / CAST(max_size AS numeric(30, 2)) AS UsedPercentage
INTO
	#tmp
FROM 
	tempdb.sys.database_files tbl
WHERE
	size / max_size >= 80


IF EXISTS(SELECT TOP 1 1 FROM #tmp) BEGIN
	SET @vDummyTable = Rollsmary.util.CreateHTMLTable((SELECT * FROM #tmp FOR XML RAW,ELEMENTS XSINIL));
	SET @vEmailContent = CONCAT(@vEmailContent, CAST(@vDummyTable AS NVARCHAR(MAX)), '<br /><br />');

	-- PRINT @vEmailContent;
	EXEC msdb.dbo.sp_send_dbmail @profile_name = 'SUNCITY', 
								@recipients= 'it.ba@suncity-group.com;jay@alliance.hk;jacky.yeung@acsdev.net;mark.yau@acsdev.net;nick.chow@acsdev.net;carey.chan@acsdev.net;david.tsang@acsdev.net;',
								@subject = 'WARNING - Rollsmary TempDB in low free space',
								@body = @vEmailContent,
								@body_format = 'HTML';
END

DROP TABLE IF EXISTS #tmp;


END
GO
