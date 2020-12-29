SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GetRowID_MutV3] (
/*
 Remark:超過10萬Record 直接Next 將會很慢, V2改為超過10萬的用SESTART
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
	ELSE BEGIN
		DECLARE @range_first_value_output sql_variant ;  
  
		EXEC sys.sp_sequence_get_range  
		@sequence_name = @sSeqName
		, @range_size = @pRecNum
		, @range_first_value = @range_first_value_output OUTPUT ;  
  
		SET @sNextValue = CAST(@range_first_value_output AS BIGINT) + @pRecNum - 1
	END
	
	SET @pReturnRID = CONCAT(@sCompNo, FORMAT(@sNextValue, '0000000000'));
END
GO
