SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerMemberClubOptionsList_ByCompNo]
/*
	Description:
	************
	[場面V3] VIP號碼功能優化 會員卡 OptionsList 

	Remarks: 
	********
	
	Example Execution:
	******************
	exec spq.GetCustomerMemberClubOptionsList_ByCompNo 0
	exec spq.GetCustomerMemberClubOptionsList_ByCompNo 10
	exec spq.GetCustomerMemberClubOptionsList_ByCompNo 85
	exec spq.GetCustomerMemberClubOptionsList_ByCompNo 15


	*/
    @pCompNo INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		CompNo					INT,
		MemberClubCode			VARCHAR(30), 
		MemberClubTitle			NVARCHAR(50)
	)
	
	SELECT * FROM @sResult
	RETURN;
	*/

	DECLARE 
	@sCompNo INT = @pCompNo;
	
	SELECT
	mcmc.wCompNo AS CompNo,
	mcmc.wCode AS MemberClubCode,
	mlu.wTitle AS MemberClubTitle
	FROM RollsMary.dbo.mCompMemberClub AS mcmc
	INNER JOIN RollsMary.dbo.mLookUp AS mlu
		ON mcmc.wCode = mlu.wCode
	WHERE
    mlu.wActive = 'Y'
	AND
    mlu.wType = 'MEMBERSHIP_CLUB'
	AND
    (@sCompNo = 0 OR mcmc.wCompNo = @sCompNo)
	

END
GO
