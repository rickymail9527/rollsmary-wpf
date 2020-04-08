SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  proc [test].[Get_Insert_Sql] 
(
  /*
    生成 INSERT 的 SQL 語句
	EXEC [test].[Get_Insert_Sql]  'mParam','wfunctioncd = ''RETELEBTSCMV3RPT'''
  */
	@tablename varchar(256) ,  --表名
	@where varchar(max)    --過濾條件
)
AS 
BEGIN 
SET  NOCOUNT  ON 

	DECLARE  @sqlstr varchar(MAX) = ''
	DECLARE  @sqlstr1 varchar(MAX) = 'SELECT ''+'
	DECLARE  @sqlstr2 varchar(MAX) = '('
	DECLARE @where1 varchar(max) = REPLACE(@where,'''','''''')

	SELECT  @sqlstr1 = @sqlstr1 + col+ '+'',''+' ,@sqlstr2=@sqlstr2 + name + ',' 
	FROM  (
	  SELECT  CASE  
	    WHEN  a.xtype IN(127,104,106,56,60,108,52,122,48) THEN  'case when '+a.name +' is null then ''NULL'' else '+'convert(varchar,'+a.name +')'+' end'
		WHEN  a.xtype IN(175,239,167) THEN  'case when '+a.name+' is null then ''NULL'' else '+'''''''''+'+'replace('+a.name+','''''''','''''''''''')' + '+'''''''''+' end'
		WHEN  a.xtype IN(40,42) THEN  'case when '+a.name+' is null then ''NULL'' else '+ '''''''''+' +'convert(varchar,'+a.name +')'+ '+'''''''''+' end'
		WHEN  a.xtype IN(61,48) THEN  'case when '+a.name+' is null then ''NULL'' else '+'''''''''+'+'convert(varchar(23),'+a.name +',121)'+ '+'''''''''+' end'
		WHEN  a.xtype IN(62,59) THEN  'case when '+a.name+' is null then ''NULL'' else '+'convert(varchar(23),'+a.name +',2)'+' end'
		WHEN  a.xtype =231 THEN  'case when '+a.name+' is null then ''NULL'' else '+'''N''''''+'+'replace('+a.name+','''''''','''''''''''')' + '+'''''''''+' end'
		ELSE  '''NULL''' END  AS  col, a.colid, a.name
		FROM  syscolumns a
		WHERE  a.id = object_id(@tablename) and a.xtype not in (189,34,35,36) AND 
		COLUMNPROPERTY(a.id, a.name, 'IsIdentity') <> 1
	)t ORDER  BY  colid

	SET @sqlstr ='SELECT ''IF NOT EXISTS (SELECT 1 FROM ' + @tablename + ' WHERE ' + @where1 + ' ) BEGIN '''
	SET @sqlstr = @sqlstr + 'SELECT ''INSERT INTO ' + @tablename + left(@sqlstr2,len(@sqlstr2)-1)+')'' UNION ALL '
	SET @sqlstr = @sqlstr + 'SELECT ''VALUES'' '
	SET @sqlstr = @sqlstr + 'SELECT ''' + left(@sqlstr1,len(@sqlstr1)-3) + ' UNION ALL''  from '+@tablename +' WHERE '+ @where
	SET @sqlstr = @sqlstr + 'SELECT ''END '''


	--print @sqlstr
	DECLARE  @sRet TABLE  (
	    RowId  INT IDENTITY(1, 1),
	    wRet NVARCHAR(max)
	)
	INSERT INTO  @sRet(wRet)
	EXEC (@sqlstr);

	UPDATE s SET s.wRet = replace(s.wRet,'SELECT', ' (') FROM @sRet s WHERE s.RowId <> 1  
	UPDATE s SET s.wRet =replace( s.wRet,'UNION ALL', '),') FROM @sRet s 

	DECLARE @sCount Int = (SELECT COUNT(*) FROM @sRet);
	IF @sCount > 4 BEGIN
	    SELECT CASE WHEN RowId = @sCount-1 THEN LEFT(wRet,LEN(wRet)-1) ELSE wRet END AS wSqlForInsert FROM @sRet
	END
	ELSE 
	   SELECT N'表名或過濾條件不存在'
END







GO
