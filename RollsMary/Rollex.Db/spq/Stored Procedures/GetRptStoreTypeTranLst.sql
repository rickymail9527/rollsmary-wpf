/*
	借貸現況列表
	exec [spq].[GetRptStoreTypeTranLst] '20141028','20170306',0,'','','ALL'
*/
CREATE PROCEDURE [spq].[GetRptStoreTypeTranLst]
(
	/*
		存卡類轉換報表
		exec [spq].[GetRptStoreTypeTranLst] '20141028','20170306',0,'','','ALL',''
	*/
	@pFDate			AS DATETIME2(7),	-- 開始時間
	@pTDate			AS DATETIME2(7),	-- 結束時間
	@pCompNo		AS INT = 0, -- 公司
	@pAgentCodeIn   AS VARCHAR(14),	-- 戶口
	@pCurrCode as  varchar(3),			-- 貨幣
	@pType			AS VARCHAR(10),		-- C_TO_W, W_TO_C
	@pLineGrp		AS NVARCHAR(10)		--20170518 R#30577 加上wLineGrp處理

)
AS
BEGIN
	SET NOCOUNT ON
	
	 --For DBML/EDMX
	--Declare  @Result table(
	--	wUpdDt  datetime,
	--	wCompNo  int,
	--	wCompCName  nvarchar(30),
	--	Agent  nvarchar(20),
	--	AgentName  nvarchar(30),
	--	wCurrCode  varchar(3),
	--	wCurrCName  nvarchar(20),
	--	wCash10k  numeric(18,4),
	--	wUpdBy  nvarchar(30),
	--	wAuthBy  nvarchar(30),
	--  wUpdUsrId	 varchar(15),
	--	wAuthUsrId	 varchar(15),
	--	wRemark  nvarchar(500),
	--	wType	VARCHAR(10),
	--	wCashChip NUMERIC(18,4)
	--);
	--  Select * from @Result;
	--return;
	





CREATE table #Result(
		wUpdDt  datetime2,
		wCompNo  int,
		wCompCName  nvarchar(30),
		Agent  nvarchar(20),
		AgentName  nvarchar(30),
		wCurrCode  varchar(3),
		wCurrCName  nvarchar(20),
		wCashChip NUMERIC(18,4),
		wCash10k  numeric(18,4),
		wType	VARCHAR(10),
		wUpdBy  nvarchar(30),
		wAuthBy  nvarchar(30),
		wUpdUsrId	 varchar(15),
		wAuthUsrId	 varchar(15),
		wRemark  nvarchar(500)
	);
	
    
	
	---------------------------------------------------------------------------------------------------   
	-- Normal Marker
	Insert into #Result
			SELECT t.wUpdDt, t.wCompNo,(SELECT wCName FROM dbo.mCompany WHERE wCompNo = t.wCompNo) AS wCompCName,
			ma.wAgentCode AS Agent, --(SELECT wAgentCode FROM dbo.mAgent WHERE  CAST(RowID AS VARCHAR(14)) = c.wAgentCodeIn) AS Agent, 
			ma.wCName AS AgentName, --(SELECT wCName FROM dbo.mAgent WHERE  CAST(RowID AS VARCHAR(14))=c.wAgentCodeIn) AS AgentName,
			c.wCurrCode, (SELECT wCName FROM dbo.mCurrency WHERE wCurrCode = c.wCurrCode) AS wCurrCName,c.wCashChip, c.wCashChip/10000 AS wCash10k,t.wType, 
			--(SELECT wCName FROM dbo.mUsr WHERE RowID = t.wUpdBy) AS wUpdBy, (SELECT wCName FROM dbo.mUsr WHERE rowID = t.wAuthBy) AS wAuthBy,
			u1.wCName AS wUpdBy, u2.wCName AS wAuthBy, u1.wUsrId, u2.wUsrId,
			 t.wRemark
			FROM dbo.eTransferCentre t 
			LEFT JOIN dbo.eChipTran c ON t.wGuid = c.wGuid AND c.wTranType ='CR'
			Left Join mUsr u1 On u1.RowID = t.wUpdBy
			Left Join mUsr u2 On u2.RowID = t.wAuthBy
			LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = c.wAgentCodeIn
			WHERE t.wUpdDt >@pFDate AND t.wUpdDt < @pTDate 
			
			AND (@pCompNo=0 OR t.wCompNo=@pCompNo)

			AND (@pAgentCodeIn =0 OR c.wAgentCodeIn = @pAgentCodeIn)

			AND (@pCurrCode = '' OR c.wCurrCode = @pCurrCode)

			AND ((@pType = 'ALL' AND (t.wType='C_TO_W' OR t.wType='W_TO_C')) OR @pType = t.wType)

			AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp);	--20170518 R#30577 加上wLineGrp處理
	

	SELECT 
		wUpdDt ,
		wCompNo,
		wCompCName,		
		Agent,
		AgentName,
		wCurrCode,
		wCurrCName,
		wCash10k,
		wUpdBy,
		wUpdUsrId,
		wType,
		wAuthBy,
		wAuthUsrId,
		wRemark,
		wCashChip
	FROM 
		#Result
        
	IF OBJECT_ID('tempdb..#Result') IS NOT NULL
		DROP TABLE #Result
END