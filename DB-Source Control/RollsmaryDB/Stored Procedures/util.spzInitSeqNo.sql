SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzInitSeqNo]
(
	@pTableCode nvarchar(50) = '',
	@pInsertMissingOnlyNoUpdate nvarchar(1) = 'Y'		-- if update = 'Y', will update all rowid of mSeqNo
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sSeqList TABLE
    (
        wCompNo int,
        wTableCode nvarchar(50),
        wSeqNo bigint
    );
	DECLARE @sCompNo int, @sTableCode nvarchar(50), @sSql nvarchar(max)
	IF (@pInsertMissingOnlyNoUpdate = 'Y')
	BEGIN
		--- Get New Record to Temp Table  (first 10000 record use for system use)
		INSERT INTO @sSeqList (wCompNo, wTableCode, wSeqNo)	
			Select c.wCompNo, sysobjects.name, (cast(wCompNo as bigint) * 100000000) +10000 from sysobjects  
				Left JOIN syscolumns ON sysobjects.id = syscolumns.id
				Left JOIN systypes ON syscolumns.xtype=systypes.xtype
				cross join mCompany	c
			WHERE sysobjects.xtype='U' AND syscolumns.name = 'rowid' and syscolumns.colstat=0
				And (cast(c.wCompNo as nvarchar(5)) +'_'+ sysobjects.name) Not In
					(Select cast(wCompNo as nvarchar(5))+ '_' + wTableCode from mSeqNo)
			Order by sysobjects.name
		--- Add to mSeqNo Table From Temp Table
		INSERT INTO mSeqNo (wCompNo, wTableCode, wSeqNo)
			Select wCompNo, wTableCode, wSeqNo From @sSeqList
	END
	ELSE
	BEGIN
		INSERT INTO @sSeqList (wCompNo, wTableCode, wSeqNo)	
			Select c.wCompNo, sysobjects.name, 0  from sysobjects  
				Left JOIN syscolumns ON sysobjects.id = syscolumns.id
				Left JOIN systypes ON syscolumns.xtype=systypes.xtype
				cross join mCompany	c
			WHERE sysobjects.xtype='U' AND syscolumns.name = 'rowid' and syscolumns.colstat=0
				And (@pTableCode = '' or sysobjects.name = @pTableCode)
			Order by sysobjects.name
	END	
	--- Update Seq No
	DECLARE rt_cursor CURSOR FOR
		SELECT wCompNo, wTableCode FROM @sSeqList Order by wTableCode, wCompNo
	OPEN rt_cursor;
	FETCH NEXT FROM rt_cursor INTO @sCompNo, @sTableCode;
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sSql = 'Update s set wSeqNo = (Select Max(src.RowID) + 1 From '+ @sTableCode + ' src' +
				   ' Where src.wCompNo='+ CAST(@sCompNo as nvarchar(5)) + ' AND src.RowID LIKE ''' + CAST(@sCompNo as nvarchar(5)) + '%'') '+
				   ' From mSeqNo s Where s.wCompNo=' + CAST(@sCompNo as nvarchar(5))+ 
				   ' And s.wTableCode=' + ''''+ @sTableCode +''''
		BEGIN TRY
        	PRINT @sSql;
			exec sp_sqlexec @sSql
		END TRY
		BEGIN CATCH
			--
		END CATCH		
		---					
		FETCH NEXT FROM rt_cursor INTO @sCompNo, @sTableCode;
	END;
	CLOSE rt_cursor;	
	DEALLOCATE rt_cursor;	
END



GO
