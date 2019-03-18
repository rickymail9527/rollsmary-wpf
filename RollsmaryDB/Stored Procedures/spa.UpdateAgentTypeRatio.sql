SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[UpdateAgentTypeRatio] (
	@pAgentCodeIn		VARCHAR(14) = '',
	@pYear				VARCHAR(4) = '',
	@pMonth				VARCHAR(2) = '',
	@pDate				DATE,
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pMainCompNo		INT,
	@pMainCageCodeIn	VARCHAR(14),
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0
	DECLARE @sNow datetime2(7) = dbo.fnUTC8Now()

	DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	--SELECT * FROM @sReturnRowID RETURN

	CREATE TABLE  #tmpRtn(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wYearMonth varchar(6)
	)

	CREATE TABLE #tmpCustWinLossSammary(
		wCustWLRowID bigint,
		wAgentCodeIn varchar(14),
		wCustomerRID bigint,
		wCapitalAmount numeric(18,4),
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wAgentType varchar(15),
		wYear varchar(4),
		wMonth varchar(2),
		wCompNo int,
		wCageCodeIn VARCHAR(14),
		wMaxDate date
	)

	CREATE TABLE #tmpCustWinLossCapital(
		wCustWLRowID bigint,
		wCapitalAmount numeric(18,4),
		wAgentType varchar(15),
		wYear varchar(4),
		wMonth varchar(2)
	)

	IF ISNULL(@pYear,'') = '' AND ISNULL(@pMonth,'') = '' AND ISNULL(@pCompNo,0) != 0 BEGIN
		
		SELECT @pYear = p.wYear, @pMonth = p.wMonth FROM dbo.mSettlePeriod p WHERE p.wCompNo=@pCompNo AND p.wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN p.wStartDate AND p.wEndDate 

	END

	BEGIN TRY
		;WITH cteAllRollTran AS (
			 SELECT ert.wAgentCodeIn, ert.wTranNo FROM dbo.eRollTran AS ert WITH (NOLOCK)
			 --UNION ALL
			 --SELECT vrt.wAgentCodeIn, vrt.wTranNo FROM arch.vwRollTran AS vrt WITH (NOLOCK)
		),
		cteCustWinLossTran AS (
			SELECT ecwlt.RowID, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wDate, ert.wAgentCodeIn
			FROM eCustWinLossTran ecwlt WITH (NOLOCK)
			INNER JOIN cteAllRollTran ert ON ecwlt.wRollTranNo = ert.wTranNo
			WHERE ert.wAgentCodeIn = @pAgentCodeIn
		)
		,tmpCustWinLossTran AS (
			SELECT Max(cte.wDate) AS wMaxDate, cte.wRelateCustWLTranRID, cte.wAgentCodeIn
			FROM cteCustWinLossTran cte
			GROUP BY cte.wRelateCustWLTranRID,cte.wAgentCodeIn
		)
		INSERT INTO #tmpCustWinLossSammary
		(
		    wCustWLRowID, wAgentCodeIn, wCustomerRID, wCapitalAmount, wCurrCode, wFxRate,wAgentType, wYear, wMonth, wCompNo, wCageCodeIn, wMaxDate
		)
		SELECT ecwlt.RowID AS wCustWLRowID, tcwlt.wAgentCodeIn, ecwlt.wCustomerRid, 0 AS wCapitalAmount, ecwlt.wCurrCode, ecwlt.wFxRate, ISNULL(ecwlt.wAgentType,'AGENT'),
			   p.wYear, p.wMonth, ecwlt.wCompNo, ecwlt.wCageCodeIn, tcwlt.wMaxDate
		FROM tmpCustWinLossTran tcwlt
		INNER JOIN dbo.eCustWinLossTran ecwlt WITH (NOLOCK) ON ecwlt.wDate = tcwlt.wMaxDate 
			AND (tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID)
		INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo = ecwlt.wCompNo AND p.wCageCodeIn = ecwlt.wCageCodeIn AND isnull(ecwlt.wDate,tcwlt.wMaxDate) BETWEEN  p.wStartDate AND p.wEndDate 
		WHERE 
			(@pYear = p.wYear)
		AND 
			(@pMonth = p.wMonth)

		INSERT INTO #tmpCustWinLossCapital 
		( wCustWLRowID, wCapitalAmount,wAgentType, wYear, wMonth)
		SELECT ecwlr.wCustWinLossTranRID, SUM(ecwlr.wAmt * stcwls.wFxRate), stcwls.wAgentType, p.wYear, p.wMonth
		FROM #tmpCustWinLossSammary stcwls
		INNER JOIN dbo.eCustWinLossRemark ecwlr WITH (NOLOCK) ON stcwls.wCustWLRowID = ecwlr.wCustWinLossTranRID AND ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y'
		INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo = stcwls.wCompNo AND p.wCageCodeIn = stcwls.wCageCodeIn AND isnull(ecwlr.wDate,stcwls.wMaxDate) BETWEEN  p.wStartDate AND p.wEndDate 
		GROUP BY ecwlr.wCustWinLossTranRID, stcwls.wAgentType, p.wYear, p.wMonth

		INSERT INTO #tmpRtn
		(
		    wAgentCodeIn,wAgentCount,wGamblersCount,wAgentCapital,wGamblersCapital,wYearMonth
		)
		SELECT tcwls.wAgentCodeIn, 
			ISNULL(SUM(CASE WHEN tcwls.wAgentType = 'AGENT' THEN 1 ELSE 0 END),0) AS wAgentCount, 
			ISNULL(SUM(CASE WHEN tcwls.wAgentType = 'GAMBLERS' THEN 1 ELSE 0 END),0) AS wGamblersCount, 
			ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'AGENT' THEN tcwlc.wCapitalAmount ELSE 0 END),0) AS wAgentCapital, 
			ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'GAMBLERS' THEN tcwlc.wCapitalAmount ELSE 0 END),0) AS wGamblersCapital,
			tcwls.wYear + tcwls.wMonth AS wYearMonth
		FROM #tmpCustWinLossSammary tcwls
		LEFT JOIN #tmpCustWinLossCapital tcwlc ON tcwls.wCustWLRowID = tcwlc.wCustWLRowID
		WHERE 
			@pAgentCodeIn = tcwls.wAgentCodeIn
		AND 
			@pYear = tcwls.wYear
		AND 
			@pMonth = tcwls.wMonth
		GROUP BY tcwls.wAgentCodeIn, tcwls.wYear, tcwls.wMonth

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

			SELECT wAgentCodeIn,wAgentCount,wGamblersCount,wAgentCapital,wGamblersCapital,wYearMonth 
			FROM #tmpRtn
			ORDER BY wYearMonth 

			--RowID BIGINT, wAgentCodeIn VARCHAR(14), wAgentCount INT, wGamblersCount INT, wAgentCapital NUMERIC, wGamblersCapital NUMERIC, 
			--wYearMonth VARCHAR(6), wType VARCHAR(10), wUpdBy BIGINT, wUpdDt DATETIME2

			DECLARE @sAgentTypeRatioInsertXml xml, @sAgentTypeRatioUpdateXml xml

			SELECT @sAgentTypeRatioUpdateXml = (SELECT matr.RowID AS RowID, t.wAgentCodeIn AS wAgentCodeIn, t.wAgentCount AS wAgentCount, t.wGamblersCount AS wGamblersCount, 
				t.wAgentCapital AS wAgentCapital, t.wGamblersCapital AS wGamblersCapital,t.wYearMonth AS wYearMonth, 'P' AS wType, '0' AS wUpdBy, @sNow AS wUpdDt
								FROM #tmpRtn t
								INNER JOIN dbo.mAgentTypeRatio matr ON matr.wAgentCodeIn = t.wAgentCodeIn AND matr.wYearMonth = t.wYearMonth
								FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetAgentTypeRatio @sAgentTypeRatioUpdateXml,'U',@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
			RAISERROR ('Update Set Agent Type Ratio ERROR', 16, 1);
			END
			
			SELECT @sAgentTypeRatioInsertXml = (SELECT 0 AS RowID, t.wAgentCodeIn AS wAgentCodeIn, t.wAgentCount AS wAgentCount, t.wGamblersCount AS wGamblersCount, 
				t.wAgentCapital AS wAgentCapital, t.wGamblersCapital AS wGamblersCapital,t.wYearMonth AS wYearMonth, 'P' AS wType, '0' AS wUpdBy, @sNow AS wUpdDt
								FROM #tmpRtn t
								LEFT JOIN dbo.mAgentTypeRatio matr ON matr.wAgentCodeIn = t.wAgentCodeIn AND matr.wYearMonth = t.wYearMonth
								WHERE matr.RowID IS NULL
								FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetAgentTypeRatio @sAgentTypeRatioInsertXml,'I',@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
			RAISERROR ('Insert Set Agent Type Ratio ERROR', 16, 1);
			END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	       COMMIT
	    END
	END TRY
	BEGIN CATCH
		DECLARE 
	    	@sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	    	@sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

			IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END

	    -- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#tmpRtn') IS NOT NULL
	DROP TABLE #tmpRtn

	IF OBJECT_ID('tempdb..#tmpCustWinLossSammary') IS NOT NULL
	DROP TABLE #tmpCustWinLossSammary
	
	IF OBJECT_ID('tempdb..#tmpCustWinLossCapital') IS NOT NULL
	DROP TABLE #tmpCustWinLossCapital
END
GO
