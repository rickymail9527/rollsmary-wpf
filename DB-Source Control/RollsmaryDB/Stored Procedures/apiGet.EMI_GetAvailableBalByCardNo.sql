SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[EMI_GetAvailableBalByCardNo] ( 
    @pCardNo VARCHAR(50)		-- BTM Card No
)
AS
	BEGIN
		SET NOCOUNT ON;
	
		WITH	cteUsr
				  AS (
					   SELECT
						muc.wUsrRid,
						muc.wBTMCardNo
					   FROM
						dbo.mUsrCard AS muc
					   WHERE
						muc.wBTMCardNo = @pCardNo
						AND muc.wStatus = 'A'
					 ),
				cteTTLChip
				  AS (
					   SELECT
						ect.wUsrRid,
						wTTLChipAmt = SUM(( CASE WHEN ect.wTranType = 'CS' THEN 1
												 ELSE -1
											END ) * ect.wCashChip)
					   FROM
						dbo.eUsrChipTran AS ect
						INNER JOIN cteUsr
						ON cteUsr.wUsrRid = ect.wUsrRid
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
						INNER JOIN cteUsr
						ON cteUsr.wUsrRid = mucm.wUsrRid
					   WHERE
						ect.wStatus = 'O'
					   GROUP BY
						mucm.wUsrRid
					 )
			SELECT
				wCardNo = cteUsr.wBTMCardNo,
				wCapitalBal = ISNULL(cteTTLCapital.wTTLCapitalAmt, 0),
				wChipBal = ISNULL(cteTTLChip.wTTLChipAmt, 0)
			FROM
				cteUsr
				LEFT JOIN cteTTLCapital
				ON cteTTLCapital.wUsrRid = cteUsr.wUsrRid
				LEFT JOIN cteTTLChip
				ON cteTTLChip.wUsrRid = cteUsr.wUsrRid;		
	END;

GO
