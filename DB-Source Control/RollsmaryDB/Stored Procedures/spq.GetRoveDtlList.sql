SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE PROCEDURE [spq].[GetRoveDtlList] (@pTranNo VARCHAR(14))
AS
BEGIN
    /*
		版面：戶口 > 巨額報表管理
	*/
    --SET NOCOUNT ON added to prevent extra result sets from
    --interfering with SELECT statements.
    SET NOCOUNT ON;

    WITH cteAllRoveTranDtl AS (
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
    SELECT
	   mc.wCName AS wCompCName,
	   ma.wAgentCode_Display,
	   mu.wCName AS wUpdByName,
	   ertd.RowID,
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
	   ertd.wRemark
    FROM cteAllRoveTranDtl ertd
    LEFT JOIN mCompany mc ON mc.wCompNo = ertd.wCompNo
    LEFT JOIN mAgent ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
    LEFT JOIN mUsr mu ON mu.RowID = ertd.wUpdBy
    WHERE (@pTranNo = ertd.wTranNo)
		AND wIsVoid = 'N';



END;



GO
