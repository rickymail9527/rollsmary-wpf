SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustExternalRollDtl] (
	/*
		版面：主界面-->客人買碼button popup-->客人買碼確認

		全部:
		EXEC [spq].[GetCustExternalRollDtl] 0, '', 0, 0, '', 'A', 'A',''

		需確認的出碼要求:
		EXEC [spq].[GetCustExternalRollDtl] 10, '', 0, 0, 'BUYCHIP', 'O', 'I',''
	*/
	@pCompNo INT = 0,
	@pAgentCodeIn VARCHAR(14) = '',
	@pCustomerRid BIGINT = 0,
	@pCustExternalRollRid BIGINT = 0,
	@pType VARCHAR(20) = '',
	@pStatus CHAR(1) = 'A', -- A = All
	@pSysStatus CHAR(1) = 'A', -- A = All
	@pLineGrp NVARCHAR(10) --2017-05-17 R#30577 加上wLineGrp處理
	)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCustExternalRoll AS
	(
		SELECT RowID, wCompNo, wDate, wShift, wAgentCodeIn, wCustomerRid, wCurrCode, wTotRollingAmt, wRollTranRid,
		wTotWinLoss, wStatus, wSysStage, wCurDateTime
		FROM dbo.eCustExternalRoll AS ecer
		UNION
		SELECT RowID, wCompNo, wDate, wShift, wAgentCodeIn, wCustomerRid, wCurrCode, wTotRollingAmt, wRollTranRid,
		wTotWinLoss, wStatus, wSysStage, wCurDateTime 
		FROM arch.vwCustExternalRoll AS vcer
	), cteAllCustExternalRollDtl AS
	(
		SELECT RowID, wUpdDt, wUpdBy, wCustExternalRollRid, wSysStatus, wType, wCurDateTime, wAmount, wResponseStatus 
		FROM dbo.eCustExternalRollDtl AS ecerd
		UNION
		SELECT RowID, wUpdDt, wUpdBy, wCustExternalRollRid, wSysStatus, wType, wCurDateTime, wAmount, wResponseStatus  
		FROM arch.vwCustExternalRollDtl AS vcerd
	)
	SELECT ecerd.RowID,
		ecerd.wCustExternalRollRid,
		ecer.wCompNo,
		ecer.wDate,
		ecer.wShift,
		ecer.wAgentCodeIn,
		ma.wAgentCode_Display,
		ecer.wCustomerRid,
		mc.wCustCName,
		mce.wCustomerID AS wCustExternalCustID,
		ecer.wCurrCode,
		ecer.wRollTranRid,
		ecer.wTotRollingAmt,
		ecer.wTotWinLoss,
		ecer.wStatus,
		ecer.wSysStage,
		ecerd.wCurDateTime,
		ecerd.wType,
		ecerd.wAmount,
		ecerd.wSysStatus,
		ecerd.wResponseStatus,
		ecerd.wUpdBy,
		ecerd.wUpdDt
	FROM cteAllCustExternalRoll ecer
	INNER JOIN cteAllCustExternalRollDtl ecerd
		ON ecer.RowID = ecerd.wCustExternalRollRid
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ecer.wAgentCodeIn
	INNER JOIN dbo.mCustomer mc
		ON mc.RowID = ecer.wCustomerRid
	INNER JOIN dbo.mCustExternal mce
		ON mce.wCustomerRid = mc.RowID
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
			ecerd.wType = @pType
			OR @pType = ''
			)
		AND (
			ecer.wStatus = @pStatus
			OR @pStatus = 'A'
			)
		AND (
			ecerd.wSysStatus = @pSysStatus
			OR @pSysStatus = 'A'
			)
		AND (
			@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp) --2017-05-17 R#30577 加上wLineGrp處理
		    )
	ORDER BY ecer.wCurDateTime DESC 
END
GO
