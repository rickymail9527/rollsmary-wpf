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
	--for dbml
	--DECLARE @rtn TABLE(		
 --      RowID BIGINT NOT NULL,
 --      wCompNo INT NOT NULL,
 --      wCageCodeIn VARCHAR(14),
 --      wTranNo VARCHAR(14),
 --      wSeqNo INT NOT NULL,
 --      wDate DATE,
 --      wShift CHAR(1) NOT NULL,
 --      wRollDateTime DATETIME2(7) NOT NULL,
 --      wCashType VARCHAR(5) NOT NULL,
 --      wRolling DECIMAL(22,4) NOT NULL,
 --      wDailyBal DECIMAL(22,4) NOT NULL,
 --      wMthBal DECIMAL(22,4) NOT NULL,
 --      wRemark NVARCHAR(100),
 --      wSetType VARCHAR(5),
 --      wUpdBy BIGINT,
 --      wUpdDt DATETIME2(7),
 --      wPrtPage INT,
 --      wPrtRow INT,
 --      wYear VARCHAR(4),
 --      wMonth VARCHAR(2),
 --      wIOURefNo VARCHAR(50),
 --      wCardCode NVARCHAR(5),
 --      wPeriodCodeIn VARCHAR(14),
 --      wCurrCode VARCHAR(3) NOT NULL,
 --      wCounter VARCHAR(2) NOT NULL,
 --      wAgentStaffName NVARCHAR(50),
 --      wRollTranRolling DECIMAL(22,4),
 --      wAgentCodeIn VARCHAR(14),
 --      wAgentCode NVARCHAR(20),
 --      wInDateTime DATETIME2(7),
 --      wOutDateTime DATETIME2(7),
 --      wAgentCode_Old NVARCHAR(20),
 --      wAgentCode_Src NVARCHAR(20),
 --      wCName NVARCHAR(50),
 --      wAgentCode_Display NVARCHAR(30),
 --      wLineGrp NVARCHAR(10),
 --      wSort1 NVARCHAR(20),
 --      wSort2 NVARCHAR(20),
 --      wSort3 NVARCHAR(20),
 --      wCageCName NVARCHAR(30),
 --      wCashAmt DECIMAL(18,4),
 --      wCapitalAmt DECIMAL(18,4),
 --      wIOUAmt DECIMAL(18,4),
 --      wCIOUAmt Decimal(18,4),
 --      wMIOUAmt Decimal(18,4) NOT NULL,
 --      wCashRatioAmt DECIMAL(18,4),
 --      wCapitalRatioAmt DECIMAL(18,4),
 --      wIOURatioAmt DECIMAL(18,4),
 --      wCIOURatioAmt DECIMAL(18,4),
 --      wMIOURatioAmt DECIMAL(18,4),
 --      wCashRatio DECIMAL(18,4) NOT NULL,
 --      wCapitalRatio DECIMAL(18,4),
 --      wIOURatio DECIMAL(18,4),
 --      wCIOURatio DECIMAL(18,4),
 --      wMIOURatio DECIMAL(18,4),
 --      wUpdCName NVARCHAR(30),
 --      wChipCode VARCHAR(10),
 --      wIsMthInterestRoll CHAR(1),
 --      wIsLocalCapital CHAR(1) NOT NULL,
 --      wRefNoOperate VARCHAR(200),
 --      wRefNoForeign VARCHAR(200),
 --      wRefNoBPlay VARCHAR(200),
 --      wSettleInstantTranNo VARCHAR(20),
 --      wCageDailyBal DECIMAL(22,4),
 --      wPlayType VARCHAR(10),
 --      wCustType CHAR(1),
 --      wTelbSessionID BIGINT,
 --      wCageMthBal DECIMAL(22,4),
 --      wAuthBy BIGINT,
 --      wRollSource VARCHAR(15) NOT NULL,
 --      wGuid VARCHAR(30) NOT NULL,
 --      wShowType VARCHAR(3),
 --      wSettleCurrCode VARCHAR(3) NOT NULL,
 --      wPlaceUpdBy BIGINT NOT NULL,
	--   wSection INT,
	--   wSectionStatus Varchar(10)
	--)
	--SELECT * FROM @rtn


	


	DECLARE @sTranNo VARCHAR(14) = @pTranNo;
    DECLARE @sSectionMax INT=0;


	;With cteAllRollTran AS
	(
		--Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		--wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode
		--from arch.vwRollTran WITH (nolock)
		--UNION ALL
		Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode,wStatus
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
		wRollSource, wGuid, wCageMthBal, wAuthBy, wPlaceUpdBy,wSection
		from dbo.eRollTranDtl WITH (nolock)
		WHERE wTranNo = @sTranNo
	)
	
	SELECT * 
	INTO #sRollTranDtl 
	FROM cteAllRollTranDtl
	CREATE UNIQUE INDEX tmp_UQ_RolltranDtl ON #sRollTranDtl (RowID);

	 SELECT  @sSectionMax = MAX(etd.wSection) 
	 FROM dbo.eRollTranDtl AS etd
	 WHERE etd.wTranNo = @sTranNo

	;WITH cteAllRollTranDtlSectionStatus AS
    (
	   SELECT etd.wSection,CASE WHEN etd.wSection < @sSectionMax THEN 'SUSPEND' ELSE 
	   (CASE WHEN et.wStatus='C' AND etd.wSection =@sSectionMax THEN 'FINISHED' ELSE (IIF(ercd.RowID IS NOT NULL,'SUSPEND','ACTIVE')) END) 
	    END AS wSectionStatus
	   FROM dbo.eRollTranDtl AS etd
	   INNER JOIN dbo.eRollTran AS et ON etd.wTranNo = et.wTranNo
	   LEFT JOIN dbo.eRollingCentreDtl AS ercd ON ercd.wRefNo = etd.wTranNo AND ercd.wType = 'R_SUSPEND' AND ercd.wStatus = 'O'
	   WHERE etd.wTranNo = @sTranNo
	),cteAllRollTranDtlGroupBySection AS (
	   SELECT wSection,wSectionStatus
	   FROM cteAllRollTranDtlSectionStatus
	   GROUP BY wSection,wSectionStatus
	) 

	SELECT * 
	INTO #sRollTranDtlSectionStatus
	FROM cteAllRollTranDtlGroupBySection 
	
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
		   (SELECT SUM(wRolling) FROM #sRollTranDtl srtd WHERE srtd.wTranNo = rtd.wTranNo AND srtd.wSeqNo <= rtd.wSeqNo AND rtd.wSection = srtd.wSection ) AS wRollTranRolling,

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
		  rt.wShowType, rt.wSettleCurrCode, rtd.wPlaceUpdBy,rtd.wSection,rtdss.wSectionStatus
		FROM #sRollTran AS rt WITH (NOLOCK)INNER JOIN
			 #sRollTranDtl AS rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo LEFT JOIN 
			 #sRollTranDtlSectionStatus AS rtdss ON rtd.wSection = rtdss.wSection INNER JOIN
			 --#sRollTranDtlRatioResult AS rtdr ON rtdr.wReferRID = rtd.RowID INNER JOIN
             dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus <> 'T' INNER JOIN
             dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy INNER JOIN
			 dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn 
		 WHERE rtd.wTranNo = @sTranNo ORDER BY wSeqNo Desc;

		IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
        DROP TABLE #sRollTran;

		IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
        DROP TABLE #sRollTranDtl;

		IF OBJECT_ID('tempdb..#sRollTranDtlSectionStatus') IS NOT NULL
        DROP TABLE #sRollTranDtlSectionStatus;

		--DROP TABLE IF EXISTS #sRollTranDtlRatioResult;

END
GO
