SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCustomerXML]
	@pInJson        NVARCHAR(4000),
	@pErrorCd		INT OUTPUT,
	@pErrorMessage	NVARCHAR(1000) OUTPUT
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @pCustomerID	VARCHAR(14) = '',
			@pCustName		NVARCHAR(50) = '',
			@pRecStatus		CHAR(1) = 'N', -- N - All / A - Active / T - Terminate
			@pPageSize		INT = 999,
			@pPageNum		INT = 1

	SELECT
		@pCustomerID = CustomerID,
		@pCustName	 = CustName,
		@pRecStatus	 = RecStatus,
		@pPageSize	 = PageSize,
		@pPageNum	 = PageNum

	FROM OPENJSON (@pInJson) 
	WITH (
		CustomerID VARCHAR(14) '$.req.customerID',
		CustName   VARCHAR(14) '$.req.custName',
		RecStatus  VARCHAR(14) '$.req.recStatus',
		PageSize   VARCHAR(14) '$.req.pageSize',
		PageNum    VARCHAR(14) '$.req.pageNum'
	) 
	
    ;WITH tResult AS (
	SELECT c.RowID,
           c.CustomerID,
           c.CustName,
           c.NickName,
           c.BirthDate,
           c.CrtTimestamp,
           c.Nationality,
           c.PlaceOfBirth,
           c.Sex,
           c.Lang,
           c.SMSLang,
           c.IsOwner,
           c.Introducer,
           NULL AS CustRemark,
           c.RecStatus,
           NULL AS UpdBy,
           NULL AS UpdDT
	FROM dbo.Customer c
	WHERE 
		(@pCustomerID = '' OR c.CustomerID = @pCustomerID)
		AND (@pCustName = '' OR c.CustName = @pCustName)
		AND (@pRecStatus = 'N' OR c.RecStatus = @pRecStatus)
	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;

	SELECT @pErrorCd = 1, @pErrorMessage = 'test'
END


GO
