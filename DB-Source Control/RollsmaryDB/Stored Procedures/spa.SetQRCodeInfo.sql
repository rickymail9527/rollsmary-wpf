SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQRCodeInfo]
(

	@pAgentCode		AS NVARCHAR(20),
	@pAgentCName	AS NVARCHAR(100),
	@pQRCodeStr		AS NVARCHAR(max),
	@pMsg			AS Nvarchar(100) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		
	DECLARE  @sAgentCode AS	NVARCHAR(20) = @pAgentCode,
    @sAgentCodeIn AS VARCHAR(14) = '',
	@sAgentCName AS NVARCHAR(50),
	@sAgentStatus AS CHAR(1)

	IF @sAgentCode != ''
	BEGIN
		SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn, @sAgentCName = wCName, @sAgentStatus = wStatus FROM mAgent 
			WHERE (wStatus IN ('A','I')) AND (wAgentCode=@sAgentCode Or wAgentCode_Old=@sAgentCode Or wAgentCode_Src=@sAgentCode) 
				And wType Not In ('AUTH')
	END

	IF ISNULL(@sAgentCodeIn, '') = ''
	BEGIN
		SET @pMsg = N'此戶口不存在'
	END
	ELSE IF @sAgentStatus = 'I'
	BEGIN
		SET @pMsg = N'戶口不活躍'
	END 
	ELSE IF REPLACE(ISNULL(TRIM(LOWER(@sAgentCName)), ''),' ','') <> REPLACE(TRIM(LOWER(@pAgentCName)),' ','')
	BEGIN
		SET @pMsg = N'戶口名不正確'
	END
	

	SELECT @sAgentCodeIn AS  wAgentCodeIn, @sAgentCName AS wCName


	BEGIN TRY
		
		INSERT INTO RollsMary_Sync.dbo.eQRCodeLog
		(
		    wCurDateTime,
		    wAgentCodeIn,
		    wAgentCode,
		    wAgentCName,
		    wQRCodeStr
		)
		VALUES
		(   GETDATE(), 
		    @sAgentCodeIn, 
		    @pAgentCode,   
		    @pAgentCName,  
		    @pQRCodeStr            
		)
		
	END TRY
	BEGIN CATCH
	END CATCH
END
GO
