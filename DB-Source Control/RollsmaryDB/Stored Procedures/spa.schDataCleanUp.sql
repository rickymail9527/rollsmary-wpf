SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[schDataCleanUp]
AS
BEGIN
	SET NOCOUNT ON;

	--- zToken ---------------------
	SELECT 
		wToken,
		wDtCrt,
		wDtLstUsed,
		wValid,
		wUsrId,
		wParam
	INTO 
		#tToken 
	FROM 
		dbo.zToken WHERE wDtCrt >= DATEADD(SECOND, -300, GETDATE())

	TRUNCATE TABLE dbo.zToken

	DBCC CHECKIDENT (zToken, RESEED, 0)

	INSERT dbo.zToken
	(
		wToken,
		wDtCrt,
		wDtLstUsed,
		wValid,
		wUsrId,
		wParam
	)
	SELECT 
		wToken,
		wDtCrt,
		wDtLstUsed,
		wValid,
		wUsrId,
		wParam
	FROM
		#tToken

	DROP TABLE IF EXISTS #tToken

END
GO
