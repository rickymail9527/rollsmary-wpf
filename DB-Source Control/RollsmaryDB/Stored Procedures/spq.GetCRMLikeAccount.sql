SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMLikeAccount]
(
	/*		
		exec spq.GetCRMLikeAccount '1000010180'
		exec spq.GetCRMLikeAccount '7000020648'
		exec spq.GetCRMLikeAccount '2100018627'
	*/
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sCName NVARCHAR(30)
	DECLARE @sIDNo	NVARCHAR(25)

	SELECT 
		@sCName = wCName,
		@sIDNo  = wIDNo
	FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn

		PRINT @sCName + @sIDNo

	;WITH cteAgent AS (
	SELECT 
		wAgentCodeIn,
		wAgentCode_Display,
		wCName,
		wIDNo,
		wTel
	FROM 
		mAgent
	WHERE 
		((wCName = @sCName  and ISNULL(wCName,'') != '')or (wIDNo = @sIDNo and ISNULL(wIDNo,'') != '' And wIDNo != '--'))
	And
		wAgentCodeIn != @pAgentCodeIn
	And
		wType = 'AGENT'
	And
		wStatus ='A' 
	
	), cteAllCreditTran AS (
		SELECT RowID, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt,
		wCreditAmtYellow, wCreditAmtForeign, wAgentCodeIn, wStatus 
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt,
		-- wCreditAmtYellow, wCreditAmtForeign, wAgentCodeIn, wStatus  
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	)

	SELECT ca.* ,
			wCreditAmt				=	ISNULL(ec.wCreditAmt,0),
			wCashLoanAmt			=	ISNULL(wCashLoanAmt,0),
			wCapitalAmt				=	ISNULL(wCapitalAmt,0),
			wCreditCapitalAmt		=	ISNULL(wCreditCapitalAmt,0),
			wMthInterestAmt			=	ISNULL(wMthInterestAmt,0),
			wMasterCasinoCreditAmt	=	ISNULL(wMasterCasinoCreditAmt,0),
			wCreditAmtYellow		=	ISNULL(wCreditAmtYellow,0),
			wCreditAmtForeign		=	ISNULL(wCreditAmtForeign,0)
	FROM 
		cteAgent ca 
	LEFT JOIN 
		cteAllCreditTran ec on ca.wAgentCodeIn = ec.wAgentCodeIn and ec.wStatus ='O'
END


GO
