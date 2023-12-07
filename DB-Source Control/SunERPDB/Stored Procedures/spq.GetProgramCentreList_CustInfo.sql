SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCentreList_CustInfo]
/*
	Description:
	************
	This SP Get the information of a Custumer in table dbo.ProgramCentre

	Remarks: 
	********
	未傾好點樣出個 MemberCodeID (21/01/2020)

	Example Execution:
	******************


	*/
    @pProgramCentreRID		BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
		@sProgramCentreRID			BIGINT = @pProgramCentreRID
	/*
	DECLARE @sResult TABLE
	(
		CustName  NVARCHAR(50),
		CustType  VARCHAR(10),
		CustRemark NVARCHAR(500),
		MemberCodeID  VARCHAR(50),
		IDType VARCHAR(10),
		IDNo VARCHAR(30),
		Photo VARBINARY(MAX),
		CustomerRID		BIGINT,
		BirthDate	date
	)
	*/
	SELECT
		TOP 1
		CASE WHEN pc.CustomerRID <> 0 THEN ISNULL(c.CustName, '') ELSE pc.CustName END AS CustName, 
		CASE WHEN pc.CustomerRID <> 0 THEN ISNULL(c.NickName, '') ELSE pc.NickName END AS NickName,
		pc.CustType,
		pc.CustRemark,
		'' AS MemberCodeID,
		ISNULL(ci.IDType, pc.IDType) AS IDType, 
		ISNULL(ci.IDNo, pc.IDNo) AS IDNo, 
		NULL AS Photo,
		pc.CustomerRID,
		pc.BirthDate
	FROM dbo.ProgramCentre pc
	LEFT JOIN dbo.Customer AS c
		ON c.RowID = pc.CustomerRID
	LEFT JOIN dbo.CustomerID AS ci
		ON ci.CustomerRID = pc.CustomerRID
		AND pc.IDType = ci.IDType
	WHERE 
		pc.RowID = @sProgramCentreRID


END
GO
