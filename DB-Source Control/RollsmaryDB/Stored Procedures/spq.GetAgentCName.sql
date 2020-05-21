SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCName]
(

	@pAgentCode		AS NVARCHAR(20),
	@pAgentCName	AS NVARCHAR(100),
	@pMsg			AS Nvarchar(100) OUTPUT
)
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
	DECLARE  @sAgentCode AS		NVARCHAR(20) = @pAgentCode,
    @sAgentCodeIn AS	VARCHAR(14) = '',
	@sAgentCName AS NVARCHAR(50)

	IF @sAgentCode != ''
	BEGIN
		SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn, @sAgentCName = wCName FROM mAgent 
			WHERE (wStatus='A') AND (wAgentCode=@sAgentCode Or wAgentCode_Old=@sAgentCode Or wAgentCode_Src=@sAgentCode) 
				And wType Not In ('AUTH')
	END

	IF ISNULL(@sAgentCodeIn, '') = ''
	BEGIN
		SET @pMsg = N'此戶口不存在'
	END

	IF REPLACE(ISNULL(TRIM(LOWER(@sAgentCName)), ''),' ','') <> REPLACE(TRIM(LOWER(@pAgentCName)),' ','')
	BEGIN
		SET @pMsg = N'戶口名不正確'
	END

	SELECT @sAgentCodeIn AS  wAgentCodeIn, @sAgentCName AS wCName


GO
