SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_Login]
(
	@pUsrName	VARCHAR(15),
	@pPassword	VARCHAR(64),
	@pCompNo	INT,
	@pErrCode	INT = 0 OUTPUT,
	@pMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sLineGrp NVARCHAR(10),
			@sPwd varchar(64),
			@sDept VARCHAR(15),
			@sFailCnt SMALLINT,
			@sSuccess char(1) = 'N',
			@sLineGrpCompCName NVARCHAR(40),
			@sCurrCode VARCHAR(3),
			@sSysTableSetting NVARCHAR(3000);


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
			wLineGrpCompCName NVARCHAR(40)
	    )
	--SELECT * FROM @sReturnTable RETURN;
	
	SELECT * 
	INTO #tmpLoginUser
		FROM dbo.mUsr mu 
		WHERE mu.wUsrId = @pUsrName 
		AND mu.wStatus = 'ACTIVE' 
		AND ISNULL(mu.wTerminationDate, '2099-12-31') >= dbo.fnUTC8Now() 
		AND mu.wFailCnt < 99
		
	SELECT TOP 1 
		@sPwd = wPass, 
		@sLineGrp = wLineGrp, 
		@sDept = tlu.wDept, 
		@sFailCnt = tlu.wFailCnt 
	FROM #tmpLoginUser tlu 
	

	SELECT @sSysTableSetting = mst.wValue FROM dbo.mSysTable mst
	WHERE 
		mst.wItemCode = 'IPAD_LOGIN_AUTH_EXCLUDE_DEPT' + @sLineGrp
		AND mst.wValue LIKE '%' + @sDept + '%'

	IF (ISNULL(@sSysTableSetting, '') = '') 
	BEGIN
		SET @pErrCode = 1;
		SET @pMsg = N'ALLOW STAFF ONLY'
		RETURN
	END

	IF (ISNULL(@sFailCnt, 0) > 99) 
	BEGIN
		SET @pErrCode = 2;
		SET @pMsg = N'LOGIN TOO MANY FAILURE'
		RETURN
	END

	IF @sPwd != @pPassword BEGIN
		SET @sSuccess = 'N'
		UPDATE dbo.mUsr
		SET
			wFailCnt = wFailCnt + 1,
			wLstFailed = GETDATE()
		WHERE wUsrId = @pUsrName 
			AND wStatus = 'ACTIVE' 
	END
	ELSE BEGIN
		SET @sSuccess = 'Y'
		set @pMsg = 'OK';
		UPDATE dbo.mUsr
		SET
			wFailCnt = 0,
			wLstLogin = GETDATE()
		WHERE wUsrId = @pUsrName 
			AND wStatus = 'ACTIVE' 
				
		INSERT INTO @sReturnTable
		(
			wUsrRid,
			wRoleCd,
			wDisplayName,
			wTitle,
			wCompNo,
			wLineGrp,
			wCageCodeIn,
			wCurrCode,
			wDept
		)
		SELECT TOP 1 RowID,wRoleCd,wCName,wTitle,wCompNo,wLineGrp,wCageCodeIn,'',wDept FROM #tmpLoginUser tlu
	END 

	IF (@sSuccess = 'N') 
	BEGIN
		SET @pErrCode = 3;
		SET @pMsg = N'INCORRECT PASSWORD'
		RETURN
	END
	
	SELECT 
		@sLineGrpCompCName = mclg.wLineGrpCompCName 
	FROM dbo.mCompanyLineGrp mclg
	WHERE 
		mclg.wExpireYearMth = ''
		AND mclg.wLineGrp = @sLineGrp
		AND mclg.wCompNo = @pCompNo
		AND (mclg.wHaveCounter = 1 OR mclg.wHaveCounter = -1)

	IF (@sLineGrpCompCName IS NULL) 
	BEGIN
		SET @pErrCode = 4;
		SET @pMsg = N'LOGIN USER NOT FOUND'
		RETURN
	END

	SELECT @sCurrCode = mc.wCurrCode FROM dbo.mCompany mc
	WHERE mc.wCompNo = @pCompNo

	UPDATE r 
	SET 
		r.wCurrCode = @sCurrCode,
		r.wLineGrpCompCName = @sLineGrpCompCName
	FROM @sReturnTable r

	SELECT 
		srt.wUsrRid, 
		srt.wRoleCd, 
		srt.wDisplayName, 
		srt.wTitle, 
		srt.wCompNo, 
		srt.wLineGrp, 
		srt.wCageCodeIn,
		srt.wCurrCode, 
		srt.wDept, 
		srt.wLineGrpCompCName 
	FROM @sReturnTable srt


	IF OBJECT_ID('tempdb..#tmpLoginUser') IS NOT NULL
		DROP TABLE #tmpLoginUser
END





GO
