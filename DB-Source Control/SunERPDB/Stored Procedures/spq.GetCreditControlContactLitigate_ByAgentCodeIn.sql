SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlContactLitigate_ByAgentCodeIn]
/*
	Description:
	************
	This SP gets the joined records from dbo.CreditControlContact and dbo.CreditControlContactDtl  and filter by RecType = 'ASSET'

	Remarks: 
	********

	Example Execution:
	******************
		exec [spq].[GetCreditControlContactLitigate_ByAgentCodeIn] '2500030538'
	*/
    @pAgentCodeIn			VARCHAR(14) -- necessary
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		LitigateStartDate	datetime2(7),
		CaseRefNo			varchar(50),
		CaseLocation		nvarchar(200),
		LoanCertCurrCode	varchar(3),
		LoanCertAmt			NUMERIC(18,4),	
		LastUpDate			DATE,
		RecRemark			nvarchar(2000)
	)
	*/

	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn


	 ;WITH cteResult AS (
	 SELECT
		   ccl.RowID,			
		   ccl.LitigateStartDate,
		   ccl.CaseRefNo,			
		   ccl.CaseLocation	,	
		   ccl.LoanCertCurrCode	,
		   ccl.LoanCertAmt		
	FROM   dbo.CreditControlLitigate AS ccl		   
	WHERE  ccl.AgentCodeIn = @sAgentCodeIn
	AND ccl.RecStatus = 'A'
		
	)
	, cteDtl AS (
		SELECT ROW_NUMBER() OVER ( PARTITION BY ccld.CreditLitigateRID 
							   ORDER BY ccld.RecDate  DESC , ccld.CrtTimestamp DESC  ) AS RowNum ,
		ccld.CreditLitigateRID, ccld.RecDate, ccld.RecRemark FROM dbo.CreditControlLitigateDtl AS ccld
		INNER JOIN cteResult cr
		ON cr.RowID = ccld.CreditLitigateRID
		WHERE ccld.RecStatus = 'A'
	
	)

	SELECT ctr.RowID,
           ctr.LitigateStartDate,
           ctr.CaseRefNo,
           ctr.CaseLocation,
           ctr.LoanCertCurrCode,
           ctr.LoanCertAmt	,
		   cdl.RecDate AS LastUpDate,
		   ISNULL(cdl.RecRemark, '') AS RecRemark
	FROM cteResult ctr
	LEFT JOIN  cteDtl cdl
	ON ctr.RowID = cdl.CreditLitigateRID AND cdl.RowNum = 1

END
GO
