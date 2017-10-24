CREATE PROCEDURE [util].[CheckIndexUsage]
AS
BEGIN

SELECT   OBJECT_NAME(S.[OBJECT_ID]) AS [OBJECT NAME], 
         I.[NAME] AS [INDEX NAME], 
         USER_SEEKS, 
         USER_SCANS, 
         USER_LOOKUPS, 
		 'Total Read' = USER_SEEKS + USER_SCANS + USER_LOOKUPS,
         USER_UPDATES 
FROM     SYS.DM_DB_INDEX_USAGE_STATS AS S 
INNER JOIN 
	SYS.INDEXES AS I ON I.[OBJECT_ID] = S.[OBJECT_ID] AND I.INDEX_ID = S.INDEX_ID 
INNER JOIN 
	SYS.databases d ON d.database_id = s.database_id
WHERE    
	OBJECTPROPERTY(S.[OBJECT_ID],'IsUserTable') = 1 
AND
	i.is_disabled != 1
AND
	d.name = 'RollsMary'
ORDER BY
	'Total Read'

END