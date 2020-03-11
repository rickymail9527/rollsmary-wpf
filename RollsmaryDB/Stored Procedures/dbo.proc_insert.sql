SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE proc [dbo].[proc_insert] 
(
  /*
    生成 INSERT 的 SQL 語句
	exec [dbo].[proc_insert]  'mParam','wfunctioncd = ''RETELEBTSCMV3RPT'''
  */
	@tablename varchar(256),  --表名
	@where varchar(max)    --過濾條件
)
as
begin
set nocount on

	declare @sqlstr varchar(MAX) = ''
	declare @sqlstr1 varchar(MAX) = 'SELECT ''+'
	declare @sqlstr2 varchar(MAX) = '('

	select @sqlstr1 = @sqlstr1 + col+ '+'',''+' ,@sqlstr2=@sqlstr2 + name + ',' 
	from (
	  select case 
	    when a.xtype IN(127,104,106,56,60,108,52,122,48) then 'case when '+a.name+' is null then ''NULL'' else '+'convert(varchar,'+a.name +')'+' end'
		when a.xtype IN(175,239,167) then 'case when '+a.name+' is null then ''NULL'' else '+'''''''''+'+'replace('+a.name+','''''''','''''''''''')' + '+'''''''''+' end'
		when a.xtype IN(40,42) then 'case when '+a.name+' is null then ''NULL'' else '+ '''''''''+' +'convert(varchar,'+a.name +')'+ '+'''''''''+' end'
		when a.xtype IN(61,48) then 'case when '+a.name+' is null then ''NULL'' else '+'''''''''+'+'convert(varchar(23),'+a.name +',121)'+ '+'''''''''+' end'
		when a.xtype IN(62,59) then 'case when '+a.name+' is null then ''NULL'' else '+'convert(varchar(23),'+a.name +',2)'+' end'
		when a.xtype =231 then 'case when '+a.name+' is null then ''NULL'' else '+'''N''''''+'+'replace('+a.name+','''''''','''''''''''')' + '+'''''''''+' end'
		else '''NULL''' end as col, a.colid, a.name
		from syscolumns a
		where a.id = object_id(@tablename) and a.xtype not in (189,34,35,36) AND 
		COLUMNPROPERTY(a.id, a.name, 'IsIdentity') <> 1
	)t order by colid

	set @sqlstr = 'select ''' + left(@sqlstr1,len(@sqlstr1)-3)+' UNION ALL''  from '+@tablename +' where '+@where
	set @sqlstr = 'select ''INSERT INTO ' + @tablename + left(@sqlstr2,len(@sqlstr2)-1)+')'' union all '+ @sqlstr
	--print @sqlstr
	exec( @sqlstr)
end







GO
