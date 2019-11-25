SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetShiftUserLst]
/*
	版面：系統->當值員工管理 / 營運當值員工管理
	Remark: 
	--exec spq.[GetShiftUserLst] 10,'1000000002', '2015-01-01', '2018-01-01', '', null, null, 10, 'CAGE','PLACE',null
*/
	@pCompNo				INT,
	@pCageCodeIn			VARCHAR(14),
	@pFmDate				DATETIME2,
	@pToDate				DATETIME2,
	@pLineGrp				NVARCHAR(10),
	@pSort					VARCHAR(20),
	@pPageNum				INT,
	@pPageSize				INT,
	@pDept					VARCHAR(15)='',
	@pType					VARCHAR(15) = 'PLACE', --OPERATE/PLACE， 營運當值員工管理@pType='OPERATE'
	@pOperateLocationGrp	BIGINT  = NULL  --@pType = OPERATE時可以Filter @pOperateLocationGrp
AS
BEGIN
	SET NOCOUNT ON; 

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pType = ISNULL(@pType,'PLACE');

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchShiftUser VARCHAR(1);

		SET @sTable = 'eShiftUser';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchShiftUser OUTPUT;	--varchar(1)

	;WITH cteAllShiftUser AS (
		SELECT RowID, wCageCodeIn, wCompNo, wDate, wLineGrp, wDutyCompNo, wDutyCageCodeIn, wShift, wUpdBy, wUpdDt, wUserRID,
		wDeptCode, wStartDt, wEndDt, wGuid, wType, wOperateLocationGrp
		FROM dbo.eShiftUser AS esu WITH (nolock)
		UNION ALL
		SELECT RowID, wCageCodeIn, wCompNo, wDate, wLineGrp, wDutyCompNo, wDutyCageCodeIn, wShift, wUpdBy, wUpdDt, wUserRID,
		wDeptCode, wStartDt, wEndDt, wGuid, wType, wOperateLocationGrp 
		FROM arch.vwShiftUser AS vsu WITH (nolock) WHERE @sUseArchShiftUser = 'Y'
	),tResult AS (
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wDate, wShift, su.wCompNo DESC)
			WHEN 'RETURN' THEN
				ROW_NUMBER() OVER (ORDER BY wDate DESC)
			END AS wRowNum,
 			su.RowID, su.wCageCodeIn, su.wCompNo, su.wDate, su.wLineGrp, su.wDutyCompNo, su.wDutyCageCodeIn, su.wShift, su.wUpdBy, su.wUpdDt, su.wUserRID,
			c.wCName AS wCompCName, c.wEName AS wCompEName,
			cc.wCName AS wDutyCompCName, cc.wEName AS wDutyCompEName,
			cg.wCName AS wCageCName, cg.wEName AS wCageEName,
			cg2.wCName AS wDutyCageCName, cg2.wEName AS wDutyCageEName,
			u.wUsrId AS wShiftUsrId, u.wCName AS wUserCName,
			uu.wCName AS wUpdByCName,
			md.wCName AS wDeptTitle, su.wDeptCode,
			su.wStartDt, su.wEndDt, su.wGuid,ISNULL(su.wType,'PLACE') AS wType,su.wOperateLocationGrp,ml.wTitle AS  wOpLocationGrpName
		  FROM
		  	cteAllShiftUser su
		  LEFT JOIN
		  	mCompany c ON c.wCompNo = su.wCompNo
		  LEFT JOIN
		  	mCompany cc ON su.wDutyCompNo = cc.wCompNo
		  LEFT JOIN
			mCage cg ON cg.wCageCodeIn = su.wCageCodeIn
		  LEFT JOIN
			mCage cg2 ON su.wDutyCageCodeIn = cg2.wCageCodeIn
		  LEFT JOIN
		  	musr u WITH (NOLOCK) ON su.wUserRID = u.RowID
		  LEFT JOIN
		  	musr uu WITH (NOLOCK) ON su.wUpdBy = uu.RowID
		  LEFT JOIN 
			dbo.mDepartment md WITH (NOLOCK) ON md.wCode  = u.wDept AND md.wUserLineGrp = u.wLineGrp 
		  LEFT JOIN dbo.mLookUp AS ml ON ml.RowID = su.wOperateLocationGrp
		  WHERE (su.wLineGrp = @pLineGrp)
			AND (ISNULL(@pCompNo,'') = '' OR su.wDutyCompNo = @pCompNo OR @pType = 'OPERATE') --如果是營運 > 營運當值員工管理 時, disable 公司,
			AND (ISNULL(@pCageCodeIn,'') = '' OR su.wDutyCageCodeIn = @pCageCodeIn OR @pType = 'OPERATE') --如果是營運 > 營運當值員工管理 時, disable Cage,
			AND (su.wDate BETWEEN @pFmDate AND @pToDate OR (@pFmDate IS NULL AND @pToDate IS NULL))
			AND (ISNULL(@pDept, '')='' OR u.wDept = @pDept)
			AND (ISNULL(su.wType,'PLACE') = @pType)
			AND (ISNULL(@pOperateLocationGrp,'') = '' OR su.wOperateLocationGrp = @pOperateLocationGrp)
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum
	OFFSET (@pPageNum-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
