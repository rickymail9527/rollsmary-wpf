SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_GetShiftUser_SameOperate] (
	/*
		版面：跟單員工List- 新增跟單員工(撞貨)  Get
		Remark:  從spq.GetShiftUser_SameOperate傳入@pXML,過濾非本場地(當@pType='PLACE')或場地所在組別(當@pType='OPERATE')外的跟單員工.
	*/
	
	@pXML  XML,--從Operate 傳進來要過濾的wFollowBy  
	@pOperateLocationGrp BIGINT,
	@pType VARCHAR(15) = 'OPERATE',
	@pCompNo INT 
	)
AS

BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle	INT

	DECLARE @sOperateTranStaff TABLE (
	    wFollowBy		BIGINT
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO
	    @sOperateTranStaff
	SELECT
	    wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wKey	BIGINT
	)

	SELECT ecwls.*,mu.wCName, esu.wOperateLocationGrp,esu.wDutyCompNo
		FROM @sOperateTranStaff AS ecwls
		LEFT JOIN dbo.eShiftUser AS esu ON esu.wUserRID = ecwls.wFollowBy
		LEFT JOIN dbo.mUsr mu ON ecwls.wFollowBy = mu.RowID AND mu.RowID = esu.wUserRID 	
		WHERE  ((@pType = 'OPERATE'  AND esu.wOperateLocationGrp = @pOperateLocationGrp) OR (@pType = 'PLACE'   AND  mu.wDept = 'FRONT' AND esu.wDutyCompNo = @pCompNo)) 
		GROUP BY ecwls.wFollowBy,mu.wCName,esu.wOperateLocationGrp,esu.wDutyCompNo


END





GO
