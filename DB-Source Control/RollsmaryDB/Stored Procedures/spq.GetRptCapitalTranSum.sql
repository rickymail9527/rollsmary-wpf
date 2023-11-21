SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	存碼現況總數表
*/
CREATE PROCEDURE [spq].[GetRptCapitalTranSum]
(
	-- exec spqGetRptChipTranSum 10, '', '12/14/2012', 'I', ''
	@pCompNo		AS	INT,
	@pAgentCode	AS  NVARCHAR(20),
	@pTDate			AS  DATETIME,
	@pIBType		AS	VARCHAR(5),
	@pLineGrp nvarchar(10),
    @pIsInternal	AS  VARCHAR(1) = 'N' --'Y' or 'N'
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000

    --- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	
	--DECLARE @exAgentList TABLE
	create table #exAgentList (rAgentCodeIn varchar(14))
	INSERT INTO #exAgentList(rAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn);
	
	if @pIBType = 'M' begin
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wCompNo, wAgentCodeIn, wAmount, wCurDateTime, wTranType, wType, wStatus, wIsInternal 
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wAgentCodeIn, wAmount, wCurDateTime, wTranType, wType, wStatus, wIsInternal  
			FROM arch.vwCapitalTran AS vct WITH (nolock)
		),
		CapitalSum as (
			select ct.wCompNo, ct.wAgentCodeIn, 
				sum((isnull(ct.wAmount,0)))/@sAmtUnit as wTranAmt
			FROM cteAllCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				and ct.wTranType = 'CS'
				AND	ct.wType = @pIBType
				and ct.wStatus = 'O'
				and ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
			GROUP BY ct.wCompNo, ct.wAgentCodeIn
			)
		SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, cs.wTranAmt,
				a.wAgentCode, a.wCName as wAgentName, c.wCName as wCompName
			FROM CapitalSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
			WHERE (a.wType in ('Agent','STORE','STOREC'))
				AND (@pAgentCode ='' OR a.wAgentCode = @pAgentCode)
				AND	((@pLineGrp = '' and cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList))
					 OR a.wLineGrp = @pLineGrp)
				--AND NOT (@pLineGrp = '' AND cs.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
				AND round(cs.wTranAmt,6) <> 0
			Order by a.wAgentCode
	end
	else begin
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wCompNo, wAgentCodeIn, wTranType, wAmount, wIsInternal, wType, wCurDateTime 
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wAgentCodeIn, wTranType, wAmount, wIsInternal, wType, wCurDateTime  
			FROM arch.vwCapitalTran AS vct WITH (nolock)
		),
		CapitalSum as (
			select ct.wCompNo, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt
			FROM cteAllCapitalTran ct
			WHERE (@pCompNo = 0 or ct.wCompNo = @pCompNo)
				AND	ct.wCurDateTime <= @pTDate
				AND	ct.wType = @pIBType
				AND ct.wIsInternal = (case when @pIsInternal = 'Y' then ct.wIsInternal else @pIsInternal end)
			GROUP BY ct.wCompNo, ct.wAgentCodeIn
			)
		SELECT cs.wCompNo, cs.wAgentCodeIn, @pIBType as wType, cs.wTranAmt,
				a.wAgentCode, a.wCName as wAgentName, c.wCName as wCompName
			FROM CapitalSum cs
				left join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				inner join mCompany c on c.wCompNo = cs.wCompNo
			WHERE (a.wType in ('Agent','STORE','STOREC'))
				AND (@pAgentCode ='' OR a.wAgentCode = @pAgentCode)
				AND	((@pLineGrp = '' and cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList ))
					 OR a.wLineGrp = @pLineGrp)
				AND round(cs.wTranAmt,6) <> 0
			Order by a.wAgentCode
	end
	--SELECT t.wCompNo, t.wAgentCodeIn, t.wType, (t.wTranAmt/@sAmtUnit) as wTranAmt,
	--		a.wAgentCode, a.wCName as wAgentName, c.wCName as wCompName
	--FROM @taChipTran t
	--	inner join mAgent a on t.wAgentCodeIn = a.wAgentCodeIn
	--	inner join mCompany c on c.wCompNo = t.wCompNo
	--Where wTranAmt <> 0
	--Order by a.wAgentCode

	IF OBJECT_ID('tempdb..#exAgentList') IS NOT NULL
		DROP TABLE #exAgentList
	
END

GO
