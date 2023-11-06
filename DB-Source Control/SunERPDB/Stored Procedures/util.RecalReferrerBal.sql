SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalReferrerBal]
	@pUpdate		VARCHAR = 'N',
	@pReferrerProfileRID	BIGINT  
AS
BEGIN
    SET NOCOUNT ON;

	SET @pReferrerProfileRID = ISNULL(@pReferrerProfileRID,0)

	;WITH cteReferrerBal AS (
		SELECT rct.ReferrerProfileRID, rct.CurrCode, SUM(rct.Amt * CASE WHEN rct.TranType = 'CS' THEN 1 ELSE -1 END) AS ChipAmt 
		FROM dbo.ReferrerChipTran rct 
		WHERE @pReferrerProfileRID = 0 OR rct.ReferrerProfileRID = @pReferrerProfileRID
		GROUP BY rct.ReferrerProfileRID, rct.CurrCode 
	)
	
	SELECT * 
	INTO #sReferrerBal 
	FROM cteReferrerBal nbal

	SELECT rb.ReferrerProfileRID,
		   rb.CurrCode,
		   rb.ChipAmt, 
		   '===>',
		   nrb.ReferrerProfileRID,
		   nrb.CurrCode,
		   nrb.ChipAmt 
	FROM dbo.ReferrerBal rb
	FULL OUTER JOIN #sReferrerBal nrb
	ON rb.ReferrerProfileRID = nrb.ReferrerProfileRID
	AND nrb.CurrCode = rb.CurrCode
	WHERE (@pReferrerProfileRID = 0 
	OR rb.ReferrerProfileRID = @pReferrerProfileRID)
	AND (rb.ChipAmt <> nrb.ChipAmt
	OR rb.ReferrerProfileRID IS NULL 
	OR nrb.ReferrerProfileRID IS NULL )

	--- Start Update
	IF (@pUpdate = 'Y') BEGIN
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;
				
				DELETE 
					ab 
				FROM 
					dbo.ReferrerBal ab 
				LEFT JOIN 
					#sReferrerBal cal 
				ON ab.ReferrerProfileRID = cal.ReferrerProfileRID
					AND ab.CurrCode = cal.CurrCode
				WHERE
					cal.ReferrerProfileRID IS NULL AND (@pReferrerProfileRID = 0 OR ab.ReferrerProfileRID = @pReferrerProfileRID)
                    
				INSERT 
					dbo.ReferrerBal (ReferrerProfileRID,CurrCode,ChipAmt)
				SELECT
					cal.ReferrerProfileRID,cal.CurrCode,cal.ChipAmt
				FROM
					#sReferrerBal cal
				LEFT JOIN
					dbo.ReferrerBal ab 
				ON ab.ReferrerProfileRID = cal.ReferrerProfileRID
					AND ab.CurrCode = cal.CurrCode
				WHERE
					ab.ReferrerProfileRID IS NULL
                    
				UPDATE
					ab
				SET
					ab.ChipAmt = cal.ChipAmt
				FROM 
					dbo.ReferrerBal ab 
				INNER JOIN 
					#sReferrerBal cal 
				ON ab.ReferrerProfileRID = cal.ReferrerProfileRID
					AND ab.CurrCode = cal.CurrCode
				WHERE
					ab.ChipAmt != cal.ChipAmt

			COMMIT

			SELECT 'Update Success'
		END TRY
		BEGIN CATCH			
			ROLLBACK
		END CATCH						
	END


	DROP TABLE IF EXISTS #sReferrerBal


END
GO
