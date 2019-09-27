SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCRMPlaceCnt] (
	/*		
		exec spqGetCRMPlaceCnt 0, '201405'
		
	*/
	@pCompNo INT,
	@pYearMth AS VARCHAR(6)
	)
AS
BEGIN
	DECLARE @sPrevYearMth VARCHAR(6),
		@sCurrYearMth VARCHAR(6),
		@sPrevPeriodStartDate DATETIME2(7),
		@sDefaultMainCompNo INT

	SET @sDefaultMainCompNo = CASE WHEN @pCompNo = 0 THEN dbo.fnGetMainCompNo(NULL, '') ELSE @pCompNo END

	SELECT @sCurrYearMth = (wYear + wMonth)
	FROM mSettlePeriod
	WHERE wYear = substring(@pYearMth, 1, 4)
		AND wMonth = substring(@pYearMth, 5, 2)
		AND wCompNo = @sDefaultMainCompNo

	SET @sPrevYearMth = dbo.fnAddYearMth(@sCurrYearMth, - 1)

	SELECT @sPrevPeriodStartDate = wStartDateTime
	FROM mSettlePeriod
	WHERE wYear + wMonth = @sPrevYearMth
		AND wCompNo = @sDefaultMainCompNo
		--select @sCurrYearMth, @sPrevYearMth, @sPrevPeriodStartDate; return
		

	;WITH cteWinLoss
	AS (
		SELECT wRollTranNo,
			wCompNo,
			wStatus AS wPlaceStatus,
			wTableCodeIn
		FROM eCustWinLossTran
		WHERE wDate >= @sPrevPeriodStartDate
		),
	cteRollDtl
	AS (
		SELECT rd.wTranNo,
			MAX(rd.wCompNo) AS wCompNo,
			SUM(rd.wRolling) AS wRolling,
			MAX(ertdi.wIOURefNo) AS wIOURefNo,
			MAX(rd.wYear + rd.wMonth) AS wYearMth
		FROM eRollTranDtl rd	
		INNER JOIN eRollTran rt
			ON rt.wTranNo = rd.wTranNo
		left JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=rd.RowID
		WHERE rd.wDate >= @sPrevPeriodStartDate
			AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
		GROUP BY rd.wTranNo
		)
	SELECT w.wCompNo,
		SUM(CASE WHEN wPlaceStatus = 'O' THEN 1 ELSE 0 END) AS wCurrRollCnt,
		SUM(CASE WHEN wPlaceStatus = 'O' THEN isnull(rd.wRolling, 0) ELSE 0 END) AS wCurrRolling,
		SUM(CASE WHEN wPlaceStatus = 'O'
					AND (wIOURefNo != '') THEN 1 ELSE 0 END) AS wCurrIOUCnt,
		SUM(CASE WHEN wPlaceStatus = 'O'
					AND (wIOURefNo != '') THEN isnull(rd.wRolling, 0) ELSE 0 END) AS wCurrIOU,
		SUM(CASE WHEN rd.wYearMth = @sPrevYearMth THEN 1 ELSE 0 END) AS wPrevMthRollCnt,
		SUM(CASE WHEN rd.wYearMth = @sCurrYearMth THEN 1 ELSE 0 END) AS wCurrMthRollCnt,
		SUM(CASE WHEN wPlaceStatus = 'O'
					AND ISNULL(wTableCodeIn, '') != '' THEN 1 ELSE 0 END) AS wCurrVIPRoomCnt,
		SUM(CASE WHEN wPlaceStatus = 'O'
					AND ISNULL(wTableCodeIn, '') = '' THEN 1 ELSE 0 END) AS wCurrMassCnt,
		SUM(CASE WHEN wPlaceStatus = 'O'
					AND ISNULL(wRefNoBPlay, '') != '' THEN 1 ELSE 0 END) AS wCurrBPlayCnt,
		SUM(CASE WHEN wPlaceStatus = 'O'
					AND ISNULL(wIsOperateTran, '') = 'Y' THEN 1 ELSE 0 END) AS wCurrOperateCnt
	FROM  cteWinLoss AS w
		LEFT JOIN cteRollDtl rd
			ON rd.wTranNo = w.wRollTranNo
		LEFT JOIN eRollTran r WITH (NOLOCK)
			ON r.wTranNo = w.wRollTranNo
	WHERE @pCompNo = 0
		OR w.wCompNo = @pCompNo
	GROUP BY w.wCompNo
	ORDER BY w.wCompNo
END




GO
