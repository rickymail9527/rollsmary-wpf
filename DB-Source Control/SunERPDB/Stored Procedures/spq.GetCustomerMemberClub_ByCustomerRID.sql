SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerMemberClub_ByCustomerRID]
/*
	Description:
	************
	OP# 36286
	[場面V3] VIP號碼功能優化
	開數時 會員卡 pop up

	Remarks: 
	********
	
	Example Execution:
	******************
	exec spq.GetCustomerMemberClub_ByCustomerRID 10000000010010, 10
	*/
    @pCustomerRID BIGINT,
	@pCompNo INT 
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		MemberClubCode			VARCHAR(30), 
		MemberClubTitle			NVARCHAR(50),
		MemberCodeID			VARCHAR(50),
		Remark					NVARCHAR(2000)
	)
	
	SELECT * FROM @sResult
	RETURN;
	*/

	DECLARE 
	@sCustomerRID BIGINT = @pCustomerRID,
	@sCompNo INT = @pCompNo;
	
	SELECT
    cmc.MemberClubCode,
	ISNULL(mlu.wTitle, N'') AS MemberClubTitle,
	cmc.MemberCodeID,
	cmc.Remark
	FROM dbo.CustomerMemberClub AS cmc
	INNER JOIN RollsMary.dbo.mCompMemberClub AS mcmc
		ON cmc.MemberClubCode = mcmc.wCode
	LEFT JOIN RollsMary.dbo.mLookUp AS mlu
		ON cmc.MemberClubCode = mlu.wCode AND mlu.wType = 'MEMBERSHIP_CLUB'
	WHERE
    cmc.CustomerRID = @sCustomerRID
	AND 
	mcmc.wCompNo = @sCompNo
	AND 
	cmc.RecStatus = 'A'
	
	


END
GO
