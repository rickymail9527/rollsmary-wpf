SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalReferrerRunningBal]
		@pUpdate VARCHAR = 'N',
        @pReferrerProfileRID BIGINT,
        @pStartDate DATETIME2
AS
BEGIN
    SET NOCOUNT ON;

	SET @pReferrerProfileRID = ISNULL(@pReferrerProfileRID, 0);
	SET @pStartDate = ISNULL(@pStartDate, '1990-01-01');


	SELECT ROW_NUMBER() OVER  (PARTITION BY rct.ReferrerProfileRID,
									   rct.CurrCode 
									   ORDER BY rct.ReferrerProfileRID,
									   rct.CurrCode,
									   rct.CrtTimestamp,
									   rct.RowID
							 )  AS RunID,
		   rct.RowID,
		   rct.ReferrerProfileRID,
		   rct.CrtTimestamp,
		   rct.TranType,
		   rct.CurrCode,
		   rct.Amt,
		   0 AS TotSetAmt
		   --rct.TotSetAmt
	INTO #sRChipTran
	FROM dbo.ReferrerChipTran rct
	WHERE rct.CrtTimestamp > @pStartDate
		  AND
		  (
			  @pReferrerProfileRID = 0
			  OR rct.ReferrerProfileRID = @pReferrerProfileRID
		  );


	--Update Base
	;WITH cteBase AS (
		SELECT * FROM #sRChipTran srct 
		WHERE srct.RunID = 1
	), cteBaseSum AS (
		SELECT rct.ReferrerProfileRID, rct.CurrCode, SUM(rct.Amt * CASE WHEN rct.TranType = 'CS' THEN 1 ELSE -1 END) AS BaseAmt 
		FROM dbo.ReferrerChipTran rct
		INNER JOIN cteBase b
		ON b.ReferrerProfileRID = rct.ReferrerProfileRID
		AND b.CurrCode = rct.CurrCode
		WHERE rct.CrtTimestamp < b.CrtTimestamp 
		GROUP BY rct.ReferrerProfileRID, rct.CurrCode

	)
	UPDATE b SET 
	b.TotSetAmt = ISNULL(bs.BaseAmt,0) + (b.Amt * CASE WHEN b.TranType = 'CS' THEN 1 ELSE 0 END)
	FROM cteBase b
	LEFT JOIN cteBaseSum bs
	ON b.ReferrerProfileRID = bs.ReferrerProfileRID
		AND b.CurrCode = bs.CurrCode

	DECLARE @sTotSetAmt NUMERIC(18,4) = 0

	;WITH cteUpdate AS (
		SELECT TOP 100000000 * 
		FROM #sRChipTran
		ORDER BY ReferrerProfileRID, CurrCode, RunID
	)

	UPDATE u SET 
	@sTotSetAmt = CASE WHEN u.RunID = 1 THEN u.TotSetAmt ELSE @sTotSetAmt + (u.Amt * CASE WHEN u.TranType = 'CS' THEN 1 ELSE -1 END) END 
	, u.TotSetAmt = @sTotSetAmt
	FROM cteUpdate u

	SELECT cal.RunID,
		   cal.RowID,
		   cal.ReferrerProfileRID,
		   cal.CrtTimestamp,
		   cal.TranType,
		   cal.CurrCode,
		   cal.Amt,
		   cal.TotSetAmt
	FROM #sRChipTran cal
	INNER JOIN dbo.ReferrerChipTran rct
	ON cal.RowID = rct.RowID
	WHERE cal.TotSetAmt <> rct.TotSetAmt

	--- Start Update
	IF (@pUpdate = 'Y') BEGIN
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;
				
				UPDATE rct SET rct.TotSetAmt = cal.TotSetAmt
				FROM #sRChipTran cal
				INNER JOIN dbo.ReferrerChipTran rct
				ON cal.RowID = rct.RowID
				WHERE cal.TotSetAmt <> rct.TotSetAmt

			COMMIT

			SELECT 'Update Success'
		END TRY
		BEGIN CATCH			
			ROLLBACK
		END CATCH						
	END

	DROP TABLE IF EXISTS #sRChipTran


END
GO
