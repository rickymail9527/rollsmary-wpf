SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTran_View_ByRowID_Queue]
(
	/*Get 所有Field,   vwRollTran*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼
	  vwRollTran _rollTran = pDb.vwRollTran.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();
	*/

	WITH cteAllCustWinLossTran AS (
			SELECT RowID, wRollTranNo, wWinLoss FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wRollTranNo, wWinLoss FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		), 
		cteAllRollTranDtlOperate AS (
		     SELECT wTranNo FROM dbo.eRollTranDtlOperate AS ertdo
		     UNION ALL
		     SELECT wTranNo FROM arch.vwRollTranDtlOperate AS vrtdo
	     ),
		cteCustWinLossTran AS (
			SELECT wRollTranNo, COUNT(*) AS wPlaceCount, SUM(wWinLoss) AS wPlaceWinLoss
                    FROM  cteAllCustWinLossTran
                     GROUP BY wRollTranNo), cteHasOperate AS
			(SELECT  wTranNo, COUNT(*) AS wOpCnt
			  FROM   cteAllRollTranDtlOperate
			  GROUP BY wTranNo),
		 cteAllRollTran AS
		(
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
			wCurrCode, wFxRate, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, 
			wAgentStaffName, wIsOperateTran, wIsCageFirst, wIsGrpFirst, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wTelbSessionID
			from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
			wCurrCode, wFxRate, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, 
			wAgentStaffName, wIsOperateTran, wIsCageFirst, wIsGrpFirst, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wTelbSessionID 
			from dbo.eRollTran WITH (nolock)
		),
		cteAllOperateTranDtl AS (
			 SELECT RowID, wStatusOperate, wAmount, wRolling, wStatusPlace, wWinLoss, wCapitalTemp, wRollTranNo FROM dbo.eOperateTranDtl AS eotd
			--  UNION ALL
			--  SELECT RowID, wStatusOperate, wAmount, wRolling, wStatusPlace, wWinLoss, wCapitalTemp, wRollTranNo FROM arch.vwOperateTranDtl AS votd
		),
		cteRollTran AS (  
		SELECT  rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
								  rt.wCurrCode, rt.wFxRate, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, ISNULL(rt.wStatus_Place, N'O') AS wStatus_Place, 
								  rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wAgentStaffName, rt.wIsOperateTran, a.wAgentCode, a.wCName, a.wLineGrp, a.wType AS wAgentType, 
								  a.wSort1, a.wSort2, a.wSort3, rt.wRollingKey AS wCapital, rt.wIsCageFirst, rt.wIsGrpFirst, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, cwt.wPlaceCount, 
								  cwt.wPlaceWinLoss, a.wAgentCode_Display, otd.RowID AS wOperateTranDtlRID, otd.wStatusOperate AS wOpStatusOperate, otd.wStatusPlace AS wOpStatusPlace, 
								  otd.wAmount AS wOpAmount, otd.wRolling AS wOpRolling, otd.wWinLoss AS wOpWinLoss, otd.wCapitalTemp AS wOpCapitalTemp, hasOp.wOpCnt, 
								  mc.wCName AS wCageName, rt.wTelbSessionID AS wTelbSessionID
		 FROM   cteAllRollTran AS rt LEFT OUTER JOIN
								  dbo.mAgent AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
								  cteCustWinLossTran AS cwt ON cwt.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
								  cteAllOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
								  cteHasOperate AS hasOp ON hasOp.wTranNo = rt.wTranNo LEFT OUTER JOIN
								  dbo.mCage AS mc ON mc.wCageCodeIn = rt.wCageCodeIn AND mc.wStatus = 'A'
           )
	 SELECT * FROM cteRollTran
		WHERE RowID = @pRowID;
END
GO
