USE [CRM]
GO

DECLARE	@return_value int

EXEC	@return_value = [dba].[MoveIndexToFileGroup]
		@DBName = 'CRM',
		@ObjectNameList = '',
		@SchemaName = 'dbo',
		@FileGroupName = N'CRM_IDX'

SELECT	'Return Value' = @return_value

GO
