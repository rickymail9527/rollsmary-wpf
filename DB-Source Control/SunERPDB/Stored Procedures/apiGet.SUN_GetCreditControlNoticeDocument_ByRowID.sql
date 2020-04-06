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

		1.1 拎審批版面 既 幕佬/戶主 
		1.2 拎哂 幕佬, 戶主 有關既Docment
		1.3 出 RESULT
	
	*/

	-- 0.1 Declare Variable
	DECLARE @sRowID BIGINT = @pRowID

	/*
	DECLARE @sResult TABLE
	(
		NoticeRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		AgentNameDisplay	NVARCHAR(100), -- CName + NickName
		AuthIdentity		VARCHAR(10), -- BOSS / OWNER
		DocumentData		VARBINARY(MAX),
		DocumentType		VARCHAR(20), -- PHOTO/ID/PASSPORT
		DocName				NVARCHAR(100),
		DocExt				VARCHAR(5)
	)
	*/

	-- 0.2 Declare Tables
	CREATE TABLE #sAgentList(
		AgentRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		AgentNameDisplay	NVARCHAR(100),
		AuthIdentity		VARCHAR(10)
	)

	CREATE TABLE #sDocumentList(
		RowNum				BIGINT, -- Order By UpdDT Desc
		RefRID				BIGINT,
		DocumentData		VARBINARY(MAX),
		DocumentType		VARCHAR(20),
		DocName				NVARCHAR(100),
		DocExt				VARCHAR(5)
	)

	
	-- 1.1 拎審批版面 既 幕佬/戶主 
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
	ma2.wCName + CASE WHEN ISNULL(ma2.wNickName, '') != '' THEN '(' + ma2.wNickName + ')' ELSE '' END AS AgentNameDisplay,
	ma2.wAuthIdentity AS AuthIdentity
	FROM RollsMary.dbo.mAgent ma 
	INNER JOIN dbo.CreditControlNotice ccn
		ON ccn.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent ma2
		ON ma2.wUpLvlAgentCodeIn = ma.wAgentCodeIn
	WHERE
	ccn.RowID = @sRowID
	AND 
	ma2.wAuthIdentity IN ('BOSS', 'OWNER')


	-- 1.2 拎哂 幕佬, 戶主 有關既Docment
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
	ROW_NUMBER() OVER (PARTITION BY ed.wRefRID, ed.wType ORDER BY ed.wUpdDt DESC) AS RowNum,
	ed.wRefRID AS RefRID,
	ed.wFileData AS DocumentData,
	ed.wType AS DocumentType,
	ed.wDocName AS DocName,
	ed.wDocExt AS DocExt
	FROM RollsMary_Doc.dbo.eDocument ed
	INNER JOIN #sAgentList sal
		ON  ed.wRefRID = sal.AgentRID
			AND
			ed.wType IN ('PHOTO', 'ID', 'PASSPORT')
			AND 
			ed.wCategory = 'AGENT'
			AND
            ed.wRefTable = 'mAgent'
			AND 
			ed.wStatus = 'A'
	
	 SELECT * FROM #sDocumentList

	-- 1.3 出 RESULT
	SELECT 
	sal.AgentRID,
	sal.AgentCodeIn,
	sal.AgentNameDisplay,
	sal.AuthIdentity,
	CASE WHEN sdl.RefRID IS NOT NULL THEN sdl.DocumentData -- 
	ELSE
		CASE WHEN sdl2.RefRID IS NOT NULL 
		THEN sdl2.DocumentData
		ELSE sdl3.DocumentData
		END
	END AS DocumentData,
	CASE WHEN sdl.RefRID IS NOT NULL THEN sdl.DocumentType -- 
	ELSE
		CASE WHEN sdl2.RefRID IS NOT NULL 
		THEN sdl2.DocumentType
		ELSE sdl3.DocumentType
		END
	END AS DocumentType,
	CASE WHEN sdl.RefRID IS NOT NULL THEN sdl.DocName -- 
	ELSE
		CASE WHEN sdl2.RefRID IS NOT NULL 
		THEN sdl2.DocName
		ELSE sdl3.DocName
		END
	END AS DocName,
	CASE WHEN sdl.RefRID IS NOT NULL THEN sdl.DocExt -- 
	ELSE
		CASE WHEN sdl2.RefRID IS NOT NULL 
		THEN sdl2.DocExt
		ELSE sdl3.DocExt
		END
	END AS wDocExt
	FROM #sAgentList sal
	LEFT JOIN #sDocumentList sdl
		ON sdl.RefRID = sal.AgentRID AND sdl.DocumentType = 'PHOTO' AND sdl.RowNum = 1
	LEFT JOIN #sDocumentList sdl2
		ON sdl2.RefRID = sal.AgentRID AND sdl2.DocumentType = 'ID' AND sdl2.RowNum = 1
	LEFT JOIN #sDocumentList sdl3
		ON sdl3.RefRID = sal.AgentRID AND sdl3.DocumentType = 'ID' AND sdl3.RowNum = 1
			 




	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList

	IF OBJECT_ID('tempdb..#sDocumentList') IS NOT NULL
		DROP TABLE #sDocumentList
	

END
GO
