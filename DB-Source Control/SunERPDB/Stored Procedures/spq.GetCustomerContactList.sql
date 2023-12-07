SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerContactList]
/*
	Description:
	************
	This SP get the ContactTypes for (實名客人新增聯絡資料) 出返果6個既CustomerExt

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCustomerContactList] 28000000064573
	*/
    @pCustomerRID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID      BIGINT,
		CustomerRID BIGINT,
		CrtTimestamp DATETIME2(7),
		ExtType   VARCHAR(30),
		ExtValue  NVARCHAR(200),
		UpdBy	  BIGINT,
		UpdDT     DATETIME2(7)
	)
	*/

	DECLARE
	@sCustomerRID BIGINT = @pCustomerRID;

	SELECT
	ce.RowID,
    ce.CustomerRID,
    ce.CrtTimestamp,
    ce.ExtType,
    ce.ExtValue,
    ce.UpdBy,
    ce.UpdDT
	FROM dbo.CustomerExt ce
	WHERE
	ce.CustomerRID = @sCustomerRID
	AND
	ce.ExtType IN ( 'EMAIL','TEL','QQ','WECHAT','WHATSAPP','LINE')
	


	
	IF OBJECT_ID('tempdb..#sCustomerContactTypesList') IS NOT NULL
        DROP TABLE #sCustomerContactTypesList;

END
GO
