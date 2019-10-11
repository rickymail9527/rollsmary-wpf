SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[CheckTelbStatus] (
	-- refer from spqGetAgentCommDrink
	--account_A21
	/*
		exec util.CheckTelbStatus 20790, 0
		exec util.CheckTelbStatus 0, -21375
	*/
	@pRowID BIGINT = 0, --mCustomerTelbLog RowID
	@pSessionID BIGINT = 0
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @pRowID != 0
	BEGIN
		DECLARE @sSessionID AS VARCHAR(35) = ''
		DECLARE @steblSessionID AS VARCHAR(35) = ''
		DECLARE @sTmpteblSessionID AS VARCHAR(35) = ''

		SELECT @steblSessionID = CAST(mctl.wSessionID AS VARCHAR) + '_' + CAST(mctl.RowID AS VARCHAR),
			@sTmpteblSessionID = 'T' + CAST(mctl.rowID AS VARCHAR) + '_' + CAST(mctl.RowID AS VARCHAR),
			@sSessionID = mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.RowID = @pRowID

		IF (@sSessionID = '-1')
		BEGIN
			SET @sSessionID = '-100'
		END

		IF @steblSessionID = '-1'
		BEGIN
			SET @steblSessionID = '-100'
		END

		SELECT 'eCapitalTran' AS TableName,
			ect.wTelbSessionID,
			*
		FROM dbo.eCapitalTran ect
		WHERE ect.wTelbSessionID = @steblSessionID
			OR ect.wTelbSessionID = @sTmpteblSessionID

		SELECT 'eIOUTran' AS TableName,
			wTelbSessionID,
			*
		FROM dbo.eIOUTran ei
		WHERE ei.wTelbSessionID = @steblSessionID
			OR ei.wTelbSessionID = @sTmpteblSessionID

		SELECT 'eRollTran' AS TableName,
			wTelbSessionID,
			*
		FROM dbo.eRollTran ert
		WHERE ert.wTelbSessionID = @sSessionID

		SELECT 'eRollTranDtl' AS TableName,
			wTelbSessionID,
			*
		FROM dbo.eRollTranDtl ertd
		WHERE ertd.wTelbSessionID = @steblSessionID
			OR ertd.wTelbSessionID = @sTmpteblSessionID

		SELECT 'eBPlayTran' AS TableName,
			wTelbSessionID,
			*
		FROM dbo.eBPlayTran ertd
		WHERE ertd.wTelbSessionID = @steblSessionID
			OR ertd.wTelbSessionID = @sTmpteblSessionID

		SELECT 'eAPILOG_spqGetTelbCustLogin' AS TableName,
			*
		FROM RollsMary_Sync.dbo.eAPILogDone
		WHERE wApiName In ('ActionTelebetMovement', 'Telebet_API_PlayExit', 'Telebet_API_BuyChip', 'TelebetExtNo',
						   'CancelReserveRolling', 'FundOutReady',
						   'FundInReject', 'FundInReadyFastStart', 'FundInReadyFastSuccess', 
						   'PreFundInRequest', 'PreFundInReject', 'PreFundInFastStart', 'PreFundInFastSuccess')
			AND RollsMary_Sync.dbo.eAPILogDone.wReferRID = @pRowID
		order by wCurDateTime DESC

	END

	IF @pSessionID != 0
	BEGIN
		SELECT 'mCustomerTelebetLog' AS TableName,
			*
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wSessionID = @pSessionID
	END
END



GO
