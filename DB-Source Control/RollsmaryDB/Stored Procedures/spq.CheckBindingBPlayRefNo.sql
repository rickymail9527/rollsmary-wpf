SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckBindingBPlayRefNo]
(
	/*
		exec spqCheckBindingBPlayRefNo 'BTA00083', 'H'
		exec spqCheckBindingBPlayRefNo 'BTA00083', 'H'
		exec spqCheckBindingBPlayRefNo 'BTA00083', 'Y'
		exec spqCheckBindingBPlayRefNo 'BTA00083', 'Y'
			Select wRefNo, wBPlayNo, a.wAgentCode, wCurDateTime, wAmount from eCapitalTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn where t.wType ='H' And t.wBPlayNo != '' order by t.wRefNo
			Select wRefNo, wBPlayNo, a.wAgentCode, wCurDateTime, wAmount from eSpecialIOUTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  where t.wType ='Y' And t.wBPlayNo != '' order by t.wRefNo
	*/
	@pBPlayRefNo VARCHAR(20),
	@pBindType VARCHAR(2)		-- H- 存款Hold, I- MARKER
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
		wAlreadyBind varchar(1),		-- Y or Empty	
		------
		wBpRefNo varchar(20),	
		wBpSeqNo int,
		wBpGameSiteName nvarchar(50),
		wBpCapitalHKD numeric(18,4) default 0
	)
	select * from @sBindList;return;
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
		wBpRefNo varchar(20),	
		wBpSeqNo int,
		wBpGameSiteName nvarchar(50),
		wBpCapitalHKD numeric(18,4) default 0
    );
	---------------------------------------------------------------------------------------------
	-- Add Already Binding
	If (@pBindType = 'H') BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wRefNo, wCurDateTime, wAmount, wAgentCodeIn, wType, wBPlayRefNo, wStatus FROM dbo.eCapitalTran  AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wCurDateTime, wAmount, wAgentCodeIn, wType, wBPlayRefNo, wStatus FROM arch.vwCapitalTran AS vct WITH (nolock)
		)
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmount, 'Y' 
			From cteAllCapitalTran t 
				Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn 
			where t.wType ='H' 
			And t.wBPlayRefNo = @pBPlayRefNo 
			AND t.wStatus = 'O' --如果加彩...會先還再凍..所以只取OPEN
			order by t.wRefNo
	END
	-- 可對應多張MARKER
	--ELSE IF (@pBindType = 'I') BEGIN
		--Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
		--	Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmountHKD, 'Y' 
		--		From eIOUTran t 
		--		Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  
		--	Where Right(t.wTranType,1) ='O' 
		--	And t.wBPlayRefNo = @pBPlayRefNo 
		--	order by t.wRefNo
	--END			
	---------------------------------------------------------------------------------------------	
	-- Add BPlay Info
	Declare @sBase int;
	SET @sBase = 10000;

	WITH cteAllBPlayTran AS (
	   SELECT RowID, wRefNo FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wRefNo FROM arch.vwBPlayTran AS vbpt
	),
	cteAllBPlayTranDtl AS (
	   SELECT RowID, wSeqNo, wCapital, wCapitalFxRate, wBPlayTranRID, wGameSite, wCustFxRate, wCapitalFxRateDiv, wCustFxRateDiv 
	   FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT RowID, wSeqNo, wCapital, wCapitalFxRate, wBPlayTranRID, wGameSite, wCustFxRate, wCapitalFxRateDiv, wCustFxRateDiv 
	   FROM arch.vwBPlayTranDtl AS vbptd
	)
	Insert into #sBindList (wAlreadyBind, wBpRefNo, wBpSeqNo,  wBpGameSiteName, wBpCapitalHKD)
		select '', ot.wRefNo , otd.wSeqNo ,  gs.wCName as wOPGameSiteName, 
			wOpCapitalHKD = otd.wCapital * (CASE WHEN isnull(otd.wCapitalFxRate,0) = 0 THEN 1 ELSE isnull(wCapitalFxRate,0) END)
											* (CASE WHEN isnull(otd.wCustFxRate,0) = 0 THEN 1 ELSE isnull(wCustFxRate,0) END)
											/ (CASE WHEN isnull(wCapitalFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCapitalFxRateDiv,0) END)
											/ (CASE WHEN isnull(wCustFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCustFxRateDiv,0) END)
											--* otd.wMutiplyPercentage / 100
											/ @sBase
		From 
			cteAllBPlayTran ot
		Inner Join
			cteAllBPlayTranDtl otd on ot.RowID=otd.wBPlayTranRID
		LEFT JOIN
    		vwBPlaySite gs ON gs.wCompNo = otd.wGameSite
		Where ot.wRefNo = @pBPlayRefNo
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END



GO
