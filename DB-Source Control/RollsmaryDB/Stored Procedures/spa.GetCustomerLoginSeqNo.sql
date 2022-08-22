SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[GetCustomerLoginSeqNo] (
	@pAgentCodeIn AS VARCHAR(14),
	@pCustomerRid AS BIGINT,
	@pTelbAcctVer AS INT,
	@rtn AS BIGINT OUTPUT
	/*
		DECLARE @rtn AS BIGINT
		EXEC [spa].[GetCustomerLoginSeqNo] '1000048634', 33000000010048, 2, @rtn OUTPUT
		PRINT @rtn
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	IF (
			SELECT COUNT(*)
			FROM mCustomerLoginSeqNo
			WHERE wAgentCodeIn = @pAgentCodeIn
				AND wCustomerRid = @pCustomerRid
				AND wTelbAcctVer = @pTelbAcctVer
			) = 0
	BEGIN
		DECLARE @sAgentCode_Old			AS NVARCHAR(20)
		DECLARE @sSeqNoStr				AS VARCHAR(10)
		DECLARE @sSeqNo					AS INT
		DECLARE @sTelbCustomerID		AS VARCHAR(25)
		DECLARE @sUpLvlTelbCustomerID	AS VARCHAR(25)

		----------------------------------------------------------------
		--Get Data from mAgent / mCustomer
		IF (@pCustomerRid = 0)
		BEGIN 
			SELECT @sAgentCode_Old = ma.wAgentCode_Old
			FROM dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @pAgentCodeIn

			SELECT TOP 1 @sTelbCustomerID = mc.wTelbCustomerID
			FROM dbo.mCustomer mc
			WHERE mc.wTelbCustomerID LIKE @sAgentCode_Old + '-%'
				AND mc.wTelbAcctVer = @pTelbAcctVer
			ORDER BY mc.wTelbCustomerID DESC
		END
		ELSE
		BEGIN
			SELECT TOP 1 @sUpLvlTelbCustomerID = mc.wTelbCustomerID
			FROM dbo.mCustomer mc
			WHERE mc.RowID = @pCustomerRid

			SELECT TOP 1 @sTelbCustomerID = mc.wTelbCustomerID
			FROM dbo.mCustomer mc
			WHERE mc.wTelbCustomerID LIKE (@sUpLvlTelbCustomerID + '-%')
				AND mc.wTelbAcctVer = @pTelbAcctVer
			ORDER BY mc.wTelbCustomerID DESC
		END
        
		----------------------------------------------------------------
		--
		IF (ISNULL(@sTelbCustomerID, '') = '')
		BEGIN
			SET @sSeqNo = 0
		END
		ELSE
		BEGIN
			SELECT TOP 1 @sSeqNoStr = item
			FROM dbo.fnSplit(@sTelbCustomerID, '-')
			WHERE item NOT IN ('V','C')
			ORDER BY RowId DESC 

			SET @sSeqNo = CAST(@sSeqNoStr AS INT)
		END

		INSERT INTO mCustomerLoginSeqNo (
			wAgentCodeIn,
			wSeqNo,
			wCustomerRid,
			wTelbAcctVer
			)
		SELECT @pAgentCodeIn,
			@sSeqNo,
			@pCustomerRid,
			@pTelbAcctVer
	END
	----------------------------------------------------------------
	-- Update next value
	UPDATE mCustomerLoginSeqNo
	SET wSeqNo = wSeqNo + 1,
		@rtn = wSeqNo + 1
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wCustomerRid = @pCustomerRid
		AND wTelbAcctVer = @pTelbAcctVer
END

GO
