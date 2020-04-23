SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec spq.GetRollTranDtlByTranNo '10000000160366'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetRollTranDtlByTranNo_Print]
(
	/*版面:賬房轉碼*/
	@pTranNo varchar(14) -- get outstanding when = -1, otherwise get by tranNo
	, @pRowID BIGINT
)
AS

--jackytest
--declare @pTranNo varchar(14) = '70000000101887'

BEGIN
	SET NOCOUNT ON;

	-- for dbml
	--DECLARE @sResult TABLE
	--(
	--	[RowID] BIGINT,
	--	[wCompNo] INT,
	--	[wCageCodeIn] VARCHAR(14),
	--	[wTranNo] VARCHAR(14),
	--	[wSeqNo] INT,
	--	[wDate] DATE,
	--	[wShift] CHAR(1),
	--	[wRollDateTime] DATETIME2(7),
	--	[wCashType] VARCHAR(5),
	--	[wRolling] NUMERIC(22, 4),
	--	[wDailyBal] NUMERIC(22, 4),
	--	[wMthBal] NUMERIC(22, 4),
	--	[wRemark] NVARCHAR(100),
	--	[wSetType] VARCHAR(5),
	--	[wUpdBy] BIGINT,
	--	[wUpdDt] DATETIME2(7),
	--	[wPrtPage] INT,
	--	[wPrtRow] INT,
	--	[wYear] VARCHAR(4),
	--	[wMonth] VARCHAR(2),
	--	[wIOURefNo] VARCHAR(50),
	--	[wCardCode] NVARCHAR(5),
	--	[wPeriodCodeIn] VARCHAR(14),
	--	[wCurrCode] VARCHAR(3),
	--	[wCounter] VARCHAR(2),
	--	[wAgentStaffName] NVARCHAR(50),
	--	[wRollTranRolling] NUMERIC(38, 4),
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wAgentCode] NVARCHAR(20),
	--	[wInDateTime] DATETIME2(7),
	--	[wOutDateTime] DATETIME2(7),
	--	[wAgentCode_Old] NVARCHAR(20),
	--	[wAgentCode_Src] NVARCHAR(20),
	--	[wCName] NVARCHAR(50),
	--	[wAgentCode_Display] NVARCHAR(30),
	--	[wLineGrp] NVARCHAR(10),
	--	[wSort1] NVARCHAR(20),
	--	[wSort2] NVARCHAR(20),
	--	[wSort3] NVARCHAR(20),
	--	[wCageCName] NVARCHAR(30),
	--	[wCashAmt] NUMERIC(38, 4),
	--	[wCapitalAmt] NUMERIC(38, 4),
	--	[wIOUAmt] NUMERIC(38, 4),
	--	[wCIOUAmt] NUMERIC(38, 4),
	--	[wMIOUAmt] NUMERIC(38, 4),
	--	[wCashRatioAmt] NUMERIC(38, 4),
	--	[wCapitalRatioAmt] NUMERIC(38, 4),
	--	[wIOURatioAmt] NUMERIC(38, 4),
	--	[wCIOURatioAmt] NUMERIC(38, 4),
	--	[wMIOURatioAmt] NUMERIC(38, 4),
	--	[wCashRatio] NUMERIC(38, 4),
	--	[wCapitalRatio] NUMERIC(38, 4),
	--	[wIOURatio] NUMERIC(38, 4),
	--	[wCIOURatio] NUMERIC(38, 4),
	--	[wMIOURatio] NUMERIC(38, 4),
	--	[wUpdCName] NVARCHAR(30),
	--	[wChipCode] VARCHAR(10),
	--	[wIsMthInterestRoll] CHAR(1),
	--	[wIsLocalCapital] CHAR(1),
	--	[wRefNoOperate] VARCHAR(200),
	--	[wRefNoForeign] VARCHAR(200),
	--	[wRefNoBPlay] VARCHAR(200),
	--	[wSettleInstantTranNo] VARCHAR(20),
	--	[wCageDailyBal] NUMERIC(22, 4),
	--	[wPlayType] VARCHAR(10),
	--	[wCustType] CHAR(1),
	--	[wTelbSessionID] BIGINT,
	--	[wCageMthBal] NUMERIC(22, 4),
	--	[wAuthBy] BIGINT,
	--	[wRollSource] VARCHAR(15),
	--	[wGuid] VARCHAR(30),
	--	[wShowType] VARCHAR(3),
	--	[wSettleCurrCode] VARCHAR(3),
	--	[wPlaceUpdBy] BIGINT
	--);



	--SELECT * FROM @sResult
	--RETURN



	DECLARE @sTranNo VARCHAR(14) = @pTranNo, @sRowID BIGINT = @pRowID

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
		AND RowID = @sRowID
	)
	
	SELECT * 
	INTO #sRollTranDtl 
	FROM cteAllRollTranDtl
	CREATE UNIQUE INDEX tmp_UQ_RolltranDtl ON #sRollTranDtl (RowID);
	
	;WITH cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr 
		--UNION ALL
		--SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr 
	)
	
	-- Performance Test
	SELECT 
		rtdr.wReferRID, 
		wCashAmt = SUM(IIF(wRollTypeCode = 'C', wRollInput, 0)),
		wCapitalAmt = SUM(IIF(wRollTypeCode = 'S', wRollInput, 0)),
		wIOUAmt = SUM(IIF(wRollTypeCode = 'I', wRollInput, 0)),
		wCIOUAmt = SUM(IIF(wRollTypeCode = 'CI', wRollInput, 0)),
		wMIOUAmt = SUM(IIF(wRollTypeCode = 'MI', wRollInput, 0)),
		wCashRatioAmt = SUM(IIF(wRollTypeCode = 'C', wRollRatio, 0)),
		wCapitalRatioAmt = SUM(IIF(wRollTypeCode = 'S', wRollRatio, 0)),
		wIOURatioAmt = SUM(IIF(wRollTypeCode = 'I', wRollRatio, 0)),
		wCIOURatioAmt = SUM(IIF(wRollTypeCode = 'CI', wRollRatio, 0)),
		wMIOURatioAmt = SUM(IIF(wRollTypeCode = 'MI', wRollRatio, 0)),
		wCashRatio = SUM(IIF(wRollTypeCode = 'C', wRatio, 0)),
		wCapitalRatio = SUM(IIF(wRollTypeCode = 'S', wRatio, 0)),
		wIOURatio = SUM(IIF(wRollTypeCode = 'I', wRatio, 0)),
		wCIOURatio = SUM(IIF(wRollTypeCode = 'CI', wRatio, 0)),
		wMIOURatio = SUM(IIF(wRollTypeCode = 'MI', wRatio, 0))
	INTO
		#sRollTranDtlRatioResult
	FROM 
		#sRollTranDtl rtd 
	INNER JOIN
		cteAllRollTranDtlRatio rtdr ON rtd.rowid = rtdr.wReferRid
	GROUP BY
		rtdr.wReferRID

	CREATE UNIQUE INDEX tmp_UQ_RollTranDtlRatio ON #sRollTranDtlRatioResult (wReferRid);

	SELECT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
		 rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, 
		 rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow,
		  rtd.wYear, rtd.wMonth, rtd.wIOURefNo, rt.wCardCode, rtd.wPeriodCodeIn, rtd.wCurrCode, rt.wCounter, rt.wAgentStaffName,

		    --CASE WHEN rtd.wRollTranBal IS NULL THEN (SELECT SUM(wRolling) FROM dbo.eRolltranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo )ELSE rtd.wRollTranBal END AS wRollTranRolling, 
		   (SELECT SUM(wRolling) FROM #sRollTranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo ) AS wRollTranRolling,

		   rtd.wAgentCodeIn, a.wAgentCode, rt.wInDateTime, rt.wOutDateTime
		  ,a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display, a.wLineGrp, a.wSort1, a.wSort2, a.wSort3, c.wCName AS wCageCName

		  , rtdr.wCashAmt
		  , rtdr.wCapitalAmt
		  , rtdr.wIOUAmt
		  , rtdr.wCIOUAmt
		  , rtdr.wMIOUAmt

		  , rtdr.wCashRatioAmt
		  , rtdr.wCapitalRatioAmt
		  , rtdr.wIOURatioAmt
		  , rtdr.wCIOURatioAmt
		  , rtdr.wMIOURatioAmt

		  ,rtdr.wCashRatio, rtdr.wCapitalRatio, rtdr.wIOURatio, rtdr.wCIOURatio, rtdr.wMIOURatio
		  
		  , u.wCName AS wUpdCName 
		  ,rt.wChipCode, ISNULL(rtd.wIsMthInterestRoll, 'N') AS wIsMthInterestRoll, ISNULL(rtd.wIsLocalCapital, 'N') AS wIsLocalCapital
		  ,rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rtd.wSettleInstantTranNo, rtd.wCageDailyBal, rt.wPlayType, ISNULL(rt.wCustType, 'N') AS wCustType, rt.wTelbSessionID, rtd.wCageMthBal, rtd.wAuthBy
		  ,rtd.wRollSource,rtd.wGuid,
		  rt.wShowType, rt.wSettleCurrCode, rtd.wPlaceUpdBy
		FROM #sRollTran AS rt WITH (NOLOCK)INNER JOIN
			 #sRollTranDtl AS rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo INNER JOIN
			 #sRollTranDtlRatioResult AS rtdr ON rtdr.wReferRID = rtd.RowID INNER JOIN
             dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' INNER JOIN
             dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy INNER JOIN
			 dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn 
		 WHERE rtd.wTranNo = @sTranNo 
		 ORDER BY wSeqNo DESC;

		IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
        DROP TABLE #sRollTran;

		IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
        DROP TABLE #sRollTranDtl;

		DROP TABLE IF EXISTS #sRollTranDtlRatioResult;

END
GO
