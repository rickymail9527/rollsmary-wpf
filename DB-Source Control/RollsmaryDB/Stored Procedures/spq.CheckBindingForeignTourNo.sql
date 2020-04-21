SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckBindingForeignTourNo]
(
	/*
		exec spqCheckBindingForeignTourNo 'FR000025#', 'H'
		exec spqCheckBindingForeignTourNo 'FR000025#', 'H'
		exec spqCheckBindingForeignTourNo 'FR000025#', 'Y'
		exec spqCheckBindingForeignTourNo 'FR000025#', 'Y'
			Select wRefNo, wForeignTourNo, a.wAgentCode, wCurDateTime, wAmount from eCapitalTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn where t.wType ='H' And t.wForeignTourNo != '' order by t.wRefNo
			Select wRefNo, wForeignTourNo, a.wAgentCode, wCurDateTime, wAmount from eSpecialIOUTran t left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  where t.wType ='Y' And t.wForeignTourNo != '' order by t.wRefNo
	*/
	@pForeignTourNo VARCHAR(20),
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
		wAlreadyBind varchar(1),		-- Y or Empty	
		------
		wFoRefNo varchar(20),	
		wFoSeqNo int,
		wFoGameSiteName nvarchar(50),
		wFoCapitalHKD numeric(18,4) default 0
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
		wFoRefNo varchar(20),	
		wFoSeqNo int,
		wFoGameSiteName nvarchar(50),
		wFoCapitalHKD numeric(18,4) default 0
    );

	---------------------------------------------------------------------------------------------
	-- Add Already Binding
	If (@pBindType = 'H') BEGIN
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wRefNo, wCurDateTime, wAmount, wType, wAgentCodeIn, wForeignTourNo FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wCurDateTime, wAmount, wType, wAgentCodeIn, wForeignTourNo FROM arch.vwCapitalTran AS vct WITH (nolock)
		)
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmount, 'Y' 
			From cteAllCapitalTran t 
				Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn 
			where t.wType ='H' And t.wForeignTourNo = @pForeignTourNo order by t.wRefNo
	END
	ELSE IF (@pBindType = 'Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wRefNo, wCurDateTime, wAmountHKD, wAgentCodeIn, wType, wForeignTourNo FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wRefNo, wCurDateTime, wAmountHKD, wAgentCodeIn, wType, wForeignTourNo FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		Insert into #sBindList (wRefNo, wAgentCode, wAgentCodeIn, wCurDateTime, wAmount, wAlreadyBind)
			Select t.wRefNo, a.wAgentCode, a.wAgentCodeIn, t.wCurDateTime, t.wAmountHKD, 'Y' 
				From cteAllSpecialIOUTran t 
				Left join mAgent a on a.wAgentCodeIn=t.wAgentCodeIn  
			Where t.wType ='Y' And t.wForeignTourNo = @pForeignTourNo order by t.wRefNo
	END			
	---------------------------------------------------------------------------------------------	
	-- Add Foreign Info
	Declare @sBase int;
	SET @sBase = 10000;

	WITH cteAllForeignTran AS (
	   SELECT RowID, wForeignTourNo FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT RowID, wForeignTourNo FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranDtl AS (
	   SELECT wSeqNo, wCapital, wCapitalFxRate, wCustFxRate, wCapitalFxRateDiv, wCustFxRateDiv, wForeignTranRID, wGameSite FROM dbo.eForeignTranDtl AS eftd
	   UNION ALL
	   SELECT wSeqNo, wCapital, wCapitalFxRate, wCustFxRate, wCapitalFxRateDiv, wCustFxRateDiv, wForeignTranRID, wGameSite FROM arch.vwForeignTranDtl AS vftd
	)
	Insert into #sBindList (wAlreadyBind, wFoRefNo, wFoSeqNo,  wFoGameSiteName, wFoCapitalHKD)
		select '', ot.wForeignTourNo as wRefNo, MAX(otd.wSeqNo) as wSeqNo,  lu.wTitle as wOPGameSiteName, 
			wOpCapitalHKD = SUM(otd.wCapital * (CASE WHEN isnull(otd.wCapitalFxRate,0) = 0 THEN 1 ELSE isnull(wCapitalFxRate,0) END)
											* (CASE WHEN isnull(otd.wCustFxRate,0) = 0 THEN 1 ELSE isnull(wCustFxRate,0) END)
											/ (CASE WHEN isnull(wCapitalFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCapitalFxRateDiv,0) END)
											/ (CASE WHEN isnull(wCustFxRateDiv,0) = 0 THEN 1 ELSE isnull(wCustFxRateDiv,0) END)
											--* otd.wMutiplyPercentage / 100
											/ @sBase)
		From 
			cteAllForeignTran ot
		Inner Join
			cteAllForeignTranDtl otd on ot.RowID=otd.wForeignTranRID
		LEFT JOIN
    		mLookup lu ON lu.wType = 'F_GAMESITE' AND lu.wCode = otd.wGameSite
		Where ot.wForeignTourNo = @pForeignTourNo
		group by ot.wForeignTourNo,lu.wTitle
	---------------------------------------------------------------------------------------------
	Select * From #sBindList
	---------------------------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sbindlist') IS NOT NULL
		DROP TABLE #sbindlist
	
	RETURN

END



GO
