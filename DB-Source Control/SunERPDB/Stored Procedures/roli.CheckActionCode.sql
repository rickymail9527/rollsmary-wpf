SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [roli].[CheckActionCode]
/*
	Description:
	************
	This SP is used to check the ActionCode

	Remarks: 
	********
	
	Example Execution:
	******************
	DECLARE @pSuccess INT = 0 
	EXEC roli.CheckActionCode @pActionCode = 'ny23' , @pSuccess =  @pSuccess OUTPUT -- varchar(64)
	*/
(
	@pActionCode VARCHAR(64),
	@pSuccess		INT = 0 OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	

	/*
	DECLARE @sResult TABLE
	(
		wUsrRid   BIGINT, 
		wUsrId	VARCHAR(15),
		wCompNo    INT, 
		wDisplayName    NVARCHAR(40),
		wLineGrp NVARCHAR(10),
		wTitle   NVARCHAR(50)
	);

	*/
	DECLARE
	@sActionCode VARCHAR(64) = @pActionCode;

	CREATE TABLE #sUser(
		wUsrRid   BIGINT, 
		wUsrId	VARCHAR(15),
		wCompNo    INT, 
		wDisplayName    NVARCHAR(40),
		wLineGrp NVARCHAR(10),
		wTitle   NVARCHAR(50)
	)

	INSERT INTO #sUser
	(
	    wUsrRid,
		wUsrId,
	    wCompNo,
	    wDisplayName,
	    wLineGrp,
	    wTitle
	)
	SELECT TOP 1
		mu.RowID AS wUsrRid, 
		mu.wUsrId,
		mu.wCompNo, 
		ISNULL(mu.wCName, mu.wName) AS wDisplayName,
		mu.wLineGrp,
		mu.wTitle 
	FROM RollsMary.dbo.mUsr mu
	WHERE mu.wActionCode = @sActionCode
	AND mu.wStatus = 'ACTIVE'

	
	SELECT
	wUsrRid,
	wUsrId,
	wCompNo,
	wDisplayName,
	wLineGrp,
	wTitle
	FROM #sUser u

	
	IF (SELECT COUNT (*) FROM #sUser ) > 0
	BEGIN
		SET @pSuccess = 1;	
	END 


	IF OBJECT_ID('tempdb..#sUser') IS NOT NULL 
		DROP TABLE #sUser
	
END




GO
