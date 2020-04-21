SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetRoveTranDtl] 10000000019186

CREATE PROCEDURE [spq].[GetRoveTranDtl]
	@pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllRoveTran AS (
	   SELECT wTranNo, RowID FROM dbo.eRoveTran AS ert
	--    UNION ALL
	--    SELECT wTranNo, RowID FROM arch.vwRoveTran AS vrt
     ), cteAllRoveTranDtl AS (
	   SELECT ertd.RowID,
			ertd.wCompNo,
			ertd.wDate,
			ertd.wAgentCodeIn,
			ertd.wTranNo,
			ertd.wTranType,
			ertd.wTenderType,
			ertd.wAmountHKD,
			ertd.wCurrCode,
			ertd.wFxRate,
			ertd.wAmount,
			ertd.wCountry,
			ertd.wBankConc,
			ertd.wTicketRefNo,
			ertd.wRelName,
			ertd.wXBR,
			ertd.wRefTable,
			ertd.wRefRIDs,
			ertd.wCurDateTime,
			ertd.wUpdBy,
			ertd.wUpdDt,
			ertd.wAuthBy,
			ertd.wIsVoid,
			ertd.wRemark FROM dbo.eRoveTranDtl AS ertd
	--    UNION ALL
	--    SELECT vrtd.RowID,
	-- 		vrtd.wCompNo,
	-- 		vrtd.wDate,
	-- 		vrtd.wAgentCodeIn,
	-- 		vrtd.wTranNo,
	-- 		vrtd.wTranType,
	-- 		vrtd.wTenderType,
	-- 		vrtd.wAmountHKD,
	-- 		vrtd.wCurrCode,
	-- 		vrtd.wFxRate,
	-- 		vrtd.wAmount,
	-- 		vrtd.wCountry,
	-- 		vrtd.wBankConc,
	-- 		vrtd.wTicketRefNo,
	-- 		vrtd.wRelName,
	-- 		vrtd.wXBR,
	-- 		vrtd.wRefTable,
	-- 		vrtd.wRefRIDs,
	-- 		vrtd.wCurDateTime,
	-- 		vrtd.wUpdBy,
	-- 		vrtd.wUpdDt,
	-- 		vrtd.wAuthBy,
	-- 		vrtd.wIsVoid,
	-- 		vrtd.wRemark FROM arch.vwRoveTranDtl AS vrtd
	)
	SELECT rtd.RowID, rtd.wCompNo, rtd.wDate, rtd.wAgentCodeIn, rtd.wTranNo, rtd.wTranType, rtd.wTenderType, rtd.wAmountHKD, 
			rtd.wCurrCode, rtd.wFxRate, rtd.wAmount, rtd.wCountry, rtd.wBankConc, rtd.wTicketRefNo, rtd.wRelName, rtd.wXBR, 
			rtd.wRefTable, rtd.wRefRIDs, rtd.wCurDateTime, rtd.wUpdBy, rtd.wUpdDt, rtd.wAuthBy, rtd.wIsVoid, rtd.wRemark
	FROM cteAllRoveTran rt
	INNER JOIN cteAllRoveTranDtl rtd
	ON rtd.wTranNo = rt.wTranNo
	WHERE rt.RowID = @pRowID
	
END

GO
