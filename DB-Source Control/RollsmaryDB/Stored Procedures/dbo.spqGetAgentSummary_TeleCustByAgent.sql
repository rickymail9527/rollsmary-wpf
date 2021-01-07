SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentSummary_TeleCustByAgent]
(
	/*
		exec spqGetAgentSummary_TeleCustByAgent 0, 'H','3000013387', 0, 'STORE_C','CNY', 'manila', ''
		exec spqGetAgentSummary_TeleCustByAgent 0, 'D','3000013387', '', 'STORE_C','CNY','manila', 'philip02'
		
	*/
	@pCompNo int=0,
    @pShowType varchar(10),			-- H = Summary, D=Detail	
	@pAgentCodeIn varchar(14),	
	@pCustomerRid bigint,
	@pStoreType varchar(10)='STORE_C',
	@pCurrCode	varchar(5)='HKD',
    @pLocation VARCHAR(50)='macau',
	@pLocationGrp VARCHAR(15)='mac01'

)
AS
BEGIN
	SET NOCOUNT ON;	
	Create table #RtnList(
		 wRowId int identity(1,1) primary key
		,wCompNo			INT
		,wCompCName		    NVARCHAR(30)		
		,wAgentCodeIn	    VARCHAR(14)
		,wAgentCName	    NVARCHAR(30)
		,wAgentCode_Display NVARCHAR(30)
		,wCustomerRid	    bigint
		,wTelbCustomerID    VARCHAR(30)
		,wStoreType			VARCHAR(10)
		,wCurrCode			VARCHAR(3)
		,wCashChip			NUMERIC(18,4)
		,wCashChipBal		NUMERIC(18,4)
		,wRemark			NVARCHAR(500)
		,wCurDateTime		DATETIME2(7)
		,wDepositor			NVARCHAR(30)
		,wTranType			VARCHAR(2)
		,wTranTypeDesc		NVARCHAR(10)
		,wDate				DATETIME2(7)
		,wUpdBy				BIGINT
		,wUpdByCName		NVARCHAR(30)
		,wCageCName			NVARCHAR(30)
	);
	/*
	--EDMX
	declare @sRtnList table (
		 wRowId int identity(1,1) primary key
		,wCompNo			INT
		,wCompCName		    NVARCHAR(30)		
		,wAgentCodeIn	    VARCHAR(14)
		,wAgentCName	    NVARCHAR(30)
		,wAgentCode_Display NVARCHAR(30)
		,wCustomerRid	    BIGINT
		,wTelbCustomerID    VARCHAR(30)
		,wStoreType			VARCHAR(10)
		,wCurrCode			VARCHAR(5)
		,wCashChip			NUMERIC(18,4)
		,wCashChipBal		NUMERIC(18,4)
		,wRemark			NVARCHAR(500)
		,wCurDateTime		DATETIME2(7)
		,wDepositor			NVARCHAR(30)
		,wTranType			VARCHAR(2)
		,wTranTypeDesc		NVARCHAR(10)
		,wDate				DATETIME2(7)
		,wUpdBy				BIGINT
		,wUpdByCName		NVARCHAR(30)
		,wCageCName			NVARCHAR(30)
	);

	SELECT wRowId, wCompNo,wCompCName,wAgentCodeIn	   
				,wAgentCName,wAgentCode_Display, wCustomerRid, wTelbCustomerID,wStoreType, wCurrCode,wCashChip			
				,wCashChipBal,wRemark, wCurDateTime, wDepositor, wTranType, wTranTypeDesc		
				,wDate,wUpdBy, wUpdByCName, wCageCName 
	FROM @sRtnList
	return
	*/
	if @pShowType ='H' 
	begin
		INSERT INTO #RtnList (wCompNo,wCompCName,wAgentCodeIn	   
				,wAgentCName,wAgentCode_Display, wCustomerRid, wTelbCustomerID,wStoreType, wCurrCode,wCashChip			
				,wCashChipBal,wRemark, wCurDateTime, wDepositor, wTranType, wTranTypeDesc		
				,wDate,wUpdBy, wUpdByCName, wCageCName)
		SELECT	0 as wCompNo 
				, '' as wCompCName
				, e.wAgentCodeIn
				, max(a.wCName) as wAgentCName
				, max(a.wAgentCode_Display) as wAgentCode_Display
				, e.wCustomerRid
				, max(c.wTelbCustomerID) as wTelbCustomerID						
				, '' as wStoreType 
				, e.wCurrCode 
				, 0 as wCashChip
				, sum((case when wTranType='CS' then 1 else -1 end)* wCashChip) as wCashChipBal
				, '' as wRemark
				, null as wCurDateTime
				, '' as wDepositor
				, '' as wTranType
				, '' as wTranTypeDesc
				, cast(null as datetime2(7)) as wDate	
				, '' as wUpdBy
				, '' as wUpdByCName
				, '' AS wCageCName
		FROM dbo.eCustomerChipTran e with (nolock)
		inner join dbo.mAgent a with (nolock) on a.wAgentCodeIn=e.wAgentCodeIn
		inner join dbo.mCustomer c with (nolock) on c.RowID = e.wCustomerRid
		inner join dbo.mCompany m on m.wCompNo =e.wCompNo
		where e.wType='TB' 
				and wStoreType=@pStoreType
				and (@pCurrCode='' or e.wCurrCode=@pCurrCode)
				and (@pAgentCodeIn='' or e.wAgentCodeIn =@pAgentCodeIn)
				and (isnull(@pCustomerRid,0)=0 or e.wCustomerRid=@pCustomerRid)
				and (@pLocation='' or m.wLocation = @pLocation)
				and (@pLocationGrp='' or m.wLocationGrp = @pLocationGrp)
		group by e.wAgentCodeIn, wCustomerRid , e.wCurrCode , e.wStoreType
		having sum((case when wTranType='CS' then 1 else -1 end)* wCashChip)<>0
		
	end
	else
	begin
		INSERT INTO #RtnList (wCompNo,wCompCName,wAgentCodeIn	   
				,wAgentCName,wAgentCode_Display, wCustomerRid, wTelbCustomerID,wStoreType, wCurrCode,wCashChip			
				,wCashChipBal,wRemark, wCurDateTime, wDepositor, wTranType, wTranTypeDesc		
				,wDate,wUpdBy, wUpdByCName, wCageCName)
		SELECT	e.wCompNo 
				, m.wCName as wCompCName
				, e.wAgentCodeIn
				, a.wCName as wAgentCName
				, a.wAgentCode_Display as wAgentCode_Display
				, e.wCustomerRid
				, c.wTelbCustomerID as wTelbCustomerID					
				, e.wStoreType 
				, e.wCurrCode 
				, e.wCashChip
				, (e.wTotSetAmt_Cash) as wCashChipBal
				, e.wRemark
				, e.wCurDateTime
				, c.wCustCName as wDepositor
				, e.wTranType
				, (case when e.wTranType ='CS' then N'存入' else N'提取' end) as wTranTypeDesc
				, e.wDate	
				, e.wUpdBy
				, u.wCName as wUpdByCName
				, mcg.wCName AS wCageCName
		FROM dbo.eCustomerChipTran e with (nolock)
		inner join dbo.mAgent a with (nolock) on a.wAgentCodeIn=e.wAgentCodeIn
		inner join dbo.mCustomer c with (nolock) on c.RowID = e.wCustomerRid
		inner join dbo.mCompany m on m.wCompNo=e.wCompNo
		inner join dbo.mUsr u with (nolock) on u.RowID = e.wUpdBy
		LEFT JOIN dbo.mCage mcg WITH (NOLOCK) ON mcg.wCageCodeIn = e.wCageCodeIn
		where e.wType='TB' 
				and wStoreType=@pStoreType
				and e.wCurrCode=@pCurrCode
				and (@pAgentCodeIn='' or e.wAgentCodeIn =@pAgentCodeIn)
				and (isnull(@pCustomerRid,0)=0 or e.wCustomerRid=@pCustomerRid)
				and (@pLocation='' or m.wLocation = @pLocation)
				and (@pLocationGrp='' or m.wLocationGrp = @pLocationGrp)
				and e.wTotSetAmt_Cash<>0
	end


	SELECT wRowId, wCompNo,wCompCName,wAgentCodeIn	   
				,wAgentCName,wAgentCode_Display, wCustomerRid, wTelbCustomerID,wStoreType, wCurrCode,wCashChip			
				,wCashChipBal,wRemark, wCurDateTime, wDepositor, wTranType, wTranTypeDesc		
				,wDate,wUpdBy, wUpdByCName, wCageCName 
	FROM #RtnList
	ORDER BY wTelbCustomerID

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
END
GO
