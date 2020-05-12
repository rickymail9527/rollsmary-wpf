SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranSectionTempForCheck] (
/*  版面： 營運管理Dtl
	Remark:	 	保存前檢查是否有修改佔成		@Before_SaveCommand 
	Exec  [spq].[GetOperateTranSectionTempForCheck] 142345,1,1
*/

	@pOperateTranDtlRID BIGINT,
	@pLastSectionNo		INT,
	@pStatusPlace		VARCHAR(5)

	)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT   wOperateTranDtlRID , temp.wCompNo , wXMLOperateTranCompLst,wOperateTranCompChgLst, wCurrentSectionNo , wCurrentSectionRolling , wCurrentSectionWinLoss ,
			 wNextCapitalTemp , wNextCapitalTempRemark , wNextOnTableCapitalAmt , temp.wNextRemark,temp.wCurrentSectionRemark, temp.wIntroduceRemark,temp.wDefaultMainCompNo, temp.wGunterPassword , 
			 wDefaultMainCompNo , wSettleShift ,temp.wUpdBy,temp.wStatusPlace,otd.wLastSectionNo
	 FROM dbo.eOperateTranSectionTemp AS temp 
	 INNER JOIN dbo.eOperateTranDtl AS otd ON temp.wOperateTranDtlRID = otd.RowID AND temp.wCurrentSectionNo = @pLastSectionNo
	 WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND temp.wStatusPlace = @pStatusPlace
END









GO
