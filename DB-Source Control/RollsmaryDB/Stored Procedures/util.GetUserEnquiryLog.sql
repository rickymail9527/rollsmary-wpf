SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[GetUserEnquiryLog]
(	
	/*
		exec [util].[GetUserEnquiryLog] 'XX7936', '', '2016/07/01', '2016/08/1', ''
		exec [util].[GetUserEnquiryLog] 'XX7936', '01030028', '2016/07/01', '2016/08/1', ''
	*/
	@pAgentCode NVARCHAR(20),
	@pUsrId VARCHAR(15),
	@pFrDateTime DATETIME2 = NULL,
	@pToDateTime DATETIME2 = NULL,
	@pFunctionName NVARCHAR(100)
)
AS
BEGIN
	DECLARE
	@sDbName AS 		VARCHAR(100),
	@sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();

	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	CREATE TABLE #sFunctionName
	(
		wRowID BIGINT IDENTITY(1,1) NOT NULL,
		wFunctionCd NVARCHAR(150),
		wCName NVARCHAR(1000)
	);
	CREATE NONCLUSTERED INDEX IDX_FN1 ON #sFunctionName (wFunctionCd)

	CREATE TABLE #sRoleFunctionListMain
    (
		wRowID BIGINT IDENTITY(1,1) NOT NULL,
		wRoleName NVARCHAR(50),
		wRoleRid BIGINT,
		wRoleCd VARCHAR(15),
		wFunctionCd VARCHAR(40),
		wView CHAR(1),
		wMenu CHAR(1),
		wSearch CHAR(1),
		wInsert CHAR(1),
		wUpdate CHAR(1),
		wDelete CHAR(1),
		wPrint CHAR(1),
		wExport CHAR(1)
    );
	CREATE NONCLUSTERED INDEX IDX_RFMAIN1 ON #sRoleFunctionListMain (wRoleRid, wFunctionCd)

	DECLARE @sRoleRid BIGINT, @sAgentCodeIn VARCHAR(14), @sUsrRid BIGINT
	SELECT @sRoleRid=RowID FROM dbo.mRole WHERE wRoleCd='administrator'
	SET @sAgentCodeIn = ''
	SET @sUsrRid = 0
	IF (@pAgentCode != N'') BEGIN
		IF (SELECT COUNT(*) FROM dbo.mAgent WHERE (wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode) AND wStatus IN ('A','I','T') AND wType = 'AGENT') =0 BEGIN
			RAISERROR ('AgentCode Not Found', 16, 1);
			GOTO ExitSP
		END
		ELSE BEGIN
			SET @sAgentCodeIn = ISNULL((SELECT wAgentCodeIn FROM dbo.mAgent WHERE (wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode) AND wStatus IN ('A','I','T') AND wType = 'AGENT'), '')
		END
	END
	IF (@pUsrId != '') BEGIN
		IF (SELECT COUNT(*) FROM dbo.mUsr WHERE wUsrId = @pUsrId) =0 BEGIN
			RAISERROR ('UserID Not Found', 16, 1);
			GOTO ExitSP
		END
		ELSE BEGIN
			SET @sUsrRid = ISNULL((SELECT RowID FROM dbo.mUsr WHERE wUsrId = @pUsrId),0)
		END
	END
	---------------------------------------------------------------------------------------------------------------------
	--IF (@pAgentCode !=N'' AND @sAgentCodeIn='') BEGIN
	--	RAISERROR ('AgentCode Not Found', 16, 1);
	--	GOTO ExitSP
	--END
	--IF (@pUsrId !='' AND @sUsrRid IS NULL) BEGIN
	--	RAISERROR ('UserID Not Found', 16, 1);
	--	GOTO ExitSP
	--END
	--IF (@pAgentCode ='' AND @pUsrId = '') BEGIN
	--	RAISERROR ('Please input one of below parameter: AgentCode Or UserID ', 16, 1);
	--	GOTO ExitSP
	--END
	---------------------------------------------------------------------------------------------------------------------
	-- Insert Function Name List
	;WITH cteFunctionName AS
	 (
		SELECT (CASE WHEN SUBSTRING(wCode, 1, 4)='type' AND (wCode LIKE N'%_core%' OR wCode LIKE N'%_report%') THEN
					REPLACE(REPLACE(REPLACE(SUBSTRING(wCode, 5,100),'_Core',''),'_ReportGrp',''),'_Report','')
				ELSE 
					--(CASE WHEN SUBSTRING(wCode, 1, 3)='txt' THEN SUBSTRING(wCode, 4,100) 
					--ELSE
					wCode 
					--END)
				END) AS wFunctionCd, 
				wCName
		FROM dbo.mFunctionNaming --WHERE wCode LIKE N'type%' AND (wCode LIKE N'%_Core%' OR wCode LIKE N'%_Report%')
	 )
	 INSERT INTO #sFunctionName
	         ( wFunctionCd, wCName )
	 SELECT f.wFunctionCd, -- wFunctionCd - nvarchar(150)
				f.wCName  -- wCName - nvarchar(100)
	      FROM cteFunctionName f	
	
	----------------------------------------
	-- Insert Main Function Role List
	;WITH cteRoleFunctionMain AS 
	(
		--"VIEW", "MENU", "SEARCH", "INSERT", "UPDATE", "DELETE", "PRINT", "EXPORT"
		SELECT s1.wRoleName, s1.wRoleRid, s1.wRoleCd, s1.wFunctionCd, 
			max(isnull(s1.[VIEW],'')) as wView, max(isnull(s1.MENU,'')) as wMenu, max(isnull(s1.SEARCH,'')) as wSearch,
			max(isnull(s1.[INSERT],'')) as wInsert, max(isnull(s1.[UPDATE],'')) as wUpdate, max(isnull(s1.[DELETE],'')) as wDelete,
			max(isnull(s1.[PRINT],'')) as wPrint, max(isnull(s1.EXPORT,'')) as wExport
		 FROM 
			(SELECT r.wTitle AS wRoleName, rf.* 
				FROM dbo.mRoleFunction rf
				INNER JOIN dbo.mRole r ON r.RowID=rf.wRoleRid	 
				WHERE rf.wStatus='A' AND (rf.wRoleRid=@sRoleRid OR @sRoleRid IS NULL)
			) AS t
		 pivot (max(wStatus) for wActionType In ([VIEW], [MENU], [SEARCH], [INSERT], [UPDATE], [DELETE], [PRINT], [EXPORT])) as s1	 
		 GROUP BY s1.wRoleName, s1.wRoleRid, s1.wRoleCd, s1.wFunctionCd
	) 
	INSERT INTO #sRoleFunctionListMain
	        ( wRoleName ,
	          wRoleRid ,
	          wRoleCd ,
	          wFunctionCd ,
	          wView ,
	          wMenu ,
	          wSearch ,
	          wInsert ,
	          wUpdate ,
	          wDelete ,
	          wPrint ,
	          wExport
	        )
	SELECT c.wRoleName , -- wRoleName - nvarchar(50)
	          c.wRoleRid , -- wRoleRid - bigint
	          c.wRoleCd , -- wRoleCd - varchar(15)
	          c.wFunctionCd , -- wFunctionCd - varchar(40)
	          c.wView , -- wView - char(1)
	          c.wMenu , -- wMenu - char(1)
	          c.wSearch , -- wSearch - char(1)
	          c.wInsert , -- wInsert - char(1)
	          c.wUpdate , -- wUpdate - char(1)
	          c.wDelete , -- wDelete - char(1)
	          c.wPrint , -- wPrint - char(1)
	          c.wExport  -- wExport - char(1)
	      FROM cteRoleFunctionMain c
	  
	---------------------------------------------------------------------------------------------------------------------	
	-- ;WITH cteAllUserEnquiryLog AS (
	--	  SELECT wDateTime, wComputerName, wAction, wPage, wPageName, wUserRID, wAgentCodeIn, wCompNo FROM [RollsMary_Sync].dbo.eUserEnquiryLog AS euel
	--	  UNION ALL
	--	  SELECT wDateTime, wComputerName, wAction, wPage, wPageName, wUserRID, wAgentCodeIn, wCompNo FROM arch.vwUserEnquiryLog AS vuel
	-- ),
	-- cteFunctionStart AS
	-- (
	--	 SELECT fn.wCName AS wFunctionName, f.wFunctionCd, f.wParentCd, f.wNamespace, f.wActionType, f.wStatus, f.wDllName, f.wSort 
	--	 FROM dbo.mFunction f
	--		LEFT JOIN #sFunctionName fn ON fn.wFunctionCd=f.wFunctionCd
	--	 WHERE f.wStatus='A'
	-- )
	-- ,cteFunctionFinal AS
	-- (
	--	 SELECT f.* 
	--	 FROM cteFunctionStart f
	--	 WHERE f.wFunctionName IS NOT NULL
	--	 UNION ALL
	--	 SELECT fn.wCName AS wFunctionName, f.wFunctionCd, f.wParentCd, f.wNamespace, f.wActionType, f.wStatus, f.wDllName, f.wSort 
	--	 FROM cteFunctionStart f
	--		LEFT JOIN #sFunctionName fn ON fn.wFunctionCd= 'txt' + f.wFunctionCd
	--	 WHERE f.wFunctionName IS NULL
	-- )
	-- , cteFunction AS
	-- (
	--	SELECT cteFunctionFinal.wFunctionName, cteFunctionFinal.wFunctionCd, cteFunctionFinal.wParentCd, cteFunctionFinal.wSort
	--	 FROM cteFunctionFinal
	--	 GROUP BY cteFunctionFinal.wFunctionName, cteFunctionFinal.wFunctionCd, cteFunctionFinal.wParentCd, cteFunctionFinal.wSort
	-- )
	-- ,cteFunctionStep AS (
 --   		SELECT m.wFunctionCd, m.wParentCd, m.wSort, m.wFunctionName, 
	--			CAST(STR(ROW_NUMBER() OVER (ORDER BY m.wSort),5) AS VARCHAR(MAX)) AS wStep,
	--			CAST(m.wFunctionName AS NVARCHAR(MAX)) AS wStep_Name
 --   		FROM cteFunction m
 --   		WHERE m.wParentCd='ROOT'
 --   		UNION ALL
 --   		SELECT m.wFunctionCd, m.wParentCd, m.wSort, m.wFunctionName,
	--			fs.wStep + '.' + STR(ROW_NUMBER()  OVER (PARTITION BY m.wParentCd ORDER BY m.wParentCd, m.wFunctionCd),5),
	--			CAST((fs.wStep_Name + ' > ' + m.wFunctionName) AS NVARCHAR(MAX)) AS wStep_Name
 --   		FROM cteFunction m 
	--			INNER JOIN cteFunctionStep fs ON m.wParentCd = fs.wFunctionCd
	--)	
	--SELECT u.wUsrId, u.wCName, lg.wDateTime, lg.wComputerName, a.wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName,
	--		lg.wAction, c.wCName as wCompCName, fs.wFunctionName, fs.wStep_Name, lg.wPage, lg.wPageName 
	--	FROM cteAllUserEnquiryLog lg
	--	LEFT JOIN cteFunctionStep fs ON fs.wFunctionCd = lg.wPageName
	--	LEFT JOIN dbo.mUsr u ON u.RowID = lg.wUserRID
	--	LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = lg.wAgentCodeIn
	--	LEFT JOIN dbo.mCompany c ON c.wCompNo = lg.wCompNo
	--WHERE (@sAgentCodeIn = '' OR lg.wAgentCodeIn = @sAgentCodeIn)
	--		AND (@sUsrRid = 0 OR lg.wUserRID = @sUsrRid)
	--		AND (lg.wDateTime BETWEEN ISNULL(@pFrDateTime, '1900/01/01') AND ISNULL(@pToDateTime, GETDATE()))
	--		AND (@pFunctionName = '' OR fs.wFunctionName LIKE N'%'+ @pFunctionName + N'%')
	--ORDER BY u.wUsrId, a.wAgentCode_Display, lg.wDateTime DESC

	SET @sSql = '

	;WITH cteAllUserEnquiryLog AS (
		  SELECT wDateTime, wComputerName, wAction, wPage, wPageName, wUserRID, wAgentCodeIn, wCompNo, wActionDesc FROM ' + @sDbName + '_Sync.dbo.eUserEnquiryLog AS euel
	 ),
	 cteFunctionStart AS
	 (
		 SELECT fn.wCName AS wFunctionName, f.wFunctionCd, f.wParentCd, f.wNamespace, f.wActionType, f.wStatus, f.wDllName, f.wSort 
		 FROM dbo.mFunction f
			LEFT JOIN #sFunctionName fn ON fn.wFunctionCd=f.wFunctionCd
		 WHERE f.wStatus=''A''
	 )
	 ,cteFunctionFinal AS
	 (
		 SELECT f.* 
		 FROM cteFunctionStart f
		 WHERE f.wFunctionName IS NOT NULL
		 UNION ALL
		 SELECT fn.wCName AS wFunctionName, f.wFunctionCd, f.wParentCd, f.wNamespace, f.wActionType, f.wStatus, f.wDllName, f.wSort 
		 FROM cteFunctionStart f
			LEFT JOIN #sFunctionName fn ON fn.wFunctionCd= ''txt'' + f.wFunctionCd
		 WHERE f.wFunctionName IS NULL
	 )
	 , cteFunction AS
	 (
		SELECT cteFunctionFinal.wFunctionName, cteFunctionFinal.wFunctionCd, cteFunctionFinal.wParentCd, cteFunctionFinal.wSort
		 FROM cteFunctionFinal
		 GROUP BY cteFunctionFinal.wFunctionName, cteFunctionFinal.wFunctionCd, cteFunctionFinal.wParentCd, cteFunctionFinal.wSort
	 )
	 ,cteFunctionStep AS (
    		SELECT m.wFunctionCd, m.wParentCd, m.wSort, m.wFunctionName, 
				CAST(STR(ROW_NUMBER() OVER (ORDER BY m.wSort),5) AS VARCHAR(MAX)) AS wStep,
				CAST(m.wFunctionName AS NVARCHAR(MAX)) AS wStep_Name
    		FROM cteFunction m
    		WHERE m.wParentCd=''ROOT''
    		UNION ALL
    		SELECT m.wFunctionCd, m.wParentCd, m.wSort, m.wFunctionName,
				fs.wStep + ''.'' + STR(ROW_NUMBER()  OVER (PARTITION BY m.wParentCd ORDER BY m.wParentCd, m.wFunctionCd),5),
				CAST((fs.wStep_Name + '' > '' + m.wFunctionName) AS NVARCHAR(MAX)) AS wStep_Name
    		FROM cteFunction m 
				INNER JOIN cteFunctionStep fs ON m.wParentCd = fs.wFunctionCd
	)	
	SELECT u.wUsrId, u.wCName, lg.wDateTime, lg.wComputerName, a.wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName,
			lg.wAction, c.wCName as wCompCName, fs.wFunctionName, fs.wStep_Name, lg.wPage, lg.wPageName, lg.wActionDesc
		FROM cteAllUserEnquiryLog lg
		LEFT JOIN cteFunctionStep fs ON fs.wFunctionCd = lg.wPageName
		LEFT JOIN dbo.mUsr u ON u.RowID = lg.wUserRID
		LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = lg.wAgentCodeIn
		LEFT JOIN dbo.mCompany c ON c.wCompNo = lg.wCompNo
	WHERE ('''+ @sAgentCodeIn + ''' = '''' OR lg.wAgentCodeIn = ''' + @sAgentCodeIn + ''')
			AND (' + CONVERT(VARCHAR(MAX),@sUsrRid) + ' = 0 OR lg.wUserRID = ' + CONVERT(VARCHAR(MAX),@sUsrRid) + ')
			AND (lg.wDateTime BETWEEN ''' + ISNULL(CONVERT(VARCHAR(MAX),@pFrDateTime,120), '1900-01-01') + ''' AND '''+ ISNULL(CONVERT(VARCHAR(MAX),@pToDateTime,120), CONVERT(VARCHAR(MAX),GETDATE(),121)) +''')
			AND (''' + @pFunctionName + ''' = '''' OR fs.wFunctionName LIKE N''%''+ ''' + @pFunctionName + ''' + N''%'')
	ORDER BY u.wUsrId, a.wAgentCode_Display, lg.wDateTime DESC
	'

	EXEC (@sSql)

--select @sAgentCodeIn, @sUsrRid
ExitSP:
	---------------------------------------------------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sFunctionName') IS NOT NULL
		DROP TABLE #sFunctionName
	IF OBJECT_ID('tempdb..#sRoleFunctionListMain') IS NOT NULL
		DROP TABLE #sRoleFunctionListMain
	IF OBJECT_ID('tempdb..#sRoleFunctionOtherGrp') IS NOT NULL
		DROP TABLE #sRoleFunctionOtherGrp
	
END
GO
GRANT EXECUTE ON  [util].[GetUserEnquiryLog] TO [ITUserSU]
GO
