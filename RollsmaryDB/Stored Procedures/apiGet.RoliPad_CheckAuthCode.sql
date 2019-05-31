SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_CheckAuthCode]
(
	@pActionCode VARCHAR(64),
	@pCompNo int
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sDept VARCHAR(15),
			@sUsrRowID BIGINT,
			@sSuccess char(1) = 'N',
			@sTranDate DATE,
			@sTranShift VARCHAR(1),
			@sSysTableSetting NVARCHAR(3000);


	DECLARE @sReturnTable TABLE (
			wUsrRid bigint,
			wLoginName varchar(15),			
			wCompNo int,
			wDisplayName nvarchar(30),
			wLineGrp nvarchar(10),
			wTitle nvarchar(50)			
	    )
	--SELECT * FROM @sReturnTable RETURN;
	
	SELECT TOP 1 * 
	INTO #tmpLoginUser
	FROM dbo.mUsr mu
	WHERE mu.wActionCode = @pActionCode
	AND mu.wStatus = 'ACTIVE'

	SELECT TOP 1 
		@sUsrRowID = tlu.RowID,
		@sDept = tlu.wDept		
	FROM #tmpLoginUser tlu 	

	SELECT @sSysTableSetting = mst.wValue FROM dbo.mSysTable mst
	WHERE 
		mst.wItemCode = 'IPAD_LOGIN_AUTH_EXCLUDE_DEPT'
		AND mst.wValue LIKE '%' + @sDept + '%'


	SELECT 
		@sTranDate = ISNULL(ecs.wDate, dbo.fnUTC8Now()),
		@sTranShift = ecs.wShift
	FROM dbo.eCompShift ecs
	WHERE ecs.wCompNo = @pCompNo
	AND ecs.wComplete = 0
	ORDER BY ecs.wStartDateTime desc

	SELECT
		sa.RowID, 
		sa.wCompNo, 
		u.wCName AS wAuthCName,
		sa.wLineGrp
	INTO #tmpAuthUser
	FROM
		eShiftAuth sa
	LEFT JOIN
		musr u WITH (NOLOCK) ON sa.wUserRID = u.RowID
	WHERE 
		sa.wCompNo = @pCompNo
		AND sa.wDate = @sTranDate
		AND (sa.wShift = '4' OR sa.wShift = @sTranShift)
		AND sa.wUserRID = @sUsrRowID

	IF (ISNULL(@sSysTableSetting, '') != '') BEGIN	
		INSERT INTO @sReturnTable
				( wUsrRid, wLoginName, wCompNo, wDisplayName, wLineGrp, wTitle )
		SELECT 
			tlu.RowID AS wUsrRid, 
			'' AS wLoginName,
			tlu.wCompNo, 
			tlu.wCName,
			tlu.wLineGrp,
			'' AS wTitle
		FROM #tmpLoginUser tlu
	END
	ELSE IF (SELECT COUNT(*) FROM #tmpAuthUser tau) > 0 BEGIN
		INSERT INTO @sReturnTable
				( wUsrRid, wLoginName, wCompNo, wDisplayName, wLineGrp, wTitle )
		SELECT 
			tlu.RowID AS wUsrRid, 
			'' AS wLoginName,
			tlu.wCompNo, 
			tlu.wAuthCName,
			tlu.wLineGrp,
			'' AS wTitle
		FROM #tmpAuthUser tlu
	END
	
	SELECT * FROM @sReturnTable

	IF OBJECT_ID('tempdb..#tmpLoginUser') IS NOT NULL
		DROP TABLE #tmpLoginUser
	
	IF OBJECT_ID('tempdb..#tmpAuthUser') IS NOT NULL
		DROP TABLE #tmpAuthUser
END
GO
