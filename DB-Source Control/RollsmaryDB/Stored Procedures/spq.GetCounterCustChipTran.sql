SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterCustChipTran]
	/*
		exec spq.GetCounterCustChipTran 10, '10/28/2014', '2', 'TB', '','HKD'
		exec spq.GetCounterCustChipTran 10, '02/06/2013', '2', 'TB', 'V',''
		exec spq.GetCounterCustChipTran 10, '10/28/2014', '3', 'TB', 'ZA','CNY'
	*/
	@pCompNo INT,
	@pCageCodeIn Varchar(14),
	@pDate DATETIME,
	@pShift VARCHAR(2),
	@pType VARCHAR(10),		--- 'TB' - 電投客人存Card
	@pLineGrp NVARCHAR(10),
	@pCurrCode VARCHAR(3)
AS
BEGIN
	SET NOCOUNT ON	
	/*
	declare @sCustChipTran table
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,   
		wCageCodeIn Varchar(14),     
		wDate datetime,
		wShift char(1),
		wCurDateTime datetime,
		wTranType varchar(2),
		wAgentCodeIn varchar(14),
		wDepositor nvarchar(30),
		wTelbCustomerID varchar(25),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType varchar(2),
		wTypeDesc nvarchar(10),
		wRemark nvarchar(500),
		wCompCName nvarchar(30),
		wCageCName nvarchar(30),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wUserName nvarchar(30)
    )
	Select * from @sCustChipTran;return;
	*/
	

	Create table #sCustChipTran
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,   
		wCageCodeIn Varchar(14),
		wDate datetime,
		wShift char(1),
		wCurDateTime datetime,
		wTranType varchar(2),
		wAgentCodeIn varchar(14),
		wDepositor nvarchar(30),
		wTelbCustomerID varchar(25),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType varchar(2),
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
			@sUseArcheCustomerChipTran VARCHAR(1);

	SET @sTable = 'eCustomerChipTran';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustomerChipTran OUTPUT;
							
	;WITH cteAllCustomerChipTran AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType,
		wCustomerRid, wUpdBy, wCurrCode, wRemark
		FROM dbo.eCustomerChipTran AS ecct
		UNION
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wCashChip, wNNChip, wType,
		wCustomerRid, wUpdBy, wCurrCode, wRemark 
		FROM arch.vwCustomerChipTran AS vcct WHERE @sUseArcheCustomerChipTran = 'Y'
	)
	Insert into #sCustChipTran (wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wTelbCustomerID, wCustomerRowID, wCashChip, wNNChip, wType, 
							wTypeDesc, wRemark, wCompCName, wCageCName, wAgentCode_Display, wAgentCName, wUserName)
		Select ecct.wCompNo, ecct.wCageCodeIn, ecct.wDate, ecct.wShift, ecct.wCurDateTime, ecct.wTranType, ecct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, wTelbCustomerID, ecct.wCustomerRid AS wCustomerRowID,
			   ecct.wCashChip, ecct.wNNChip, ecct.wType, (CASE WHEN ecct.wTranType='CS' THEN N'存入' ELSE N'提取' END) as wTypeDesc, ecct.wRemark, 
			   m.wCName as wCompCName, cg.wCName as wCageCName, a.wAgentCode_Display, a.wCName as wAgentCName, u.wCName as wUserName
			From cteAllCustomerChipTran ecct WITH (NOLOCK)
			INNER JOIN 
				mCustomer mc on ecct.wCustomerRid = mc.RowID
			LEFT JOIN
				mCompany m WITH (NOLOCK) ON m.wCompNo = ecct.wCompNo
			LEFT JOIN
				mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ecct.wCageCodeIn
			LEFT JOIN
				mAgent a WITH (NOLOCK) ON ecct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				mUsr u WITH (NOLOCK) ON ecct.wUpdBy = u.RowID
			Left JOIN 
				#TmpExcludeLineGrp grp on grp.wLineGrp in (a.wLineGrp,a.wViewGrp)
			Where 
				(@pType = '' Or ecct.wType = @pType)
				And (@pCompNo = 0 Or ecct.wCompNo = @pCompNo)
				And (@pCageCodeIn = '' OR ecct.wCageCodeIn = @pCageCodeIn)
				And (ecct.wDate = @pDate) 
				And (@pShift = '' Or ecct.wShift = @pShift)				
				And ((@pLineGrp ='' And grp.wLineGrp is null)
						Or (@pLineGrp !='' And grp.wLineGrp is not null))
				AND (ecct.wCurrCode = @pCurrCode OR @pCurrCode = '')
	------------------------------------------------------------------------------------------
	Select * from #sCustChipTran
	ORDER BY wCurDateTime DESC

	IF OBJECT_ID('tempdb..#sCustChipTran') IS NOT NULL
		DROP TABLE #sCustChipTran
	IF OBJECT_ID('tempdb..#TmpExcludeLineGrp') IS NOT NULL
		DROP TABLE #TmpExcludeLineGrp

END
GO
