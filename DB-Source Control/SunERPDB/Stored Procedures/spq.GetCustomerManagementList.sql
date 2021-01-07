SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerManagementList]
(
	/*
		答理實名客人LIST
		exec [spq].[GetCustomerManagementList]
		@pFilterJson = N'
		{
			"AgentCodeIn": "1000031235",
			"IDNo": "",
			"CustName": "",
			"Tel": ""
		}'
	*/
	@pFilterJson					NVARCHAR(MAX)	= ''				-- 普通Filter Json			
)
AS
BEGIN 
	SET NOCOUNT ON;

--DECLARE @pFilterJson NVARCHAR(MAX) = N'
--		{
--			"AgentCodeIn": "1000031235",
--			"IDNo": "",
--			"CustName": "",
--			"Tel": ""
--		}'

	/*
		DECLARE @RtnResult TABLE  (
			RowID			BIGINT,
			CustomerID		VARCHAR(14),
			CustName		NVARCHAR(50),
			NickName		NVARCHAR(50),
			AgentCodeIn		VARCHAR(14),
			AgentCode_Old	NVARCHAR(20),
			ID				NVARCHAR(500)
			
		)
	*/

	
	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter

		-- Filter
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼
		@sIDNo							VARCHAR(30) = '',		-- 部門
		@sCustName						NVARCHAR(50) = '',		-- 狀態
		@sTel							NVARCHAR(200) = ''		-- 電話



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

	;WITH cteFilterResult AS ( --distinct以免俾customerID 搞到dupicate 
	SELECT DISTINCT c.RowID, c.CustomerID, c.CustName, c.NickName, cr.AgentCodeIn, ma.wAgentCode_Old 
	FROM dbo.CustomerRelate AS cr
	INNER JOIN dbo.Customer AS c
	ON cr.CustomerRID = c.RowID
	INNER JOIN RollsMary.dbo.mAgent AS ma
	ON ma.wAgentCodeIn = cr.AgentCodeIn
	LEFT JOIN dbo.CustomerExt AS ce
	ON ce.CustomerRID = c.RowID AND ce.ExtType = 'TEL'
	LEFT JOIN dbo.CustomerID cid ON 
	cid.CustomerRID = c.RowID AND cid.RecStatus = 'A'
	WHERE (cr.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND (c.CustName = @sCustName OR @sCustName = '')
	AND ((cid.IDNo = @sIDNo AND cid.IDType IN ('CNID', 'HKID', 'MOID') ) OR @sIDNo = '')
	AND (ce.ExtValue = @sTel OR @sTel = '')
	AND cr.RecStatus = 'A'	
	
	),
	cteCustomerID AS (
	SELECT DISTINCT STRING_AGG(lui.Title + ' | ' + ci.IDNo, N' 、' ) AS ID , cfr.RowID FROM cteFilterResult cfr
	INNER JOIN dbo.CustomerID AS ci
	ON ci.CustomerRID = cfr.RowID
	INNER JOIN dbo.LookUpItem AS lui
	ON lui.RecCode = ci.IDType
	WHERE lui.RecType = 'ACCT_PASSPTTYPE'
	AND ci.RecStatus = 'A'
	GROUP BY cfr.RowID
	)
	--SELECT * FROM cteFilterResult

	SELECT cdr.RowID,
           cdr.CustomerID,
           cdr.CustName,
           cdr.NickName,
		   cdr.AgentCodeIn,
		   cdr.wAgentCode_Old AS AgentCode_Old,
           ISNULL(cteID.ID, '') AS ID FROM cteFilterResult cdr
		   LEFT JOIN cteCustomerID cteID ON cteID.RowID = cdr.RowID
		   ORDER BY cdr.RowID
	

END
GO
