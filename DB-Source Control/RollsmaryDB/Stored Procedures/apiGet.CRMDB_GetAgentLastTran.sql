SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CRMDB_GetAgentLastTran]
(	
	-- CRM Dashboard
	-- 10.0 Get Agent the Last change transaction -->Date Time
	-- exec [apiGet].[CRMDB_GetAgentLastTran] '1000050316'
	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 

	@pAgentCodeIn	VARCHAR(14)		-- AgentCodeIn
)
AS
BEGIN
	SET NOCOUNT ON
	--dbml
	
	--declare @sRtnList table (		
	--	wTranDesc			nvarchar(50) default(''),		
	--	wDateTime			datetime2(7) not null
	--)
	--select * from  @sRtnList
	--return
	

	CREATE TABLE #sLastTran (
		wTableName		varchar(30),
		wType			varchar(20),
		wDateTime		datetime2(7) not null
	)

	CREATE TABLE #sTranType (
		wTableName		varchar(30),		
		wType			varchar(20),	
		wTranDesc		nvarchar(50) default('')			
	)

	insert into #sTranType
		Select           'mAgent'   , '' ,  N'戶口資料'
		union all Select 'mAgentExt', '' ,  N'戶口資料'
		union all Select 'mAgentPhoto', '', N'戶口圖片'
		union all Select 'eIOUTran', 'CIO', N'公司IOU'
		union all Select 'eIOUTran', 'CIR', N'歸還公司IOU'
		union all Select 'eIOUTran', 'IO' , N'借款'
		union all Select 'eIOUTran', 'IR' , N'歸還借款'
		union all Select 'eIOUTran', 'SO' , N'股本'
		union all Select 'eIOUTran', 'SR' , N'歸還股本'		
		union all Select 'eSpecialIOUTran', 'CIO_Y', N'公司IOU - 營運' 
		union all Select 'eSpecialIOUTran', 'CIR_Y', N'歸還公司IOU - 營運' 
		union all Select 'eSpecialIOUTran', 'CWO_Y', N'客人未取 - 營運'  
		union all Select 'eSpecialIOUTran', 'CWR_Y', N'客人已取 - 營運'  
		union all Select 'eSpecialIOUTran', 'IO_Y',  N'借款 - 營運' 
		union all Select 'eSpecialIOUTran', 'IR_Y',	 N'歸還借款 - 營運' 
		union all Select 'eSpecialIOUTran', 'SO_Y',  N'股本 - 營運' 
		union all Select 'eSpecialIOUTran', 'SR_Y',  N'歸還股本 - 營運' 
		union all Select 'eSpecialIOUTran', 'TSO_Y', N'暫存 - 營運' 
		union all Select 'eSpecialIOUTran', 'TSR_Y', N'取暫存 - 營運' 
		union all Select 'eSpecialIOUTran', 'CIO_F', N'公司IOU - 海外' 
		union all Select 'eSpecialIOUTran', 'CIR_F', N'歸還公司IOU - 海外' 
		union all Select 'eSpecialIOUTran', 'CWO_F', N'客人未取 - 海外'  
		union all Select 'eSpecialIOUTran', 'CWR_F', N'客人已取 - 海外'  
		union all Select 'eSpecialIOUTran', 'IO_F',  N'借款 - 海外' 
		union all Select 'eSpecialIOUTran', 'IR_F',	 N'歸還借款 - 海外' 
		union all Select 'eSpecialIOUTran', 'SO_F',  N'股本 - 海外' 
		union all Select 'eSpecialIOUTran', 'SR_F',  N'歸還股本 - 海外' 
		union all Select 'eSpecialIOUTran', 'TSO_F', N'暫存 - 海外' 
		union all Select 'eSpecialIOUTran', 'TSR_F', N'取暫存 - 海外' 
		union all Select 'eRollTranDtl'	, '' , N'轉碼'
		union all Select 'eExpTran'		, '',  N'消費'
		union all Select 'eChipTran'	, 'CS_STORE_C_B', N'存款'
		union all Select 'eChipTran'	, 'CR_STORE_C_B', N'提款'
		union all Select 'eChipTran'	, 'CS_STORE_C_I', N'存單'
		union all Select 'eChipTran'	, 'CR_STORE_C_I', N'提單'
		union all Select 'eChipTran'	, 'CS_STORE_M_I', N'存M'
		union all Select 'eChipTran'	, 'CR_STORE_M_I', N'提M'
		union all Select 'eChipTran'	, 'CS_WIN_B'	, N'存羸'
		union all Select 'eChipTran'	, 'CR_WIN_B'	, N'取羸'
		union all Select 'eBFTran'	, 'DRINK',  N'積分'
		union all Select 'eBFTran'	, 'BFEXP',  N'欠前消費'			
		union all Select 'eCustWinLossDtl', '',  N'上下數'



	insert into #sLastTran(wTableName, wType, wDateTime)
		select Top 1 
			'mAgent', '', wUpdDt from dbo.mAgent with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null	order by wUpdDt desc
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'mAgentExt', '', wUpdDt from dbo.mAgentExt with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	insert into #sLastTran(wTableName, wType, wDateTime)	
		--select Top 1 
		--	'mAgentPhoto', '', wUpdDt from dbo.mAgentPhoto with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc	
		SELECT TOP 1 
			'mAgentPhoto','',wUpdDt FROM  RollsMary_Doc.dbo.eDocument WHERE wRefTable ='magent' AND wRefRid = @pAgentCodeIn AND  wType IN('PHOTO','ID','PASSPORT','SIGNATURE', 'APPLICATION') AND wStatus = 'A' AND wUpdDt is not null order by wUpdDt DESC
			
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eIOUTran', wTranType, wUpdDt from dbo.eIOUTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eSpecialIOUTran', wTranType+'_'+wType, wUpdDt from dbo.eSpecialIOUTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	
	;With cteAllRollTranDtl AS
	(
		Select TOP 1 RowID, wAgentCodeIn, wUpdDt from arch.vwRollTranDtl WITH (nolock) order by wUpdDt desc
		UNION ALL
		Select TOP 1 RowID, wAgentCodeIn, wUpdDt from dbo.eRollTranDtl WITH (nolock) order by wUpdDt desc
	)
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eRollTranDtl', '', wUpdDt from cteAllRollTranDtl with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eExpTran', '', wUpdDt from dbo.eExpTran  with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eChipTran', wTranType +'_'+ wStoreType +'_'+ wType, wUpdDt from dbo.eChipTran  with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eBFTran', wItemGrp, wUpdDt from dbo.eBFTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
	)
	insert into #sLastTran(wTableName, wType, wDateTime)
		select Top 1
			'eCustWinLossDtl', '', wld.wUpdDt 
			from 
				dbo.eCustWinLossTran wl with (nolock)
			inner join
				cteAllRollTran rt with (nolock) on rt.wTranNo=wl.wRollTranNo
			inner join 
				dbo.eCustWinLossDtl wld with (nolock) on wld.wCustWinLossTranRID =wl.RowID
			where
				rt.wAgentCodeIn=@pAgentCodeIn
			order by
				wld.wUpdDt desc

	--Return 
	select Top 1
		isnull(wTranDesc,'') as wTranDesc, wDateTime
	from 
		#sLastTran t
	left join 
		#sTranType mt on mt.wTableName=t.wTableName and mt.wType=t.wType
	order by 
		wDateTime desc

	IF OBJECT_ID('tempdb..#sLastTran') IS NOT NULL
		DROP TABLE  #sLastTran
	IF OBJECT_ID('tempdb..#sTranType') IS NOT NULL
		DROP TABLE  #sTranType
	
END

GO
