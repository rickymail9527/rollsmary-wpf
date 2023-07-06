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
--DECLARE

--@pFDate			AS DATETIME2(7) = '2019-01-01',	-- 開始時間
--@pTDate			AS DATETIME2(7) = '2021-10-10',	-- 結束時間
--@pCompNo		AS INT = 0, -- 公司
--@pAgentCodeIn   AS VARCHAR(14) = '',	-- 戶口
--@pCurrCode AS  VARCHAR(3) = '',			-- 貨幣
--@pType			AS VARCHAR(10),		-- C_TO_W, W_TO_C
--@pLineGrp		AS NVARCHAR(10) = '',		--20170518 R#30577 加上wLineGrp處理
--@pIncludeInactiveAccount AS	VARCHAR(1)



BEGIN
	SET NOCOUNT ON
	
	 --For DBML/EDMX
/*	Declare  @Result table(
		wUpdDt  DATETIME2,
		wCompNo  INT,
		wCompCName  NVARCHAR(30),
		Agent  NVARCHAR(20),
		AgentName  NVARCHAR(30),
		wCurrCode  VARCHAR(3),
		wCurrCName  NVARCHAR(20),
		wCashChip NUMERIC(18,4),
		wCash10k  NUMERIC(18,4),
		wType	VARCHAR(20),
		wUpdBy  NVARCHAR(30),
		wAuthBy  NVARCHAR(30),
		wUpdUsrId	 VARCHAR(15),
		wAuthUsrId	 VARCHAR(15),
		wRemark  NVARCHAR(1000),
		wSysRemark NVARCHAR(1000),
		wFromType VARCHAR(20),
		wToType VARCHAR(20),
		wDeptCName NVARCHAR(50),
		wDate DATE,
		wLabel NVARCHAR(10)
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
		wType	VARCHAR(20),
		wUpdBy  NVARCHAR(30),
		wAuthBy  NVARCHAR(30),
		wUpdUsrId	 VARCHAR(15),
		wAuthUsrId	 VARCHAR(15),
		wRemark  NVARCHAR(1000),
		wSysRemark NVARCHAR(1000),
		wFromType VARCHAR(20),
		wToType VARCHAR(20),
		wDeptCName NVARCHAR(50),
		wDate DATE,
		wLabel NVARCHAR(10)
	);
	
	
	DECLARE @sStoreType AS TABLE (
		wType VARCHAR(20),
		wStoreType Varchar(20)
	)
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('C','STORE_C')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('CC','STORE_CC')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('CH','STORE_CH')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('R','WIN_R')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('CO','WIN_C')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('W','WIN')

	INSERT INTO @sStoreType (wType,wStoreType) VALUES('C_N','STORE_C_N')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('CC_N','STORE_CC_N')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('CH_N','STORE_CH_N')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('R_N','WIN_R_N')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('CO_N','WIN_C_N')
	INSERT INTO @sStoreType (wType,wStoreType) VALUES('W_N','WIN_N')

    
	DECLARE @sStoreTypeMap AS TABLE (
		wType VARCHAR(20),
		wFromType VARCHAR(20),
		wToType VARCHAR(20)
	)

	;WITH cteStoreType AS (
		SELECT a.wType + '_TO_' + b.wType AS wType, 
		a.wStoreType AS wFromType,
		b.wStoreType AS wToType
		FROM @sStoreType a
		CROSS JOIN @sStoreType b
	)
	INSERT INTO @sStoreTypeMap
	SELECT cst.wType,
           cst.wFromType,
           cst.wToType 
	FROM cteStoreType cst
	
	
	---------------------------------------------------------------------------------------------------   
	-- Normal Marker
	;WITH cteAllChipTran AS (
		SELECT RowID, wCurrCode, wCashChip, wAgentCodeIn, wGuid, wTranType, ect.wSysRemark, ect.wDate FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCurrCode, wCashChip, wAgentCodeIn, wGuid, wTranType, vct.wSysRemark, vct.wDate FROM arch.vwChipTran AS vct WITH (nolock) 
	), cteAllTransferCentre AS (
		SELECT wGuid, wUpdDt, wCompNo, wRemark, wAuthBy, wUpdBy, wType FROM dbo.eTransferCentre AS etc WITH (nolock)
	), cteCF_NON_STANDARD AS (
		SELECT * FROM dbo.mAgentIdentity mai WHERE mai.wType = 'CF_NON_STANDARD'
	), cteCF_INACTIVE AS (
		SELECT * FROM dbo.mAgentIdentity mai WHERE mai.wType = 'CF_INACTIVE'
	)

	Insert into #Result
	(
	    wUpdDt,
	    wCompNo,
	    wCompCName,
	    Agent,
	    AgentName,
	    wCurrCode,
	    wCurrCName,
	    wCashChip,
	    wCash10k,
	    wType,
	    wUpdBy,
	    wAuthBy,
	    wUpdUsrId,
	    wAuthUsrId,
	    wRemark,
		wSysRemark,
	    wFromType,
	    wToType,
		wDeptCName,
		wDate,
		wLabel
	)

	SELECT t.wUpdDt,
		   t.wCompNo,
		   (SELECT wCName FROM dbo.mCompany WHERE wCompNo = t.wCompNo) AS wCompCName,
		   ma.wAgentCode AS Agent,
		   ma.wCName AS AgentName,
		   c.wCurrCode,
		   (SELECT wCName FROM dbo.mCurrency WHERE wCurrCode = c.wCurrCode) AS wCurrCName,
		   c.wCashChip,
		   c.wCashChip / 10000 AS wCash10k,
		   t.wType,
		   u1.wCName AS wUpdBy,
		   u2.wCName AS wAuthBy,
		   u1.wUsrId,
		   u2.wUsrId AS wAuthUsrId,
		   t.wRemark,
		   c.wSysRemark,
		   stm.wFromType,
		   stm.wToType,
		   md.wCName AS wDeptCName,
		   wDate,
		   CASE WHEN ma.wType != 'AGENT' THEN N'公司戶口'
		   WHEN ci.wValue = 'Y' THEN N'合資不活躍'
		   WHEN cns.wValue = 'Y' THEN N'合資不達標'
		   ELSE N'達標' END AS wLabel
		   
	FROM cteAllTransferCentre t
	INNER JOIN @sStoreTypeMap stm
	ON t.wType = stm.wType
	LEFT JOIN cteAllChipTran c ON t.wGuid = c.wGuid AND c.wTranType ='CR'
	Left Join mUsr u1 On u1.RowID = t.wUpdBy
	LEFT JOIN dbo.mDepartment md 
	ON u1.wDept = md.wCode
	AND u1.wLineGrp = md.wUserLineGrp
	Left Join mUsr u2 On u2.RowID = t.wAuthBy
	LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = c.wAgentCodeIn
	LEFT JOIN cteCF_INACTIVE ci ON c.wAgentCodeIn = ci.wAgentCodeIn AND ci.wValue = 'Y'
	LEFT JOIN cteCF_NON_STANDARD cns ON c.wAgentCodeIn = cns.wAgentCodeIn AND cns.wValue = 'Y'
	WHERE t.wUpdDt >@pFDate AND t.wUpdDt < @pTDate 
			
	AND (@pCompNo=0 OR t.wCompNo=@pCompNo)

	AND (@pAgentCodeIn =0 OR c.wAgentCodeIn = @pAgentCodeIn)

	AND (@pCurrCode = '' OR c.wCurrCode = @pCurrCode)

	--AND ((@pType = 'ALL' AND (t.wType='C_TO_W' OR t.wType='W_TO_C')) OR @pType = t.wType)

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
		wSysRemark,
		wCashChip,
		wFromType,
		wToType,
		wDeptCName,
		wDate,
		wLabel
	FROM 
		#Result
        
	IF OBJECT_ID('tempdb..#Result') IS NOT NULL
		DROP TABLE #Result
END



GO
