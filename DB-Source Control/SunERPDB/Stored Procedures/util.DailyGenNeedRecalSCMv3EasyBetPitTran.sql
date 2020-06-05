SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[DailyGenNeedRecalSCMv3EasyBetPitTran] (
/*
	Remark:這個sp只是為了處理E城好E投PitTran的記錄不正確的数据
*/
	@pPitDate	DATE,	--這是離場的日期, TelebetGameHist裡面TranTypeCd為MEX的PitDate
	@pAdmissionID BIGINT,	
	@pFromPitDate DATE, --因為可能考慮到需要Gen一個時間段內的場面記錄，所以加一個時間範圍
	@pToPitDate DATE, --因為可能考慮到需要Gen一個時間段內的場面記錄，所以加一個時間範圍
	@pTestMode	INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT

	/*
	DECLARE	@pErrCode INT,
		    @pErrMsg NVARCHAR(200);
	EXEC [SUNERP].[util].[DailyGenNeedRecalSCMv3EasyBetPitTran] @pPitDate = '2019-04-01',             -- date
										@pAdmissionID = 0,            -- BIGINT
										@pFromPitDate = null,     -- date
										@pToPitDate = null, -- date
										@pTestMode = 1,
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
	SELECT @pErrCode, @pErrMsg
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0,
			@sMainCompNo INT = 95,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sRecCount INT = 0,
		    @sRuningIndex INT = 1,
			@sXMLSCMv3ActionShiftCut XML,
			@sTempAdmissionID BIGINT,
			@sTempCompNo INT,
			@sTempCageCodeIn VARCHAR(14),
			@sTempPitDate DATE,
			@sTempSCMv3ShiftCutPitDate DATE,
			@sTempLastDiffYearMth VARCHAR(6) = '' --2019-05-30  因爲到了月底,用截更的@pPitDate跟前一日的月份對比,如果不同傳上一個月的月份 

	CREATE TABLE #sGenSCMv3EasyBetPitTran_AdmissionID(
		AdmissionID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		PitDate DATE,
		Rolling NUMERIC(22,4),
		WinLoss NUMERIC(22,4)
	)
	CREATE INDEX INDEX_All ON #sGenSCMv3EasyBetPitTran_AdmissionID(AdmissionID,CompNo,CageCodeIn,PitDate)

	CREATE TABLE #sGenSCMv3EasyBetPitTran_DeletePitTran(
		PitTranRID BIGINT
	)

	CREATE TABLE #sDailyGenNeedRecalSCMv3EasyBetPitTran_NeedRecalAdmissionID(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		AdmissionID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		PitDate DATE
	)
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = ''; 

	BEGIN TRY	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		IF @pPitDate IS NULL AND ISNULL(@pAdmissionID,0) = 0 AND @pFromPitDate IS NULL AND @pToPitDate IS NULL
		BEGIN
			--如果都沒傳param的話，默認是找前一個星期的數據
			SET @pFromPitDate  = DATEADD(DAY,-8,GETDATE())
			SET @pToPitDate = DATEADD(DAY,-1,GETDATE()) 
		END

		--1.insert滿足條件的已經離場的入場編號
		INSERT INTO #sGenSCMv3EasyBetPitTran_AdmissionID
		(
		    AdmissionID,
			CompNo,
			CageCodeIn,
			PitDate,
			Rolling,
			WinLoss
		)
		SELECT tgh.AdmissionID,tgh.CompNo,tgh.CageCodeIn,tgh.PitDate,
			   ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END), 0) AS Rolling,
			   ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END), 0) AS WinLoss
		FROM dbo.TelebetGameHist tgh WITH(NOLOCK)
		INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID
		WHERE tt.TelbTranVer = 2 AND
			  (tgh.AdmissionID = @pAdmissionID OR ISNULL(@pAdmissionID,0) = 0) AND
			  (tgh.PitDate = @pPitDate OR @pPitDate IS NULL) AND
			  (tgh.PitDate >= @pFromPitDate OR @pFromPitDate IS NULL) AND
			  (tgh.PitDate <= @pToPitDate OR @pToPitDate IS NULL) AND
			  (CONCAT(tgh.PitYear,tgh.PitMonth) >= '201905') --好E投201904已經入了一條大數了
		GROUP BY tgh.AdmissionID,tgh.CompNo,tgh.CageCodeIn,tgh.PitDate
		HAVING ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END), 0) <> 0 OR
			   ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END), 0) <> 0

		--2.删除那些PitTran RecStatus為A的記錄,或者同一日同一個CageCodeIn有多個場面記錄PitTranRoll的記錄（因為新增的時候PitTran已經是離場，所以不會有多個PitTranRoll）
		;WITH cteGenSCMv3EasyBetPitTranAdmissionID AS(
			SELECT DISTINCT AdmissionID
			FROM #sGenSCMv3EasyBetPitTran_AdmissionID
		)
		INSERT INTO #sGenSCMv3EasyBetPitTran_DeletePitTran
		(
		    PitTranRID
		)
		SELECT pt.RowID
		FROM cteGenSCMv3EasyBetPitTranAdmissionID ca
		INNER join dbo.PitTran pt WITH(NOLOCK) ON ca.AdmissionID = pt.AdmissionID
		WHERE pt.RecStatus = 'A'

		INSERT INTO #sGenSCMv3EasyBetPitTran_DeletePitTran
		(
		    PitTranRID
		)
		SELECT pt.RowID
		FROM #sGenSCMv3EasyBetPitTran_AdmissionID sa
		INNER JOIN SUNERP.dbo.PitTran pt ON pt.AdmissionID = sa.AdmissionID AND pt.CompNo = sa.CompNo AND pt.CageCodeIn = sa.CageCodeIn
		INNER JOIN SUNERP.dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.PitDate = sa.PitDate
		LEFT JOIN #sGenSCMv3EasyBetPitTran_DeletePitTran dpt ON dpt.PitTranRID = ptr.PitTranRID
		WHERE dpt.PitTranRID IS NULL
		GROUP BY pt.RowID
		HAVING COUNT(ptr.RowID) > 1

		IF EXISTS(SELECT 1 FROM #sGenSCMv3EasyBetPitTran_DeletePitTran)
		BEGIN
			--刪除PitTranCapital
			DELETE ptc
			FROM #sGenSCMv3EasyBetPitTran_DeletePitTran dpt
			INNER JOIN dbo.PitTranCapital ptc ON ptc.PitTranRID = dpt.PitTranRID

			--刪除PitTranRoll
			DELETE ptr
			FROM #sGenSCMv3EasyBetPitTran_DeletePitTran dpt
			INNER JOIN dbo.PitTranRoll ptr ON ptr.PitTranRID = dpt.PitTranRID

			--刪除PitTranCust
			DELETE ptc
			FROM #sGenSCMv3EasyBetPitTran_DeletePitTran dpt
			INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID = dpt.PitTranRID

			--刪除PitTranSeat
			DELETE pts
			FROM #sGenSCMv3EasyBetPitTran_DeletePitTran dpt
			INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID = dpt.PitTranRID

			--刪除PitTran
			DELETE pt
			FROM #sGenSCMv3EasyBetPitTran_DeletePitTran dpt
			INNER JOIN dbo.PitTran pt ON pt.RowID = dpt.PitTranRID

			SELECT '#sGenSCMv3EasyBetPitTran_DeletePitTran',dpt.*
			FROM #sGenSCMv3EasyBetPitTran_DeletePitTran dpt
		END
		
		--3.找到轉碼數和上下數不相同的記錄，update PitTranRoll的轉碼數和上下數，每一日同一個CageCodeIn只會有一個場面記錄,也只有一個PitTranRoll
		;WITH ctePitTranRoll AS(
			SELECT ptr.RowID AS PitTranRollRID,sa.Rolling,sa.WinLoss  
			FROM #sGenSCMv3EasyBetPitTran_AdmissionID sa
			INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AdmissionID = sa.AdmissionID AND pt.CompNo = sa.CompNo AND pt.CageCodeIn = sa.CageCodeIn
			INNER JOIN SUNERP.dbo.PitTranRoll ptr WITH(NOLOCK) ON ptr.PitTranRID = pt.RowID AND ptr.PitDate = sa.PitDate
			WHERE sa.Rolling <> ISNULL(ptr.Rolling,0) OR
				  sa.Winloss <> ISNULL(ptr.WinLoss,0)
		)
		UPDATE ptr
		SET ptr.Rolling = cptr.Rolling,ptr.WinLoss = cptr.Winloss
		FROM ctePitTranRoll cptr
		INNER JOIN dbo.PitTranRoll ptr ON ptr.RowID = cptr.PitTranRollRID

		--4.補上漏的PitTran和PitTranRoll
		;WITH ctePitTranRoll AS(
			SELECT sa.AdmissionID,
				   sa.CompNo,
				   sa.CageCodeIn,
				   sa.PitDate
			FROM #sGenSCMv3EasyBetPitTran_AdmissionID sa
			INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AdmissionID = sa.AdmissionID AND pt.CompNo = sa.CompNo AND pt.CageCodeIn = sa.CageCodeIn
			INNER JOIN SUNERP.dbo.PitTranRoll ptr WITH(NOLOCK) ON ptr.PitTranRID = pt.RowID AND ptr.PitDate = sa.PitDate
			GROUP BY sa.AdmissionID,sa.CompNo,sa.CageCodeIn,sa.PitDate
		)
		INSERT INTO #sDailyGenNeedRecalSCMv3EasyBetPitTran_NeedRecalAdmissionID
		(
		    AdmissionID,
		    CompNo,
		    CageCodeIn,
		    PitDate
		)
		SELECT sa.AdmissionID,sa.CompNo,sa.CageCodeIn,sa.PitDate
		FROM #sGenSCMv3EasyBetPitTran_AdmissionID sa
		LEFT JOIN ctePitTranRoll cptr ON cptr.AdmissionID = sa.AdmissionID AND cptr.CompNo = sa.CompNo AND cptr.CageCodeIn = sa.CageCodeIn AND cptr.PitDate = sa.PitDate
		WHERE cptr.AdmissionID IS NULL

		IF EXISTS(SELECT 1 FROM #sDailyGenNeedRecalSCMv3EasyBetPitTran_NeedRecalAdmissionID)
		BEGIN
			SELECT @sRecCount = COUNT(*) FROM #sDailyGenNeedRecalSCMv3EasyBetPitTran_NeedRecalAdmissionID

			WHILE @sRuningIndex <= @sRecCount 
			BEGIN
				SELECT @sTempAdmissionID = nra.AdmissionID,
					   @sTempCompNo = nra.CompNo,
					   @sTempCageCodeIn = nra.CageCodeIn,
					   @sTempPitDate = nra.PitDate
				FROM #sDailyGenNeedRecalSCMv3EasyBetPitTran_NeedRecalAdmissionID nra
				WHERE nra.RowNum = @sRuningIndex

				SET @sTempLastDiffYearMth = ''
				SET @sTempSCMv3ShiftCutPitDate = DATEADD(DAY,-1, @sTempPitDate);--前一日

				--2019-05-30 用截更的@pPitDate跟前一日的月份對比,如果不同傳上一個月的月份
				IF  CONVERT(VARCHAR(6),@sTempPitDate,112) <> CONVERT(VARCHAR(6),@sTempSCMv3ShiftCutPitDate,112)
				BEGIN
					SET @sTempLastDiffYearMth = CONVERT(VARCHAR(6),@sTempSCMv3ShiftCutPitDate,112);
				END

				SELECT @sXMLSCMv3ActionShiftCut = (
					SELECT @sTempAdmissionID AS AdmissionID, 
						   @sTempCompNo AS MainCompNo,
						   @sTempCageCodeIn AS CageCodeIn,
						   @sTempPitDate AS PitDate, 
						   @sTempLastDiffYearMth AS YearMth --2019-05-30  因爲到了月底,用截更的@pPitDate跟前一日的月份對比,如果不同傳上一個月的月份
					FOR XML RAW ('Record'), ROOT ('DataSet')
				);
								
				EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_ACTIONSHIFTCUT_PROCESS',             -- varchar(50)
											   @pSpParamXML = @sXMLSCMv3ActionShiftCut,          -- xml
											   @pErrCode = @pErrCode OUTPUT, -- int
											   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
				IF @pErrCode <> 0 
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				SET @sRuningIndex = @sRuningIndex + 1;
			END
		END


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;

   END TRY
   BEGIN CATCH
		DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log
					EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;  
	END CATCH

	IF OBJECT_ID('tempdb..#sGenSCMv3EasyBetPitTran_AdmissionID') IS NOT NULL
		DROP TABLE #sGenSCMv3EasyBetPitTran_AdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3EasyBetPitTran_DeletePitTran') IS NOT NULL
		DROP TABLE #sGenSCMv3EasyBetPitTran_DeletePitTran
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3EasyBetPitTran_NeedRecalAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3EasyBetPitTran_NeedRecalAdmissionID

		
END
GO
