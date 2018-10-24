--exec [spq].[GetIOUPenalty_Grp_AgentType] '', null,null,'Y','','',0,'',''
CREATE PROCEDURE [spq].[GetIOUPenalty_Grp_AgentType]
	@pAgentCodeIn AS varchar(14) = '',
	@pIOURid as bigint = null,
	@pPenaltyRID as bigint = null,
	@pOutStandOnly as varchar(1) = 'Y',
	@pMType as VARCHAR(5) = '',
	@pLocation as VARCHAR(50)='',
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14)='',
	@pCurrCode			CHAR(3) = ''
AS
BEGIN
	SET NOCOUNT ON;
	 --use for generate class mode at wcf
	--Declare @stmpResult Table
 --   (
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wCurrCode varchar(3),
	--	wOutstandAmt NUMERIC(18,4),
	--	wOutstandAmtHKD NUMERIC(18,4),
	--	wMType varchar(5)          
 --   );
	--SELECT * FROM @stmpResult
	--return;

	CREATE TABLE #stmpResult(
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wCurrCode varchar(3),
		wOutstandAmt NUMERIC(18,4),
		wOutstandAmtHKD NUMERIC(18,4),
		wMType varchar(5)  
	)

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @sLocationGrp varchar(15), @sDefaultCageCodeIn varchar(14)
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    )         
	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	Select @sDefaultCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo AND s.wCageCodeIn = @sDefaultCageCodeIn
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where (@pAgentCodeIn = '' Or (@pAgentCodeIn != ''  And wLvlAgentCodeIn = @pAgentCodeIn))	
							And v.wExpireYearMth='' And v.wAgentCodeIn=v.wLvlAgentCodeIn
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;	
    ----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	if (@pPenaltyRID is not null) begin
		Select @pIOURid= wIOURid, @pAgentCodeIn = wAgentCodeIn
			From eIOUPenalty Where RowID = @pPenaltyRID;
--Select wIOURid From eIOUPenalty Where RowID = @pPenaltyRID
	end
	else begin
		Set @pIOURid = isnull(@pIOURid, 0);
	end 

	-----------------------------------------------------------------------------
	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
	;WITH cteVw
	AS (
		SELECT  b.RowID, c.wLocation as wCompLocation,c.wLocationGrp as wCompLocationGrp,b.wCompNo, b.wCageCodeIn,
			b.wAgentCodeIn, b.wIOURid, b.wRefNo,c.wCurrCode as wCompCurrCode,b.wCurrCode,b.wFxRate,
			b.wDisable_Permanent, b.wDisable_Current,
			b.wStatus, b.wActionType, b.wLastSettleDate, b.wPenaltyRID,
			b.wSystem, 
			(b.wCurPenalty - b.wTotSettleAmt) as wOutstandAmt,
			(b.wCurPenaltyHKD - b.wTotSettleAmtHKD) as wOutstandAmtHKD,
			c.wCName as wCompCName, c.wEName as wCompEName,
			cg.wCName as wCageCName, cg.wEName as wCageEName,
			c.wSortSeq as wCompSeq,
			p.wCName as wUpdCName, p.wName as wUpdEName,		
			a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp, a.wViewGrp, a.wAgentCode_Display,
			(CASE WHEN isnull(b.wMType,'') = '' THEN 'IOU' ELSE b.wMType END) as wMType
		From eIOUPenalty b
		Left Join eIOUPenalty bf on bf.RowID=b.wPenaltyRID
		Left Join mCompany c on c.wCompNo = b.wCompNo
		Left Join mCage cg on cg.wCageCodeIn = b.wCageCodeIn
		Left Join mUsr p on p.RowId = b.wUpdBy	
		Left Join mAgent a on a.wAgentCodeIn = b.wAgentCodeIn And UPPER(a.wType)='AGENT'
	)
	INSERT INTO #stmpResult
	SELECT ip.wAgentCodeIn, ip.wAgentCode,
			--ip.wCurrCode,
			'' AS wCurrCode,
			--wOutstandAmt = sum((isnull(ip.wOutstandAmt,0))),
			0 AS wOutstandAmt,
			wOutstandAmtHKD = sum((CASE WHEN c.wLocation=@pLocation And ip.wMType = 'IOU' THEN isnull(ip.wOutstandAmt,0) ELSE isnull(ip.wOutstandAmtHKD,0) END))
			,ip.wMType
		FROM cteVw ip
			inner join #sTmpLevelList v on v.wAgentCodeIn=ip.wAgentCodeIn
			Left Join eIOUTran i on i.RowID = ip.wIOURid
			LEFT JOIN eSpecialIOUTran siou ON siou.RowID = ip.wIOURid
			Left Join mCompany c on c.wCompNo = ISNULL(i.wCompNo, siou.wCompNo)
			Left Join mCage cg on cg.wCageCodeIn = ISNULL(i.wCageCodeIn, siou.wCageCodeIn)
		WHERE ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1
			And (@pOutStandOnly = 'N' Or (@pOutStandOnly = 'Y' And ip.wStatus = 'O'))
			--And ip.wAgentCodeIn = @pAgentCodeIn
			And (@pIOURid=0 or (@pIOURid != 0 And ip.wIOURid = @pIOURid))
			--And (@pLocation =''  or c.wLocation =@pLocation)
			And (@pLocation In ('', 'macau') or c.wLocation =@pLocation)
			And (ip.wMType = @pMType OR @pMType = '')
			AND (c.wCompNo = @pCompNo OR @pCompNo = 0)
			AND (cg.wCompNo = @pCageCodeIn OR @pCageCodeIn = '')
			AND (ip.wCurrCode = @pCurrCode OR @pCurrCode = '')
		GROUP BY ip.wAgentCodeIn, ip.wAgentCode, ip.wMType
		HAVING sum(isnull(ip.wOutstandamt,0)) <> 0
		ORDER BY ip.wAgentCodeIn, ip.wAgentCode

		INSERT INTO #stmpResult
		SELECT wAgentCodeIn,wAgentCode,'', 0,sum(isnull(wOutstandAmtHKD,0)),'ALL' FROM #stmpResult sr GROUP BY wAgentCodeIn, wAgentCode

		SELECT * FROM #stmpResult ORDER BY wMType, wCurrCode

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#stmpResult') IS NOT NULL
		DROP TABLE #stmpResult
END