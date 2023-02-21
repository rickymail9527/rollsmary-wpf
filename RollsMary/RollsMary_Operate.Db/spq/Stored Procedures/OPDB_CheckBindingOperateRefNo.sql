CREATE PROCEDURE [spq].[OPDB_CheckBindingOperateRefNo](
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
		wOPGameSiteName nvarchar(50),
		wOpCapitalHKD numeric(18,4) default 0
    );
		
	---------------------------------------------------------------------------------------------	
	-- Add Operate Info
	Insert into #sBindList (wAlreadyBind, wOpRefNo, wOpSeqNo, wOpIntroducerCodeIn, wOPGameSiteName, wOpCapitalHKD)
		select '', ot.wRefNo, otd.wSeqNo, otd.wIntroducer, lu.wTitle as wOPGameSiteName, 
			wOpCapitalHKD = otd.wCapital * otd.wMutiplyPercentage / 100
		From 
			eOperateTran ot
		Inner Join
			eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
		LEFT JOIN
    		mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
		Where ot.wRefNo = @pOperateRefNo
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END
