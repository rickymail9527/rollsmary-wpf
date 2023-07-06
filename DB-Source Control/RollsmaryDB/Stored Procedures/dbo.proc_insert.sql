SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE proc [dbo].[proc_insert] 
(
  /*
    說明:本地用,生成 INSERT 的 SQL 語句
	exec [dbo].[proc_insert]  'dbo.mParam','wFunctioncd = ''RETELEBTSCMV3RPT''',0
  */
	@tablename varchar(256),     --表名
	@where varchar(max) = '',    --過濾條件
	@type int = 0                --0 insert 格式  1 Exists insert 格式 2 insert values 格式
)
as
begin
set nocount on
	declare @sRetText NVARCHAR(MAX) = '';
	declare @sqlstr nvarchar(MAX) = ''
	declare @sqlstr1 nvarchar(MAX) = '''+'
	declare @sqlstr2 nvarchar(MAX) = '('

	declare @sRet table (
	    RowId  INT IDENTITY(1, 1),
	    wRet NVARCHAR(MAX)
	)

	IF object_id(@tablename) IS NULL BEGIN
	  PRINT  N'[表名不存在]';  RETURN;
	END

	IF RTRIM(ISNULL(@where,''))  = '' BEGIN
	   SET @where = '1=1'
	END

	INSERT INTO @sRet(wRet)
	EXEC('SELECT TOP 1 wRet = '''' FROM ' + @tablename +' WHERE ' + @where)
	IF NOT EXISTS(SELECT 1 FROM @sRet) BEGIN
	  PRINT  N'[無數據]';  RETURN;
	END
	ELSE BEGIN	
	  DELETE @sRet;
	END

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

	set @sqlstr =  CASE WHEN @type = 0 THEN '' ELSE 'select ''IF NOT EXISTS(SELECT 1 FROM ' + @tablename +' WHERE ' + replace(@where,'''','''''') + ') BEGIN'' union all ' END
	            + 'select ''INSERT INTO ' + @tablename + left(@sqlstr2,len(@sqlstr2)-1)+')'' union all '
	            +  CASE WHEN @type = 2 THEN 'select ''VALUES'' union all ' ELSE '' END
	            + 'select ''' + CASE WHEN @type = 2 THEN '(' ELSE 'SELECT ' END + left(@sqlstr1,len(@sqlstr1)-3)+ '' + CASE WHEN @type = 2 THEN '),' ELSE ' UNION ALL' END + '''  from '+@tablename +' where '+ @where
				+  CASE WHEN @type = 0 THEN '' ELSE 'select ''END''' END
	--print @sqlstr
	INSERT INTO @sRet(wRet)
	EXEC(@sqlstr);

	DECLARE @sCount Int = (SELECT MAX(RowId) FROM @sRet);

	IF  @type = 0 
		SELECT CASE WHEN RowId = @sCount THEN LEFT(wRet,LEN(wRet)-9) ELSE wRet END AS wSqlForInsert FROM @sRet ORDER BY RowId
	ELSE IF  @type = 2 
		SELECT CASE WHEN RowId = @sCount - 1 THEN LEFT(wRet,LEN(wRet)-1) ELSE wRet END AS wSqlForInsert FROM @sRet  ORDER BY RowId
	ELSE 
		SELECT CASE WHEN RowId = @sCount - 1 THEN LEFT(wRet,LEN(wRet)-9) ELSE wRet END AS wSqlForInsert FROM @sRet  ORDER BY RowId
end
GO
