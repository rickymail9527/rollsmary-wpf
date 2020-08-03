SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCustomer]
	@pCustomerID	VARCHAR(14) = '',
	@pCustName		NVARCHAR(50) = '',
	@pRecStatus		CHAR(1) = 'N', -- N - All / A - Active / T - Terminate
	@pPageSize		INT = 999,
	@pPageNum		INT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sCustomerID VARCHAR(14) = @pCustomerID,
        @sCustName NVARCHAR(50) = @pCustName,
        @sRecStatus CHAR(1) = @pRecStatus,
		@sPageSize INT = @pPageSize,
		@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CustomerID		VARCHAR(14), 
		CustName		NVARCHAR(50), 
		NickName		NVARCHAR(50), 
		BirthDate		DATE, 
		CrtTimestamp	DATETIME2(7), 
		Nationality		VARCHAR(3), 
		PlaceOfBirth	VARCHAR(3), 
		Sex				CHAR(1), 
		Lang			VARCHAR(3), 
		SMSLang			VARCHAR(3), 
		IsOwner			CHAR(1), 
		Introducer		BIGINT, 
		CustRemark		NVARCHAR(500), 
		ProvinceCode	VARCHAR(14), 
		CityCode		VARCHAR(14), 
		CountyCode		VARCHAR(14), 
		Remark			NVARCHAR(500), 
		RecStatus		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDt			DATETIME2(7),
		RecordCount		INT
	)
	--*/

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
           c.CustRemark,
		   c.ProvinceCode,
		   c.CityCode,
		   c.CountyCode,
		   c.Remark,
           c.RecStatus,
           c.UpdBy,
           c.UpdDT
	FROM dbo.Customer c
	WHERE 
		(@sCustomerID = '' OR c.CustomerID = @sCustomerID)
		AND (@sCustName = '' OR c.CustName = @sCustName)
		AND (@sRecStatus = 'N' OR c.RecStatus = @sRecStatus)
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
END


GO
