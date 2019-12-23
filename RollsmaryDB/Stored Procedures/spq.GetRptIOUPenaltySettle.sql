SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptIOUPenaltySettle]
(
	/*
		exec spqGetIOUPenaltySettle 0, null, null, '', ''
		exec spqGetIOUPenaltySettle 10, '01/31/2013 01:00', '06/01/2013 08:20', '', 'B'
	*/
	@pLocation VARCHAR(50)='macau',
	@pLocationGrp varchar(15)='mac01',
    @pCompNo int = 0,
	@pFromDate	DATETIME = NULL,
	@pToDate	DATETIME = NULL,
	@pAgentCodeIn varchar(14) = '',
	@pLineGrp nvarchar(10) = '',
	@pMType varchar(10)			-- IOU =Normal IOU, F=海外, Y=營運
)
AS
BEGIN
	SET NOCOUNT ON

	--------------------------------------------------------------------------------------
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	-- Get Line Group Info
	Declare @sInclude smallint, @sYearMth varchar(6)
	Declare @sCutOffDate Datetime, @sBase int
	---
	IF (@pToDate is null OR @pToDate='')
	BEGIN
		SET @sYearMth = SUBSTRING(convert(varchar(11),getDate(),112), 1, 6)
	END
	ELSE
	BEGIN
		SET @sYearMth = SUBSTRING(convert(varchar(11),@pToDate,112), 1, 6)
	END

	Set @sCutOffDate = CONVERT(date, GETDATE());
	SET @sBase = 10000;
	--------------------------------------------------------------------------------------
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
 --select * from @sLineGrpLst	
/********************/
	------- SHR_MODE ---------------------------------------------------------------------
	--DECLARE @sTmpLevelList TABLE
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14)
	)    
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y') vs 
				Left Join dbo.mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
			Group By vs.wAgentCodeIn
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList Select @pAgentCodeIn as wAgentCodeIn
	END

	-- SELECT * FROM #sTmpLevelList
	--select wAgentCodeIn From dbo.fnGetLevelListWithFilter(null, '201307', 'N', 'N', '', '', 0, 'N') GROUP by wAgentCodeIn
	--------------------------------------------------------------------------------------

	--SELECT c.wCName AS wCompanyCName, p.wDate AS wDate, a.wAgentCode AS wAgentCode, a.wCName AS wAgentCName, p.wRefNo, p.wYearMth, p.wSystem,
	--  p.wInAmt AS wPenaltyAmt, p.wShift, p.wCurDateTime,
	--  p.wRemark AS wRemark, s.wSettleRID AS wSettleID, p.wDate as wSettleDate, s.wAmount AS wSettleAmount

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUPenalty VARCHAR(1);


		SET @sTable = 'eIOUPenalty';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchIOUPenalty OUTPUT;	--varchar(1)


	;WITH cteAllIOUPenalty AS 
     (
		SELECT RowID, wRefNo, wYearMth, wDate, wShift, wCurDateTime, wOutAmt, wRemark, wCurrCode, wAgentCodeIn, wActionType, wMType, wCompNo FROM dbo.eIOUPenalty AS eip
		UNION ALL
		SELECT RowID, wRefNo, wYearMth, wDate, wShift, wCurDateTime, wOutAmt, wRemark, wCurrCode, wAgentCodeIn, wActionType, wMType, wCompNo FROM arch.vwIOUPenalty AS vip WHERE @sUseArchIOUPenalty = 'Y'
     ),
	cteAllIOUPenaltySettle AS (
	  SELECT wAmount, wSettleRID, wPenaltyRID, wCompNo, wUpdBy FROM dbo.eIOUPenaltySettle AS eips
	  UNION ALL
	  SELECT wAmount, wSettleRID, wPenaltyRID, wCompNo, wUpdBy FROM arch.vwIOUPenaltySettle AS vips WHERE @sUseArchIOUPenalty = 'Y'
     )
	SELECT p.RowID as wSettleRID, c.wCName AS wCompanyCName, p.wDate AS wDate, p.wShift, p.wCurDateTime, a.wAgentCode AS wAgentCode, a.wCName AS wAgentCName, p.wOutAmt as wOutAmt, p.wRemark,
		   p2.wRefNo, p2.wYearMth, s.wAmount as wAmtDtl, s.wSettleRID AS wSettleID, u.wCName as wUpdUser, a.wAgentCode_Display AS wAgentCode_Display, p.wCurrCode
	FROM cteAllIOUPenaltySettle AS s
		INNER JOIN cteAllIOUPenalty AS p ON p.RowID = s.wSettleRID
		INNER JOIN cteAllIOUPenalty AS p2 ON p2.RowID = s.wPenaltyRID
		LEFT JOIN dbo.mCompany AS c ON s.wCompNo = c.wCompNo
		LEFT JOIN dbo.mAgent AS a ON p.wAgentCodeIn = a.wAgentCodeIn
		left join dbo.mUsr as u on u.RowID=s.wUpdBy
		Left Join @sLineGrpLst g on g.wLineGrp = a.wLineGrp
	WHERE p2.wActionType = ''
		AND (@pCompNo = 0 or s.wCompNo=@pCompNo)
		AND (@pFromDate is null or p.wCurDateTime>=@pFromDate)
		AND (@pToDate is null or p.wCurDateTime<=@pToDate)
		--AND (@pAgentCodeIn='' or a.wAgentCodeIn=@pAgentCodeIn)
		And (@pAgentCodeIn = '' or a.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
		And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		And p.wMType = @pMType
		And p2.wMType = @pMType
		And (@pLocation='' or c.wLocation = @pLocation)
		And (@pLocationGrp='' or c.wLocationGrp = @pLocationGrp)
	Order by a.wSort1, a.wSort2, a.wSort3, p.wCompNo, p.wCurDateTime, p.wDate, p.wShift, p.RowID, p2.wRefNo, wYearMth;

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END
GO
