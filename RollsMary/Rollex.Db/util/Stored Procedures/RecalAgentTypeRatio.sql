CREATE PROCEDURE [util].[RecalAgentTypeRatio] (
	@pAgentCodeIn		VARCHAR(14) = '',
	@pYear varchar(4) = '',
	@pMonth varchar(2) = '',
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
    -- EXEC util.RecalAgentIOU '1000010180,1000001234'
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0
	DECLARE @sNow datetime2(7) = dbo.fnUTC8Now()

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
		wMaxDate date
	)

	CREATE TABLE #tmpCustWinLossCapital(
		wCustWLRowID bigint,
		wCapitalAmount numeric(18,4),
		wAgentType varchar(15),
		wYear varchar(4),
		wMonth varchar(2)
	)

	DECLARE @sRecordCount int
	declare @sCTRowNo bigint = 0

	BEGIN TRY
		;WITH cteCustWinLossTran AS (
			SELECT ecwlt.RowID, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wDate
			FROM eCustWinLossTran ecwlt WITH (NOLOCK)
		)
		,tmpCustWinLossTran AS (
			SELECT Max(cte.wDate) AS wMaxDate, cte.wRelateCustWLTranRID
			FROM cteCustWinLossTran cte WITH (NOLOCK)
			GROUP BY cte.wRelateCustWLTranRID
		)
		INSERT INTO #tmpCustWinLossSammary
			(
				wCustWLRowID, wAgentCodeIn, wCustomerRID, wCapitalAmount, wCurrCode, wFxRate,wAgentType, wYear, wMonth, wCompNo, wMaxDate
			)
		SELECT ecwlt.RowID AS wCustWLRowID, ert.wAgentCodeIn, ecwlt.wCustomerRid, 0 AS wCapitalAmount, ecwlt.wCurrCode, ecwlt.wFxRate, ISNULL(ecwlt.wAgentType,'AGENT'),
			   p.wYear, p.wMonth, ecwlt.wCompNo, tcwlt.wMaxDate
		FROM tmpCustWinLossTran tcwlt
			INNER JOIN dbo.eCustWinLossTran ecwlt WITH (NOLOCK) ON ecwlt.wDate = tcwlt.wMaxDate 
				AND (tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID)
			INNER JOIN eRollTran ert WITH (NOLOCK) ON ert.wTranNo = ecwlt.wRollTranNo
			INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=ecwlt.wCompNo AND isnull(ecwlt.wDate,tcwlt.wMaxDate) BETWEEN  p.wStartDate AND p.wEndDate 
		WHERE 
			(@pAgentCodeIn = ert.wAgentCodeIn OR @pAgentCodeIn = '')
		AND 
			(@pYear = p.wYear OR @pYear = '')
		AND 
			(@pMonth = p.wMonth OR @pMonth = '')

		-----------------------------------------------
		INSERT INTO #tmpCustWinLossCapital 
			( wCustWLRowID, wCapitalAmount,wAgentType, wYear, wMonth)
		SELECT ecwlr.wCustWinLossTranRID, SUM(ecwlr.wAmt * stcwls.wFxRate), stcwls.wAgentType, p.wYear, p.wMonth
		FROM #tmpCustWinLossSammary stcwls
			INNER JOIN dbo.eCustWinLossRemark ecwlr WITH (NOLOCK) ON stcwls.wCustWLRowID = ecwlr.wCustWinLossTranRID AND ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y'
			INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=stcwls.wCompNo AND isnull(ecwlr.wDate,stcwls.wMaxDate) BETWEEN  p.wStartDate AND p.wEndDate 
		WHERE ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y'
		GROUP BY ecwlr.wCustWinLossTranRID, stcwls.wAgentType, p.wYear, p.wMonth

		-----------------------------------------------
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
			(@pAgentCodeIn = tcwls.wAgentCodeIn OR @pAgentCodeIn = '')
		AND 
			(@pYear = tcwls.wYear OR @pYear = '')
		AND 
			(@pMonth = tcwls.wMonth OR @pMonth = '')
		GROUP BY tcwls.wAgentCodeIn, tcwls.wYear, tcwls.wMonth

		-----------------------------------------------
		--IF @sBeginTranCount = 0 BEGIN
	 --       BEGIN TRAN
	 --   END

			SELECT wAgentCodeIn,wAgentCount,wGamblersCount,wAgentCapital,wGamblersCapital,wYearMonth 
			FROM #tmpRtn
			ORDER BY wYearMonth 

			--RowID BIGINT, wAgentCodeIn VARCHAR(14), wAgentCount INT, wGamblersCount INT, wAgentCapital NUMERIC, wGamblersCapital NUMERIC, 
			--wYearMonth VARCHAR(6), wType VARCHAR(10), wUpdBy BIGINT, wUpdDt DATETIME2

			DECLARE @sYearMonth varchar(6)

			DECLARE @sAgentTypeRatioInsertXml xml, @sAgentTypeRatioUpdateXml xml

			--DECLARE cuYearMonth CURSOR FORWARD_ONLY
			--FOR
			--SELECT tr.wYearMonth
			--FROM #tmpRtn tr
			--ORDER BY wYearMonth

			--OPEN cuYearMonth

			--FETCH NEXT
			--FROM cuYearMonth
			--INTO @sYearMonth

			--WHILE (@@FETCH_STATUS = 0)
			--BEGIN
				
				UPDATE matr SET wAgentCount = t.wAgentCount, wGamblersCount = t.wGamblersCount, 
					wAgentCapital = t.wAgentCapital, wGamblersCapital = t.wGamblersCapital,wYearMonth = t.wYearMonth, wType = 'P', wUpdBy = '0', wUpdDt = @sNow
				FROM mAgentTypeRatio matr
				INNER JOIN #tmpRtn t ON matr.wAgentCodeIn = t.wAgentCodeIn AND matr.wYearMonth = t.wYearMonth
				--WHERE matr.wYearMonth = @sYearMonth

				--/*
				SELECT @sRecordCount = count(*) FROM #tmpRtn t
									--LEFT JOIN dbo.mAgentTypeRatio matr ON matr.wAgentCodeIn = t.wAgentCodeIn AND matr.wYearMonth = t.wYearMonth
									--WHERE matr.RowID IS NULL AND t.wYearMonth = @sYearMonth
				--/*
				--SELECT @sRecordCount, @sCTRowNo
				--*/

				exec [spa].[GetRowID_Mut] 95, 'mAgentTypeRatio', @sRecordCount, @sCTRowNo output
				set @sCTRowNo -= @sRecordCount

				INSERT INTO dbo.mAgentTypeRatio
				(
				    RowID,
				    wAgentCodeIn,
				    wAgentCount,
				    wGamblersCount,
				    wAgentCapital,
				    wGamblersCapital,
				    wYearMonth,
				    wType,
				    wUpdBy,
				    wUpdDt
				)
				SELECT (row_number() over (order by t.wYearMonth,t.wAgentCodeIn)) + @sCTRowNo, t.wAgentCodeIn AS wAgentCodeIn, t.wAgentCount AS wAgentCount, t.wGamblersCount AS wGamblersCount, 
					t.wAgentCapital AS wAgentCapital, t.wGamblersCapital AS wGamblersCapital,t.wYearMonth AS wYearMonth, 'P' AS wType, '0' AS wUpdBy, @sNow AS wUpdDt
									FROM #tmpRtn t
									--LEFT JOIN dbo.mAgentTypeRatio matr ON matr.wAgentCodeIn = t.wAgentCodeIn AND matr.wYearMonth = t.wYearMonth
									--WHERE /*matr.RowID IS NULL AND*/ t.wYearMonth = @sYearMonth

				--SELECT @sAgentTypeRatioInsertXml = (SELECT 0 AS RowID, t.wAgentCodeIn AS wAgentCodeIn, t.wAgentCount AS wAgentCount, t.wGamblersCount AS wGamblersCount, 
				--	t.wAgentCapital AS wAgentCapital, t.wGamblersCapital AS wGamblersCapital,t.wYearMonth AS wYearMonth, 'P' AS wType, '0' AS wUpdBy, @sNow AS wUpdDt
				--					FROM #tmpRtn t
				--					LEFT JOIN dbo.mAgentTypeRatio matr ON matr.wAgentCodeIn = t.wAgentCodeIn AND matr.wYearMonth = t.wYearMonth
				--					WHERE matr.RowID IS NULL AND t.wYearMonth = @sYearMonth
				--					FOR XML RAW('Record'), ROOT('DataSet'));

				--EXEC spa.SetAgentTypeRatio @sAgentTypeRatioInsertXml,'I',10,'',@pErrCode output,@pErrMsg OUTPUT

				--IF @pErrCode > 0 BEGIN
				--RAISERROR ('Insert Set Agent Type Ratio ERROR', 16, 1);
				--END

				--SELECT @sAgentTypeRatioUpdateXml = (SELECT matr.RowID AS RowID, t.wAgentCodeIn AS wAgentCodeIn, t.wAgentCount AS wAgentCount, t.wGamblersCount AS wGamblersCount, 
				--	t.wAgentCapital AS wAgentCapital, t.wGamblersCapital AS wGamblersCapital,t.wYearMonth AS wYearMonth, 'P' AS wType, '0' AS wUpdBy, @sNow AS wUpdDt
				--					FROM #tmpRtn t
				--					LEFT JOIN dbo.mAgentTypeRatio matr ON matr.wAgentCodeIn = t.wAgentCodeIn AND matr.wYearMonth = t.wYearMonth
				--					WHERE matr.wAgentCodeIn IS NOT NULL AND t.wYearMonth = @sYearMonth
				--					FOR XML RAW('Record'), ROOT('DataSet'));

				--EXEC spa.SetAgentTypeRatio @sAgentTypeRatioUpdateXml,'U',10,'',@pErrCode output,@pErrMsg OUTPUT

				--IF @pErrCode > 0 BEGIN
				--RAISERROR ('Update Set Agent Type Ratio ERROR', 16, 1);
				--END
				--*/
			--	fetch next from cuYearMonth into @sYearMonth
			--END

			--CLOSE cuYearMonth

			--DEALLOCATE cuYearMonth

		--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	 --      COMMIT
	 --   END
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

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
		EXEC spa.WriteErrorLog 99, 99, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END