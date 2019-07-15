SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[UpdateTelbCustCredit] (
	/*
		USE [Rollex]
		GO
		
		DECLARE	@return_value int
		
		EXEC	@return_value = [spa].[UpdateTelbCustCredit]
				@pAgentCodeIn = N'1000010180',
				@pTelbCustRid = 1000050757,
				@pCreditAmt = 200000
		
		SELECT	'Return Value' = @return_value
		
		GO

---------------------------------------------------------------------------------------------
		USE Rollex_Sync
		SELECT TOP 100 * 
		FROM dbo.eAPILogDone ead 
		WHERE ead.wApiName = 'UpdateTelbCustCredit'
		ORDER BY ead.wCurDateTime desc
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pTelbCustRid AS BIGINT,
	@pCreditAmt AS NUMERIC(18, 4)
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRecCount INT
	DECLARE @sRtnCode AS CHAR(4)
	DECLARE @sErrMessage AS NVARCHAR(2000)
	DECLARE @sCurDateTime DATETIME2(7)
	DECLARE @sTelbCustId VARCHAR(30)
	DECLARE @sPreviousCredit NUMERIC(18, 4)
	DECLARE @sPostData NVARCHAR(max)

	SET @sCurDateTime = dbo.fnUTC8Now()

	/* Check customer exist */
	SELECT @sRecCount = COUNT(*)
	FROM dbo.vwCustomer vc
	WHERE vc.wStatus = 'A'
		AND vc.wIsTelbet = 'Y'
		AND vc.RowID = @pTelbCustRid
		AND vc.wAgentCodeIn = @pAgentCodeIn

	--SELECT @sCount
	--Return;
	/* Check customer exist */
	IF (@sRecCount = 0)
	BEGIN
		SET @sRtnCode = '5004'
		SET @sErrMessage = 'MEMBER NOT FOUND'

		SELECT CAST(1 AS BIGINT) AS RowID,
			'5004' AS wRtnCode,
			'MEMBER NOT FOUND' AS wErrMessage,
			CAST(0 AS NUMERIC(18, 4)) AS wTelbCredit,
			CAST(0 AS NUMERIC(18, 4)) AS wAvailCredit
	END
	ELSE
	BEGIN
		/* For api log*/
		SELECT @sTelbCustId = vc.wTelbCustomerID,
			@sPreviousCredit = vc.wTelbCredit
		FROM dbo.vwCustomer vc
		WHERE vc.wStatus = 'A'
			AND vc.wIsTelbet = 'Y'
			AND vc.RowID = @pTelbCustRid

		/* For api log*/
		/* Update customer credit*/
		UPDATE mc
		SET mc.wTelbCredit = @pCreditAmt
		FROM dbo.mCustomer mc
		WHERE mc.wStatus = 'A'
			AND mc.wIsTelbet = 'Y'
			AND mc.RowID = @pTelbCustRid

		/* Update customer credit*/
		/* Result set*/
		SET @sRtnCode = '0001'
		SET @sErrMessage = 'Success';

		WITH cteActiveTelbCust
		AS (
			SELECT mctl.wSessionID
			FROM dbo.mCustomerTelebetLog mctl
			WHERE mctl.wType = 'CUSTLOG'
				AND mctl.wRollTranID > 0
				AND mctl.wRollingStatus NOT IN ('2', '9')
			),
		cteTelbRolling
		AS (
			SELECT mctl.wAgentCodeIn,
				mctl.wCustomerRid,
				SUM(mctl.wRolling) AS wRollingAmt
			FROM dbo.mCustomerTelebetLog mctl
			INNER JOIN cteActiveTelbCust catc
				ON mctl.wSessionID = catc.wSessionID
			WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
				AND mctl.wRequestStatus = 'S'
			GROUP BY mctl.wAgentCodeIn,
				mctl.wCustomerRid
		),
		ctePoint
		AS (
			SELECT etcb.wAgentCodeIn,
				etcb.wCustomerRid,
				SUM(CASE WHEN wType = 'POINT' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountPoint,
				SUM(CASE WHEN wType = 'WIN_LOSS' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountWinLoss,
				SUM(CASE WHEN wType = 'GAME_OPERATOR' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountGameOp,
				SUM(wAmount * cl.wFxRate) AS wTotAmount
			FROM eTelebetCustBal etcb
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'CNY', NULL)
				) cl
				ON etcb.wCurrCode = cl.wCurr
			GROUP BY etcb.wAgentCodeIn,
				etcb.wCustomerRid
			)
		SELECT mc.RowID,
			@sRtnCode AS wRtnCode,
			@sErrMessage AS wErrMessage,
			ISNULL(mc.wTelbCredit, 0) AS wTelbCredit,
			isnull(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0) AS wAvailCredit
		--ISNULL(mc.wTelbCredit, 0) - SUM(ISNULL(ci.wAmountCNY, 0) - ISNULL(ci.wTotSetAmtCNY, 0)) AS wAvailCredit
		FROM dbo.mCustomer mc
		LEFT JOIN ctePoint cp
			ON cp.wCustomerRid = mc.RowID
		LEFT JOIN cteTelbRolling ctr
			ON ctr.wCustomerRid = mc.RowID
		WHERE mc.RowID = @pTelbCustRid
			/* Result set*/
	END

	/* Insert api log */
	SET @sPostData = CONCAT (
			'pTelbCustRid=', @pTelbCustRid,
			'&sTelbCustId=', @sTelbCustId,
			'&sPreviousCredit=', @sPreviousCredit,
			'&pCreditAmt=', @pCreditAmt
			);

	EXEC [spa].[WriteApiLog] @pCompNo = 0,
		@pApiName = N'UpdateTelbCustCredit',
		@pQueryStr = N'UpdateTelbCustCredit',
		@pPostData = @sPostData,
		@pTranType = 'O',
		@pSrc = 'Rollex',
		@pResponse = @sErrMessage,
		@pFailCnt = 0,
		@pReferRID = @pTelbCustRid,
		@pStatus = 'C',
		@pActionDt = NULL,
		@pType = ''
		/* Insert api log */
END
GO
