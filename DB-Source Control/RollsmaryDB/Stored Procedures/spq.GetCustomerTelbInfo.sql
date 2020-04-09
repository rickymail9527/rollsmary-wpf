SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerTelbInfo] (
	@pCustomerRid AS BIGINT
	/*
		exec [spq].[GetCustomerTelbInfo] 0 
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTotAmountPoint NUMERIC(18, 4)
	DECLARE @sTotAmount NUMERIC(18, 4)
	DECLARE @sTotRolling NUMERIC(18, 4)
	DECLARE @sTelbCreditAvaliable NUMERIC(18, 4)
	DECLARE @sCustChipTranTypeTB NUMERIC(18, 4)
	---------------------------------------------------------------------------
	--客人存卡
	SELECT @sCustChipTranTypeTB = SUM(mcb.wTelBChip)
	FROM dbo.mCustomerBal mcb
	WHERE mcb.wCustomerRID = @pCustomerRid
	
	---------------------------------------------------------------------------
	--客人點數 及 總數
	SELECT 
		@sTotAmountPoint = SUM(CASE WHEN etcb.wType = 'POINT' THEN wAmount * cl.wFxRate ELSE 0 END),
		@sTotAmount = SUM(wAmount * cl.wFxRate)
	FROM dbo.mCustomer mc
	INNER JOIN eTelebetCustBal etcb
		ON mc.RowID = etcb.wCustomerRid
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrListByDate('', '', NULL)
		) cl
		ON etcb.wCurrCode = cl.wCurr
			AND mc.wTelbCurrCode = cl.wToCurr
	WHERE mc.RowID = @pCustomerRid
	
	---------------------------------------------------------------------------
	--已出點數
	;WITH cteActiveTelbCust
	AS (
		SELECT mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollTranID > 0
			AND mctl.wRollingStatus NOT IN ('2', '9')
			AND mctl.wSessionID > 0
			AND mctl.wCustomerRid = @pCustomerRid
	)
	SELECT @sTotRolling = SUM(mctl.wRolling)
	FROM dbo.mCustomerTelebetLog mctl
	INNER JOIN cteActiveTelbCust catc
		ON mctl.wSessionID = catc.wSessionID
	WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND mctl.wRequestStatus = 'S'
		AND mctl.wCustomerRid = @pCustomerRid

	----------------------------------------------------------------------------
	SELECT 
		ISNULL(@sCustChipTranTypeTB, 0) AS wTelBChip,
		ISNULL(@sTotAmountPoint, 0) AS wAmountPoint,
		ISNULL(@sTotAmount, 0) - ISNULL(@sTotRolling, 0) AS wTelbCreditAvaliable

END
GO
