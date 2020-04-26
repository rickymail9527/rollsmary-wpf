
CREATE PROCEDURE [spq].[GetIOUPenaltyGenInfo]
(
	-- IOU Penalty Generate Information (Get Last Generate Date base on YearMth)
	/*
		exec spqGetIOUPenaltyGenInfo '201302', '', 'IOU'
		exec [spq].[GetIOUPenaltyGenInfo] '201302', '', 'Y'
	*/
	@pYearMth varchar(6),
	@pLineGrp nvarchar(10) = '',
	@pMType varchar(10)			-- IOU =Normal IOU, F=海外, Y=營運
)
AS
BEGIN
	SET NOCOUNT ON;
	Create table #sLineGrpLst
    (
        wLineGrp nvarchar(10)
    );
	----------------------------------------------------------------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @sLastGenDate datetime
	Declare @sDefaultMainCageCodeIn varchar(14)
	Declare @sInclude smallint
    SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, '')	;
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
	--SET @pLineGrp = '';
    ----------------------------------------------------------------------------------------------------------------------    
	-- Get Line Group Info
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @pLineGrp
	END	
    ----------------------------------------------------------------------------------------------------------------------
	-- Get Last Generate Date
	Select @sLastGenDate = MAX(d.wDate) 
		From eIOUPenalty i
		inner Join eIOUPenaltyDtl d on d.wPenaltyRID = i.RowID And d.wType = 'D' And d.wStatus = 'A'
		inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
		Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
	Where i.wCompNo = @sDefaultMainCompNo And i.wCageCodeIn = @sDefaultMainCageCodeIn
		And i.wYearMth = @pYearMth And i.wSystem ='Y'
		And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		And i.wMType = @pMType
	----------------------------------------------------------------------------------------------------------------------
	Select p.wYear+p.wMonth as wYearMth, p.wPeriodCodeIn, p.wStartDate, p.wEndDate, @sLastGenDate as wLastGenDate
		From mSettlePeriod p 
		Where p.wCompNo = @sDefaultMainCompNo AND p.wCageCodeIn = @sDefaultMainCageCodeIn
		And p.wYear + p.wMonth = @pYearMth

	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
END