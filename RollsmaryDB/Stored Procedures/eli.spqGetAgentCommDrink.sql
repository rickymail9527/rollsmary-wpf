SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [eli].[spqGetAgentCommDrink]
(
	/*
		Declare @sXML xml
		exec [eli].[spqGetAgentCommDrink] 0, '201302', '1000010180', @sXML output
		select @sXML
	*/	
	@pCompNo int,
	@pYearMth nvarchar(8),
	@pAgentCodeIn varchar(18),
	@pXmlData xml OUTPUT 
)
AS
BEGIN
	SET NOCOUNT ON;	
    Create table #sCommRtnList 
    (	
		wCompNo int,
		wAgentCode nvarchar(20),
    	wAgentCodeIn varchar(18),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0
    );
    --------------------------------------------------------------------------------------			
    Declare @sYear nvarchar(4), @sMonth nvarchar(2), @sDefaultMainCompNo int
    Declare @sPrvYearMth nvarchar(6), @sPrvMthEndExist nvarchar(1), @sLineGrp nvarchar(10)
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	
	--------------------------------------------------------------------------------------------------------------------------------
	Insert into #sCommRtnList
		EXEC dbo.spqGetAgentCommDrink 0, @pYearMth, @pAgentCodeIn, '', 'Y', 'N', 'N', '', ''
	--------------------------------------------------------------------------------------------------------------------------------		
	SET @pXmlData = (SELECT wCompNo, wAgentCode, wAgentCodeIn, isnull(wComm,0) as wComm, (isnull(wBFDrinkShare,0) + isnull(wDrinkShare,0)) as wDrinkShare_Current, 
			(isnull(wBFDrinkNonShare,0) + isnull(wDrinkNonShare,0)) as wDrinkNonShare_Current 
		From #sCommRtnList
		FOR XML RAW('Item'), TYPE);

	IF OBJECT_ID('tempdb..#sCommRtnList') IS NOT NULL
		DROP TABLE #sCommRtnList
	
END




GO
