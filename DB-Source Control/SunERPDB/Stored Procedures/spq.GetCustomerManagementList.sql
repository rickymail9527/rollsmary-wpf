SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerManagementList]
(
	/*
		答理實名客人LIST
		OP 40435 實名客人管理優化
		- 需要加入 "戶主/授權人/幕佬" 的顯示列表
		- 最後開工時間 = 個客係埸上玩既最後一次日期
		exec [spq].[GetCustomerManagementList]
		@pFilterJson = N'
		{
			"AgentCodeIn": "1000031235",
			"IDNo": "",
			"CustName": "",
			"Tel": ""
		}', 
		@pIsShowPhoto = 'Y'
	*/
	@pFilterJson					NVARCHAR(MAX)	= ''	,			-- 普通Filter Json		
	@pIsShowPhoto					VARCHAR(1)		= 'N'
)
AS
BEGIN 
	SET NOCOUNT ON;

--DECLARE @pFilterJson NVARCHAR(MAX) = N'
--		{
--			"AgentCodeIn": "",
--			"IDNo": "1234567890",
--			"CustName": "",
--			"Tel": ""
--		}',
--		@pIsShowPhoto CHAR(1) = 'Y'

	/*
		DECLARE @RtnResult TABLE  (
			RowID			BIGINT,
			CustomerID		VARCHAR(14),
			CustName		NVARCHAR(50),
			NickName		NVARCHAR(50),
			AgentCodeIn		VARCHAR(14),
			AgentCode_Old	NVARCHAR(20),
			ID				NVARCHAR(500),
			RecType			VARCHAR(10), 
			Photo			VARBINARY(MAX),
			LastPitCheckInDate DATE
		)
	*/

	CREATE TABLE #sResult (
		RowID			BIGINT,
		CustomerID		VARCHAR(14),
		CustName		NVARCHAR(50),
		NickName		NVARCHAR(50),
		AgentCodeIn		VARCHAR(14),
		AgentCode_Old	NVARCHAR(20),
		ID				NVARCHAR(500),
		RecType			VARCHAR(10),
		Photo			VARBINARY(MAX),
		LastPitCheckInDate DATE
	)
	
	CREATE TABLE #sFilterResult (
		RowID			BIGINT,
		CustomerID		VARCHAR(14),
		CustName		NVARCHAR(50),
		NickName		NVARCHAR(50),
		AgentCodeIn		VARCHAR(14),
		AgentCode_Old	NVARCHAR(20),
		RecType			VARCHAR(10),
		AgentID			NVARCHAR(500)
	)
	
	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter

		-- Filter
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼
		@sIDNo							VARCHAR(30) = '',		-- 部門
		@sCustName						NVARCHAR(50) = '',		-- 狀態
		@sTel							NVARCHAR(200) = '',		-- 電話
		@sIsShowPhoto					VARCHAR(1) = ISNULL(@pIsShowPhoto, 'N')



	IF (@sFilterJson <> '') BEGIN
		SELECT 
			-- ***基本
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''), --
			@sIDNo = ISNULL(IDNo, ''), --
			@sCustName = ISNULL(CustName, ''),
			@sTel = ISNULL(Tel, '')
		FROM OPENJSON(@sFilterJson) 
		WITH (			 	  
			-- ***基本
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
			IDNo					VARCHAR(30)		'$.IDNo', 	
			CustName				NVARCHAR(50)	'$.CustName', 	
			Tel						NVARCHAR(200)	'$.Tel'			
		);
	END

	INSERT INTO #sFilterResult
	(
	    RowID,
	    CustomerID,
	    CustName,
	    NickName,
	    AgentCodeIn,
	    AgentCode_Old,
	    RecType,
	    AgentID
	)
	SELECT DISTINCT 
	c.RowID, 
	c.CustomerID, 
	c.CustName, 
	c.NickName, 
	cr.AgentCodeIn, 
	ma.wAgentCode_Old AS AgentCode_Old, 
	'CUST' AS RecType , 
	N'' AS AgentID
	FROM dbo.CustomerRelate AS cr
	INNER JOIN dbo.Customer AS c
		ON cr.CustomerRID = c.RowID
	INNER JOIN RollsMary.dbo.mAgent AS ma
		ON ma.wAgentCodeIn = cr.AgentCodeIn
	LEFT JOIN dbo.CustomerExt AS ce
		ON ce.CustomerRID = c.RowID AND ce.ExtType = 'TEL'
	LEFT JOIN dbo.CustomerID cid 
		ON cid.CustomerRID = c.RowID AND cid.RecStatus = 'A'
	LEFT JOIN dbo.PitTranCust AS ptc 
		ON	ptc.ReferRID = c.RowID
			AND ptc.CustType = 'CUST'
			AND ptc.IsCust = 'Y'
	LEFT JOIN dbo.PitTran AS pt
		ON	pt.RowID = ptc.PitTranRID
			AND pt.RecStatus != 'D'
	WHERE (cr.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND (c.CustName = @sCustName OR @sCustName = '')
	AND (cid.IDNo = @sIDNo OR @sIDNo = '')
	AND (ce.ExtValue = @sTel OR @sTel = '')
	AND cr.RecStatus = 'A'	

	INSERT INTO #sFilterResult
	(
	    RowID,
	    CustomerID,
	    CustName,
	    NickName,
	    AgentCodeIn,
	    AgentCode_Old,
	    RecType,
	    AgentID
	)
	SELECT DISTINCT
	ma.RowID, 
	'' AS CustomerID,
	ISNULL(ma.wCName, N'') AS CustName, 
	ISNULL(ma.wNickName, N'') AS NickName, 
	ma.wAgentCodeIn AS AgentCodeIn, 
	ma.wAgentCode_Old AS AgentCode_Old, 
	ma.wAuthIdentity AS RecType, 
	CASE WHEN ma.wIDNo <> '' THEN ISNULL(lui.Title, N'') + ' | ' + ma.wIDNo ELSE N'' END AS AgentID
	FROM RollsMary.dbo.mAgent AS ma
	LEFT JOIN RollsMary.dbo.eUsrSMSTel eust
		ON	eust.wAgentCodeIn = ma.wAgentCodeIn
			AND eust.wSMSGrp = 'TEL_GRP_TEL'
			AND eust.wStatus = 'A'
	LEFT JOIN dbo.LookUpItem AS lui
		ON lui.RecCode = ma.wIDType 
		AND lui.RecType = 'PIT_PASSPTTYPE'
	WHERE (ma.wUpLvlAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND ma.wAuthIdentity IN ('BOSS', 'OWNER', 'AUTH')
	AND ma.wType = 'AUTH'
	AND (ma.wCName = @sCustName OR @sCustName = '')
	AND ((ma.wIDNo = @sIDNo AND ma.wIDType IN ('CNID', 'HKID', 'MOID', 'ID')) OR @sIDNo = '')
	AND (eust.wTel = @sTel OR @sTel = '')
	AND ma.wStatus <> 'T'

	;WITH cteCustomerRIDList AS (
	SELECT DISTINCT RowID FROM #sFilterResult
	WHERE RecType = 'CUST'
	),
	cteCustomerID AS (
	SELECT DISTINCT STRING_AGG(lui.Title + ' | ' + ci.IDNo, N' 、' ) AS ID , cfr.RowID FROM cteCustomerRIDList cfr
	INNER JOIN dbo.CustomerID AS ci
	ON ci.CustomerRID = cfr.RowID
	INNER JOIN dbo.LookUpItem AS lui
	ON lui.RecCode = ci.IDType
	WHERE lui.RecType = 'PIT_PASSPTTYPE'
	AND ci.RecStatus = 'A'
	GROUP BY cfr.RowID
	),
	cteLastPitCheckInDT AS (--最後開工時間 
	SELECT 
	ptc.ReferRID AS CustomerRID, 
	pt.AgentCodeIn,
	MAX(pt.CheckInDT) AS LastPitCheckInDT 
	FROM #sFilterResult cfr
	INNER JOIN dbo.PitTranCust AS ptc 
		ON ptc.ReferRID = cfr.RowID
		AND ptc.CustType = 'CUST'
		AND ptc.IsCust = 'Y'
	INNER JOIN dbo.PitTran AS pt
		ON pt.RowID = ptc.PitTranRID
		AND pt.RecStatus != 'D'
	WHERE cfr.RecType = 'CUST'
	GROUP BY ptc.ReferRID, pt.AgentCodeIn
	)
	--SELECT * FROM #sFilterResult
	INSERT INTO #sResult
	(
	    RowID,
	    CustomerID,
	    CustName,
	    NickName,
	    AgentCodeIn,
	    AgentCode_Old,
	    ID,
	    RecType,
	    Photo,
	    LastPitCheckInDate
	)
	SELECT 
	cdr.RowID,
    cdr.CustomerID,
    cdr.CustName,
    cdr.NickName,
	cdr.AgentCodeIn,
	cdr.AgentCode_Old,
    CASE WHEN cdr.CustomerID <> '' THEN ISNULL(cteID.ID, '') ELSE cdr.AgentID END AS ID ,
	cdr.RecType,
	NULL,
	CAST(clp.LastPitCheckInDT AS DATE)
	FROM #sFilterResult cdr
	LEFT JOIN cteCustomerID cteID ON cteID.RowID = cdr.RowID
	LEFT JOIN cteLastPitCheckInDT clp ON clp.CustomerRID = cdr.RowID AND cdr.AgentCodeIn = clp.AgentCodeIn
		  
	
	IF @sIsShowPhoto = 'Y' BEGIN
		UPDATE sr
		SET sr.Photo = ed.wFileData
		FROM #sResult sr
		INNER JOIN RollsMary_Doc.dbo.eDocument AS ed
		ON ed.wRefRID = sr.RowID
		WHERE ed.wType = 'PHOTO'
		AND ed.wSizeType = 'S'
		AND ed.wCategory = 'CUSTOMERMANAGEMENT'
		AND sr.RecType = 'CUST'
		
		UPDATE sr
		SET sr.Photo = ed.wFileData
		FROM #sResult sr
		INNER JOIN RollsMary_Doc.dbo.eDocument AS ed
		ON ed.wRefRID = sr.RowID
		WHERE ed.wType = 'PHOTO'
		AND ed.wSizeType = 'S'
		AND ed.wCategory = 'AGENT'
		AND sr.RecType != 'CUST'
		
	END

	SELECT RowID,
           CustomerID,
           CustName,
           NickName,
           AgentCodeIn,
           AgentCode_Old,
           ID,
           RecType,
           Photo,
           LastPitCheckInDate FROM #sResult
		   ORDER BY LastPitCheckInDate desc

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
        DROP TABLE #sResult;	
	IF OBJECT_ID('tempdb..#sFilterResult') IS NOT NULL
        DROP TABLE #sFilterResult;	
		
END
GO
