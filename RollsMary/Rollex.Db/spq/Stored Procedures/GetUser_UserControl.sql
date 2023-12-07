CREATE PROCEDURE [spq].[GetUser_UserControl]
AS
	BEGIN
		SET NOCOUNT ON;

		WITH	cteTTLChip
				  AS (
					   SELECT
						wUsrRid,
						wTTLChipAmt = SUM(( CASE WHEN ect.wTranType = 'CS' THEN 1
												 ELSE -1
											END ) * ect.wCashChip)
					   FROM
						dbo.eUsrChipTran AS ect
					   WHERE
						ect.wStatus = 'O'
						AND ect.wType = 'B'
					   GROUP BY
						ect.wUsrRid
					 ),
				cteTTLCapital
				  AS (
					   SELECT
						mucm.wUsrRid,
						wTTLCapitalAmt = SUM(ect.wAmount)
					   FROM
						dbo.eCapitalTran AS ect
						INNER JOIN dbo.mUsrCapitalMapping AS mucm
						ON mucm.wCapitalTranRefNo = ect.wRefNo
						INNER JOIN dbo.mUsr AS mu
						ON mu.RowID = mucm.wUsrRid
					   WHERE
						ect.wStatus = 'O'
					   GROUP BY
						mucm.wUsrRid
					 )
			SELECT
				RowID,
				mu.wUsrId,
				wCName AS wUsrCName,
				mu.wName AS wUsrEName,
                wDisplayTitle = mu.wCName + ' (' + mu.wUsrId + ')',
				wTTLCapitalAmt = ISNULL(cteTTLCapital.wTTLCapitalAmt, 0),
				wTTLChipAmt = ISNULL(cteTTLChip.wTTLChipAmt, 0)
			FROM
				dbo.mUsr AS mu
				LEFT JOIN cteTTLCapital
				ON cteTTLCapital.wUsrRid = mu.RowID
				LEFT JOIN cteTTLChip
				ON cteTTLChip.wUsrRid = mu.RowID
			WHERE
				mu.wStatus = 'ACTIVE';

		--SELECT
		--	RowID,
		--	mu.wUsrId,
		--	wCName AS wUsrCName,
		--	mu.wName AS wUsrEName
		--FROM
		--	dbo.mUsr AS mu
		--WHERE
		--	mu.wStatus = 'ACTIVE'; 

	END;