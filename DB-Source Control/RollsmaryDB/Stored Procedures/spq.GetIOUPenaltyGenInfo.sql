SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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
	Select @sDefaultMainCageCodeIn = wCageCodeIn from dbo.mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUPenalty VARCHAR(1);

	SET @sTable = 'eIOUPenalty';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUPenalty OUTPUT;

	;With cteAllIOUPenalty AS 
     (
	   SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wYearMth, wSystem, wMType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wYearMth, wSystem, wMType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK) WHERE @sUseArcheIOUPenalty = 'Y'
     ),
	cteAllIOUPenaltyDtl AS (
	  SELECT RowID, wDate, wPenaltyRID, wType, wStatus FROM dbo.eIOUPenaltyDtl AS eipd WITH (NOLOCK)
	  UNION ALL
	  SELECT RowID, wDate, wPenaltyRID, wType, wStatus FROM arch.vwIOUPenaltyDtl AS vipd WITH (NOLOCK) WHERE @sUseArcheIOUPenalty = 'Y'
     )
	Select @sLastGenDate = MAX(d.wDate) 
		From cteAllIOUPenalty i
		inner Join cteAllIOUPenaltyDtl d on d.wPenaltyRID = i.RowID And d.wType = 'D' And d.wStatus = 'A'
		inner Join dbo.mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
		Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
	Where i.wCompNo = @sDefaultMainCompNo And i.wCageCodeIn = @sDefaultMainCageCodeIn
		And i.wYearMth = @pYearMth And i.wSystem ='Y'
		And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		And i.wMType = @pMType
	----------------------------------------------------------------------------------------------------------------------
	Select p.wYear+p.wMonth as wYearMth, p.wPeriodCodeIn, p.wStartDate, p.wEndDate, @sLastGenDate as wLastGenDate
		From dbo.mSettlePeriod p 
		Where p.wCompNo = @sDefaultMainCompNo AND p.wCageCodeIn = @sDefaultMainCageCodeIn
		And p.wYear + p.wMonth = @pYearMth

	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
END
GO
