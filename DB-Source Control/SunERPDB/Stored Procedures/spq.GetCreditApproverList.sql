SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditApproverList]
AS
BEGIN
SET NOCOUNT ON

	--DECLARE @result TABLE(
	--	RowID BIGINT,
	--	GroupType VARCHAR(20),
	--	UserID BIGINT,
	--  UsrID VASRCHAR(15),
	--	UserName NVARCHAR(50),
	--	RecStatus CHAR(1),
	--	UpdDt DATETIME2(7),
	--	UpdBy BIGINT,
	--	UpdByName NVARCHAR(50),
	--	ApproverType VARCHAR(20),
	--	ApproverTypeTitle NVARCHAR(50)
	--)

	SELECT 
		a.RowID,
		a.GroupType,
		a.UserID AS UserRID,
		mu.wUsrId AS UsrID,
		mu.wCName AS UserName,
		a.RecStatus,
		a.UpdDt,
		a.UpdBy,
		mu2.wCName AS UpdByName,
		a.ApproverType,
		lui.Title AS ApproverTypeTitle
	FROM dbo.Approver a
	INNER JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = a.UserID
	INNER JOIN RollsMary.dbo.mUsr mu2
		ON mu2.RowID = a.UpdBy
	LEFT JOIN dbo.LookUpItem lui
		ON a.ApproverType = lui.RecCode
		AND lui.RecType = 'CREDIT_APPROVER_TYPE'
	WHERE 
		a.GroupType = 'CREDITNOTICEV2'
END
GO
