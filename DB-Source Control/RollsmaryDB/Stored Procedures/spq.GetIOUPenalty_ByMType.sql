SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenalty_ByMType]
	/*	
	   OldCode: dbo.spqGetIOUPenalty_Grp
		exec spq.GetIOUPenalty_Grp '1000010016', null, null, 'Y','IOU', 'macau'
		exec spq.GetIOUPenalty_Grp '7000013892', null, null, 'N','IOU', 'macau'
		exec spq.GetIOUPenalty_Grp '7000013892', 7000023122, null, 'Y','IOU', 'macau'
		exec spq.GetIOUPenalty_Grp '', null, 1000417774, 'N', 'IOU', 'macau'
		exec spq.GetIOUPenalty_Grp '1000010180', null, null, 'Y','', 'macau'
		exec [spq].[GetIOUPenalty_ByMType] '','','','Y','','',0,'','',1,20
	*/
	@pAgentCodeIn AS varchar(14) = '',
	@pIOURid as bigint = null,
	@pPenaltyRID as bigint = null,
	@pOutStandOnly as varchar(1) = 'Y',
	@pMType as VARCHAR(5) = '',
	@pLocation as VARCHAR(50)='',
	@pCompNo			INT = 0,
	@pCageCodeIn		varchar(14)='',
	@pCurrCode			CHAR(3) = '',
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
	SET NOCOUNT ON;
		DECLARE @dFirstRow AS INT,
		@dLastRow AS INT;

	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		@dLastRow = @pPageNum * @pPageSize;
	 --use for generate class mode at wcf
	--Declare @sIOUList Table
 --   (
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wCompNo int,
	--	wCompCName nvarchar(30),
	--	wCageCodeIn varchar(15),
	--	wCageCName nvarchar(30),
	--	wIOURid BIGINT,
	--	wRefNo nvarchar(15),
	--	wCurrCode varchar(3),
	--	wOutstandAmt NUMERIC(18,4),
	--	wOutstandAmtHKD NUMERIC(18,4),
	--	wMType varchar(5),
	--	wRecordCount int
 --   );
	--SELECT * FROM @sIOUList
	--return;


	DECLARE @tmpCurrRate TABLE
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)
	
	INSERT INTO @tmpCurrRate        
	SELECT * FROM [dbo].[fnGetCurrList_All]('', '', '', '')

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @sLocationGrp varchar(15), @sDefaultMainCageCodeIn varchar(14)
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    )         
	
	SET @sLocationGrp = (Select top 1 wLocationGrp From dbo.mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn From dbo.mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
	Select @sYearMth=s.wYear+s.wMonth from dbo.mSettlePeriod s
		inner Join (Select wDate from dbo.eCompShift Where wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo AND s.wCageCodeIn = @sDefaultMainCageCodeIn
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select v.wAgentCodeIn, v.wLvlAgentCodeIn, v.wShareLevel from dbo.mAgentLevel v 
        			Where (@pAgentCodeIn = '' Or (@pAgentCodeIn != ''  And v.wLvlAgentCodeIn = @pAgentCodeIn))	
							And v.wExpireYearMth='' And v.wAgentCodeIn=v.wLvlAgentCodeIn
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;	
    ----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	if (@pPenaltyRID is not null) BEGIN
		WITH cteAllIOUPenalty AS 
	     (
			 SELECT RowID, wIOURid, wAgentCodeIn FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wIOURid, wAgentCodeIn FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     )
		Select @pIOURid= cteAllIOUPenalty.wIOURid, @pAgentCodeIn = cteAllIOUPenalty.wAgentCodeIn
			From cteAllIOUPenalty Where cteAllIOUPenalty.RowID = @pPenaltyRID;
--Select wIOURid From eIOUPenalty Where RowID = @pPenaltyRID
	end
	else begin
		Set @pIOURid = isnull(@pIOURid, 0);
	end 

	-----------------------------------------------------------------------------
	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
	;WITH cteAllIOUPenalty AS 
     (
		  SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wIOURid, wRefNo, wCurrCode, wFxRate, wDisable_Permanent, wDisable_Current,
		  wStatus, wActionType, wLastSettleDate, wPenaltyRID, wSystem, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD,
		  wMType, wUpdBy
		  FROM dbo.eIOUPenalty AS eip
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wIOURid, wRefNo, wCurrCode, wFxRate, wDisable_Permanent, wDisable_Current,
		  wStatus, wActionType, wLastSettleDate, wPenaltyRID, wSystem, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD,
		  wMType, wUpdBy 
		  FROM arch.vwIOUPenalty AS vip
     ), 
	cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCompNo, wCageCodeIn, wCurrCode, wSourceCurrCode, wRateType, wSourceFxRate, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wCompNo, wCageCodeIn, wCurrCode, wSourceCurrCode, wRateType, wSourceFxRate, wTranType FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wCompNo, wCageCodeIn, wCurrCode, wSourceCurrCode, wRateType, wSourceFxRate, wTranType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wCompNo, wCageCodeIn, wCurrCode, wSourceCurrCode, wRateType, wSourceFxRate, wTranType FROM arch.vwSpecialIOUTran AS vsit
	),
     cteVw
	AS (
		SELECT c.wLocation as wCompLocation,c.wLocationGrp as wCompLocationGrp,b.wCompNo, b.wCageCodeIn,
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
		From cteAllIOUPenalty b
		Left Join cteAllIOUPenalty bf on bf.RowID=b.wPenaltyRID
		Left Join dbo.mCompany c on c.wCompNo = b.wCompNo
		Left Join dbo.mCage cg ON cg.wCageCodeIn = b.wCageCodeIn
		Left Join dbo.mUsr p on p.RowID = b.wUpdBy	
		Left Join dbo.mAgent a on a.wAgentCodeIn = b.wAgentCodeIn And UPPER(a.wType)='AGENT'
	)
	,
	cteData
	AS (
	SELECT ip.wAgentCodeIn, ip.wAgentCode, ISNULL(c.wCompNo,0) as wCompNo, c.wCName as wCompCName, 
			ISNULL(cg.wCageCodeIn,'') as wCageCodeIn, cg.wCName as wCageCName, ISNULL(ip.wIOURid,0) as wIOURid, 
			wRefNo = CASE ip.wMType 
						WHEN 'IOU' THEN ISNULL(i.wRefNo,'')
						WHEN 'F' THEN ISNULL(siou.wRefNo,'')
						WHEN 'Y' THEN ISNULL(siou.wRefNo,'')
					END, 
			ip.wCurrCode,
			wOutstandAmt = sum((isnull(ip.wOutstandAmt,0))),
			--wOutstandAmtHKD = sum((CASE WHEN c.wLocation=@pLocation And ip.wMType = 'IOU' THEN isnull(ip.wOutstandAmt,0) ELSE isnull(ip.wOutstandAmtHKD,0) END)),
			wOutstandAmtHKD = sum(isnull(ip.wOutstandAmt,0) * CASE WHEN ISNULL(i.wRateType,'D') = 'D' THEN (1 / curr.wFxRate) ELSE (i.wSourceFxRate * (1 / currSrc.wFxRate)) END),
			ip.wMType
		FROM cteVw ip
			inner join #sTmpLevelList v on v.wAgentCodeIn=ip.wAgentCodeIn
			Left Join cteAllIOUTran i 				
				ON RIGHT(i.wTranType, 1) = 'O'
				AND i.wRefNo = ip.wRefNo
			LEFT JOIN cteAllSpecialIOUTran siou ON siou.RowID = ip.wIOURid
			Left Join dbo.mCompany c on c.wCompNo = ISNULL(i.wCompNo, siou.wCompNo)
			Left JOin dbo.mCage cg on cg.wCageCodeIn = ISNULL(i.wCageCodeIn, siou.wCageCodeIn)
			LEFT JOIN @tmpCurrRate curr
				ON curr.wCurrCode = IIF (@pCurrCode = '','HKD',@pCurrCode)
				AND curr.wToCurrCode = i.wCurrCode
			LEFT JOIN @tmpCurrRate currSrc
				ON currSrc.wCurrCode = IIF (@pCurrCode = '','HKD',@pCurrCode)
			AND currSrc.wToCurrCode = i.wSourceCurrCode

		WHERE ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1
			And (@pOutStandOnly = 'N' Or (@pOutStandOnly = 'Y' And ip.wStatus = 'O'))
			--And ip.wAgentCodeIn = @pAgentCodeIn
			And (@pIOURid=0 or (@pIOURid != 0 And ip.wIOURid = @pIOURid))
			--And (@pLocation =''  or c.wLocation =@pLocation)
			And (@pLocation In ('', 'macau') or c.wLocation =@pLocation)
			And (ip.wMType = @pMType OR @pMType = '')
			AND (c.wCompNo = @pCompNo OR @pCompNo = 0)
			AND (cg.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
			AND (ip.wCurrCode = @pCurrCode OR @pCurrCode = '')
		GROUP BY ip.wAgentCodeIn, ip.wAgentCode, c.wCompNo, c.wCName, cg.wCageCodeIn, cg.wCName,
				c.wSortSeq, isnull(ip.wIOURid,0), isnull(i.wRefNo,''), isnull(siou.wRefNo,''), ip.wMType,ip.wCurrCode
		HAVING sum(isnull(ip.wOutstandAmt,0)) <> 0
		--ORDER BY RowID, ip.wAgentCodeIn, ip.wAgentCode, c.wSortSeq, isnull(i.wRefNo,'')
		),cteCnt
		AS (
		SELECT count(cd.wAgentCodeIn) AS wRecordCount
		FROM cteData cd
		)
	SELECT * 
	--wAgentCodeIn, wAgentCode, wCompNo, wCompCName, wIOURid, wRefNo, wCurrCode, wOutstandAmt, wOutstandAmtHKD, wMType
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.wAgentCodeIn, cd.wAgentCode, isnull(cd.wRefNo,'')
		OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION (RECOMPILE)

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END



GO
