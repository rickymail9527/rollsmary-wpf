SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBlackListByIDNoInEmployeeBlackList](
/*
	版面: 黑名單管理-新增員工黑名單 系統檢查新增的證件號碼是否已經存在於員工黑名單中(中止的紀錄不用檢查)
	OP#38426,[黑名單]新增優化
	2020-05-14 CREATE SP
	2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100) 

	EXEC [spq].[GetBlackListByIDNoInEmployeeBlackList] '123456'
*/
	@pIDNo VARCHAR(100)  -- 需要check的IDNo
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow DATE = dbo.fnUTC8Now();

	SELECT bl.* FROM  dbo.BlackList bl 
	WHERE  bl.BlackListType = 'EMPLOYEE'
	       AND bl.IDNo = @pIDNo 
		   AND bl.ProhibitEndDate > @sNow
		   AND bl.RecStatus = 'A'

END

GO
