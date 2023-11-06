SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GetRowID_MutV2] (
/*
 Remark:超過一定數量的Record 直接Next 將會很慢, V2改為超過1000的用SESTART
 2019-07-03 [spa].[GetRowID_Mut]改爲跟[spa].[GetRowID_MutV2] 一樣
 2020-07-07_16:24:06 改爲超過1000就用Reset  For turn OP#29498
*/
	@pCompNo		INT,
    @pTableName		VARCHAR(50),
	@pRecNum		BIGINT,
    @pReturnRID		BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE
    	@sRtn				VARCHAR(14),
    	@sSeqName			VARCHAR(100),
        @sSeqExists			INT,
		@sDynamicSql		NVARCHAR(1000),
        @sNextValue			BIGINT,
        @sCompNo			INT
        
    IF LEN(@pCompNo) = 2 
    	SET @sCompNo = @pCompNo * 100
    ELSE
    	SET @sCompNo = @pCompNo
        
    SET @sSeqName = CONCAT('[dbo].[seq', @pTableName, @sCompNo, ']');

	SELECT @sSeqExists = COUNT(*)
	FROM sys.objects
	WHERE OBJECT_ID = OBJECT_ID(@sSeqName) AND type = 'SO'
    
    IF @sSeqExists = 0 BEGIN
    	-- CREATE
        SET @sDynamicSql = CONCAT('CREATE SEQUENCE ', @sSeqName, ' START WITH 10000 INCREMENT BY 1 MINVALUE 10000 MAXVALUE 99999999999999 NO CACHE');
        EXEC sp_executesql @sDynamicSql;
		-- Need to run NextValue one time first, otherwise, can't add 1 at next call
		SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
   		EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;
    END
	IF @pRecNum = 1 BEGIN
		SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
   		EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;
	END 
	ELSE IF @pRecNum < 1000 BEGIN
		DECLARE @sJoinTable NVARCHAR(1000)= 
		';with n as (
		  select 1 as n
		  union all
		  select n + 1
		  from n
		  where n <= ' + CAST(@pRecNum - 1 AS VARCHAR(20)) + '
		 ),
		 dt as (
		  SELECT 1 AS wT
		 ),Final as (
			select  dt.wT       
			from n cross join dt
			where n.n <= ' + CAST(@pRecNum - 1 AS VARCHAR(20)) + ' - (select count(*) from dt)
			union all
			select *
			
			from dt) SELECT * INTO #tmp FROM Final option (maxrecursion 0);'
			+ 'Select @sNextValue = NEXT  value for ' + @sSeqName + ' FROM #tmp DROP TABLE  #tmp'
		
		EXEC sp_executesql @sJoinTable, N'@sNextValue bigint output', @sNextValue OUTPUT;

		SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
   		EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;
	END 
	ELSE BEGIN --超過1千Record 直接Next 將會很慢, 所以用SESTART
		SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
   		EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;

		SET @sDynamicSql = CONCAT('ALTER SEQUENCE ', @sSeqName, 'RESTART WITH ',CAST((@sNextValue + @pRecNum-1) AS VARCHAR(20)));
   		EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;

		SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
   		EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;

	END
	
	SET @pReturnRID = CONCAT(@sCompNo, FORMAT(@sNextValue, '0000000000'));
END
GO
