SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [eli].[spqGetEliteCustInfo] 
	/*
		exec eli.spqGetEliteCustInfo '', '123', '', '', '', '', '' 
	*/
	@pEliteCodeIn nvarchar(20) = '', -- '' = all; if all filter params are equal, will return if record matches >= 1 param(s) (not included EliteCodeIn)
	@pCardNum nvarchar(64) = '',
	@pCName nvarchar(50) = '',
	@pEName nvarchar(50) = '',
	@pID nvarchar(25) = '',
	@pPhone nvarchar(50) = '',
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  

DECLARE @vStoredProcedure nvarchar(max) 
DECLARE @vDBName AS nvarchar(50)
DECLARE @v AS nvarchar(50)
		
BEGIN TRY    
	IF (NOT EXISTS (SELECT name 
		FROM master.dbo.sysdatabases 
		WHERE name = 'EliteCard'))
	BEGIN
		SET @pErrMessage = 'Invalid Database Name'
		return -1
	END

	IF		@pEliteCodeIn = @pCardNum
		AND @pCardNum = @pCName
		AND @pCName = @pEName
		AND @pEName = @pID	
		AND @pID = @pPhone
		AND @pPhone = @pEliteCodeIn
	BEGIN
		SELECT * FROM  [EliteCard].[dbo].[vwEliteCustInfo] 
		WHERE	(wCardNum = @pCardNum OR @pCardNum = '')
				OR (CHARINDEX(@pCName, wCName) > 0 OR @pCName = '')
				OR (CHARINDEX(@pEName, wEName) > 0 OR @pEName = '')
				OR (CHARINDEX(@pID, wID) > 0 OR @pID = '')
				OR (CHARINDEX(@pPhone, wPhone) > 0 OR @pPhone = '')
	END
	ELSE BEGIN
		SELECT * FROM  [EliteCard].[dbo].[vwEliteCustInfo] 
		WHERE	(wEliteCodeIn = @pEliteCodeIn OR @pEliteCodeIn = '')
				AND (wCardNum = @pCardNum OR @pCardNum = '')
				AND (CHARINDEX(@pCName, wCName) > 0 OR @pCName = '')
				AND (CHARINDEX(@pEName, wEName) > 0 OR @pEName = '')
				AND (CHARINDEX(@pID, wID) > 0 OR @pID = '')
				AND (CHARINDEX(@pPhone, wPhone) > 0 OR @pPhone = '')
	END
	
    SET @pErrMessage = 'OK'
    
    RETURN 0  
END TRY
BEGIN CATCH         
    set @pErrMessage = error_message()
    RETURN -1
END CATCH





GO
