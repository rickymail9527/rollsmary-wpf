SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸現況列表
	exec [spq].[GetRptStoreTypeTranLst] '20141028','20170306',0,'','','ALL','','N'
*/
CREATE PROCEDURE [spq].[GetRptStoreTypeTranLst]
(
	/*
		存卡類轉換報表
		exec [spq].[GetRptStoreTypeTranLst] '20141028','20170306',0,'','','ALL','','N'
	*/
	@pFDate			AS DATETIME2(7),	-- 開始時間
	@pTDate			AS DATETIME2(7),	-- 結束時間
	@pCompNo		AS INT = 0, -- 公司
	@pAgentCodeIn   AS VARCHAR(14),	-- 戶口
	@pCurrCode AS  VARCHAR(3),			-- 貨幣
	@pType			AS VARCHAR(10),		-- C_TO_W, W_TO_C
	@pLineGrp		AS NVARCHAR(10),		--20170518 R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS			VARCHAR(1)

)
AS
BEGIN
	SET NOCOUNT ON
	
	 --For DBML/EDMX
/*	Declare  @Result table(
		wUpdDt  datetime,
		wCompNo  int,
		wCompCName  nvarchar(30),
		Agent  nvarchar(20),
		AgentName  nvarchar(30),
		wCurrCode  varchar(3),
		wCurrCName  nvarchar(20),
		wCash10k  numeric(18,4),
		wUpdBy  nvarchar(30),
		wAuthBy  nvarchar(30),
	  wUpdUsrId	 varchar(15),
		wAuthUsrId	 varchar(15),
		wRemark  nvarchar(500),
		wType	VARCHAR(10),
		wCashChip NUMERIC(18,4)
	);
	  Select * from @Result;
	return; --*/
	





CREATE TABLE #Result(
		wUpdDt  DATETIME2,
		wCompNo  INT,
		wCompCName  NVARCHAR(30),
		Agent  NVARCHAR(20),
		AgentName  NVARCHAR(30),
		wCurrCode  VARCHAR(3),
		wCurrCName  NVARCHAR(20),
		wCashChip NUMERIC(18,4),
		wCash10k  NUMERIC(18,4),
		wType	VARCHAR(10),
		wUpdBy  NVARCHAR(30),
		wAuthBy  NVARCHAR(30),
		wUpdUsrId	 VARCHAR(15),
		wAuthUsrId	 VARCHAR(15),
		wRemark  NVARCHAR(500)
	);
	
    
	
	---------------------------------------------------------------------------------------------------   
	-- Normal Marker
	;WITH cteAllChipTran AS (
		SELECT RowID, wCurrCode, wCashChip, wAgentCodeIn, wGuid, wTranType FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCurrCode, wCashChip, wAgentCodeIn, wGuid, wTranType FROM arch.vwChipTran AS vct WITH (nolock) 
	), cteAllTransferCentre AS (
		SELECT wGuid, wUpdDt, wCompNo, wRemark, wAuthBy, wUpdBy, wType FROM dbo.eTransferCentre AS etc WITH (nolock)
		-- UNION ALL
		-- SELECT wGuid, wUpdDt, wCompNo, wRemark, wAuthBy, wUpdBy, wType FROM arch.vwTransferCentre AS vtc WITH (nolock)
	)
	Insert into #Result
			SELECT t.wUpdDt, t.wCompNo,(SELECT wCName FROM dbo.mCompany WHERE wCompNo = t.wCompNo) AS wCompCName,
			ma.wAgentCode AS Agent, --(SELECT wAgentCode FROM dbo.mAgent WHERE  CAST(RowID AS VARCHAR(14)) = c.wAgentCodeIn) AS Agent, 
			ma.wCName AS AgentName, --(SELECT wCName FROM dbo.mAgent WHERE  CAST(RowID AS VARCHAR(14))=c.wAgentCodeIn) AS AgentName,
			c.wCurrCode, (SELECT wCName FROM dbo.mCurrency WHERE wCurrCode = c.wCurrCode) AS wCurrCName,c.wCashChip, c.wCashChip/10000 AS wCash10k,t.wType, 
			--(SELECT wCName FROM dbo.mUsr WHERE RowID = t.wUpdBy) AS wUpdBy, (SELECT wCName FROM dbo.mUsr WHERE rowID = t.wAuthBy) AS wAuthBy,
			u1.wCName AS wUpdBy, u2.wCName AS wAuthBy, u1.wUsrId, u2.wUsrId,
			 t.wRemark
			FROM cteAllTransferCentre t 
			LEFT JOIN cteAllChipTran c ON t.wGuid = c.wGuid AND c.wTranType ='CR'
			Left Join mUsr u1 On u1.RowID = t.wUpdBy
			Left Join mUsr u2 On u2.RowID = t.wAuthBy
			LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = c.wAgentCodeIn
			WHERE t.wUpdDt >@pFDate AND t.wUpdDt < @pTDate 
			
			AND (@pCompNo=0 OR t.wCompNo=@pCompNo)

			AND (@pAgentCodeIn =0 OR c.wAgentCodeIn = @pAgentCodeIn)

			AND (@pCurrCode = '' OR c.wCurrCode = @pCurrCode)

			AND ((@pType = 'ALL' AND (t.wType='C_TO_W' OR t.wType='W_TO_C')) OR @pType = t.wType)

			AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)	--20170518 R#30577 加上wLineGrp處理
			AND ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y');
	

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



GO
