SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	存碼現況總數表
*/
CREATE PROCEDURE [dbo].[spqGetRptCapitalTranSum]
(
	-- exec spqGetRptCapitalTranSum 0, '', '02/02/2016', 'B', ''
	@pCompNo		AS	INT,
	@pAgentCode	AS  NVARCHAR(20),
	@pTDate			AS  DATETIME,
	@pIBType		AS	VARCHAR(5),
	@pLineGrp 		AS 	nvarchar(10),
    @pIsInternal	AS  VARCHAR(1) = 'N' --'Y' or 'N'
)
AS
BEGIN

	SET NOCOUNT ON
	DECLARE @sAmtUnit int = 10000
    
	--declare  @taChipTran Table
  --  create table #taChipTran 
  --  (
  --  	--wRowID				BIGINT IDENTITY (1, 1) NOT NULL,
		--wCompNo				INT NOT NULL,
		--wAgentCodeIn varchar(14) NOT NULL,
		--wAgentName			NVARCHAR(30),
		--wCompName			NVARCHAR(30),
		--wType				NVARCHAR(2)	NULL DEFAULT '',
		--wTranAmt			NUMERIC(18,4)	NOT NULL DEFAULT 0
  --  )

	--select * from @taChipTran

	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------

	create table #exAgentList (rAgentCodeIn varchar(14))
	INSERT INTO #exAgentList(rAgentCodeIn)	SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn);

	create table #exLineGrpCompList (wCompNo int)
	IF (@pLineGrp != '') BEGIN
		INSERT INTO #exLineGrpCompList(wCompNo)			
			Select wCompNo from mCompanyLineGrp Where wLineGrp=@pLineGrp And wExpireYearMth=''
	END
	
	if @pIBType = 'M' begin
		with CapitalSum as (
			select ct.wCompNo, ct.wAgentCodeIn, 
				sum((isnull(ct.wAmount,0)))/@sAmtUnit as wTranAmt
			FROM eCapitalTran ct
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
				AND	((@pLineGrp = '' And cs.wAgentCodeIn not in (SELECT rAgentCodeIn FROM #exAgentList))
					 OR 
					 (a.wLineGrp = @pLineGrp And cs.wCompNo In (Select wCompNo FROM #exLineGrpCompList))
					)
				--AND NOT (@pLineGrp = '' AND cs.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList))
				AND round(cs.wTranAmt,6) <> 0
			Order by a.wAgentCode
	end
	else begin
		with CapitalSum as (
			select ct.wCompNo, ct.wAgentCodeIn,
				SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * 
					isnull(ct.wAmount, 0))/@sAmtUnit as wTranAmt
			FROM eCapitalTran ct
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
					 OR 
					 (a.wLineGrp = @pLineGrp And cs.wCompNo In (Select wCompNo FROM #exLineGrpCompList))
					 )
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
