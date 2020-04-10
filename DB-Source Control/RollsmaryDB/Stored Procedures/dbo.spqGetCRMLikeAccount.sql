SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCRMLikeAccount]
(
	/*		
		exec spqGetCRMLikeAccount '1000010016'
		exec spqGetCRMLikeAccount '7000020648'
		exec spqGetCRMLikeAccount '2100018627'
	*/
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sCName NVARCHAR(30)
	DECLARE @sIDNo	VARCHAR(50)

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
		eCreditTran ec on ca.wAgentCodeIn = ec.wAgentCodeIn and ec.wStatus ='O'
	
		
END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON





GO
