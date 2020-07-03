SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetOPTranDtlSection_ByRefNo]
(
	/*
	版面:	營運管理-->保存，結算，場面管理-->確認   
	Remark: 需要把數據同步到RollsMary

    2019-11-18_10:59:53 OP#35207  在opt.eOPTranDtlSection 加一加wGameSite 的column 
	*/
	@pRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT ot.wRefNo, otd.wSeqNo, otds.wSectionNo, otd.wCompNo, otd.wCageCodeIn, otd.wDate, otd.wShift, otd.wPeriodCodeIn,
		   otd.wAgentCodeIn, otd.wIntroducer, otd.wRollTranNo, otds.wMutiplyPercentage, otd.wCommType, otd.wStatusPlace, 
		   otd.wStatusOperate,otds.wCapital, otd.wCapitalCurrCode, otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustAmount, 
		   otd.wCustCurrCode, otd.wCustFxRate, otd.wCustFxRateDiv,
		   otds.wAmount, otds.wRolling, otds.wWinLoss, otds.RowID AS wImportRid,otd.wSettleCurrCode, otds.wAmount AS wSettleAmount,
		    otd.wGameSite --OP#35207  在opt.eOPTranDtlSection 加一加wGameSite 的column 
	FROM dbo.eOperateTran ot
	LEFT JOIN dbo.eOperateTranDtl otd ON otd.wOperateTranRID = ot.RowID
	LEFT JOIN dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = otd.RowID
	WHERE ot.wRefNo = @pRefNo --一定需要有單號才行
END

GO
