SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAgentRemarkHis] 
(    
	/*		
		版面:	戶口->戶口備註管理
		Remark:			@LoadData function
	
		exec [spq].[GetRptAgentRemarkHis] '','','','','','','','',null,null,'','','',null

		exec [spq].[GetRptAgentRemarkHis] 
			@pLineGrp = N'', -- nvarchar(10)
			@pAgentCodeIn = '', -- varchar(14)
			@pLocation = N'', -- nvarchar(200)
			@pForCompNo = 0, -- int
			@pCrtDept = '', -- varchar(30)
			@pCompNo = 0, -- int
			@pImportance = 0, -- int
			@pExpireDatetime = null, -- datetime
			@pFUpdDt = null, -- datetime
			@pTUpdDt = null, -- datetime
			@pCrtByCName = N'', -- nvarchar(30)
			@pUpdByCName = N'', -- nvarchar(30)
			@pForFunc = '', -- varchar(200)
			@pStatus = 'B', -- varchar(1)
			@pAgentStatus = '', -- varchar(1)
			@pKeyWords = N'', -- NVARCHAR(50)
			@pSort = '' -- varchar(20)
	*/
	@pLineGrp			AS NVARCHAR(10),
	@pAgentCodeIn		AS VARCHAR(14),
	@pLocation			AS NVARCHAR(200), --顯示部門
	@pForCompNo			AS INT,          --顯示公司
	--@pForCageCodeIn	 AS varchar(14),	--mod by Ivan Tsang 2017/02/20
	@pCrtDept			AS VARCHAR(30),          --創建部門
	@pCompNo			AS INT,          --創建公司
	--@pCageCodeIn		AS varchar(14),	--mod by Ivan Tsang 2017/02/20
	@pImportance		AS INT,
	@pExpireDatetime	AS DATETIME,
	@pFUpdDt			AS DATETIME,	-- 更新時間
	@pTUpdDt			AS DATETIME,	-- 更新時間
	@pCrtByCName		AS NVARCHAR(30),
	@pUpdByCName		AS NVARCHAR(30),	--最後經手人
	@pForFunc			AS	VARCHAR(200) = '',
	@pStatus			AS VARCHAR(1),			-- 'B'oth/'A'ctivated/'T'erminated
	@pAgentStatus		AS VARCHAR(1),			
	@pKeyWords			AS NVARCHAR(50),	-- 關鍵字
	@pSort				AS VARCHAR(200)
)
AS
BEGIN
	SET NOCOUNT ON;

	-- dhml
	/*declare @sRtnLst as TABLE
       (
		wCnt int,				
		RowID BIGINT NOT NULL,				
		wCompNo Int NOT NULL,
		wCageCodeIn VarChar(14) NOT NULL,
		wAgentCodeIn VarChar(14) NOT NULL,
		wCurDateTime DateTime2 NOT NULL,
		wForCompNo INT,
		wRemark NVarChar(2000) NOT NULL,
		wLocation NVarChar(200),
		wImportance SmallInt NOT NULL,
		wExpireDatetime DATETIME2,
		wCrtBy BigInt NOT NULL,
		wUserLineGrp NVarChar(10) NOT NULL,
		wType VarChar(10) NOT NULL,
		wUpdBy BIGINT,
		wUpdDt dateTime2,
		wCrtDept VarChar(30),
		wForCompCName NVarChar(30),
		wAgentCode NVarChar(20),
		wAgentCName NVarChar(50),
		wCrtByCName NVarChar(30),
		wUpdByCName NVarChar(30),
		wUsrId VarChar(15),
		wLineGrp NVarChar(10),
		wAgentCode_Display NVarChar(30),
		wForFunction VarChar(200) NOT NULL,
		wIsIncludeSubLevel Char(1) NOT NULL,
		wForCompCNameForDG 	NVarChar(30) NOT NULL,
		wLocationStr NVarChar(200),	
		wFunctionStr NVarChar(200)
	   );
	
	
	select * from @sRtnLst
	return	*/
	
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
	SET @pKeyWords = ISNULL(@pKeyWords, '');

	Declare @sNow DateTime2(7) = dbo.fnUTC8Now();

	IF @pForFunc <> ''
		SET @pForFunc = ',' + @pForFunc + ','
	
	--default sorting
        IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = '|RowID|'
            END

	--SET @pExpireDatetime = ISNULL(@pExpireDatetime,'');
	;WITH vwView AS(
		SELECT     
			arh.RowID, arh.wCompNo, arh.wCageCodeIn, arh.wAgentCodeIn, arh.wCurDateTime, arh.wForCompNo, arh.wRemark, arh.wLocation, arh.wImportance, 
			arh.wExpireDatetime, arh.wCrtBy, arh.wUserLineGrp, arh.wType, arh.wUpdBy, arh.wUpdDt, arh.wCrtDept, arh.wForFunction, arh.wIsIncludeSubLevel,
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
		WHERE (@pAgentStatus= '' OR a.wStatus = @pAgentStatus)
		--LEFT JOIN 
			--mCage AS cg ON cg.wCageCodeIn = arh.wCageCodeIn -- mod by Ivan Tsang (+ wFo)
	),
      cteLocationStr AS (
	SELECT 
		arh.RowID,
		STUFF(
		(SELECT      ',' + lu.wCName
			FROM      (SELECT wCode, wCName FROM mDepartment WHERE wUserLineGrp = arh.wUserLineGrp) AS lu
			WHERE      ',' + arh.wLocation + ',' LIKE '%,' + lu.wCode + ',%'
			FOR XML PATH('')), 1, 1, '') AS wLocationStr
    FROM 
	mAgentRemarkHis arh
    WHERE 
	ISNULL(arh.wLocation,'') != ''
   ),
      cteFunctionStr AS (
	SELECT 
		arh.RowID,
		STUFF(
		(SELECT      ',' + lu.wTitle 
			FROM      (SELECT wCode, wTitle FROM dbo.mLookUp WHERE wType = 'REMARK_FOR_FUNC') AS lu
			WHERE      ',' + arh.wForFunction + ',' LIKE '%,' + lu.wCode + ',%'
			FOR XML PATH('')), 1, 1, '') AS wFunctionStr
    FROM 
	mAgentRemarkHis arh
    WHERE 
	ISNULL(arh.wForFunction,'') != ''
   )
	SELECT COUNT(vwView.RowID) OVER () AS wCnt,
		vwView.RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCurDateTime,wForCompNo,wRemark,wLocation,wImportance,wExpireDatetime
		,wCrtBy,wUserLineGrp,wType,wUpdBy,wUpdDt,wCrtDept,wForCompCName,wAgentCode, wAgentCName,wCrtByCName
		,wUpdByCName,wUsrId, wLineGrp,wAgentCode_Display, wForFunction, wIsIncludeSubLevel,
		ISNULL(wForCompCName,N'集團') AS wForCompCNameForDG,ISNULL(ls.wLocationStr,N'所有') AS wLocationStr,ISNULL(fs.wFunctionStr,'') AS wFunctionStr
	FROM vwView 
	LEFT JOIN cteLocationStr ls ON vwView.RowID = ls.RowID
	LEFT JOIN cteFunctionStr fs ON vwView.RowID = fs.RowID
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
		 (@pKeyWords = '' OR  ',' + ISNULL(wRemark,'') + ',' LIKE N'%'+ @pKeyWords + '%') AND
		  (@pStatus = 'B'  OR 
		  (@pStatus = 'A' AND ISNULL(wExpireDatetime,@sNow) >= @sNow) OR
		  (@pStatus = 'T' AND ISNULL(wExpireDatetime,@sNow) < @sNow) 
		  )
	--ORDER BY RowID
	ORDER BY CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) = 1
                         THEN wAgentCode_Display
                    END DESC,
			CASE WHEN CHARINDEX('|wForCompCNameForDG_DESC|', @pSort) = 1
				THEN wForCompCName
			END DESC,
			CASE WHEN CHARINDEX('|wImportance_DESC|', @pSort) = 1
				THEN wImportance
			END DESC,
			CASE WHEN CHARINDEX('|wRemark_DESC|', @pSort) = 1
				THEN wRemark
			END DESC,
			CASE WHEN CHARINDEX('|wExpireDatetime_DESC|', @pSort) = 1
				THEN wExpireDatetime
			END DESC,
			CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) = 1
				THEN wCurDateTime
			END DESC,
			CASE WHEN CHARINDEX('|wCrtByCName_DESC|', @pSort) = 1
				THEN wCrtByCName
			END DESC,
			CASE WHEN CHARINDEX('|wUpdDt_DESC|', @pSort) = 1
				THEN wUpdDt
			END DESC,
			CASE WHEN CHARINDEX('|wUpdByCName_DESC|', @pSort) = 1
				THEN wUpdByCName
			END DESC,
			CASE WHEN CHARINDEX('|RowID|', @pSort) = 1
				THEN vwView.RowID
			END,
			CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort) = 1
                         THEN wAgentCode_Display
                    END,
			CASE WHEN CHARINDEX('|wForCompCNameForDG|', @pSort) = 1
				THEN wForCompCName
			END,
			CASE WHEN CHARINDEX('|wImportance|', @pSort) = 1
				THEN wImportance
			END,
			CASE WHEN CHARINDEX('|wRemark|', @pSort) = 1
				THEN wRemark
			END,
			CASE WHEN CHARINDEX('|wExpireDatetime|', @pSort) = 1
				THEN wExpireDatetime
			END,
			CASE WHEN CHARINDEX('|wCurDateTime|', @pSort) = 1
				THEN wCurDateTime
			END,
			CASE WHEN CHARINDEX('|wCrtByCName|', @pSort) = 1
				THEN wCrtByCName
			END,
			CASE WHEN CHARINDEX('|wUpdDt|', @pSort) = 1
				THEN wUpdDt
			END,
			CASE WHEN CHARINDEX('|wUpdByCName|', @pSort) = 1
				THEN wUpdByCName
			END
			
			
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS
	--FETCH NEXT @pPageSize ROWS ONLY
	--OPTION  ( RECOMPILE )
END


GO
