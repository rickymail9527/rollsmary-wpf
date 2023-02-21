SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetChipPreviousDepositors]
(
	@pAgentCodeIn AS		VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON

SELECT isnull(mc.wCustCName,'') as wDepositor FROM 
	eChipTran as ect 
LEFT JOIN 
	mCustomer mc on ect.wCustomerRid=mc.RowID
WHERE ect.wAgentCodeIn=@pAgentCodeIn GROUP BY mc.wCustCName;
END




GO
