SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetAllShiftUser] (
/*
	版面： 跟單員工List->搜尋
	Remark:營運跟單人

	EXEC [apiGet].[OP_GetAllShiftUser]  '2016-12-21',10,'OPERATE',2,'2016-12-21 16:30'

*/
	@pDate DATE,
	@pOperateLocationGrp BIGINT,
	@pType		VARCHAR(15) = 'OPERATE',
	@pCompNo int = 0,
	--@pDeptCode varchar(30) = 'OPERATE',
	@pShift CHAR(1) = '4',
	@pSetDatetime DATETIME2(7)
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT esu.wType, esu.wOperateLocationGrp, esu.wDutyCompNo,esu.wDate,esu.wShift,esu.wUserRID,mu.wCName, mu.wUsrId, mu.wName,
		--分Db, 要在Operate Join dbo. [dbo].[eOperateTranStaff] opts ON opts.wFollowBy = esu.wUserRID AND (ecwls.wStatus = 'O')
		 CAST(NULL AS CHAR(1)) AS wStatus
	--, ISNULL(ecwls.wStatus,'') AS wStatus
	FROM dbo.eShiftUser esu 
	--分db前的Join,  LEFT JOIN dbo. [dbo].[eOperateTranStaff] opts ON opts.wFollowBy = esu.wUserRID AND (opts.wStatus = 'O')
	LEFT JOIN dbo.mUsr mu ON esu.wUserRID = mu.RowID
	WHERE    --R#26556 Update 2017-2-4 抽人的時候不再用wDeptCode，轉用wType，營運不再用wDutyCompNo，用wOperateLocationGrp			 
	    esu.wOperateLocationGrp = @pOperateLocationGrp AND 
		--OP#2323 改為區分營運或場面
		((@pType = 'OPERATE'  AND esu.wOperateLocationGrp = @pOperateLocationGrp) OR (@pType = 'PLACE'   AND  mu.wDept = 'FRONT' AND esu.wDutyCompNo = @pCompNo)) AND
			ISNULL(esu.wType,'PLACE') = @pType 	
		--AND  esu.wType  = @pType
		--esu.wDutyCompNo = @pCompNo 
		--AND esu.wDeptCode = @pDeptCode
		AND (@pSetDatetime BETWEEN esu.wStartDt AND esu.wEndDt)
	--注：要改為要Client處理Group: GROUP BY esu.wOperateLocationGrp,esu.wDate,esu.wShift,esu.wUserRID,mu.wCName, mu.wUsrId, mu.wName, opts.wStatus
	----這一句將不用到-----要在Client處理Group:  GROUP BY esu.wDutyCompNo,esu.wDate,esu.wShift,esu.wUserRID,mu.wCName, mu.wUsrId, mu.wName, opts.wStatus

END


GO
