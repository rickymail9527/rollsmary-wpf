SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[CRMDB_GetAgentLastTran]
(	
	-- CRM Dashboard
	-- 10.0 Get Agent the Last change transaction -->Date Time
	--
	-- exec [apiGet].[CRMDB_GetAgentLastTran] '1000010180'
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
			'mAgent', '', wUpdDt from RollsMary.dbo.mAgent with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null	order by wUpdDt desc
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'mAgentExt', '', wUpdDt from RollsMary.dbo.mAgentExt with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	insert into #sLastTran(wTableName, wType, wDateTime)	
		--select Top 1 
		--	'mAgentPhoto', '', wUpdDt from RollsMary.dbo.mAgentPhoto with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc	
		SELECT TOP 1 
			'mAgentPhoto','',wUpdDt FROM  RollsMary_Doc.dbo.eDocument WHERE wRefTable ='magent' AND wRefRid = @pAgentCodeIn AND wType IN('PHOTO','ID','PASSPORT','SIGNATURE', 'APPLICATION') AND wStatus = 'A' AND wUpdDt is not null order by wUpdDt DESC
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eIOUTran', wTranType, wUpdDt from RollsMary.dbo.eIOUTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	
	insert into #sLastTran(wTableName, wType, wDateTime)	
		select Top 1 
			'eSpecialIOUTran', wTranType+'_'+wType, wUpdDt from RollsMary.dbo.eSpecialIOUTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wUpdDt is not null order by wUpdDt desc
	
	;With cteAllRollTranDtl AS
	(
		Select TOP 1 RowID, wAgentCodeIn, wUpdDt from RollsMary.arch.vwRollTranDtl WITH (nolock) order by wUpdDt desc
		UNION ALL
		Select TOP 1 RowID, wAgentCodeIn, wUpdDt from RollsMary.dbo.eRollTranDtl WITH (nolock) order by wUpdDt desc
	)
	INSERT INTO #sLastTran(wTableName, wType, wDateTime)	
		SELECT TOP 1 
			'eRollTranDtl', '', wUpdDt FROM cteAllRollTranDtl WITH (NOLOCK) WHERE wAgentCodeIn=@pAgentCodeIn AND wUpdDt IS NOT NULL ORDER BY wUpdDt DESC
	
	INSERT INTO #sLastTran(wTableName, wType, wDateTime)	
		SELECT TOP 1 
			'eExpTran', '', wUpdDt FROM RollsMary.dbo.eExpTran  WITH (NOLOCK) WHERE wAgentCodeIn=@pAgentCodeIn AND wUpdDt IS NOT NULL ORDER BY wUpdDt DESC
	
	INSERT INTO #sLastTran(wTableName, wType, wDateTime)	
		SELECT TOP 1 
			'eChipTran', wTranType +'_'+ wStoreType +'_'+ wType, wUpdDt FROM RollsMary.dbo.eChipTran  WITH (NOLOCK) WHERE wAgentCodeIn=@pAgentCodeIn AND wUpdDt IS NOT NULL ORDER BY wUpdDt DESC
	INSERT INTO #sLastTran(wTableName, wType, wDateTime)	
		SELECT TOP 1 
			'eBFTran', wItemGrp, wUpdDt FROM RollsMary.dbo.eBFTran WITH (NOLOCK) WHERE wAgentCodeIn=@pAgentCodeIn AND wUpdDt IS NOT NULL ORDER BY wUpdDt DESC
	;WITH cteAllRollTran AS
	(
		SELECT RowID, wAgentCodeIn, wTranNo FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranNo FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
	)
	INSERT INTO #sLastTran(wTableName, wType, wDateTime)
		SELECT TOP 1
			'eCustWinLossDtl', '', ptr.UpdDT AS wUpdDt 
			FROM 
				dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN
				cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=pt.RollTranNo AND rt.wAgentCodeIn=@pAgentCodeIn
			INNER JOIN 
			dbo.PitTranRoll ptr WITH (NOLOCK) ON ptr.PitTranRID =pt.RowID				
			--RollsMary.dbo.eCustWinLossDtl wld WITH (NOLOCK) ON wld.wCustWinLossTranRID =pt.RowID						
			ORDER BY
				ptr.UpdDt DESC

	--Return 
	SELECT TOP 1
		ISNULL(wTranDesc,'') AS wTranDesc, wDateTime
	FROM 
		#sLastTran t
	LEFT JOIN 
		#sTranType mt ON mt.wTableName=t.wTableName AND mt.wType=t.wType
	ORDER BY 
		wDateTime DESC

	IF OBJECT_ID('tempdb..#sLastTran') IS NOT NULL
		DROP TABLE  #sLastTran
	IF OBJECT_ID('tempdb..#sTranType') IS NOT NULL
		DROP TABLE  #sTranType
	
END



GO
