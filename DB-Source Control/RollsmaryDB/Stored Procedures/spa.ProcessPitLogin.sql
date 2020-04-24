SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****71- mUsr ****/
CREATE PROCEDURE [spa].[ProcessPitLogin]
	(
	    @pUser	varchar(15), -- I/U/D
	    @pPassword	varchar(64),
		@pCompNo int,
		@pDomain varchar(50),
		--@pDomainGuid varchar(100),
	    @pErrCode		INT = 0 OUTPUT,
	    @pMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE 
			@sRoleCd			VARCHAR(15),
			@sRoleFuncCount		INT

	    /*  
	    DECLARE @sReturnTable TABLE (
			wUsrRid bigint,
			wRoleCd varchar(15),
			wDisplayName nvarchar(30),
			wTitle nvarchar(50),
			wCompNo int,
			wLineGrp nvarchar(10),
			wCageCodeIn varchar(14),
			wCurrCode varchar(3),
			wDept varchar(15),
			wSysLang varchar(20),
			wStaffSMS varchar(15),
			wSuccess char(1),
			wIsReadOnly char(1)
	    )
		
		SELECT * FROM @sReturnTable
		--*/
	    
	    SELECT @pErrCode = 0, @pMsg = '';

		SELECT @sRoleCd = mu.wRoleCd
		FROM dbo.mUsr mu 
		WHERE 
			mu.wUsrId = @pUser 
			AND mu.wStatus = 'ACTIVE' 
			AND ISNULL(mu.wTerminationDate, '2099-12-31') >= dbo.fnUTC8Now() 
			AND mu.wFailCnt < 99
		

		SELECT @sRoleFuncCount = COUNT(mrf.wRoleRid) 
		FROM dbo.mFunction mf
		INNER JOIN dbo.mRoleFunction mrf
			ON mrf.wFunctionCd = mf.wFunctionCd
			AND mrf.wActionType = mf.wActionType
		WHERE 
			mf.wFunctionCd = ''
			AND mf.wActionType = 'LOGIN'
			AND mf.wStatus = 'A'
			AND mrf.wStatus = 'A'
			AND mrf.wRoleCd = @sRoleCd
		
		--IF (@sRoleFuncCount > 0) BEGIN
			EXEC spa.ProcessLogin @pUser, @pPassword, @pCompNo, @pDomain, @pErrCode OUTPUT, @pMsg OUTPUT
		--END
		--ELSE
		--BEGIN
		--	SET @pErrCode = 999;
		--	SET @pMsg = 'No Right';

		--	RAISERROR (@pMsg, 16, 1);
		--END
	END
GO
