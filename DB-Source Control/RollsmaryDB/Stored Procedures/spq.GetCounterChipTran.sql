SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCounterChipTran]
(
	/*
		exec dbo.spqGetCounterChipTran 10, '02/06/2013', '2', 'B', ''
		exec dbo.spqGetCounterChipTran 10, '02/06/2013', '2', 'B', 'V'
	*/
	@pCompNo INT,
	@pCageCodeIn varchar(14),
	@pDate DATETIME,
	@pShift VARCHAR(2),
	@pType VARCHAR(1),		--- 'B' - 存Card (if 'B', then include埋 凍M)
	@pLineGrp NVARCHAR(10)	
)
AS
BEGIN
	SET NOCOUNT ON	
	
	--declare @sChipTran table
 --   (	
 --       wRowId int identity(1,1) primary key,
 --       wCompNo int,   
	--    wCageCodeIn varchar(14),
	--	wDate DATETIME,
	--	wShift CHAR(1),
	--	wCurDateTime DATETIME,
	--	wTranType VARCHAR(2),
	--	wAgentCodeIn varchar(14),
	--	wDepositor NVARCHAR(30),
	--	wCustomerRowID bigint,
	--	wCashChip NUMERIC(18,4),
	--	wNNChip NUMERIC(18,4),
	--	wType VARCHAR(1),
	--	wTypeDesc NVARCHAR(10),
	--	wRemark NVARCHAR(500),
	--	wCompCName NVARCHAR(30),
	--	wCageCName NVARCHAR(30),
	--	wAgentCode_Display NVARCHAR(30),
	--	wAgentCName NVARCHAR(50),
	--	wUserName NVARCHAR(30)
 --   )
	--SELECT * from @sChipTran;return;
	

	CREATE TABLE #sChipTran
    (	
        wRowId INT IDENTITY(1,1) PRIMARY KEY,
        wCompNo INT,        
		wCageCodeIn Varchar(14),
		wDate DATETIME,
		wShift CHAR(1),
		wCurDateTime DATETIME,
		wTranType VARCHAR(2),
		wAgentCodeIn varchar(14),
		wDepositor NVARCHAR(30),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType VARCHAR(1),
		wTypeDesc NVARCHAR(10),
		wRemark NVARCHAR(500),
		wCompCName NVARCHAR(30),
		wCageCName Nvarchar(30),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(50),
		wUserName NVARCHAR(30)
    )
	CREATE TABLE #TmpExcludeLineGrp(
		wLineGrp NVARCHAR(10)
	)
	
	
	--------------------------------------------------------------------------------------	
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)
	--------------------------------------------------------------------------------------	
	SET @pDate = CONVERT(DATE, @pDate);
	--- Find Period of Parameter Date
	SELECT @sYearMth = wYear + wMonth FROM mSettlePeriod 
		WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn
		AND @pDate BETWEEN wStartDate AND wEndDate
	--- Find Exclude LineGrp
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp g 
										WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn And
										(g.wEffectYearMth <= @sYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @sYearMth))),'')
	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO #TmpExcludeLineGrp(wLineGrp)
			SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')
	END
--select * from #TmpExcludeLineGrp
	-------------------------------------------------------------------------------------------------
	--- 存卡

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1),
			@sUseArcheCapitalTran VARCHAR(1)

	SET @sTable = 'eChipTran';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT; 	

	SET @sTable = 'eCapitalTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT; 	

	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType, wRemark, wUpdBy, wCustomerRid
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType, wRemark, wUpdBy, wCustomerRid 
		FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
	)
	INSERT INTO #sChipTran (wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
							wTypeDesc, wRemark, wCompCName, wCageCName, wAgentCode_Display, wAgentCName, wUserName)
		SELECT ct.wCompNo, ct.wCageCodeIn,  ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, ISNULL(mc.wCustCName,'') AS wDepositor, ct.wCustomerRid AS wCustomerRowID,
			   ct.wCashChip, ct.wNNChip, ct.wType, '' AS wTypeDesc, ct.wRemark, m.wCName AS wCompCName, cg.wCName AS wCageCName, a.wAgentCode_Display, a.wCName AS wAgentCName, u.wCName AS wUserName
			FROM cteAllChipTran ct WITH (NOLOCK)
			LEFT JOIN
				mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			LEFT JOIN
				mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
			LEFT JOIN
				mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN 
				mCustomer mc on ct.wCustomerRid=mc.RowID
			Left JOIN #TmpExcludeLineGrp grp on grp.wLineGrp = a.wLineGrp
			Where 
				(@pType = '' Or ct.wType = @pType)
				And (@pCompNo = 0 Or ct.wCompNo = @pCompNo)
				And (@pCageCodeIn = '' Or ct.wCageCodeIn = @pCageCodeIn)
				And (ct.wDate = @pDate) 
				And (@pShift = '' Or ct.wShift = @pShift)
				And (@pLineGrp ='' Or a.wLineGrp = @pLineGrp)
				And grp.wLineGrp is null
	--- 凍M
	IF @pType = 'B' BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID,wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn,wAmount, wType, wRemark, wUpdBy, wCustomerRid
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID,wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn,wAmount, wType, wRemark, wUpdBy, wCustomerRid
			FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
		)
		INSERT INTO #sChipTran (wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
								wTypeDesc, wRemark, wCompCName, wCageCName, wAgentCode_Display, wAgentCName, wUserName)
			SELECT ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, ISNULL(mc.wCustCName,'') AS wDepositor, ct.wCustomerRid AS wCustomerRowID,
				   ct.wAmount, 0 AS wNNChip, ct.wType, (CASE WHEN ct.wType = 'F' THEN '凍卡' ELSE '' END) AS wTypeDesc, 
				   ct.wRemark, m.wCName AS wCompCName, cg.wCName AS wCageCName,  a.wAgentCode_Display, a.wCName AS wAgentCName, u.wCName AS wUserName
				FROM cteAllCapitalTran ct WITH (NOLOCK)
				LEFT JOIN
					mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
				LEFT JOIN
					mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
				LEFT JOIN
					mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN
					mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
				LEFT JOIN 
					mCustomer mc on ct.wCustomerRid=mc.RowID
				Left JOIN #TmpExcludeLineGrp grp on grp.wLineGrp = a.wLineGrp
				Where 
					ct.wType = 'F'
					And (@pCompNo = 0 Or ct.wCompNo = @pCompNo)
					And (@pCageCodeIn = '' Or ct.wCageCodeIn = @pCageCodeIn)
					And (ct.wDate = @pDate) 
					And (@pShift = '' Or ct.wShift = @pShift)
					And (@pLineGrp ='' Or a.wLineGrp = @pLineGrp)
					And grp.wLineGrp is null
	END
	------------------------------------------------------------------------------------------
	SELECT wRowId,wCompNo, wCageCodeIn, wDate,wShift,wCurDateTime,wTranType,wAgentCodeIn,wDepositor,wCustomerRowID,wCashChip,
			wNNChip,wType,wTypeDesc,wRemark,wCompCName, wCageCName,wAgentCode_Display,wAgentCName,wUserName
		 from #sChipTran

	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
		DROP TABLE #sChipTran
	IF OBJECT_ID('tempdb..#TmpExcludeLineGrp') IS NOT NULL
		DROP TABLE #TmpExcludeLineGrp

END

GO
