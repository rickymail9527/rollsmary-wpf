SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	exec [spq].[GetCustomerTelbRolling] '', '', 0, ''
*/
CREATE PROCEDURE [spq].[GetCustomerTelbRolling] (
	@pAgentCodeIn		VARCHAR(14),
	@pTelbCustomerID	VARCHAR(30),
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14)
)
AS
BEGIN
	--string pAgentCodeIn, string pAgentCode, string pTel, string pCName
	SET NOCOUNT ON;
	DECLARE @sZoneCD VARCHAR(5) = ''


	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pCompNo = ISNULL(@pCompNo, 0);
	SET @pTelbCustomerID = ISNULL(@pTelbCustomerID, '')
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '')

	IF (@pCompNo != 0 AND @pCageCodeIn != '') BEGIN
		SELECT TOP 1 @sZoneCD = mtcs.wZoneCD FROM dbo.mTelebetCompSet mtcs
		WHERE 
			(
				@pCompNo = 0
				OR mtcs.wCompNo = @pCompNo)
			AND 
			(
				@pCageCodeIn = ''
				OR mtcs.wCageCodeIn = @pCageCodeIn)
	END
	

	SELECT 
		ma.wAgentCodeIn,
		ma.wAgentCode_Display,
		mc.RowID AS wCustRowID,
		mc.wCustCName,
		mc.wTelbCustomerID, 
		mc.wTelbCustomerNumID,
		@sZoneCD AS wZoneCD
	FROM dbo.mCustomer mc
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	WHERE
		mc.wIsTelbet = 'Y' 
		AND (
				@pAgentCodeIn = ''
				OR mc.wAgentCodeIn = @pAgentCodeIn)
		AND (
				@pTelbCustomerID = ''
				OR wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
				OR wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%')
	
END 
GO
