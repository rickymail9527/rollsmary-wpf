SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetCreditControlNoticeDocument_ByRowID]
/*
	Description:
	************
	OP #37571
	SunPeople 審批版面加幕佬/戶主相

	Remarks: 
	********
	1. 顯示幕佬/戶主相片
	2. 多過一個戶主都照顯示
	3. 沒有相片顯示身份證/passport
		冇PHOTO > 冇 ID > passport

	update on 07/05/2020 (May):
	OP# 37907
	SunPeople通報審批版面
	顯示人頭戶幕佬資料
	Order: MD幕佬 > 幕佬 > 戶主

	Example Execution:
	******************
	EXEC apiGet.SUN_GetCreditControlNoticeDocument_ByRowID 80000000010000


	*/
    @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

	/*
		0.1 Declare Variable
		0.2 Declare Tables

		1.1 拎審批版面 既 MD幕佬/幕佬/戶主 
		1.2 拎哂 幕佬, 戶主 有關既Docment
		1.3 拎走 O size (如果有S SIZE)
		1.4 出 RESULT
	
	*/

	-- 0.1 Declare Variable
	DECLARE @sRowID BIGINT = @pRowID

	/*
	DECLARE @sResult TABLE
	(
		AgentCodeIn			VARCHAR(14),
		AgentNameDisplay	NVARCHAR(100), -- 名稱 -- CName + NickName
		AuthIdentity		VARCHAR(10), -- 身份 (MD幕佬/幕老/戶主) -- MDBOSS / BOSS / OWNER
		DocumentData		VARBINARY(MAX), -- 檔案內容
		DocumentType		VARCHAR(20), -- 檔案類型 -- PHOTO/ID/PASSPORT
		DocName				NVARCHAR(100), -- 檔案名稱
		DocExt				VARCHAR(5) -- 檔案  副檔名 (e.g.: jpg, png)
	)

	SELECT * from @sResult
	return
	--*/

	-- 0.2 Declare Tables
	CREATE TABLE #sAgentList(
		AgentRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		AgentNameDisplay	NVARCHAR(100),
		AuthIdentity		VARCHAR(10)
	)

	CREATE TABLE #sDocumentListAllSizes(
		RefRID				BIGINT,
		DocumentData		VARBINARY(MAX),
		DocumentType		VARCHAR(20),
		DocName				NVARCHAR(100),
		DocExt				VARCHAR(5),
		DocSizeType			CHAR(1),
		DocumentTypeSeqNo	INT,
		UpdDT				DATETIME2(7)
	)

	CREATE TABLE #sDocumentList(
		RowNum				BIGINT, -- Order By UpdDT Desc
		RefRID				BIGINT,
		DocumentData		VARBINARY(MAX),
		DocumentType		VARCHAR(20),
		DocName				NVARCHAR(100),
		DocExt				VARCHAR(5)
	)

	
	-- 1.1 拎審批版面 既 MD幕佬/幕佬/戶主 
	INSERT INTO #sAgentList
	(
	    AgentRID,
	    AgentCodeIn,
	    AgentNameDisplay,
	    AuthIdentity
	)
	SELECT 
		ma2.RowID AS AgentRID,
		ma2.wAgentCodeIn AS AgentCodeIn,
		ma2.wCName + CASE WHEN ISNULL(ma2.wNickName, '') <> '' THEN '(' + ma2.wNickName + ')' ELSE '' END AS AgentNameDisplay,
		ma2.wAuthIdentity AS AuthIdentity
	FROM RollsMary.dbo.mAgent ma 
	INNER JOIN dbo.CreditControlNotice ccn
		ON ccn.AgentCodeIn = ma.wAgentCodeIn 
	INNER JOIN RollsMary.dbo.mAgent ma2
		ON ma2.wUpLvlAgentCodeIn = ma.wAgentCodeIn 
	WHERE
		ccn.RowID = @sRowID
		AND ma2.wAuthIdentity IN('BOSS', 'MDBOSS') 
		AND ma.wStatus IN ('A', 'I')
		AND ma2.wStatus IN ('A', 'I')

	-- OP#38346, 戶主相修改為顯示戶口的相片
	INSERT INTO #sAgentList
	(
	    AgentRID,
	    AgentCodeIn,
	    AgentNameDisplay,
	    AuthIdentity
	)
	SELECT 
		ma.RowID AS AgentRID,
		ma.wAgentCodeIn AS AgentCodeIn,
		ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') <> '' THEN '(' + ma.wNickName + ')' ELSE '' END AS AgentNameDisplay,
		'OWNER' AS AuthIdentity
	FROM RollsMary.dbo.mAgent ma 
	INNER JOIN dbo.CreditControlNotice ccn
		ON ccn.AgentCodeIn = ma.wAgentCodeIn
	WHERE
		ccn.RowID = @sRowID
		AND ma.wStatus IN ('A', 'I')


	-- 1.2 拎哂 MD幕佬, 幕佬, 戶主 有關既Docment
	-- OP#38346, 用返原size
	INSERT INTO #sDocumentListAllSizes
	(
	    RefRID,
	    DocumentData,
	    DocumentType,
	    DocName,
	    DocExt,
	    DocSizeType,
		DocumentTypeSeqNo,
		UpdDT
	)
	SELECT 
		ed.wRefRID AS RefRID,
		ed.wFileData AS DocumentData,
		ed.wType AS DocumentType,
		ed.wDocName AS DocName,
		ed.wDocExt AS DocExt,
		ed.wSizeType AS DocSizeType,
		CASE WHEN ed.wType = 'PHOTO' THEN 1
			 WHEN ed.wType = 'ID' THEN 2
			 ELSE 3
		END AS DocumentTypeSeqNo,
		ed.wUpdDt AS UpdDT
	FROM RollsMary_Doc.dbo.eDocument ed
	INNER JOIN #sAgentList sal
		ON ed.wRefRID = sal.AgentRID
	WHERE	
		ed.wType IN ('PHOTO', 'ID', 'PASSPORT')
		AND ed.wCategory = 'AGENT'
		AND	ed.wRefTable = 'mAgent'
		AND	ed.wStatus = 'A'
		AND	ed.wSizeType = 'O'

	-- 1.3 delete O size when there are S size
	--DELETE sdlas
	--FROM #sDocumentListAllSizes sdlas
	--INNER JOIN #sDocumentListAllSizes sdlas2
	--	ON sdlas.RefRID = sdlas2.RefRID 
	--	AND sdlas.DocumentType = sdlas2.DocumentType 
	--WHERE
	--	sdlas.DocSizeType = 'O'
	--	AND sdlas2.DocSizeType = 'S'
	--	AND	sdlas2.RefRID IS NOT NULL


	INSERT INTO #sDocumentList
	(
	    RowNum,
		RefRID,
	    DocumentData,
	    DocumentType,
		DocName,
		DocExt
	)
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY sdlas.RefRID ORDER BY sdlas.DocumentTypeSeqNo, sdlas.UpdDT DESC) AS RowNum,
		sdlas.RefRID,
		sdlas.DocumentData,
		sdlas.DocumentType,
		sdlas.DocName,
		sdlas.DocExt
	FROM #sDocumentListAllSizes sdlas
	

	-- 1.4 出 RESULT
	SELECT 
		sal.AgentCodeIn,
		sal.AgentNameDisplay,
		sal.AuthIdentity,
		sdl.DocumentData,
		sdl.DocumentType,
		sdl.DocName,
		sdl.DocExt
	FROM #sAgentList sal
	LEFT JOIN #sDocumentList sdl
		ON sdl.RefRID = sal.AgentRID 
		AND sdl.RowNum = 1
	ORDER BY 
	CASE sal.AuthIdentity WHEN 'MDBOSS' THEN 1 
		WHEN 'BOSS' THEN 2 
	ELSE 3 END, sal.AgentCodeIn


	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList

	IF OBJECT_ID('tempdb..#sDocumentListAllSizes') IS NOT NULL
		DROP TABLE #sDocumentListAllSizes
			
	IF OBJECT_ID('tempdb..#sDocumentList') IS NOT NULL
		DROP TABLE #sDocumentList
	

END
GO
