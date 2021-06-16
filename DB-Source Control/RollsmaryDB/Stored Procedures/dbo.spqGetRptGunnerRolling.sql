SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- spqGetRptMCompany 10
CREATE PROCEDURE [dbo].[spqGetRptGunnerRolling] (
--EXEC [dbo].[spqGetRptGunnerRolling]   '','','2014-07-01','2015-07-31'

	@pAgentCodeIn AS VARCHAR(14),
	@pGunner AS VARCHAR(30),
	@pFDate AS DATE,
	@pTDate AS DATE
	)
AS
BEGIN
	SELECT 
		ROW_NUMBER() OVER (
				ORDER BY rt.wCompNo
				) AS RowID,
		rt.wCompNo,
		mc.wCName AS wCompName,
		wDate,
		wAgentCode_Display,
		wInDateTime,
		wOutDateTime,
		rt.wCurrCode,
		rt.wRolling,
		rt.wCustWinLoss,
		rgd.wGunnerID,
		rgd.wRolling AS wGunnerRolling
	FROM dbo.eRollTranGunnerDtl rgd
	INNER JOIN (
		SELECT 
			rt.wCompNo,
			rt.wDate,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCurrCode,
			rt.wTranNo,
			rt.wAgentCodeIn,
			rt.wCustWinLoss,
			SUM(erd.wRolling * erd.wFxRateChip) AS wRolling
		FROM dbo.eRollTran rt
		INNER JOIN dbo.eRollTranDtl erd
			ON rt.wTranNo = erd.wTranNo
		WHERE (
				@pAgentCodeIn = ''
				OR rt.wAgentCodeIn = @pAgentCodeIn
				)
			AND (rt.wDate BETWEEN @pFDate AND @pTDate)
		GROUP BY 
		rt.wCompNo,
		rt.wDate,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCurrCode,
			rt.wTranNo,
			rt.wAgentCodeIn,
			rt.wCustWinLoss
		) rt
		ON rgd.wTranNo = rt.wTranNo
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = rt.wAgentCodeIn
	INNER JOIN dbo.mCompany mc ON mc.wCompNo = rt.wCompNo
	WHERE (
			@pGunner = ''
			OR rgd.wGunnerID = @pGunner
			)
		AND rgd.wStatus = 'O'
END
GO
