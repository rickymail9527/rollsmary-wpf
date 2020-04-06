SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMPlaceCnt] (
	/*		
		exec spq.GetCRMPlaceCnt 0,'', '201405'
		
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
		
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sPrevPeriodStartDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eCustWinLossTran';
	SET @sDateTime = @sPrevPeriodStartDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eRollTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wStatus, wTableCodeIn, wDate FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRollTranNo, wCompNo, wCageCodeIn, wStatus, wTableCodeIn, wDate FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCustWinLossTran = 'Y'
	), cteWinLoss
	AS (
		SELECT wRollTranNo,
			wCompNo,
			wCageCodeIn,
			wStatus AS wPlaceStatus,
			wTableCodeIn
		FROM cteAllCustWinLossTran
		WHERE wDate >= @sPrevPeriodStartDate
		),
	cteAllRollTran AS
	(
		Select wTranNo, wShowType, wRefNoBPlay, wIsOperateTran from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select wTranNo, wShowType, wRefNoBPlay, wIsOperateTran from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		SELECT  RowID,wTranNo, wCompNo, wCageCodeIn, wRolling, wIOURefNo, wYear, wMonth, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT  RowID,wTranNo, wCompNo, wCageCodeIn, wRolling, wIOURefNo, wYear, wMonth, wDate from dbo.eRollTranDtl rtd WITH (nolock)
	),cteAllRollTranDtlMaxIOURefNo AS(	
			SELECT	 rtd.wTranNo,
					 MAX(ertdi.wIOURefNo) AS wIOURefNo
           FROM cteAllRollTranDtl rtd
		   LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=rtd.RowID 	
		   GROUP BY  rtd.wTranNo
	),
	cteRollDtl
	AS (
		SELECT rd.wTranNo,
			MAX(rd.wCompNo) AS wCompNo,
			MAX(rd.wCageCodeIn) AS wCageCodeIn,
			SUM(rd.wRolling) AS wRolling,
			MAX(rd.wIOURefNo) AS wIOURefNo,
			MAX(rd.wYear + rd.wMonth) AS wYearMth
		FROM cteAllRollTranDtl rd			
		INNER JOIN cteAllRollTran rt
			ON rt.wTranNo = rd.wTranNo
		WHERE rd.wDate >= @sPrevPeriodStartDate
			AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
		GROUP BY rd.wTranNo
	),cteRollDtlSummary AS(
		SELECT rd.wTranNo,
               rd.wCompNo,
               rd.wCageCodeIn,
               rd.wRolling,
               ISNULL(rdrf.wIOURefNo,'') AS wIOURefNo ,
               rd.wYearMth	 FROM cteRollDtl rd
			   LEFT JOIN cteAllRollTranDtlMaxIOURefNo rdrf ON rdrf.wTranNo = rd.wTranNo		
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
		LEFT JOIN cteRollDtlSummary rd
			ON rd.wTranNo = w.wRollTranNo
		LEFT JOIN cteAllRollTran r WITH (NOLOCK)
			ON r.wTranNo = w.wRollTranNo
	WHERE (@pCompNo = 0
		OR w.wCompNo = @pCompNo)
		AND (@pCageCodeIn ='' OR w.wCageCodeIn = @pCageCodeIn)
	GROUP BY w.wCompNo, w.wCageCodeIn
	ORDER BY w.wCompNo, w.wCageCodeIn
END







GO
