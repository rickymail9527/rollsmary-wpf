CREATE PROCEDURE [spq].[GetAgentCompanyStoreCard]
(
	@pCompNo	AS int,
	@pType	AS varchar(50),
	@pCageCodeIn AS varchar(14)
)
AS
	SET NOCOUNT ON;
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pType = ISNULL(@pType,'');

	SELECT wAgentCodeIn,wAgentCode
	FROM [dbo].[mAgent] c
	WHERE (@pCompNo = 0 OR c.wCompNo = @pCompNo) 
		AND (@pType = '' OR c.wType = @pType)
		AND (@pCageCodeIn = '' OR c.wCageCodeIn = @pCageCodeIn) -- mod by Ivan Tsang 2017/2/20
		  ; 

RETURN 0
