CREATE PROCEDURE [apiGet].[OP_CheckBindingOperateRefNo](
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

	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END
