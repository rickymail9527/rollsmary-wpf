SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetRowID] (
	@pCompNo		INT,
    @pTableName		VARCHAR(50)
)
RETURNS VARCHAR(14)
AS
BEGIN
	DECLARE
    	@sRtn				VARCHAR(14),
    	@sSeqName			VARCHAR(100),
        @sSeqExists			INT,
		@sDynamicSql		VARCHAR(1000),
        @sNextValue			BIGINT
        
    SET @sSeqName = CONCAT('[dbo.].[seq', @pTableName, @pCompNo, ']');

	SELECT @sSeqExists = COUNT(*)
	FROM sys.objects
	WHERE OBJECT_ID = OBJECT_ID(@sSeqName) AND type = 'SO'
    
    IF @sSeqExists = 0 BEGIN
    	-- ALTER
        EXEC sp_executesql 'ALTER SEQUENCE ', @sSeqName, ' START WITH 10000 INCREMENT BY 1 MINVALUE 10000 MAXVALUE 9999999999'
        
		SET @sNextValue = 10000;
    END
    ELSE BEGIN
		SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
    	EXEC sp_executesql @sDynamicSql, N'@sNextValue int output', @sNextValue output;   	
    END

	
	SET @sRtn = CONCAT(@pCompNo, FORMAT(@sNextValue, '0000000000'));
    RETURN @sRtn;
END

GO
