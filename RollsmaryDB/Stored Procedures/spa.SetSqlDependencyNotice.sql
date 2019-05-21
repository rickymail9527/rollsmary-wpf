SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSqlDependencyNotice]
(
	@pTableName		VARCHAR(50),
	@pRefRID		BIGINT,
	@pUpdDt			DATETIME2 
)
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SET @pUpdDt = ISNULL(@pUpdDt, dbo.fnUTC8Now())

		INSERT INTO dbo.eSqlDependencyNotice
			(wTableName, wRefRID, wUpdDt)
		SELECT @pTableName, @pRefRID, @pUpdDt
	END TRY
	BEGIN CATCH
	END CATCH		
END

GO
