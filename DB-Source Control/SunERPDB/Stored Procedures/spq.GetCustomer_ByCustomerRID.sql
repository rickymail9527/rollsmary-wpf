SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomer_ByCustomerRID]
	@pCustomerRID	BIGINT = 0

	/*
	OP 37002 管理實名客人 -- 埸面客人資料
	exec [spq].[GetCustomer_ByCustomerRID] 10000000010019
	*/

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


DECLARE @sCustomerRID BIGINT = @pCustomerRID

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
		Province		nvarchar(100),
		City			nvarchar(100),
		County			nvarchar(100),
		NationalityTitle nvarchar(100),	
		CrtDate			DATE,
		Photo			VARBINARY(MAX)

	)
	--*/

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
	   ISNULL(mcd.wCName, '') AS Province,
	   ISNULL(mcd2.wCName, '') AS City,
	   ISNULL(mcd3.wCName, '') AS County,
	   ISNULL(mc.wCName, '') AS NationalityTitle,
	   CAST(c.CrtTimestamp AS DATE) AS CrtDate,
	   NULL AS Photo
	   FROM dbo.Customer AS c	 
		LEFT JOIN RollsMary.dbo.mCountry AS mc
		ON mc.wCountryCode = c.Nationality
		LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd 
		ON c.ProvinceCode = mcd.wCountryDtlCode
		LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd2 
		ON c.CityCode = mcd2.wCountryDtlCode
		LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd3 
		ON c.CountyCode = mcd3.wCountryDtlCode
		WHERE c.RowID = @sCustomerRID


	
END

GO
