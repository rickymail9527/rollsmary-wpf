SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetCounterChipTranV2]
(
	/*
		exec dbo.spqGetCounterChipTranV2 10, '10/28/2014', '2', 'B', '',''
		exec dbo.spqGetCounterChipTranV2 10, '02/06/2013', '2', 'B', 'V',''
		exec dbo.spqGetCounterChipTranV2 10, '10/28/2014', '3', 'B', 'ZA','HKD'
	*/
	@pCompNo INT,
	@pDate DATETIME,
	@pShift VARCHAR(2),
	@pType VARCHAR(1),		--- 'B' - 存Card (if 'B', then include埋 凍M)
	@pLineGrp NVARCHAR(10),
	@pCurrCode varchar(3)
)
AS
BEGIN
	SET NOCOUNT ON	
	Create table #sChipTran
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,        
		wDate datetime,
		wShift char(1),
		wCurDateTime datetime,
		wTranType varchar(2),
		wAgentCodeIn varchar(14),
		wDepositor nvarchar(30),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType varchar(1),
		wTypeDesc nvarchar(10),
		wRemark nvarchar(500),
		wCompCName nvarchar(30),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wUserName nvarchar(30)
    )
	CREATE TABLE #TmpExcludeLineGrp(
		wLineGrp NVARCHAR(10)
	)
	
	/*
	declare @sChipTran table
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,        
		wDate datetime,
		wShift char(1),
		wCurDateTime datetime,
		wTranType varchar(2),
		wAgentCodeIn varchar(14),
		wDepositor nvarchar(30),
		wCustomerRowID bigint,
		wCashChip NUMERIC(18,4),
		wNNChip NUMERIC(18,4),
		wType varchar(1),
		wTypeDesc nvarchar(10),
		wRemark nvarchar(500),
		wCompCName nvarchar(30),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wUserName nvarchar(30)
    )
	Select * from @sChipTran;return;
	*/
	
	--------------------------------------------------------------------------------------	
	Declare @sYearMth varchar(6)
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)
	--------------------------------------------------------------------------------------	
	SET @pDate = convert(date, @pDate);
	--- Find Period of Parameter Date
	Select @sYearMth = wYear + wMonth FROM mSettlePeriod 
		WHERE wCompNo =@pCompNo AND @pDate BETWEEN wStartDate AND wEndDate
	--- Find Exclude LineGrp
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp g 
										WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo AND 
										(g.wEffectYearMth <= @sYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @sYearMth))),'')
	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO #TmpExcludeLineGrp(wLineGrp)
			SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')
	END
--select * from #TmpExcludeLineGrp
	-------------------------------------------------------------------------------------------------
	--- 存卡
	Insert into #sChipTran (wCompNo, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
							wTypeDesc, wRemark, wCompCName, wAgentCode_Display, wAgentCName, wUserName)
		Select ct.wCompNo, ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wCustomerRid AS wCustomerRowID,
			   ct.wCashChip, ct.wNNChip, ct.wType, (CASE WHEN ct.wTranType='CS' THEN N'存入' ELSE N'提取' END) as wTypeDesc, ct.wRemark, m.wCName as wCompCName, a.wAgentCode_Display, a.wCName as wAgentCName, u.wCName as wUserName
			From eChipTran ct WITH (NOLOCK)
			LEFT JOIN
				mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			LEFT JOIN
				mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN 
				mCustomer mc on ct.wCustomerRid=mc.RowID
			Left JOIN 
				#TmpExcludeLineGrp grp on grp.wLineGrp in (a.wLineGrp,a.wViewGrp)
			Where 
				(@pType = '' Or ct.wType = @pType)
				And (@pCompNo = 0 Or ct.wCompNo = @pCompNo)
				And (ct.wDate = @pDate) 
				And (@pShift = '' Or ct.wShift = @pShift)				
				And ((@pLineGrp ='' And grp.wLineGrp is null)
						Or (@pLineGrp !='' And grp.wLineGrp is not null))
				AND (ct.wCurrCode = @pCurrCode OR @pCurrCode = '')

	--- 凍M
	IF @pType = 'B' BEGIN
		Insert into #sChipTran (wCompNo, wDate, wShift, wCurDateTime, wTranType, wAgentCodeIn, wDepositor, wCustomerRowID, wCashChip, wNNChip, wType, 
								wTypeDesc, wRemark, wCompCName, wAgentCode_Display, wAgentCName, wUserName)
			Select ct.wCompNo, ct.wDate, ct.wShift, ct.wCurDateTime, ct.wTranType, ct.wAgentCodeIn, isnull(mc.wCustCName,'') as wDepositor, ct.wCustomerRid AS wCustomerRowID,
				   ct.wAmount, 0 as wNNChip, ct.wType, (CASE WHEN ct.wType = 'F' THEN N'凍卡-' ELSE '' END)+(CASE WHEN ct.wTranType='CS' THEN N'存入' ELSE N'提取' END) as wTypeDesc, 
				   ct.wRemark, m.wCName as wCompCName, a.wAgentCode_Display, a.wCName as wAgentCName, u.wCName as wUserName
				From eCapitalTran ct WITH (NOLOCK)
				LEFT JOIN
					mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
				LEFT JOIN
					mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN
					mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
				LEFT JOIN 
					mCustomer mc on ct.wCustomerRid=mc.RowID
				Left JOIN 
					#TmpExcludeLineGrp grp on grp.wLineGrp in (a.wLineGrp,a.wViewGrp)
				Where 
					ct.wType = 'F'
					And (@pCompNo = 0 Or ct.wCompNo = @pCompNo)
					And (ct.wDate = @pDate) 
					And (@pShift = '' Or ct.wShift = @pShift)					
					And ((@pLineGrp ='' And grp.wLineGrp is null)
							Or (@pLineGrp !='' And grp.wLineGrp is not null))
					AND (ct.wCurrCode = @pCurrCode OR @pCurrCode = '')
	END
	------------------------------------------------------------------------------------------
	Select * from #sChipTran

	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
		DROP TABLE #sChipTran
	IF OBJECT_ID('tempdb..#TmpExcludeLineGrp') IS NOT NULL
		DROP TABLE #TmpExcludeLineGrp

END








GO
