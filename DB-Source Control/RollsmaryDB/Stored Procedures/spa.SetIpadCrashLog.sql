SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetIpadCrashLog]
	(
	    @pException		    nvarchar(2000),
		@pCrashTime			datetime,
		@pUserName			nvarchar(20),
		@pVersion			varchar(20)
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		INSERT INTO 
			[dbo].[eIpadCrashLog](exception,crashTime,userName,[version])
		VALUES(@pException,@pCrashTime,@pUserName,@pVersion)
	END
GO
