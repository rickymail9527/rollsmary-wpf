
CREATE PROCEDURE [apiSet].[Telb_SetGunnerType] (
	/*
	EXEC [apiSet].[Telb_SetGunnerType] '00109100016', 'SwQhD9RHTPHmoQGzbXdIEA==', 'N', '', ''
*/
	@pSessionID BIGINT,
	@pRollTranID BIGINT,
	@pIsSCGunner AS CHAR(1) = 'N',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN TRY
	SET NOCOUNT ON;

	DECLARE @vLogInfo VARCHAR(300)
	DECLARE @sLastSettleYearMth VARCHAR(6)

	SELECT @sLastSettleYearMth = MAX(est.wYearMth) FROM dbo.eSettleTran est WHERE est.wSettleLineGrp = ''

	IF ( SELECT COUNT(1) FROM dbo.eRollTran ert WHERE ert.wTelbSessionID = @pSessionID AND ert.RowID = @pRollTranID ) <> 1
	BEGIN
		--Check Sessionid validate
		SET @pErrCode = 7001
		SET @pErrMsg = 'ERR_INVALID_SESSION_ID'
	END
	ELSE
	BEGIN
		IF (
				SELECT COUNT(1)
				FROM dbo.eRollTran ert
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
				WHERE ert.wTelbSessionID = @pSessionID
					AND ert.RowID = @pRollTranID
					AND msp.wYear + msp.wMonth <= @sLastSettleYearMth
				) > 0
		BEGIN
			--Check rollTran record is non-settle
			SET @pErrCode = 7057
			SET @pErrMsg = 'Cannot update Rolling record because there is settle already.'
		END
	END

	IF (@pErrCode = 0)
	BEGIN
		UPDATE ert
		SET ert.wIsSCGunner = @pIsSCGunner
		FROM dbo.eRollTran ert
		WHERE ert.wTelbSessionID = @pSessionID
			AND ert.RowID = @pRollTranID
	END
END TRY
BEGIN CATCH

	EXEC spa.WriteErrorLog 0, 0, N'SetTelbGunnerType', @vLogInfo, 0, ''
END CATCH