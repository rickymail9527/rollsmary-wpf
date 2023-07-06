SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUnCompletedApprovedCreditApplicationCount] 
AS
    BEGIN
        SET NOCOUNT ON;
	
		
	SELECT  
		COUNT(1) AS Total
	FROM dbo.CreditApplication ca
	WHERE
		ca.RecStatus = 'A' AND ca.CreditTranRID IS NULL
    END;
GO
