SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec spq.GetRollTranDtlByTranNo '10000000160366'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetRollTranDtlByTranNo]
(
	/*版面:賬房轉碼*/
	@pTranNo varchar(14) -- get outstanding when = -1, otherwise get by tranNo
)
AS

--jackytest
--declare @pTranNo varchar(14) = '70000000101887'

BEGIN
	SET NOCOUNT ON;

	DECLARE @sTranNo VARCHAR(14) = @pTranNo

	;With cteAllRollTran AS
	(
		--Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		--wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode
		--from arch.vwRollTran WITH (nolock)
		--UNION ALL
		Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode 
		from dbo.eRollTran WITH (nolock)
	)
		
	SELECT * 
	INTO #sRollTran
	FROM cteAllRollTran rt WHERE rt.wTranNo = @sTranNo
		
	
	;WITH  cteAllRollTranDtl AS
	(
		--Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		--wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		--wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		--wRollSource, wGuid, wCageMthBal, wAuthBy, wPlaceUpdBy
		--from arch.vwRollTranDtl WITH (nolock)
		--UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		wRollSource, wGuid, wCageMthBal, wAuthBy, wPlaceUpdBy 
		from dbo.eRollTranDtl WITH (nolock)
		WHERE wTranNo = @sTranNo
	)
	
	SELECT * 
	INTO #sRollTranDtl 
	FROM cteAllRollTranDtl
	CREATE UNIQUE INDEX tmp_UQ_RolltranDtl ON #sRollTranDtl (RowID);
	
	--;WITH cteAllRollTranDtlRatio AS (
	--	SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr 
	--	--UNION ALL
	--	--SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr 
	--)
	
	---- Performance Test
	--SELECT 
	--	rtdr.wReferRID, 
	--	wCashAmt = SUM(IIF(wRollTypeCode = 'C', wRollInput, 0)),
	--	wCapitalAmt = SUM(IIF(wRollTypeCode = 'S', wRollInput, 0)),
	--	wIOUAmt = SUM(IIF(wRollTypeCode = 'I', wRollInput, 0)),
	--	wCIOUAmt = SUM(IIF(wRollTypeCode = 'CI', wRollInput, 0)),
	--	wMIOUAmt = SUM(IIF(wRollTypeCode = 'MI', wRollInput, 0)),
	--	wCashRatioAmt = SUM(IIF(wRollTypeCode = 'C', wRollRatio, 0)),
	--	wCapitalRatioAmt = SUM(IIF(wRollTypeCode = 'S', wRollRatio, 0)),
	--	wIOURatioAmt = SUM(IIF(wRollTypeCode = 'I', wRollRatio, 0)),
	--	wCIOURatioAmt = SUM(IIF(wRollTypeCode = 'CI', wRollRatio, 0)),
	--	wMIOURatioAmt = SUM(IIF(wRollTypeCode = 'MI', wRollRatio, 0)),
	--	wCashRatio = SUM(IIF(wRollTypeCode = 'C', wRatio, 0)),
	--	wCapitalRatio = SUM(IIF(wRollTypeCode = 'S', wRatio, 0)),
	--	wIOURatio = SUM(IIF(wRollTypeCode = 'I', wRatio, 0)),
	--	wCIOURatio = SUM(IIF(wRollTypeCode = 'CI', wRatio, 0)),
	--	wMIOURatio = SUM(IIF(wRollTypeCode = 'MI', wRatio, 0))
	--INTO
	--	#sRollTranDtlRatioResult
	--FROM 
	--	#sRollTranDtl rtd 
	--INNER JOIN
	--	cteAllRollTranDtlRatio rtdr ON rtd.rowid = rtdr.wReferRid
	--GROUP BY
	--	rtdr.wReferRID

	--CREATE UNIQUE INDEX tmp_UQ_RollTranDtlRatio ON #sRollTranDtlRatioResult (wReferRid);

	SELECT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
		 rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, 
		 rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow,
		  rtd.wYear, rtd.wMonth, rtd.wIOURefNo, rt.wCardCode, rtd.wPeriodCodeIn, rtd.wCurrCode, rt.wCounter, rt.wAgentStaffName,

		    --CASE WHEN rtd.wRollTranBal IS NULL THEN (SELECT SUM(wRolling) FROM dbo.eRolltranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo )ELSE rtd.wRollTranBal END AS wRollTranRolling, 
		   (SELECT SUM(wRolling) FROM #sRollTranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo ) AS wRollTranRolling,

		   rtd.wAgentCodeIn, a.wAgentCode, rt.wInDateTime, rt.wOutDateTime
		  ,a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display, a.wLineGrp, a.wSort1, a.wSort2, a.wSort3, c.wCName AS wCageCName

		  ,Cast(0 as numeric(18,4)) as wCashAmt
		  ,Cast(0 as numeric(18,4)) as wCapitalAmt
		  ,Cast(0 as numeric(18,4)) as wIOUAmt
		  ,Cast(0 as numeric(18,4)) as wCIOUAmt
		  ,Cast(0 as numeric(18,4)) as wMIOUAmt
		  
		  ,Cast(0 as numeric(18,4)) as wCashRatioAmt
		  ,Cast(0 as numeric(18,4)) as wCapitalRatioAmt
		  ,Cast(0 as numeric(18,4)) as wIOURatioAmt
		  ,Cast(0 as numeric(18,4)) as wCIOURatioAmt
		  ,Cast(0 as numeric(18,4)) as wMIOURatioAmt

		  ,Cast(0 as numeric(18,4)) as wCashRatio
		  ,Cast(0 as numeric(18,4)) as wCapitalRatio
		  ,Cast(0 as numeric(18,4)) as wIOURatio
		  ,Cast(0 as numeric(18,4)) as wCIOURatio
		  ,Cast(0 as numeric(18,4)) as wMIOURatio
		  
		  , u.wCName AS wUpdCName 
		  ,rt.wChipCode, ISNULL(rtd.wIsMthInterestRoll, 'N') AS wIsMthInterestRoll, ISNULL(rtd.wIsLocalCapital, 'N') AS wIsLocalCapital
		  ,rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rtd.wSettleInstantTranNo, rtd.wCageDailyBal, rt.wPlayType, ISNULL(rt.wCustType, 'N') AS wCustType, rt.wTelbSessionID, rtd.wCageMthBal, rtd.wAuthBy
		  ,rtd.wRollSource,rtd.wGuid,
		  rt.wShowType, rt.wSettleCurrCode, rtd.wPlaceUpdBy
		FROM #sRollTran AS rt WITH (NOLOCK)INNER JOIN
			 #sRollTranDtl AS rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo INNER JOIN
			 --#sRollTranDtlRatioResult AS rtdr ON rtdr.wReferRID = rtd.RowID INNER JOIN
             dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' INNER JOIN
             dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy INNER JOIN
			 dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn 
		 WHERE rtd.wTranNo = @sTranNo ORDER BY wSeqNo DESC;

		IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
        DROP TABLE #sRollTran;

		IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
        DROP TABLE #sRollTranDtl;

		--DROP TABLE IF EXISTS #sRollTranDtlRatioResult;

END
GO
