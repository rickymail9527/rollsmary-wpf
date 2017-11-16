CREATE PROCEDURE [spq].[GetAgentRemarkHis] 
(    
	/*		
		版面:	戶口->戶口備註管理
		Remark:			@LoadData function
	
		exec [spq].[GetAgentRemarkHis] '','','','','','','','',null,null,'','','',null,1,20
	*/
	@pLineGrp        AS NVARCHAR(10),
	@pAgentCodeIn    AS VARCHAR(14),
	@pLocation       AS NVARCHAR(200), --顯示部門
	@pForCompNo      AS INT,          --顯示公司
	--@pForCageCodeIn	 AS varchar(14),	--mod by Ivan Tsang 2017/02/20
	@pCrtDept        AS VARCHAR(30),          --創建部門
	@pCompNo         AS INT,          --創建公司
	--@pCageCodeIn	 AS varchar(14),	--mod by Ivan Tsang 2017/02/20
	@pImportance     AS INT,
	@pExpireDatetime AS DATETIME,
	@pFUpdDt			AS DATETIME,	-- 更新時間
	@pTUpdDt			AS DATETIME,	-- 更新時間
	@pCrtByCName     AS NVARCHAR(30),
	@pUpdByCName	 AS NVARCHAR(30),	--最後經手人
	@pForFunc		 AS	VARCHAR(200) = '',
	@pStatus		AS VARCHAR(1),			-- 'B'oth/'A'ctivated/'T'erminated
	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT,
	@pPageSize		AS INT
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pLocation = ISNULL(@pLocation,'');
	SET @pForCompNo = ISNULL(@pForCompNo,0);
	--SET @pForCageCodeIn = ISNULL(@pForCageCodeIn, '');
	SET @pCrtDept = ISNULL(@pCrtDept,'');
	SET @pCompNo = ISNULL(@pCompNo,0);
	--SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');
	SET @pImportance = ISNULL(@pImportance,0);
	SET @pCrtByCName = ISNULL(@pCrtByCName,'');
	SET @pUpdByCName = ISNULL(@pUpdByCName,'');

	SET @pForFunc = ISNULL(@pForFunc, '');

	Declare @sNow DateTime2(7) = dbo.fnUTC8Now();

	IF @pForFunc <> ''
		SET @pForFunc = ',' + @pForFunc + ','

	--SET @pExpireDatetime = ISNULL(@pExpireDatetime,'');
	;WITH vwView AS(
		SELECT     
			arh.RowID, arh.wCompNo, arh.wCageCodeIn, arh.wAgentCodeIn, arh.wCurDateTime, arh.wForCompNo, arh.wRemark, arh.wLocation, arh.wImportance, 
			arh.wExpireDatetime, arh.wCrtBy, arh.wUserLineGrp, arh.wType, arh.wUpdBy, arh.wUpdDt, arh.wCrtDept, arh.wForFunction,
			c.wCName AS wForCompCName, a.wAgentCode, 
			a.wCName AS wAgentCName, uc.wCName AS wCrtByCName, uu.wCName AS wUpdByCName, uc.wUsrId
			,a.wLineGrp, a.wAgentCode_Display, a.wViewGrp --2017-04-24 加上wViewGrp
		FROM         
			dbo.mAgentRemarkHis AS arh 
		LEFT JOIN
			mCompany AS c ON arh.wForCompNo = c.wCompNo 
		LEFT JOIN
			mAgent AS a ON arh.wAgentCodeIn = a.wAgentCodeIn 
		LEFT JOIN
			dbo.mUsr AS uc ON arh.wCrtBy = uc.RowID 
		LEFT JOIN
			dbo.mUsr AS uu ON arh.wUpdBy = uu.RowID
		--LEFT JOIN 
			--mCage AS cg ON cg.wCageCodeIn = arh.wCageCodeIn -- mod by Ivan Tsang (+ wFo)
	)
	SELECT COUNT(RowID) OVER () AS wCnt,
		RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCurDateTime,wForCompNo,wRemark,wLocation,wImportance,wExpireDatetime
		,wCrtBy,wUserLineGrp,wType,wUpdBy,wUpdDt,wCrtDept,wForCompCName,wAgentCode, wAgentCName,wCrtByCName
		,wUpdByCName,wUsrId, wLineGrp,wAgentCode_Display, wForFunction,
		ISNULL(wForCompCName,N'集團') AS wForCompCNameForDG
	FROM vwView 
	WHERE 
	     (@pLineGrp = '' OR  wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp) AND --2017-4-25  R#30398 加上wLineGrp處理
		 (@pAgentCodeIn = '' OR  wAgentCodeIn = @pAgentCodeIn) AND
		 (@pLocation = '' OR  wLocation = @pLocation) AND
		 (@pForCompNo = 0 OR  wForCompNo = @pForCompNo OR @pForCompNo IS NULL) AND
		 (@pCrtDept = '' OR  wCrtDept = @pCrtDept) AND
		 (@pCompNo = 0 OR  wCompNo = @pCompNo) AND
		 (@pImportance = 0 OR  wImportance = @pImportance) AND
		 (@pCrtByCName = '' OR  wCrtByCName = @pCrtByCName) AND
		 (@pExpireDatetime  IS NULL OR  DATEDIFF(dd,wExpireDatetime,@pExpireDatetime) <= 0) AND 
		 (@pUpdByCName = '' OR  wUpdByCName = @pUpdByCName) AND
		((@pFUpdDt IS NULL OR wUpdDt >= @pFUpdDt) AND (@pTUpdDt IS NULL OR wUpdDt <= @pTUpdDt )) AND		
		 (@pForFunc = '' OR  ',' + ISNULL(wForFunction,'') + ',' LIKE '%'+ @pForFunc + '%') AND
		  (@pStatus = 'B'  OR 
		  (@pStatus = 'A' and ISNULL(wExpireDatetime,@sNow) >= @sNow) OR
		  (@pStatus = 'T' and ISNULL(wExpireDatetime,@sNow) < @sNow) 
		  )
	ORDER BY RowID
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END

