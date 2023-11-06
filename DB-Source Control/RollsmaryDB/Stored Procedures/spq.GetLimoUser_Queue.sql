SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetLimoUser_Queue] (
	@pStatus VARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT userId,
	    domainCd,
	    userType,
	    status,
	    username,
	    pwd,
	    pwdSalt,
	    email,
	    mobile,
	    nickname,
	    profilePic,
	    langCd,
	    failedLoginCount,
	    dateCreated,
	    dateLogin,
	    dateFailedLogin,
	    dateUpdated,
	    updatedBy,
	    state,
	    staffId,
	    counterId,
	    extension,
	    vipExtension,
	    isLdap,
	    adAccount
	FROM limoDb.limo.[User] AS u
	WHERE u.status = @pStatus
	AND ISNULL(u.isLdap, 0) = 1

END
GO
