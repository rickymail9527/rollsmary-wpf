SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzDropReplicationColumn] 

AS
BEGIN

Select 'IF  EXISTS (SELECT * FROM dbo.sysobjects WHERE id = OBJECT_ID(N''' + DC.Name + ''') and Type = ''D'')
            ALTER TABLE [' + OBJECT_SCHEMA_NAME(SO.ID) + '].[' + SO.Name + '] DROP CONSTRAINT [' + DC.Name + ']'         
From SysObjects SO inner join SysColumns SC
    on SO.ID = SC.ID
                      inner join sys.default_constraints DC
    on SO.ID = DC.Parent_object_id
   and SC.colid = DC.Parent_column_id
 Where SO.XTYPE = 'U' 
   and SC.Name = 'msrepl_tran_version' 
union
Select 'IF EXISTS (SELECT * FROM dbo.syscolumns where id = OBJECT_ID(N''' + SO.Name + ''') and Name = ''msrepl_tran_version'')
           ALTER TABLE [' + OBJECT_SCHEMA_NAME(SO.ID) + '].[' + SO.Name  + '] DROP COLUMN [msrepl_tran_version]  '        
From SysObjects SO inner join SysColumns SC
    on SO.ID = SC.ID
                      inner join sys.default_constraints DC
    on SO.ID = DC.Parent_object_id
   and SC.colid = DC.Parent_column_id
 Where SO.XTYPE = 'U' 
   and SC.Name = 'msrepl_tran_version'
 order by 1 

END



GO
