SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--計算本次入場的 TelebetTranDailySnapshot & TelebetTranDailySettlement
CREATE PROCEDURE [spa].[RecalTelebetTranDailySummaryForExit] (
	@pAdmissionID AS BIGINT
)
AS
-- sample call
-- EXEC [spa].[RecalTelebetTranDailySummaryForExit] 3153930
BEGIN
	SET NOCOUNT ON;


	DECLARE @sSnapshot_cursor CURSOR
	DECLARE 
		@pPitDate		DATE,
		@pCageCodeIn	VARCHAR(14),
		@pCompNo		INT

	INSERT INTO SUNERP_Log.dbo.SpLog
	(
	    NounceToken,
	    SpName,
	    SpParam,
	    TestMode
	)
	VALUES
	(
	    '',											-- NounceToken - varchar(50)
		OBJECT_NAME(@@PROCID),						-- SpName - varchar(100)
	    CONCAT('@pAdmissionID = ', @pAdmissionID),	-- SpParam - nvarchar(max)
	    0											-- TestMode - int
	)

	DECLARE @sTelbVersion INT
	SELECT @sTelbVersion = tt.TelbTranVer 
	FROM dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID

	-- 離場都無 settlement

	IF (@sTelbVersion = 1)
	BEGIN
		SET @sSnapshot_cursor = CURSOR FAST_FORWARD FOR 
			/* 所有相關的 CageCodeIn + PitDate */
			SELECT 
				tgh.CageCodeIn, tgh.PitDate 
			FROM 
				dbo.TelebetGameHist tgh (NOLOCK)
			WHERE 
				tgh.AdmissionID = @pAdmissionID 
			GROUP BY 
				tgh.CageCodeIn, tgh.PitDate
			UNION
			SELECT 
				ttd.CageCodeIn, ttd.PitDate 
			FROM 
				dbo.TelebetTranDtl ttd (NOLOCK)
			WHERE 
				ttd.AdmissionID = @pAdmissionID 
			GROUP BY 
				ttd.CageCodeIn, ttd.PitDate

		OPEN @sSnapshot_cursor
		FETCH NEXT FROM @sSnapshot_cursor INTO @pCageCodeIn, @pPitDate

		WHILE @@FETCH_STATUS = 0
		BEGIN
	
			SET @pCompNo = LEFT(@pCageCodeIn, 2);
			EXEC spa.RecalTelebetTranDailySettlement @pPitDate, @pCageCodeIn, @pAdmissionID, @pCompNo, 0, 'N', '', 0, '';
			EXEC spa.RecalTelebetTranDailySnapshot @pPitDate, @pCageCodeIn, @pAdmissionID, @pCompNo, 0, '', 0, '';

			FETCH NEXT FROM @sSnapshot_cursor INTO @pCageCodeIn, @pPitDate
		END
		CLOSE @sSnapshot_cursor 
		DEALLOCATE @sSnapshot_cursor
	END
	ELSE
	BEGIN
		SET @sSnapshot_cursor = CURSOR FAST_FORWARD FOR 
			WITH cteCurrentPitDate AS (
				SELECT
					ps.CageCodeIn, ps.PitDate
				FROM
					dbo.PitShift ps (NOLOCK)
				INNER JOIN
					dbo.TelebetCompSet tcs (NOLOCK) ON ps.CageCodeIn = tcs.CageCodeIn
				/* 改做日結 Rolling 再 uncomment 番下面呢兩行 */
				 WHERE
					ps.EndDT > DATEADD(HOUR, -2, dbo.fnUTC8Now()) -- 臨時改做搵兩日, 等pitshiftcut 即計先用番上面果行
			)
			/* 所有相關的 CageCodeIn + PitDate */
			SELECT 
				tgh.CageCodeIn, tgh.PitDate 
			FROM 
				dbo.TelebetGameHist tgh (NOLOCK)
			INNER JOIN
				cteCurrentPitDate fil ON tgh.CageCodeIn = fil.CageCodeIn AND tgh.PitDate = fil.PitDate
			WHERE 
				tgh.AdmissionID = @pAdmissionID 
			GROUP BY 
				tgh.CageCodeIn, tgh.PitDate
			UNION
			SELECT 
				ttd.CageCodeIn, ttd.PitDate 
			FROM 
				dbo.TelebetTranDtl ttd (NOLOCK)
			INNER JOIN
				cteCurrentPitDate fil ON ttd.CageCodeIn = fil.CageCodeIn AND ttd.PitDate = fil.PitDate
			WHERE 
				ttd.AdmissionID = @pAdmissionID 
			GROUP BY 
				ttd.CageCodeIn, ttd.PitDate

		OPEN @sSnapshot_cursor
		FETCH NEXT FROM @sSnapshot_cursor INTO @pCageCodeIn, @pPitDate

		WHILE @@FETCH_STATUS = 0
		BEGIN
	
			SET @pCompNo = LEFT(@pCageCodeIn, 2);
			EXEC spa.RecalTelebetTranDailySettlement @pPitDate, @pCageCodeIn, @pAdmissionID, @pCompNo, 0, 'N', '', 0, '';
			EXEC spa.RecalTelebetTranDailySnapshot @pPitDate, @pCageCodeIn, @pAdmissionID, @pCompNo, 0, '', 0, '';

			FETCH NEXT FROM @sSnapshot_cursor INTO @pCageCodeIn, @pPitDate
		END
		CLOSE @sSnapshot_cursor 
		DEALLOCATE @sSnapshot_cursor

	END
	
END
GO
