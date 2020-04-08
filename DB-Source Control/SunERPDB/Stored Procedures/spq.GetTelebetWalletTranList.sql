SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetWalletTranList]
(
/*
		
		版面: 電投 - > 好易投錢包管理V3
		Remark: 
		2019-05-07，OP#26233,好E投錢包中加入顯示錢包餘點
		exec [SUNERP].[spq].[GetTelebetWalletTranList] '','','','','','','',null,null,null,null,null,'',1,100
*/
	@pAgentCodeIn  VARCHAR(14),
	@pTranType		VARCHAR(2),
	@pActionType	VARCHAR(20),
	@pStoreType	VARCHAR(20),
	@pCapitalType	VARCHAR(20),
    @pSysStatus		VARCHAR(1),
	@pCurrCode	VARCHAR(3),
	@pRatio		NUMERIC(18,4),			--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pCompNo	INT,					--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pCageCodeIn	VARCHAR(14),		--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pBeginDt		DATETIME2,				--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pEndDt		DATETIME2,				--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pLineGrp VARCHAR(50) ,
	@pPageNum INT = 1,
    @pPageSize INT = 999     
)
AS
BEGIN
    SET NOCOUNT ON;
		
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pTranType = ISNULL(@pTranType,'');
	SET @pActionType = ISNULL(@pActionType,'');
	SET @pStoreType = ISNULL(@pStoreType,' ')	;
	SET @pCapitalType = ISNULL(@pCapitalType,' ')	;
	SET @pSysStatus = ISNULL(@pSysStatus,' ')	;
	SET @pCurrCode = ISNULL(@pCurrCode,' ')	;

	--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	SET @pRatio = ISNULL(@pRatio,-1);
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
	--for dbml	
	--DECLARE @sRtnTable AS TABLE(
	--	RowID BIGINT NOT NULL,
	--	CompNo INT NOT NULL,
	--	CageCodeIn VARCHAR(14) NOT NULL,
	--	CageDate DATE NOT NULL,
	--	CageShift CHAR(1) NOT NULL,
	--	PitDate DATE NOT NULL,
	--	CrtTimestamp DATETIME2(7) NOT NULL,
	--	AgentCodeIn VARCHAR(14) NOT NULL,
	--	AgentCode_Display NVARCHAR(30),
	--	AgentCode NVARCHAR(20),
	--	AgentCName NVARCHAR(50),
	--	TranType VARCHAR(2) NOT NULL,
	--	ActionType VARCHAR(20) NOT NULL,
	--	StoreType VARCHAR(20) NOT NULL,
	--	CapitalType VARCHAR(10) NOT NULL,
	--	CurrCode VARCHAR(3) NOT NULL,
	--	Ratio NUMERIC(18,4) NOT NULL,
	--  RemainAmount NUMERIC(18,4) NOT NULL, --2019-05-07，OP#26233,好E投錢包中加入顯示錢包餘點
	--	Amount NUMERIC(18,4) NOT NULL,
	--	AmountC NUMERIC(18,4) NOT NULL,
	--	AmountS NUMERIC(18,4) NOT NULL,
	--	AmountI NUMERIC(18,4) NOT NULL,
	--	AmountCI NUMERIC(18,4) NOT NULL,
	--	AmountMI NUMERIC(18,4) NOT NULL,
	--	Remark NVARCHAR(1500) NOT NULL,
	--	UUID VARCHAR(30) NOT NULL,
	--	UUIDChipB VARCHAR(30) NOT NULL,
	--	UUIDMarker VARCHAR(30) NOT NULL,
	--	UpdBy BIGINT NOT NULL,
	--	UpdByCName NVARCHAR(30),
	--	AuthBy BIGINT NOT NULL,
	--	AuthByCName NVARCHAR(30),
	--	UpdDT DATETIME2(7) NOT NULL,
	--	SysStatus VARCHAR(1) NOT NULL,
	--	ChipRefNo VARCHAR(20) NOT NULL,
	--	IOURefNo  VARCHAR(20) NOT NULL,
	--	TelebetTranDtlRID BIGINT,
	--	RecordCount INT
	--	,GrpTotAmount NUMERIC(18,4) NOT NULL
	--)
	--SELECT * FROM @sRtnTable;
	--RETURN;
	DECLARE @RatioList AS TABLE(
		CurrCode VARCHAR(3),
		Ratio DECIMAL(18,4)
	);

	INSERT INTO @RatioList ( CurrCode, Ratio )
		VALUES ('CNY', 0),
			   ('CNY', 50.0000),
			   ('CNY', 85.0000), --2018-08-02 好E投  代理佣金(18年8月1日起) CNY 從88-->85,   HKD 從86-->80,
			   ('CNY', 87.0000),
			   ('CNY', 88.0000),
			   ('HKD', 0),
			   ('HKD', 50.0000),
			   ('HKD', 80.0000),
			   ('HKD', 83.0000),
			   ('HKD', 86.0000);

	IF	 @pAgentCodeIn = ''
	BEGIN
	;WITH cteTotalSum AS (--2019-05-07，OP#26233,好E投錢包中加入顯示錢包餘點
		SELECT '' AS AgentCodeIn, '' AS AgentCName,'' AS AgentCode, '' AS AgentCode_Display,r.CurrCode,r.Ratio,
				ISNULL(SUM(twb.Amount),0) AS RemainAmount
		FROM @RatioList AS r 
		LEFT JOIN dbo.TelebetWalletBal AS twb 
			ON r.CurrCode = twb.CurrCode 
				AND r.Ratio = twb.Ratio				
				GROUP BY r.CurrCode,r.Ratio
	),cteData AS (  
		SELECT  twt.RowID, twt.CompNo, twt.CageCodeIn, twt.CageDate, twt.CageShift,twt.PitDate, twt.CrtTimestamp, twt.AgentCodeIn,ma.wAgentCode_Display AS AgentCode_Display,ma.wAgentCode AS AgentCode,ma.wCName AS AgentCName, twt.TranType, 
				twt.ActionType, twt.StoreType, twt.CapitalType, twt.CurrCode, twt.Ratio, twt.Amount, twt.AmountC, twt.AmountS, twt.AmountI, twt.AmountCI,
				twt.AmountMI, twt.Remark, twt.UUID, twt.UUIDChipB, twt.UUIDMarker, twt.UpdBy, mu.wCName AS UpdByCName, twt.AuthBy,au.wCName AS AuthByCName, twt.UpdDT,twt.SysStatus,
				'' AS ChipRefNo,
				'' AS IOURefNo,
				ttdfir.TelebetTranDtlRID,
				ISNULL(ca.RemainAmount,0) AS RemainAmount 
				,twt.GrpTotAmount AS GrpTotAmount 
		FROM dbo.TelebetWalletTran AS twt
				LEFT JOIN RollsMary.dbo.mAgent AS ma ON twt.AgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mUsr AS mu ON twt.UpdBy = mu.RowID 
				LEFT JOIN RollsMary.dbo.mUsr AS au ON twt.AuthBy = au.RowID
				LEFT JOIN dbo.TelebetTranDtlFundInRef ttdfir ON ttdfir.UUID = twt.UUID AND ttdfir.ActionType = 'WALLET'
			    LEFT JOIN cteTotalSum ca ON ca.CurrCode = twt.CurrCode AND ca.Ratio = twt.Ratio
		WHERE (@pAgentCodeIn = '' OR twt.AgentCodeIn = @pAgentCodeIn)
				AND (@pTranType = '' OR twt.TranType = @pTranType)
				AND (@pActionType = '' OR twt.ActionType = @pActionType)
				AND (@pStoreType = '' OR twt.StoreType = @pStoreType)
				AND (@pCapitalType = '' OR twt.CapitalType = @pCapitalType)
				AND (@pSysStatus = '' OR twt.SysStatus = @pSysStatus)
				AND (@pCurrCode = '' OR twt.CurrCode = @pCurrCode)
				AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)   
				--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
				AND (@pRatio = -1 OR twt.Ratio = @pRatio)
				AND (@pCompNo = 0 OR twt.CompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR twt.CageCodeIn = @pCageCodeIn)
				AND (@pBeginDt IS NULL OR (twt.CrtTimestamp >= @pBeginDt))
				AND (@pEndDt IS NULL OR (twt.CrtTimestamp <= @pEndDt))               

	),cteRecordCount AS (
		SELECT COUNT(0) AS RecordCount FROM cteData
	)
	SELECT twt.*, rd.RecordCount FROM cteData twt, cteRecordCount AS rd							           
        ORDER BY twt.UpdDT DESC
                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
		OPTION  ( RECOMPILE );

	END
	ELSE
	BEGIN
	;WITH cteTelebetWalletBal AS(
		SELECT * FROM sunerp.dbo.TelebetWalletBal  WHERE AgentCodeIn = @pAgentCodeIn
	),	
	cteAmount AS( --2019-05-07，OP#26233,好E投錢包中加入顯示錢包餘點
		SELECT ctwb.AgentCodeIn, r.CurrCode,r.Ratio, 
				ISNULL(SUM (ctwb.Amount), 0) AS RemainAmount 
		FROM @RatioList AS r 
				LEFT JOIN cteTelebetWalletBal AS ctwb 
				ON r.CurrCode = ctwb.CurrCode 
				AND r.Ratio = ctwb.Ratio			
				GROUP BY ctwb.AgentCodeIn, r.CurrCode, r.Ratio
	),	
     cteData AS ( 
		SELECT  twt.RowID, twt.CompNo, twt.CageCodeIn, twt.CageDate, twt.CageShift,twt.PitDate, twt.CrtTimestamp, twt.AgentCodeIn,ma.wAgentCode_Display AS AgentCode_Display,ma.wAgentCode AS AgentCode,ma.wCName AS AgentCName, twt.TranType, 
				twt.ActionType, twt.StoreType, twt.CapitalType, twt.CurrCode, twt.Ratio, twt.Amount, twt.AmountC, twt.AmountS, twt.AmountI, twt.AmountCI,
				twt.AmountMI, twt.Remark, twt.UUID, twt.UUIDChipB, twt.UUIDMarker, twt.UpdBy, mu.wCName AS UpdByCName, twt.AuthBy,au.wCName AS AuthByCName, twt.UpdDT,twt.SysStatus,
				'' AS ChipRefNo,
				'' AS IOURefNo,
				ttdfir.TelebetTranDtlRID,
				ISNULL(ca.RemainAmount,0) AS RemainAmount
				,twt.GrpTotAmount AS GrpTotAmount 
		FROM dbo.TelebetWalletTran AS twt
				LEFT JOIN RollsMary.dbo.mAgent AS ma ON twt.AgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mUsr AS mu ON twt.UpdBy = mu.RowID 
				LEFT JOIN RollsMary.dbo.mUsr AS au ON twt.AuthBy = au.RowID
				LEFT JOIN dbo.TelebetTranDtlFundInRef ttdfir ON ttdfir.UUID = twt.UUID AND ttdfir.ActionType = 'WALLET'
			    LEFT JOIN cteAmount ca ON ca.AgentCodeIn = twt.AgentCodeIn AND ca.CurrCode = twt.CurrCode AND ca.Ratio = twt.Ratio
		WHERE (@pAgentCodeIn = '' OR twt.AgentCodeIn = @pAgentCodeIn)
				AND (@pTranType = '' OR twt.TranType = @pTranType)
				AND (@pActionType = '' OR twt.ActionType = @pActionType)
				AND (@pStoreType = '' OR twt.StoreType = @pStoreType)
				AND (@pCapitalType = '' OR twt.CapitalType = @pCapitalType)
				AND (@pSysStatus = '' OR twt.SysStatus = @pSysStatus)
				AND (@pCurrCode = '' OR twt.CurrCode = @pCurrCode)
				AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)   
				--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
				AND (@pRatio = -1 OR twt.Ratio = @pRatio)
				AND (@pCompNo = 0 OR twt.CompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR twt.CageCodeIn = @pCageCodeIn)
				AND (@pBeginDt IS NULL OR (twt.CrtTimestamp >= @pBeginDt))
				AND (@pEndDt IS NULL OR (twt.CrtTimestamp <= @pEndDt))               

	),cteRecordCount AS (
		SELECT COUNT(0) AS RecordCount FROM cteData
	)
	SELECT twt.*, rd.RecordCount FROM cteData twt, cteRecordCount AS rd							           
        ORDER BY twt.UpdDT DESC
                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
		OPTION  ( RECOMPILE );
	END
END;
GO
