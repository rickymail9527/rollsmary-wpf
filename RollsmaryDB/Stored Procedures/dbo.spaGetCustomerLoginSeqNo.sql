SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaGetCustomerLoginSeqNo] (
/*
DECLARE @rtn AS BIGINT
EXEC dbo.spaGetCustomerLoginSeqNo '1000047679',@rtn  OUTPUT

PRINT @rtn
*/

	@pAgentCodeIn AS VARCHAR(14),
	@rtn AS BIGINT OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	IF (
			SELECT COUNT(*)
			FROM mCustomerLoginSeqNo
			WHERE wAgentCodeIn = @pAgentCodeIn
			) = 0
	BEGIN
		DECLARE @sAgentCode_Old AS NVARCHAR(20)
		DECLARE @sSeqNo AS INT
		DECLARE @sTelbCustomerID AS VARCHAR(25)

		SELECT @sAgentCode_Old = ma.wAgentCode_Old
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn

		SELECT TOP 1 @sTelbCustomerID = mc.wTelbCustomerID
		FROM dbo.mCustomer mc
		WHERE mc.wTelbCustomerID LIKE @sAgentCode_Old + '-%'
		ORDER BY mc.wTelbCustomerID DESC

		IF (ISNULL(@sTelbCustomerID, '') = '')
		BEGIN
			SET @sSeqNo = 0
		END
		ELSE
		BEGIN
			SELECT TOP 1 @sSeqNo = CAST(item AS INT)
			FROM dbo.fnSplit(@sTelbCustomerID, '-')
			ORDER BY item
		END

		INSERT INTO mCustomerLoginSeqNo (
			wAgentCodeIn,
			wSeqNo
			)
		SELECT @pAgentCodeIn,
			@sSeqNo
	END

	--
	UPDATE mCustomerLoginSeqNo
	SET wSeqNo = wSeqNo + 1,
		@rtn = wSeqNo + 1
	WHERE wAgentCodeIn = @pAgentCodeIn;
END



GO
