SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerContactType]
/*
	Description:
	************
	This SP get the ContactTypes for (實名客人新增聯絡資料) 出返有咩ExtType就可以

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCustomerContactType] 0
	*/
    @pCustomerRID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(	
		ExtType   VARCHAR(30)
	)
	*/

	DECLARE
	@sCustomerRID BIGINT = @pCustomerRID;


	SELECT 
	ce.ExtType
	FROM dbo.CustomerExt ce
	WHERE
    ce.CustomerRID = @sCustomerRID
	AND
	ce.ExtType IN ( 'EMAIL','TEL','QQ','WECHAT','WHATSAPP','LINE')



END
GO
