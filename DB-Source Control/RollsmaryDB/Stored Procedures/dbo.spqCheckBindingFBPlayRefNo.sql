SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqCheckBindingFBPlayRefNo]
(
	/*
		exec spqCheckBindingFBPlayRefNo 'BTA00083', 'H'
		exec spqCheckBindingFBPlayRefNo 'BTA00083', 'H'
		exec spqCheckBindingFBPlayRefNo 'BTA00083', 'Y'
		exec spqCheckBindingFBPlayRefNo 'BTA00083', 'Y'
			Select wRefNo, wFBPlayNo, a.wAgentCode, wCurDateTime, wAmount from eCapitalTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn where t.wType ='H' And t.wFBPlayNo != '' order by t.wRefNo
			Select wRefNo, wFBPlayNo, a.wAgentCode, wCurDateTime, wAmount from eSpecialIOUTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  where t.wType ='Y' And t.wFBPlayNo != '' order by t.wRefNo
	*/
	@pFBPlayRefNo NVARCHAR(20),
	@pBindType NVARCHAR(2)		-- H- 存款Hold, I- MARKER
)
AS
BEGIN
	SET NOCOUNT ON;	
	/*
	declare @sBindList table
	(
		wRowId int identity(1,1) primary key,
		wRefNo nvarchar(20),	
		wAgentCode nvarchar(20),	
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wAmount numeric(18,4) default 0,
		wAlreadyBind nvarchar(1),		-- Y or Empty	
		------
		wFBpRefNo nvarchar(20),	
		wFBpSeqNo int,
		wFBpGameSiteName nvarchar(50),
		wFBpCapitalHKD numeric(18,4) default 0
	)
	select * from @sBindList;return;
	*/
	Create table #sBindList
    (
		wRowId int identity(1,1) primary key,
		wRefNo varchar(20),	
		wAgentCode nvarchar(20),	
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wAmount numeric(18,4) default 0,
		wAlreadyBind varchar(1),		-- Y or Empty	
		------
		wFBpRefNo varchar(20),	
		wFBpSeqNo int,
		wFBpGameSiteName nvarchar(50),
		wFBpCapitalHKD numeric(18,4) default 0
    );
	---------------------------------------------------------------------------------------------
	-- Add Already Binding
	If (@pBindType = 'H') BEGIN
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmount, 'Y' 
			From eCapitalTran t 
				Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn 
			where t.wType ='H' 
			And t.wFBPlayRefNo = @pFBPlayRefNo 
			AND t.wStatus = 'O' --如果加彩...會先還再凍..所以只取OPEN
			order by t.wRefNo
	END
	-- 可對應多張MARKER
	--ELSE IF (@pBindType = 'I') BEGIN
	--	Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
	--		Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmountHKD, 'Y' 
	--			From eIOUTran t 
	--			Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  
	--		Where Right(t.wTranType,1) ='O'
	--		And t.wFBPlayRefNo = @pFBPlayRefNo 
	--		order by t.wRefNo
	--END			
	---------------------------------------------------------------------------------------------	
	-- Add FBPlay Info
	Declare @sBase int;
	SET @sBase = 10000;
	Insert into #sBindList (wAlreadyBind, wFBpRefNo, wFBpSeqNo,  wFBpGameSiteName, wFBpCapitalHKD)
		select '', ot.wRefNo , otd.wSeqNo ,  gs.wCName as wOPGameSiteName, 
			wOpCapitalHKD = otd.wCapital * (CASE WHEN isnull(otd.wCapitalFxRate,0) = 0 THEN 1 ELSE isnull(wCapitalFxRate,0) END)
											* (CASE WHEN isnull(otd.wCustFxRate,0) = 0 THEN 1 ELSE isnull(wCustFxRate,0) END)
											/ (CASE WHEN isnull(wCapitalFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCapitalFxRateDiv,0) END)
											/ (CASE WHEN isnull(wCustFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCustFxRateDiv,0) END)
											--* otd.wMutiplyPercentage / 100
											/ @sBase
		From 
			eFBPlayTran ot
		Inner Join
			eFBPlayTranDtl otd on ot.RowID=otd.wFBPlayTranRID
		LEFT JOIN
    		vwFBPlaySite gs ON gs.wCompNo = otd.wGameSite
		Where ot.wRefNo = @pFBPlayRefNo
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END







GO
