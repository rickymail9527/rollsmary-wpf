
CREATE PROCEDURE [spq].[GetCRMPlaceCnt] (
	/*		
		exec spq.GetCRMPlaceCnt 0, '201405'
		
	*/
	@pCompNo INT,
	@pCageCodeIn varchar(14),
	@pYearMth AS VARCHAR(6)
	)
AS
BEGIN
	DECLARE @sPrevYearMth VARCHAR(6),
		@sCurrYearMth VARCHAR(6),
		@sPrevPeriodStartDate DATETIME2(7),
		@sDefaultMainCompNo INT,
		@sDefaultMainCageCodeIn varchar(14)

	SET @sDefaultMainCompNo = CASE WHEN @pCompNo = 0 THEN dbo.fnGetMainCompNo(NULL, '') ELSE @pCompNo END
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo And wCageCode ='001'

	SELECT @sCurrYearMth = (wYear + wMonth)
	FROM mSettlePeriod
	WHERE wYear = substring(@pYearMth, 1, 4)
		AND wMonth = substring(@pYearMth, 5, 2)
		AND wCompNo = @sDefaultMainCompNo
		And wCageCodeIn = @sDefaultMainCageCodeIn
	SET @sPrevYearMth = dbo.fnAddYearMth(@sCurrYearMth, - 1)

	SELECT @sPrevPeriodStartDate = wStartDateTime
	FROM mSettlePeriod
	WHERE wYear + wMonth = @sPrevYearMth
		AND wCompNo = @sDefaultMainCompNo
		And wCageCodeIn = @sDefaultMainCageCodeIn
		--select @sCurrYearMth, @sPrevYearMth, @sPrevPeriodStartDate; return
		

	;WITH cteWinLoss
	AS (
		SELECT wRollTranNo,
			wCompNo,
			wCageCodeIn,
			wStatus AS wPlaceStatus,
			wTableCodeIn
		FROM eCustWinLossTran
		WHERE wDate >= @sPrevPeriodStartDate
		),
	cteRollDtl
	AS (
		SELECT rd.wTranNo,
			MAX(rd.wCompNo) AS wCompNo,
			MAX(rd.wCageCodeIn) AS wCageCodeIn,
			SUM(rd.wRolling) AS wRolling,
			MAX(rd.wIOURefNo) AS wIOURefNo,
			MAX(rd.wYear + rd.wMonth) AS wYearMth
		FROM eRollTranDtl rd
		INNER JOIN eRollTran rt
			ON rt.wTranNo = rd.wTranNo
		WHERE rd.wDate >= @sPrevPeriodStartDate
			AND ISNULL(rt.wShowType, '') IN ('', 'BX')
		GROUP BY rd.wTranNo
		)
	SELECT w.wCompNo, w.wCageCodeIn,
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
	WHERE (@pCompNo = 0
		OR w.wCompNo = @pCompNo)
		AND (@pCageCodeIn ='' OR w.wCageCodeIn = @pCageCodeIn)
	GROUP BY w.wCompNo, w.wCageCodeIn
	ORDER BY w.wCompNo, w.wCageCodeIn
END