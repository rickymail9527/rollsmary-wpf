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
		CustomerRID		BIGINT
	)
	*/

	SELECT
	pc.CustName,
	pc.NickName AS NickName,
	pc.CustType,
	pc.CustRemark,
	'' AS MemberCodeID,
	pc.IDType,
	pc.IDNo,
	NULL AS Photo,
	pc.CustomerRID
	FROM dbo.ProgramCentre pc
	WHERE pc.RowID = @sProgramCentreRID


END
GO
