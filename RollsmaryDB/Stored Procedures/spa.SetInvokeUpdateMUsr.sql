SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetInvokeUpdateMUsr]
( 
	-- 对应 _wcf.InvokeUpdateMUsr
	@pRowID			bigint,
	@pCompNo		int,
	@pCageCodeIn	varchar(14),
	@pUsrId			varchar(15),
	@pPass			varchar(64),
	@pRoleCd		varchar(15),
	@pTitle			varchar(50),
	@pCName			nvarchar(30),
	@pName			nvarchar(40),
	@pEmail			nvarchar(100),
	@pLineGrp		nvarchar(10),
	@pStatus		varchar(10),
	@pLstLogin		datetime2(7),
	@pLstFailed		datetime2(7),
	@pFailCnt		smallint,
	@pCrtBy			bigint,
	@pCrtDt			datetime2(7),
	@pUpdBy			bigint,
	@pUpdDt			datetime2(7),
	@pTerminationDate	date,
	@pActionCode	varchar(64),
	@pDept			varchar(15),
	@pSysLang		varchar(20),
	@pACExpiryDate	date,
	@pPwdExpiryDate	date,
	@pStaffSMS		varchar(15),
	@pDomain		varchar(50),
	@pUserDefActionCode		varchar(64),
	@pStaffCardActionCode	varchar(64),
	@pCardActCodeCrtDt		datetime2(7),

	@pMsg					VARCHAR(200) OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON
	SET @pMsg = 'OK'
	DECLARE @sBeginTranCount INT = 0;
	SET @sBeginTranCount = @@trancount;

	IF @sBeginTranCount = 0 BEGIN
	    BEGIN TRAN
	END


	UPDATE [dbo].[mUsr] 
		SET wCompNo = ISNULL(@pCompNo, wCompNo)
		, wCageCodeIn = ISNULL(@pCageCodeIn, wCageCodeIn)
		, wUsrId = ISNULL(@pUsrId, wUsrId)
		, wPass = ISNULL(@pPass, wPass)
		, wRoleCd = ISNULL(@pRoleCd, wRoleCd)
		, wTitle = ISNULL(@pTitle, wTitle)
		, wCName = ISNULL(@pCName, wCName)
		, wName = ISNULL(@pName, wName)
		, wEmail = ISNULL(@pEmail, wEmail)
		, wLineGrp = ISNULL(@pLineGrp, wLineGrp)
		, wStatus = ISNULL(@pStatus, wStatus)
		, wLstLogin = ISNULL(@pLstLogin, wLstLogin)
		, wLstFailed = ISNULL(@pLstFailed, wLstFailed)
		, wFailCnt = ISNULL(@pFailCnt, wFailCnt)
		, wCrtBy = ISNULL(@pCrtBy, wCrtBy)
		, wCrtDt = ISNULL(@pCrtDt, wCrtDt)
		, wUpdBy = ISNULL(@pUpdBy, wUpdBy)
		, wUpdDt = ISNULL(@pUpdDt, wUpdDt)
		, wTerminationDate = ISNULL(@pTerminationDate, wTerminationDate)
		, wActionCode = ISNULL(@pActionCode, wActionCode)
		, wDept = ISNULL(@pDept, wDept)
		, wSysLang = ISNULL(@pSysLang, wSysLang)
		, wACExpiryDate = ISNULL(@pACExpiryDate, wACExpiryDate)
		, wPwdExpiryDate = ISNULL(@pPwdExpiryDate, wPwdExpiryDate)
		, wStaffSMS = ISNULL(@pStaffSMS, wStaffSMS)
		, wDomain = ISNULL(@pDomain, wDomain)
		, wUserDefActionCode = ISNULL(@pUserDefActionCode, wUserDefActionCode)
		, wStaffCardActionCode = ISNULL(@pStaffCardActionCode, wStaffCardActionCode)
		, wCardActCodeCrtDt = ISNULL(@pCardActCodeCrtDt, wCardActCodeCrtDt)
		WHERE @pRowID = RowID;

	INSERT INTO [dbo].[mUsrLog]([wUserRID], [wPass], [wActionCode], [wUpdDt], [wUpdBy], [wStaffCardActionCode])
	VALUES(@pRowID, @pPass, @pActionCode, @pUpdDt, @pUpdBy,@pStaffCardActionCode)

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END
END
GO
