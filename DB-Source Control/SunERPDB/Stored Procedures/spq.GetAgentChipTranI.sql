SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentChipTranI]
(
	/*
	Description:
	************
	This SP gets the list echipI with ATA ReferenceNo (存單既ATA單no)

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetAgentChipTranI] 'HKD', '1000048718', 10
	
	*/
	@pCurrCode		VARCHAR(3),
	@pAgentCodeIn	VARCHAR(14),
	@pCompNo		INT
)
	AS
	BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE (
		ATARefNo			VARCHAR(30),
		wRefNo				VARCHAR(15),
		wCurrCode			VARCHAR(3),
		wCashChip			NUMERIC(18,4)
	)
	--*/

	DECLARE
	@sCurrCode		VARCHAR(3) = @pCurrCode,
	@sAgentCodeIn	VARCHAR(14) = @pAgentCodeIn,
	@sCompNo		INT = @pCompNo

	SELECT 
		ISNULL(erc.wRefNo, '') AS ATARefNo,
		ect.wRefNo AS RefNo,
		ect.wCurrCode AS CurrCode,
		ect.wCashChip AS CashChip
	FROM RollsMary.dbo.eChipTran ect
	LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd
		ON ercd.wRefNo = ect.wRefNo
		-- conditions for eRollingCentreDtl and eRollingCentre
		AND ercd.wType = 'ECHIP_I' 
		AND ercd.wStatus = 'O'
		AND ercd.wCurrCode = @sCurrCode
		AND ercd.wCompNo = @sCompNo
	LEFT JOIN RollsMary.dbo.eRollingCentre erc
		ON erc.wBatchGuid = ercd.wBatchGuid
		AND erc.wAgentCodeIn = @sAgentCodeIn
	WHERE
		ect.wType = 'I'
		AND ect.wStatus = 'O'
		AND ect.wTranType = 'CS'
		AND ect.wCurrCode = @sCurrCode
		AND ect.wAgentCodeIn = @sAgentCodeIn
		AND ect.wCompNo = @sCompNo
	
	ORDER BY ect.wCurDateTime DESC

END
GO
