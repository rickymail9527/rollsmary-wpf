SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterChipTranList](
	/*
		版面上暫時沒用到
	*/
	@pCompNo INT,
	@pCageCodeIn varchar(14),
	@pDate datetime,
	@pShift VARCHAR(1),
	@pType VARCHAR(10),		--- 'B' - 存Card (if 'B', then include埋 凍M)
	@pLineGrp NVARCHAR(10)	
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
	declare @sChipTran table
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,       
		wCageCodeIn varchar(14),
		wDate datetime,
		wShift varchar(1),
		wCurDateTime datetime,
		wTranType varchar(2),
		wAgentCodeIn varchar(18),
		wDepositor nvarchar(30),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType varchar(10),
		wTypeDesc nvarchar(10),
		wRemark nvarchar(500),
		wCompCName nvarchar(30),
		wCageCName nvarchar(30),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wUserName nvarchar(30)
    )
	Select * from @sChipTran;return;
	*/


	Create table #sChipTran
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,       
		wCageCodeIn varchar(14),
		wDate datetime,
		wShift varchar(1),
		wCurDateTime datetime,
		wTranType varchar(2),
		wAgentCodeIn varchar(18),
		wDepositor nvarchar(30),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType varchar(10),
		wTypeDesc nvarchar(10),
		wRemark nvarchar(500),
		wCompCName nvarchar(30),
		wCageCName nvarchar(30),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wUserName nvarchar(30)
    )
	CREATE TABLE #TmpExcludeLineGrp(
		wLineGrp NVARCHAR(10)
	)


	--------------------------------------------------------------------------------------	
	Declare @sYearMth varchar(6)
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)
	--------------------------------------------------------------------------------------	
	SET @pDate = convert(date, @pDate);
	--- Find Period of Parameter Date
	Select @sYearMth = wYear + wMonth FROM mSettlePeriod 
		WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn
		AND @pDate BETWEEN wStartDate AND wEndDate
	--- Find Exclude LineGrp
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp g 
										WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn AND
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
	Insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
							wTypeDesc, wRemark, wCompCName, wCageCName, wAgentCode_Display, wAgentCName, wUserName)
		Select ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wCustomerRid AS wCustomerRowID,
			   ct.wCashChip, ct.wNNChip, ct.wType, '' as wTypeDesc, ct.wRemark, m.wCName as wCompCName, cg.wCName as wCageCName,
			    a.wAgentCode_Display, a.wCName as wAgentCName, u.wCName as wUserName
			From cteAllChipTran ct WITH (NOLOCK)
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
			Left JOIN #TmpExcludeLineGrp grp on grp.wLineGrp IN (a.wLineGrp,a.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			Where 
				(@pType = '' Or ct.wType = @pType)
				And (@pCompNo = 0 Or ct.wCompNo = @pCompNo)
				And (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
				And (ct.wDate = @pDate) 
				And (@pShift = '' Or ct.wShift = @pShift)
				And (@pLineGrp ='' Or @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-4-28  R#30371 加上wLineGrp處理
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
		Insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
								wTypeDesc, wRemark, wCompCName, wCageCName, wAgentCode_Display, wAgentCName, wUserName)
			Select ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wCustomerRid AS wCustomerRowID,
				   ct.wAmount, 0 as wNNChip, ct.wType, (CASE WHEN ct.wType = 'F' THEN '凍卡' ELSE '' END) as wTypeDesc, 
				   ct.wRemark, m.wCName as wCompCName, cg.wCName as wCageCName, a.wAgentCode_Display, a.wCName as wAgentCName, u.wCName as wUserName
				From cteAllCapitalTran ct WITH (NOLOCK)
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
				Left JOIN #TmpExcludeLineGrp grp on grp.wLineGrp IN (a.wLineGrp,a.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
				Where 
					ct.wType = 'F'
					And (@pCompNo = 0 Or ct.wCompNo = @pCompNo)
					And (@pCageCodeIn = '' OR ct.wCageCodeIn = @pCageCodeIn)
					And (ct.wDate = @pDate) 
					And (@pShift = '' Or ct.wShift = @pShift)
					And (@pLineGrp ='' Or @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-4-28  R#30371 加上wLineGrp處理
					And grp.wLineGrp is null
	END
	------------------------------------------------------------------------------------------
	Select * from #sChipTran

	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
		DROP TABLE #sChipTran
	IF OBJECT_ID('tempdb..#TmpExcludeLineGrp') IS NOT NULL
		DROP TABLE #TmpExcludeLineGrp

END





GO
