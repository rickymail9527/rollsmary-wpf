SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranSectionTemp] (
/*  版面：場面管理->場面確認
	Remark:	 要求修改佔成,確認後發SMS調用			@ProcessUpdateRatioSMS 
	Exec  [spq].[GetOperateTranSectionTemp] 30138
*/

	@pOperateTranDtlRID BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT   wOperateTranDtlRID , temp.wCompNo , wXMLOperateTranCompLst,wOperateTranCompChgLst, wCurrentSectionNo , wCurrentSectionRolling , wCurrentSectionWinLoss ,
			 wNextCapitalTemp , wNextCapitalTempRemark , wNextOnTableCapitalAmt , temp.wNextRemark,temp.wCurrentSectionRemark, temp.wIntroduceRemark,temp.wDefaultMainCompNo, temp.wGunterPassword , 
			 wDefaultMainCompNo , wSettleShift ,temp.wUpdBy,temp.wStatusPlace,otd.wLastSectionNo,temp.wOpenAmountStr --開工金額 R#31279 2017-05-08
	 FROM dbo.eOperateTranSectionTemp AS temp 
	 INNER JOIN dbo.eOperateTranDtl AS otd ON temp.wOperateTranDtlRID = otd.RowID AND temp.wCurrentSectionNo = (otd.wLastSectionNo - 1)
	 WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND temp.wStatusPlace = '2'
END








GO
