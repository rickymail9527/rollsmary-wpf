
CREATE PROCEDURE [apiGet].[OPDB_GetValue_CheckBindingOperateRefNo](
	/*
	版面:	罰息調整管理-->罰息調整（營運）,貸款-->營運貸款管理-->新增貸款/修改貸款/歸還貸款,
	Remark: RollsMary(GetSpecialIOUTran_ByRefNoType,GetSpecialIOUTran_ByRowId,GetSpIOUTran_BySearch)調用RollsMary_Operate的時候公用
	*/
	@pOperateRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;	
	/*
	declare @sBindList table
    (
		wRowId int identity(1,1) primary key,
		wRefNo varchar(20),	
		wAgentCode nvarchar(20),	
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wAmount numeric(18,4) default 0,
		wAlreadyBind nvarchar(1),		-- Y or Empty	
		------
		wOpRefNo varchar(20),	
		wOpSeqNo int,
		wOpIntroducerCodeIn varchar(14),
		wOPGameSite varchar(30),
		wOPGameSiteName nvarchar(50),
		wOpCapitalHKD numeric(18,4) default 0
    );
	Select * from @sBindList;return;
	*/
	CREATE table #sBindList
    (
		wRowId int identity(1,1) primary key,
		wRefNo varchar(20),	
		wAgentCode nvarchar(20),	
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wAmount numeric(18,4) default 0,
		wAlreadyBind varchar(1),		-- Y or Empty	
		------
		wOpRefNo varchar(20),	
		wOpSeqNo int,
		wOpIntroducerCodeIn varchar(14),
		wOPGameSite varchar(30),
		wOPGameSiteName nvarchar(50),
		wOpCapitalHKD numeric(18,4) default 0
    );
		
	---------------------------------------------------------------------------------------------	
	-- Add Operate Info
	Insert into #sBindList (wAlreadyBind, wOpRefNo, wOpSeqNo, wOpIntroducerCodeIn, wOPGameSite, wOPGameSiteName, wOpCapitalHKD)
		select '', ot.wRefNo, otd.wSeqNo, otd.wIntroducer,otd.wGameSite, '' as wOPGameSiteName, 
			wOpCapitalHKD = otd.wCapital * otd.wMutiplyPercentage / 100
		From 
			eOperateTran ot
		Inner Join
			eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
		-- #26556 移到Mary 的db
		--LEFT JOIN
    	--	mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
		Where ot.wRefNo = @pOperateRefNo
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END