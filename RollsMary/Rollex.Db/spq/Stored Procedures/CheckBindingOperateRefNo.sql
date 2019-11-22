CREATE PROCEDURE [spq].[CheckBindingOperateRefNo]
(
	/*
		exec spqCheckBindingOperateRefNo 'YTA000293', 'H'
		exec spqCheckBindingOperateRefNo 'YTA000083', 'H'
		exec spqCheckBindingOperateRefNo 'YTA000083', 'Y'
		exec spqCheckBindingOperateRefNo 'YTA000063', 'Y'
			Select wRefNo, wOperateRefNo, a.wAgentCode, wCurDateTime, wAmount from eCapitalTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn where t.wType ='H' And t.wOperateRefNo != '' order by t.wRefNo
			Select wRefNo, wOperateRefNo, a.wAgentCode, wCurDateTime, wAmount from eSpecialIOUTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  where t.wType ='Y' And t.wOperateRefNo != '' order by t.wRefNo

		版面:貸款-->營運貸款管理Dtl, 貸款-->貸款管理-->綜合借貸, 貸款-->營運貸款管理-->綜合借貸
		Remark: 這個sp會涉及到Operate 分db,修改的時候需要注意
	*/
	@pOperateRefNo VARCHAR(20),
	@pBindType VARCHAR(2)		-- H- 存款Hold, Y- 營運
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
	-- Add Already Binding
	If (@pBindType = 'H') BEGIN
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmount, 'Y' 
			From eCapitalTran t 
				Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn 
			where t.wType ='H' And t.wOperateRefNo = @pOperateRefNo order by t.wRefNo
	END
	ELSE IF (@pBindType = 'Y') BEGIN
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmountHKD, 'Y' 
				From eSpecialIOUTran t 
				Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  
			Where t.wType ='Y' And t.wOperateRefNo = @pOperateRefNo order by t.wRefNo
	END

	---------------------------------------------------------------------------------------------	
	-- Add Operate Info
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();
	IF(ISNULL(@sOpNewDbFlow,'') <> 'Y') BEGIN	
		Declare @sBase int;
		SET @sBase = 10000;
		Insert into #sBindList (wAlreadyBind, wOpRefNo, wOpSeqNo, wOpIntroducerCodeIn, wOPGameSiteName, wOpCapitalHKD)
			select '', ot.wRefNo, otd.wSeqNo, otd.wIntroducer, lu.wTitle as wOPGameSiteName, 
				wOpCapitalHKD = otd.wCapital * otd.wMutiplyPercentage / 100
				--wOpCapitalHKD = otd.wCapital * (CASE WHEN isnull(otd.wCapitalFxRate,0) = 0 THEN 1 ELSE isnull(wCapitalFxRate,0) END)
				--								* (CASE WHEN isnull(otd.wCustFxRate,0) = 0 THEN 1 ELSE isnull(wCustFxRate,0) END)
				--								/ (CASE WHEN isnull(wCapitalFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCapitalFxRateDiv,0) END)
				--								/ (CASE WHEN isnull(wCustFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCustFxRateDiv,0) END)
				--								* otd.wMutiplyPercentage / 100
				--								/ @sBase
			From 
				eOperateTran ot
			Inner Join
				eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
			LEFT JOIN
    			mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
			Where ot.wRefNo = @pOperateRefNo
	END
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END
GO