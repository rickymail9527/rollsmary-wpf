SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEliteCustInfo] 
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
DECLARE @tempView TABLE(
		  [wEliteCodeIn]			NVARCHAR(20)
		  ,[wCardNum]				VARCHAR(64)
		  ,[wCName]					NVARCHAR(50)
		  ,[wEName]					NVARCHAR(50)
		  ,[wGender]				VARCHAR(2)
		  ,[wID]					NVARCHAR(25)
		  ,[wBirthDate]				DATETIME
		  ,[wCountryCd]				CHAR(3)
		  ,[wEmail]					NVARCHAR(64)
		  ,[wPhone]					VARCHAR(50)
		  ,[wCompTel]				VARCHAR(50)
		  ,[wCardType]				VARCHAR(10)
		  ,[wStatus]				VARCHAR(10)
		  ,[wCardStatus]			VARCHAR(10)	
		  ,[wMarkerGranted]			DECIMAL(18,2)
		  ,[wCreditGrantedShare]	DECIMAL(18,2)
		  ,[wCreditGrantedNonShare]	DECIMAL(18,2)
		  ,[wPointShare]			DECIMAL(38,2)
		  ,[wPointNonShare]			DECIMAL(18,2)
		  ,[wAgentCodeIn]			NVARCHAR(18)
)
BEGIN TRY    
	IF (NOT EXISTS (SELECT name 
		FROM master.dbo.sysdatabases 
		WHERE name = 'EliteCard'))
	BEGIN
		SET @pErrMessage = 'Invalid Database Name'
		return -1
	END;
	WITH cteViewCustomer AS
		(
			SELECT * FROM [EliteCard].[dbo].[vwCustomerDtl] 
		),ctePoint AS(
			SELECT * FROM [EliteCard].[dbo].[vwCustValidPoint]
		)	
	INSERT INTO @tempView
	SELECT   c.wEliteCodeIn, c.wCardNum, c.wCName, c.wEName, c.wGender, c.wID, c.wBirthDate, c.wCountryCd, c.wEmail, c.wPhone, 
				c.wCompTel, c.wCardType, c.wStatus, c.wCardStatus, a.wMarkerGranted, a.wCreditGrantedShare, 
				a.wCreditGrantedNonShare, p.wPointShare, p.wPointNonShare, a.wAgentCodeIn
	FROM    cteViewCustomer AS c LEFT OUTER JOIN
			[EliteCard].[dbo].[mMem] AS a ON c.wEliteCodeIn = a.wEliteCodeIn LEFT OUTER JOIN
			ctePoint AS p ON c.wEliteCodeIn = p.wEliteCodeIn
	IF		@pEliteCodeIn = @pCardNum
		AND @pCardNum = @pCName
		AND @pCName = @pEName
		AND @pEName = @pID	
		AND @pID = @pPhone
		AND @pPhone = @pEliteCodeIn
	BEGIN
		
		SELECT * FROM  @tempView 
		WHERE	(wCardNum = @pCardNum OR @pCardNum = '')
				OR (CHARINDEX(@pCName, wCName) > 0 OR @pCName = '')
				OR (CHARINDEX(@pEName, wEName) > 0 OR @pEName = '')
				OR (CHARINDEX(@pID, wID) > 0 OR @pID = '')
				OR (CHARINDEX(@pPhone, wPhone) > 0 OR @pPhone = '')
	END
	ELSE BEGIN
		SELECT * FROM  @tempView 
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
