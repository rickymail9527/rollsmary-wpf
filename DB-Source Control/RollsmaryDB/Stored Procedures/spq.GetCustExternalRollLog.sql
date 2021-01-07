SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustExternalRollLog] (
	/*
		版面：主界面-->客人買碼button popup-->客人買碼確認 

		全部:
		EXEC [spq].[GetCustExternalRollLog] 0, '', 0, 0, 'A',''

		在場資料:
		EXEC [spq].[GetCustExternalRollLog] 10, '', 0, 0, 'O',''
	*/
	@pCompNo INT = 0,
	@pAgentCodeIn VARCHAR(14) = '',
	@pCustomerRid BIGINT = 0,
	@pCustExternalRollRid BIGINT = 0,
	@pStatus CHAR(1) = 'A', -- A = All
	@pLineGrp NVARCHAR(10) --2017-05-17 R#30577 加上wLineGrp處理
	)
AS
BEGIN
	SET NOCOUNT ON;;

	WITH cteAllCustExternalRoll AS
	(
		SELECT RowID, wCompNo, wDate, wShift, wAgentCodeIn, wCustomerRid, wTotRollingAmt, wRollTranRid,
		wTotWinLoss, wStatus, wSysStage, wCurDateTime, wUpdBy, wUpdDt FROM dbo.eCustExternalRoll AS ecer
		UNION
		SELECT RowID, wCompNo, wDate, wShift, wAgentCodeIn, wCustomerRid, wTotRollingAmt, wRollTranRid,
		wTotWinLoss, wStatus, wSysStage, wCurDateTime, wUpdBy, wUpdDt FROM arch.vwCustExternalRoll AS vcer
	), cteAllCustExternalRollDtl AS
	(
		SELECT RowID, wCustExternalRollRid, wType, wSysStatus
		FROM dbo.eCustExternalRollDtl AS ecerd
		UNION
		SELECT RowID, wCustExternalRollRid, wType, wSysStatus
		FROM arch.vwCustExternalRollDtl AS vcerd
	), cteOnsiteCustomer
	AS (
		SELECT ecer.RowID
		FROM dbo.eCustExternalRoll ecer
		INNER JOIN cteAllCustExternalRollDtl ecerd
			ON ecerd.wCustExternalRollRid = ecer.RowID
		WHERE ecerd.wType = 'BUYCHIP'
			AND ecerd.wSysStatus = 'S'
		GROUP BY ecer.RowID
		)
	SELECT ecer.RowID,
		ecer.wCompNo,
		ecer.wDate,
		ecer.wShift,
		ecer.wCurDateTime,
		ecer.wAgentCodeIn,
		ecer.wCustomerRid,
		mc.wCustCName,
		ecer.wRollTranRid,
		ecer.wTotRollingAmt,
		ecer.wTotWinLoss,
		ecer.wStatus,
		ecer.wSysStage,
		ecer.wUpdBy,
		ecer.wUpdDt
	FROM cteAllCustExternalRoll ecer
	INNER JOIN cteOnsiteCustomer coc
		ON ecer.RowID = coc.RowID
	INNER JOIN dbo.mCustomer mc
		ON mc.RowID = ecer.wCustomerRid
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ecer.wAgentCodeIn
	WHERE (
			ecer.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (
			ecer.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			ecer.wCustomerRid = @pCustomerRid
			OR @pCustomerRid = 0
			)
		AND (
			ecer.RowID = @pCustExternalRollRid
			OR @pCustExternalRollRid = 0
			)
		AND (
			ecer.wStatus = @pStatus
			OR @pStatus = 'A'
			)
		AND (
			@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp) --2017-05-17 R#30577 加上wLineGrp處理
			)
	ORDER BY ecer.wCurDateTime DESC
END
GO
