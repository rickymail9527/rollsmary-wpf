SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerByTelbCustIdOrRId]
	@pRowID		    Bigint,
	@pCustID    AS varchar (30)
AS
    SET NOCOUNT ON;
	SET @pCustID=ISNULL(@pCustID,'');
	SELECT c.RowID,c.wAgentCodeIn,c.wCustCName,c.wTelbCustomerID, c.wTelbCurrCode
	FROM
    mCustomer c
	LEFT JOIN
	mAgent a WITH (NOLOCK) ON c.wAgentCodeIn = a.wAgentCodeIn
	WHERE c.wIsTelbet='Y' AND 
	      c.wStatus='A' AND
		  ((@pRowID<>0 AND c.RowID=@pRowID) OR (@pRowID=0 AND c.wTelbCustomerID=@pCustID)) AND
		  a.wStatus='A'
RETURN 0
GO
