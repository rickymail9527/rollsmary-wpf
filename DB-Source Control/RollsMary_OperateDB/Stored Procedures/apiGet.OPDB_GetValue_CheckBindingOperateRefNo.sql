SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetValue_CheckBindingOperateRefNo](
	/*
	版面:	罰息調整管理-->罰息調整（營運）,貸款-->營運貸款管理-->新增貸款/修改貸款/歸還貸款,
	Remark: RollsMary(GetSpecialIOUTran_ByRefNoType,GetSpecialIOUTran_ByRowId,GetSpIOUTran_BySearch)調用RollsMary_Operate的時候公用
	*/
	@pOperateRefNo VARCHAR(20),
	@pHoldAmt NUMERIC(18, 4)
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
		wOpCapitalHKD numeric(18,4) default 0,
		wCurrCode varchar(3)
    );
	Select * from @sBindList;return;
	--*/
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
		wOpCapitalHKD numeric(18,4) default 0,
		wCurrCode varchar(3)
    );
		
	---------------------------------------------------------------------------------------------	
	-- Add Operate Info
	Insert into #sBindList (wAlreadyBind, wOpRefNo, wOpSeqNo, wOpIntroducerCodeIn, wOPGameSite, wOPGameSiteName, wOpCapitalHKD, wCurrCode)
		select '', ot.wRefNo, otd.wSeqNo, otd.wIntroducer,otd.wGameSite, '' as wOPGameSiteName, 
			wOpCapitalHKD = (otd.wAmount * otd.wMutiplyPercentage / 100) - @pHoldAmt,
			otd.wSettleCurrCode
		From 
			eOperateTran ot
		Inner Join
			eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
		-- #26556 移到Mary 的db
		--LEFT JOIN
    	--	mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
		Where ot.wRefNo = @pOperateRefNo --OR 
		      --(ot.wRefNo LIKE @pOperateRefNo + '%' AND LEN(ot.wRefNo) = ISNULL(LEN(@pOperateRefNo),0) + 1 AND UPPER(SUBSTRING(ot.wRefNo,LEN(ot.wRefNo),1))>='A' AND UPPER(SUBSTRING(ot.wRefNo,LEN(ot.wRefNo),1))<='Z') --2017-07-11 營運貸款管理的營運單編號可以不填最後一個字母   --2017-07-24 因為會計要求拎走根據結算貨幣加在單號後面的R/P,所以不需要了
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END

GO
