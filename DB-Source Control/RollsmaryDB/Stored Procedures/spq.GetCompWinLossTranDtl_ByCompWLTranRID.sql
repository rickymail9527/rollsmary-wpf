SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/*賭場上下數詳細*/
CREATE PROCEDURE [spq].[GetCompWinLossTranDtl_ByCompWLTranRID]
    (
      @pCompWLTranRowID BIGINT = 0,
      @pCompNo INT = 0,
	  @pCageCodeIn VARCHAR(14),
      @pDate DATE,
      @pSpecialRole CHAR(1) = 'N',
	  @pIsTemplate CHAR(1) = 'N'
	)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sNow DATE = CAST(dbo.fnUTC8Now() AS DATE);

		DECLARE @sFirstDate DATETIME
		DECLARE @sLastDate DATETIME
		DECLARE @sLastDateOfMonth DATETIME
		DECLARE @sSpecialCompNo NVARCHAR(100)
		DECLARE @sSpecialStartDate DATE
		DECLARE @sSpecialEndDate DATE

		SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0))
		SET @sLastDate = DATEADD(DAY, 1, @pDate)
		SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0))
		SELECT @sSpecialCompNo = wValue FROM mSysTable WHERE wItemCode = 'ACCSUM_SPECIALDATE_COMP'

		
		IF @pDate = @sLastDateOfMonth 
		BEGIN
			SET @sSpecialStartDate =@pDate
			SET @sSpecialEndDate  =DATEADD(DAY, -2,  CONVERT(DATE,  FORMAT( DATEADD(MONTH, 1, CONVERT(DATE, FORMAT(DATEADD(DAY, 1, @pDate),'yyyyMM') +'01',112)), 'yyyyMM')+'01',112))
        END 
		ELSE
		BEGIN
			SET @sSpecialStartDate  = DATEADD(DAY,-1 ,CONVERT(date, FORMAT(@pDate,'yyyyMM')+'01', 112))
			SET @sSpecialEndDate  = DATEADD(DAY,-1 , DATEADD(DAY, -1, DATEADD(MONTH, 1, CONVERT(date, FORMAT(@pDate,'yyyyMM')+'01', 112))))
		END 

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sFirstDate)
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheCompWinLossTran VARCHAR(1);

		SET @sTable = 'eCompWinLossTran';
		SET @sDateTime = @sFirstDate;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCompWinLossTran OUTPUT; 	
								
		;WITH cteAllCompWinLossTran AS (
			SELECT RowID, wCompNo, wDate, wCageCodeIn, wUpdBy
			FROM dbo.eCompWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wDate, wCageCodeIn, wUpdBy
			FROM arch.vwCompWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCompWinLossTran = 'Y'
		), cteAllCompWinLossTranDtl AS (
			SELECT RowID, wCompName, wCurrCode, wChipType, wWinLossAmt, wBuyChipAmt, wCasinoWinLossAmt, wCompWLTranRowID, 
			wCurDateTime, wRollingAmt, wUpdBy, wUpdDt
			FROM dbo.eCompWinLossTranDtl AS ecwltd WITH (nolock)
			UNION ALL
			SELECT RowID, wCompName, wCurrCode, wChipType, wWinLossAmt, wBuyChipAmt, wCasinoWinLossAmt, wCompWLTranRowID, 
			wCurDateTime, wRollingAmt, wUpdBy, wUpdDt
			FROM arch.vwCompWinLossTranDtl AS vcwltd WITH (nolock) WHERE @sUseArcheCompWinLossTran = 'Y'
		),cteCompWinLossTran AS (
			SELECT cwlt.wCompNo, cwlt.wDate, cwlt.wCageCodeIn,cwltd.wCompName, cwltd.wCurrCode, cwltd.wChipType,
					SUM(CASE WHEN cwlt.wDate = @pDate THEN 0 ELSE cwltd.wWinLossAmt END) AS wWinLossAmt, 
					SUM(CASE WHEN cwlt.wDate = @pDate THEN 0 ELSE cwltd.wBuyChipAmt END) AS wBuyChipAmt,
					SUM(CASE WHEN cwlt.wDate = @pDate THEN 0 ELSE cwltd.wCasinoWinLossAmt END) AS wCasinoWinLossAmt,
					(CASE 
					WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0 
						AND cwlt.wDate < @sLastDateOfMonth THEN 'Y'
					WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0 
						AND cwlt.wDate > @sFirstDate THEN 'Y'	
					
					-- OKADA  柬埔寨金界 是月前一天
					WHEN cwlt.wCompNo IN (43, 52) 
						 AND cwlt.wDate >=@sSpecialStartDate AND cwlt.wDate<= @sSpecialEndDate THEN 'Y'	
					ELSE
						'N'
					END) as wIsDisplay	
			FROM cteAllCompWinLossTran cwlt
			INNER JOIN cteAllCompWinLossTranDtl cwltd
			ON cwlt.RowID = cwltd.wCompWLTranRowID
			INNER JOIN mCompany c
			ON c.wCompNo = cwlt.wCompNo
			WHERE ( (cwlt.wCompNo NOT IN (43, 52) AND cwlt.wDate >= @sFirstDate AND cwlt.wDate < @sLastDate) OR (cwlt.wCompNo IN (43, 52) AND cwlt.wDate >=@sSpecialStartDate AND cwlt.wDate<=@sSpecialEndDate))
			GROUP BY cwlt.wCompNo, cwlt.wDate, cwlt.wCageCodeIn,cwltd.wCompName, cwltd.wCurrCode, cwltd.wChipType
		),cteCompList AS(
			SELECT ccwlt.wCompNo, ccwlt.wCageCodeIn,ccwlt.wCompName, ccwlt.wCurrCode, ccwlt.wChipType
			FROM cteCompWinLossTran ccwlt
			GROUP BY ccwlt.wCompNo, ccwlt.wCageCodeIn,ccwlt.wCompName, ccwlt.wCurrCode, ccwlt.wChipType
		),cteSumCompWinLossTran AS (
			SELECT ccwlt.wCompNo, ccwlt.wCageCodeIn,ccwlt.wCompName, ccwlt.wCurrCode, ccwlt.wChipType, 
				SUM(ccwlt.wWinLossAmt) AS wSumWinLossAmt,
				SUM(ccwlt.wBuyChipAmt) AS wSumBuyChipAmt,
				SUM(ccwlt.wCasinoWinLossAmt) AS wSumCasinoWinLossAmt
			FROM cteCompWinLossTran ccwlt
			WHERE ccwlt.wIsDisplay = 'Y'
			GROUP BY ccwlt.wCompNo, ccwlt.wCageCodeIn,ccwlt.wCompName, ccwlt.wCurrCode, ccwlt.wChipType
		), cteCurrCompWinLoss AS (
			SELECT  (CASE WHEN @pIsTemplate = 'Y' THEN 0 ELSE ecwltd.RowID END) AS RowID,
			        (CASE WHEN @pIsTemplate = 'Y' THEN 0 ELSE ecwltd.wCompWLTranRowID END) AS wCompWLTranRowID,
			        ecwltd.wCompName,
			        (CASE WHEN @pIsTemplate = 'Y' THEN '' ELSE ecwltd.wCurDateTime END) AS wCurDateTime,
			        ecwltd.wChipType,
			        (CASE WHEN @pIsTemplate = 'Y' THEN 0 ELSE ecwltd.wWinLossAmt END) AS wWinLossAmt,
			        (CASE WHEN @pIsTemplate = 'Y' THEN 0 ELSE ecwltd.wBuyChipAmt END) AS wBuyChipAmt,
			        (CASE WHEN @pIsTemplate = 'Y' THEN 0 ELSE ecwltd.wRollingAmt END) AS wRollingAmt,
			        (CASE WHEN @pIsTemplate = 'Y' THEN 0 ELSE ecwltd.wCasinoWinLossAmt END) AS wCasinoWinLossAmt,
			        ecwltd.wCurrCode,
			        (CASE WHEN @pIsTemplate = 'Y' THEN 0 ELSE ecwltd.wUpdBy END) AS wUpdBy,
					(CASE WHEN @pIsTemplate = 'Y' THEN '' ELSE mu.wCName END) AS wUpdByCName,
			        (CASE WHEN @pIsTemplate = 'Y' THEN '' ELSE ecwltd.wUpdDt END) AS wUpdDt,
			        ecwlt.wCompNo,
					ecwlt.wCageCodeIn,
			        wEditable = CAST(CASE WHEN @pSpecialRole = 'Y' THEN 1
			                              WHEN @sNow = CAST(ecwltd.wCurDateTime AS DATE) THEN 1
			                              ELSE 0
			                         END AS INT)
			FROM  cteAllCompWinLossTran ecwlt
			INNER JOIN cteAllCompWinLossTranDtl ecwltd ON ecwltd.wCompWLTranRowID = ecwlt.RowID
			LEFT JOIN dbo.mUsr mu ON ecwlt.wUpdBy = mu.RowID
			WHERE  wDate = @pDate
			 --ecwlt.RowID = @pCompWLTranRowID
			 --       OR ( ( @pCompNo = ecwlt.wCompNo
			 --              OR @pCompNo = 0
			 --            )
			 --            AND wDate = @pDate
				--		 --AND ecwlt.wCageCodeIn = @pCageCodeIn
			 --          )
		)
        SELECT  ISNULL(cccwl.RowID,0) AS RowID,
                ISNULL(cccwl.wCompWLTranRowID,0) AS wCompWLTranRowID,
                ccl.wCompName,
                ISNULL(cccwl.wCurDateTime,'') AS wCurDateTime,
                ccl.wChipType,
                ISNULL(cccwl.wWinLossAmt,0) AS wWinLossAmt,
                ISNULL(cccwl.wBuyChipAmt,0) AS wBuyChipAmt,
                ISNULL(cccwl.wRollingAmt,0) AS wRollingAmt,
                ISNULL(cccwl.wCasinoWinLossAmt,0) AS wCasinoWinLossAmt,
                ccl.wCurrCode,
                ISNULL(cccwl.wUpdBy,'') AS wUpdBy,
				ISNULL(cccwl.wUpdByCName,'') AS wUpdByCName,
                ISNULL(cccwl.wUpdDt,'') AS wUpdDt,
                ccl.wCompNo,
				ccl.wCageCodeIn,
                ISNULL(cccwl.wEditable,1) AS wEditable,
				ISNULL(cscwlt.wSumWinLossAmt,0) AS wSumWinLossAmt, 
				ISNULL(cscwlt.wSumBuyChipAmt,0) AS wSumBuyChipAmt, 
				ISNULL(cscwlt.wSumCasinoWinLossAmt,0) AS wSumCasinoWinLossAmt
        FROM  cteCompList ccl
		LEFT JOIN cteCurrCompWinLoss cccwl ON ccl.wCompNo = cccwl.wCompNo AND ccl.wCageCodeIn = cccwl.wCageCodeIn 
			AND ccl.wCompName = cccwl.wCompName AND ccl.wCurrCode = cccwl.wCurrCode AND ccl.wChipType = cccwl.wChipType
		LEFT JOIN cteSumCompWinLossTran cscwlt ON cscwlt.wCompNo = ccl.wCompNo 
			AND cscwlt.wCageCodeIn = ccl.wCageCodeIn AND cscwlt.wCompName = ccl.wCompName AND cscwlt.wCurrCode = ccl.wCurrCode AND cscwlt.wChipType = ccl.wChipType
		LEFT JOIN dbo.mCompany mc ON ccl.wCompNo = mc.wCompNo
		LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'ACCT_WL_COMP' AND mlu.wCode = ccl.wCompName 
		--ORDER BY mc.wSortSeq, ccl.wCageCodeIn, mlu.wSeqNo, ccl.wCompName,ccl.wChipType,ccl.wCurrCode	
		ORDER BY mc.wSortSeq, ccl.wCageCodeIn, ISNULL(mlu.wSeqNo,99), ccl.wCompName,ccl.wChipType,ccl.wCurrCode;
END;


		
GO
