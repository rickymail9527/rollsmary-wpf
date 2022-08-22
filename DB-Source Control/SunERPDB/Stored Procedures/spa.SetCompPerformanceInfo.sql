SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SetCompPerformanceInfo](
	-- Add the parameters for the stored procedure here
	@pDate DATE,		-- Schedule Exec Date
	@pIsInsert CHAR(1)	-- 'Y'/'N' Determine Insert Record or Select Record
)
AS
BEGIN	
	--EXEC [spa].[SetCompPerformanceInfo] '2017-11-15', 'N'

	SET NOCOUNT ON;

	IF(@pDate IS NULL)
	BEGIN
		SET @pDate = DATEADD(DAY, -1, dbo.FnUTC8Now());
	END

	CREATE TABLE #sResult(
		wDate date,
		wCompNo int,
		wCageCodeIn varchar(14),
		wTableCnt int,
		wCurrCode varchar(3),
		wRoll_C numeric(18, 4),
		wRoll_S numeric(18, 4),
		wRoll_I numeric(18, 4),
		wRoll_CI numeric(18, 4),
		wRoll_MI numeric(18, 4),
		wRoll_C_HKD numeric(18, 4),
		wRoll_S_HKD numeric(18, 4),
		wRoll_I_HKD numeric(18, 4),
		wRoll_CI_HKD numeric(18, 4),
		wRoll_MI_HKD numeric(18, 4),
		wWinLoss numeric(18, 4),
		wInPlaceTime numeric(6, 2),
		wCustWinLossTranCnt int,
		wAgentCnt int,
		wRollTranCnt int,
		wTips numeric (18, 4),
		wBookingCnt int,
		wShowType varchar(3),
		wUpdDt datetime2(7),
	)

	CREATE TABLE #tmpRollTranCustWinLossTran(
		wDate date, 
		wCompNo int,
		wCageCodeIn varchar(14),
		wCurrCode varchar(3),
		wShowType varchar(3),
		wWinLoss numeric(18, 4),
		wRoll_C numeric(18, 4),
		wRoll_CI numeric(18, 4),
		wRoll_I numeric(18, 4),
		wRoll_S numeric(18, 4),
		wRoll_MI numeric(18, 4)
	)

	CREATE TABLE #tmpRollTranCnt(
		wDate date, 
		wCompNo int,
		wCageCodeIn varchar(14),
		wCurrCode varchar(3),
		wAgentCnt int,
		wRollTranCnt int
	)

	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	DECLARE @pYearMonth varchar(6) = FORMAT(CAST(@pDate AS DATE), 'yyyyMM')
	INSERT INTO #tmpCurrRate
	exec spq.GetCurrList_ALL '', 'HKD', @pYearMonth, ''

	;WITH cteCustWinLossTranByRollTranNo AS (
		SELECT ecwlt.wRollTranNo, SUM(ecwlt.wWinLoss) sumCustWinLoss
		FROM RollsMary.dbo.eCustWinLossTran ecwlt
		WHERE ecwlt.wDate = @pDate
		GROUP BY ecwlt.wRollTranNo
	)
	INSERT INTO #tmpRollTranCustWinLossTran
	SELECT ertd.wDate, ert.wCompNo, ert.wCageCodeIn, ertd.wCurrCode, ert.wShowType, SUM(cwlt.sumCustWinLoss) AS wWinLoss,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_C,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_CI,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_I,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_S,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_MI
	FROM RollsMary.dbo.eRollTran ert
		INNER JOIN RollsMary.dbo.eRollTranDtl ertd ON ert.wTranNo = ertd.wTranNo
		INNER JOIN RollsMary.dbo.eRollTranDtlRatio ertdr ON ertd.RowID = ertdr.wReferRID
		LEFT JOIN cteCustWinLossTranByRollTranNo cwlt ON ert.wTranNo = cwlt.wRollTranNo
	WHERE ertd.wDate = @pDate
	GROUP BY ertd.wDate, ert.wCompNo, ert.wCageCodeIn, ertd.wCurrCode, ert.wShowType
	
	INSERT INTO #tmpRollTranCnt
	SELECT ertd.wDate, ert.wCompNo, ert.wCageCodeIn, ertd.wCurrCode, 
		COUNT(distinct ert.wAgentCodeIn) AS wAgentCnt, 
		COUNT(distinct ertd.wTranNo) AS wRollTranCnt 
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN RollsMary.dbo.eRollTranDtl ertd ON ert.wTranNo = ertd.wTranNo
	WHERE ertd.wDate = @pDate 
	GROUP BY ertd.wDate, ert.wCompNo, ert.wCageCodeIn, ertd.wCurrCode

	;WITH cteCustWinLossTranCnt AS(
		SELECT cwlt.wDate, cwlt.wCompNo, cwlt.wCageCodeIn, cwlt.wCurrCode, 
			COUNT(RowID) AS wCustWinLossTranCnt,
			SUM(CAST(
				CASE WHEN cwlt.wStartTime > cwlt.wEndTime THEN 
					0
				ELSE
					DATEDIFF(HOUR, cwlt.wStartTime, cwlt.wEndTime)
				END AS NUMERIC(6, 2)
			)) AS wInPlaceTime
		FROM RollsMary.dbo.eCustWinLossTran cwlt WHERE wDate = @pDate
		GROUP BY cwlt.wDate, cwlt.wCompNo, cwlt.wCageCodeIn, cwlt.wCurrCode
	), cteBookingCnt AS (
		SELECT msc.wRollexCompNo, FORMAT(eb.wCrtDt, 'yyyy-MM-dd') AS wDate, COUNT(eb.wRefNo) AS wBookingCnt
		FROM CRM.dbo.eBooking eb 
		INNER JOIN CRM.dbo.mServiceCounter msc ON msc.RowID = eb.wReqCounterRid
		WHERE FORMAT(eb.wCrtDt, 'yyyy-MM-dd') = @pDate
		GROUP BY msc.wRollexCompNo, FORMAT(eb.wCrtDt, 'yyyy-MM-dd')
	), cteTableCnt AS (
		SELECT wCompNo, COUNT(RowID) AS wTableCnt
		FROM RollsMary.dbo.mTable
		WHERE wStatus = 'O'
		GROUP BY wCompNo
	)
	INSERT INTO #sResult(wDate, wCompNo, wCageCodeIn, wTableCnt, wCustWinLossTranCnt, wCurrCode, wRoll_C, wRoll_CI, wRoll_I, wRoll_S, wRoll_MI, 
		wRoll_C_HKD, wRoll_CI_HKD, wRoll_I_HKD, wRoll_S_HKD, wRoll_MI_HKD, wWinLoss, wInPlaceTime, wAgentCnt, wRollTranCnt, wTips, wBookingCnt, wShowType, wUpdDt)
	SELECT rtcwlt.wDate, rtcwlt.wCompNo, rtcwlt.wCageCodeIn,
		ISNULL(ctc.wTableCnt, 0),
		ISNULL(cwltc.wCustWinLossTranCnt, 0),
		rtcwlt.wCurrCode, 
		wRoll_C,
		wRoll_CI,
		wRoll_I,
		wRoll_S,
		wRoll_MI, 
		wRoll_C * curr.wFxRate AS wRoll_C_HKD,
		wRoll_CI * curr.wFxRate AS wRoll_CI_HKD,
		wRoll_I * curr.wFxRate AS wRoll_I_HKD,
		wRoll_S * curr.wFxRate AS wRoll_S_HKD,
		wRoll_MI * curr.wFxRate AS wRoll_MI_HKD,
		ISNULL(rtcwlt.wWinLoss, 0),
		ISNULL(cwltc.wInPlaceTime, 0),
		ISNULL(trtc.wAgentCnt, 0),
		ISNULL(trtc.wRollTranCnt, 0),
		0,
		ISNULL(cbc.wBookingCnt, 0),
		ISNULL(rtcwlt.wShowType, ''),
		dbo.fnUTC8Now()
	FROM #tmpRollTranCustWinLossTran rtcwlt
		LEFT JOIN #tmpRollTranCnt trtc ON trtc.wDate = rtcwlt.wDate AND rtcwlt.wCompNo = trtc.wCompNo AND rtcwlt.wCageCodeIn = trtc.wCageCodeIn AND rtcwlt.wCurrCode = trtc.wCurrCode 
		LEFT JOIN cteCustWinLossTranCnt cwltc ON cwltc.wDate = rtcwlt.wDate AND cwltc.wCompNo = rtcwlt.wCompNo 
			AND rtcwlt.wCageCodeIn = cwltc.wCageCodeIn AND rtcwlt.wCurrCode = cwltc.wCurrCode
		LEFT JOIN cteBookingCnt cbc ON cbc.wDate = rtcwlt.wDate AND cbc.wRollexCompNo = rtcwlt.wCompNo
		INNER JOIN cteTableCnt ctc ON ctc.wCompNo = rtcwlt.wCompNo
		LEFT JOIN #tmpCurrRate curr ON rtcwlt.wCurrCode = curr.wCurrCode
	WHERE rtcwlt.wDate = @pDate

	IF(@pIsInsert = 'Y')
	BEGIN
		IF(EXISTS(SELECT * FROM RollsMary.[stg].[mCompPerformanceInfo] WHERE wDate = @pDate))
		BEGIN	
			DELETE FROM RollsMary.[stg].[mCompPerformanceInfo] WHERE wDate = @pDate;
		END
		INSERT INTO RollsMary.[stg].[mCompPerformanceInfo](
			[wDate],[wCompNo],[wCageCodeIn],[wTableCnt],[wCurrCode],[wRoll_C],[wRoll_S],[wRoll_I],[wRoll_CI],[wRoll_MI],
			[wRoll_C_HKD],[wRoll_S_HKD],[wRoll_I_HKD],[wRoll_CI_HKD],[wRoll_MI_HKD],[wWinLoss],[wInPlaceTime],
			[wCustWinLossTranCnt],[wAgentCnt],[wRollTranCnt],[wTips],[wBookingCnt],[wShowType],[wUpdDt]
		)
		SELECT 		
			wDate,wCompNo,wCageCodeIn,wTableCnt,wCurrCode,wRoll_C,wRoll_S,wRoll_I,wRoll_CI,wRoll_MI,
			wRoll_C_HKD,wRoll_S_HKD,wRoll_I_HKD,wRoll_CI_HKD,wRoll_MI_HKD,wWinLoss,wInPlaceTime,wCustWinLossTranCnt,
			wAgentCnt,wRollTranCnt,wTips,wBookingCnt,wShowType,wUpdDt
		FROM #sResult 
		ORDER BY wDate, wCompNo, wCageCodeIn
	END
	ELSE
	BEGIN
		SELECT 
			wDate,wCompNo,wCageCodeIn,wTableCnt,wCurrCode,wRoll_C,wRoll_S,wRoll_I,wRoll_CI,wRoll_MI,
			wRoll_C_HKD,wRoll_S_HKD,wRoll_I_HKD,wRoll_CI_HKD,wRoll_MI_HKD,wWinLoss,wInPlaceTime,wCustWinLossTranCnt,
			wAgentCnt,wRollTranCnt,wTips,wBookingCnt,wShowType,wUpdDt
		FROM #sResult 
		ORDER BY wDate, wCompNo, wCageCodeIn
	END

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult;			
	IF OBJECT_ID('tempdb..#tmpRollTranCustWinLossTran') IS NOT NULL
		DROP TABLE #tmpRollTranCustWinLossTran;
	IF OBJECT_ID('tempdb..#tmpRollTranCnt') IS NOT NULL
		DROP TABLE #tmpRollTranCnt;		
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate;		
END
GO
