SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCustomerCountTelebetLog]
(
	/*
		exec spqGetCustomerCountTelebetLog 33, 'CAGE'
	*/
	@pCompNo AS INT,
	@pOperateType AS varchar(10)
	
)
AS
BEGIN
	SET NOCOUNT ON    
	--SELECT COUNT (*) FROM  mCustomerTelebetLog Where wCompNo = @pCompNo and wRequestStatus='I' AND wOperateType = @pOperateType AND wType <> 'PLAYEXIT'
	SELECT COUNT(*) as cnt, MAX(wCurDateTime) as wUpdateDate FROM  mCustomerTelebetLog Where wCompNo = @pCompNo and wRequestStatus='I' AND wOperateType = 'CAGE' AND wType NOT IN ( 'PLAYEXIT', 'CUSTLOG' )

END



GO
