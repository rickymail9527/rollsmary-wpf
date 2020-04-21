SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetShiftUser_OperateFollow](
/*
	版面: 跟單員工List- 新增  Get
	Remark: @pXML  從  Operate 傳過來[spq].[GetOperateTranStaff_ForGetFollowBy]
*/

	@pXML  XML,--從Operate 傳進來要過濾的wFollowBy  
	@pDate DATE,
	@pType		VARCHAR(15) = 'OPERATE', --OPERATE/PLACE,  OPERATE時要check @pOperateLocationGrp
	@pOperateLocationGrp BIGINT,
	@pCompNo INT = 0,  --場面要傳CompNo
	--@pDeptCode VARCHAR(30) = 'OPERATE',
	@pShift CHAR(1) = '4',
	@pRejectUsr BIGINT = 0,
	@pSetDatetime DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle	INT

	DECLARE @sOperateTranStaff TABLE (
	    wFollowBy		BIGINT,
		wIsEffect CHAR(1), --　如果狀態是 'O','S','P','E' 則為 'N', 如果為'F'和'C'的則為'Y',與RollsMary的sp:GetOperateTranStaff_ForGetFollowBy對應
		wFollowCnt INT --當天跟單次數
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO
	    @sOperateTranStaff
	SELECT
	    wFollowBy,wIsEffect,wFollowCnt
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wFollowBy BIGINT,
		wIsEffect CHAR(1),
		wFollowCnt INT
	)

	;WITH cteData AS(
		SELECT esu.wType, esu.wOperateLocationGrp, esu.wDutyCompNo, esu.wDate, esu.wShift, esu.wUserRID, mu.wCName, ISNULL(optsy.wFollowCnt,0) AS wFollowCnt
		FROM dbo.eShiftUser esu 
		LEFT JOIN @sOperateTranStaff optsn ON optsn.wFollowBy = esu.wUserRID AND optsn.wIsEffect = 'N' --AND (opts.wStatus = 'O' OR opts.wStatus = 'S' OR opts.wStatus = 'P' OR opts.wStatus = 'E')
		LEFT JOIN @sOperateTranStaff optsy ON  optsy.wFollowBy = esu.wUserRID AND optsy.wIsEffect = 'Y' --為了算跟單員工次數
		LEFT JOIN dbo.mUsr mu ON esu.wUserRID = mu.RowID
		WHERE  
		((@pType = 'OPERATE'  AND esu.wOperateLocationGrp = @pOperateLocationGrp) OR (@pType = 'PLACE'  AND  mu.wDept = 'FRONT' AND esu.wDutyCompNo = @pCompNo)) AND
		ISNULL(esu.wType,'PLACE') = @pType AND	
		optsn.wFollowBy IS NULL AND
		(esu.wDate = @pDate OR  esu.wDate = DATEADD(DAY, -1, @pDate) OR esu.wDate = DATEADD(DAY, 1, @pDate))
		--AND esu.wDutyCompNo = @pCompNo 
		--AND mu.wDept = @pDeptCode
		AND (@pSetDatetime BETWEEN esu.wStartDt AND esu.wEndDt)
		AND esu.wUserRID <> @pRejectUsr
	),cteMinFollowCnt AS (
		SELECT MIN(cd.wFollowCnt) AS wMinFollowCnt
		FROM cteData cd
	)

	SELECT TOP 1 cd.wType, cd.wOperateLocationGrp, cd.wDutyCompNo, cd.wDate, cd.wShift, cd.wUserRID, cd.wCName
	FROM cteData cd
	INNER JOIN cteMinFollowCnt mfc ON mfc.wMinFollowCnt = cd.wFollowCnt
	ORDER BY NEWID() 
	
END

GO
