SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[CloneRoleAndRoleProg] @pRoleRID BIGINT
	,@pNewRoleCd VARCHAR(15)
	,@pNewTitle NVARCHAR(50)
	,@pUpdBy BIGINT
	,@pNewRoleRID BIGINT OUTPUT
	,@pErrMessage NVARCHAR(2000) OUTPUT
AS
SET NOCOUNT ON
SET XACT_ABORT ON

BEGIN TRY
	DECLARE @vNow DATETIME = GETDATE()
	DECLARE @vProc VARCHAR(50) = '[dbo].[spaCloneRoleAndRoleProg]'
	DECLARE @sRID BIGINT
	DECLARE @vOriwRoleCd VARCHAR(15)
	DECLARE @vOriwProgCd VARCHAR(30)
	DECLARE @vCnt INT

	SELECT @vCnt = COUNT(*)
	FROM mRole
	WHERE wRoleCd = @pNewRoleCd

	IF (@vCnt > 0)
	BEGIN
		SET @pErrMessage = N'權限編號重複'
		SET @pNewRoleRID = - 1

		RAISERROR (
				@pErrMessage
				,11
				,1
				)
	END

	SET @vCnt = 0

	IF @pRoleRID = NULL
		OR @pRoleRID <= 0
	BEGIN
		SET @pErrMessage = 'Invalid RoleRID'
		SET @pNewRoleRID = - 1

		RETURN - 1
	END

	SELECT @vOriwRoleCd = wRoleCd
	FROM mRole
	WHERE RowID = @pRoleRID

	IF ISNULL(@vOriwRoleCd, '') = ''
	BEGIN
		SET @pErrMessage = 'No record found'
		SET @pNewRoleRID = - 1

		RETURN - 1
	END

	EXEC spaGetRowID 10
		,'mRole'
		,1
		,@sRID OUTPUT;

	BEGIN TRANSACTION

	INSERT INTO [dbo].[mRole] (
		RowID
		,wCompNo
		,wCageCodeIn
		,wRoleCd
		,wTitle
		,wLineGrp
		,wCrtBy
		,wCrtDt
		,wUpdBy
		,wUpdDt
		)
	SELECT @sRID
		,wCompNo
		,wCageCodeIn
		,@pNewRoleCd
		,@pNewTitle
		,wLineGrp
		,wCrtBy
		,wCrtDt
		,@pUpdBy
		,@vNow
	FROM [dbo].[mRole]
	WHERE RowID = @pRoleRID

	SET @pNewRoleRID = @sRID

	SELECT @vCnt = count(*)
	FROM [dbo].[mRoleProg]
	WHERE wRoleCd = @vOriwRoleCd

	--IF @vCnt <= 0
	--BEGIN
	--	SET @pErrMessage = 'Duplicated ReferId'
	--	RAISERROR(@pErrMessage, 11, 1)
	--	RETURN - 1
	--END
	IF @vCnt > 0
	BEGIN
		--EXEC spaGetRowID 10
		--	,'mRoleProg'
		--	,@vCnt
		--	,@sRID OUTPUT;
		INSERT INTO [dbo].[mRoleProg] (
			wRoleRid
			,wCompNo
			,wCageCodeIn
			,wRoleCd
			,wProgCd
			,wAdd
			,wUpd
			,wDel
			,wExp
			,wPnt
			,wCrtBy
			,wCrtDt
			,wUpdBy
			,wUpdDt
			)
		SELECT (
				--@sRID - @vCnt + ROW_NUMBER() OVER (
				--	ORDER BY wRoleRid
				--	)
				@sRID
				) AS wRoleRid
			,wCompNo
			,wCageCodeIn
			,@pNewRoleCd
			,wProgCd
			,wAdd
			,wUpd
			,wDel
			,wExp
			,wPnt
			,@pUpdBy
			,wCrtDt
			,@pUpdBy
			,@vNow
		FROM [dbo].[mRoleProg]
		WHERE wRoleCd = @vOriwRoleCd
	END

	COMMIT

	SET @pErrMessage = 'OK'

	RETURN 0
END TRY

BEGIN CATCH
	IF @@trancount <> 0
		ROLLBACK TRAN

	SET @pErrMessage = error_message()
	SET @pNewRoleRID = - 1

	RETURN - 1
END CATCH




GO
