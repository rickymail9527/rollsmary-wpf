SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	凍M拆息歸還報表
*/

CREATE PROCEDURE [spq].[GetRptFreezePenaltySettle]
(
/*
	版面:	凍M拆息歸還報表
	Remark:
	exec [spq].[GetRptFreezePenaltySettle] 'macau','mac01',0,'2014-10-28 15:51:01','2017-05-16 18:49:03','','','IOU','N'
*/
	@pLocation VARCHAR(50)='macau',
	@pLocationGrp VARCHAR(15)='mac01',
    @pCompNo INT = 0,
	@pFromDate	DATETIME = NULL,
	@pToDate	DATETIME = NULL,
	@pAgentCodeIn VARCHAR(14) = '',
	@pLineGrp NVARCHAR(10) = '',
	@pMType VARCHAR(10),			-- IOU =Normal IOU, F=海外, Y=營運
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp NVARCHAR(10)
    );
	-- Get Line Group Info
	Declare @sInclude smallint, @sYearMth varchar(6)
	Declare @sCutOffDate Datetime, @sBase int

	--SELECT eiadt.wAgentCodeIn, ma.wCName AS wAgentCName, ma.wAgentCode_Display, iouma.wAgentCodeIn AS wIOUAgentCodeIn, iouma.wAgentCode_Display AS wIOUAgentCode_Display, 
	--iouma.wCName AS wIOUAgentCName,p2.wRefNo,p2.wYearMth,
	--p.wCurrCode, eiadt.wAmount as wTotAmount,eiadt.wAmount,p.wRemark,p.wCurDateTime
	--FROM eIOUPenaltySettle AS s
	--INNER JOIN eIOUPenalty AS p ON p.RowID = s.wSettleRID
	--INNER JOIN dbo.eIOUPenaltyAgentDtlTran eiadt ON p.RowID = eiadt.wPenaltySettleRID
	--INNER JOIN mAgent AS ma ON eiadt.wAgentCodeIn = ma.wAgentCodeIn
	--INNER JOIN eIOUPenalty AS p2 ON p2.RowID = s.wPenaltyRID
	--LEFT JOIN mCompany AS c ON s.wCompNo = c.wCompNo
	--LEFT JOIN mAgent AS iouma ON p.wAgentCodeIn = iouma.wAgentCodeIn
	--left join mUsr as u on u.RowID=s.wUpdBy
	--Left Join @sLineGrpLst g on g.wLineGrp = ma.wLineGrp
	--RETURN;
	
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

	;WITH cteAllIOUPenaltyAgentDtlTran AS (
	   SELECT wPenaltyRID, wPenaltyDtlRID, wType, wFreezeDtlRID, wAgentCodeIn, wAmount, wPenaltySettleRID FROM dbo.eIOUPenaltyAgentDtlTran AS eipadt
	   UNION ALL
	   SELECT wPenaltyRID, wPenaltyDtlRID, wType, wFreezeDtlRID, wAgentCodeIn, wAmount, wPenaltySettleRID FROM arch.vwIOUPenaltyAgentDtlTran AS vipadt WHERE @sUseArchIOUPenalty = 'Y'
	),
	cteAllIOUPenaltyDtl AS (
	   SELECT RowID, wPenaltyRID, wIOURid, wYearMth, wMType FROM dbo.eIOUPenaltyDtl AS eipd
	   UNION ALL
	   SELECT RowID, wPenaltyRID, wIOURid, wYearMth, wMType FROM arch.vwIOUPenaltyDtl AS vipd WHERE @sUseArchIOUPenalty = 'Y'
     ),
	cteFreezePenaltyDtl AS (
		SELECT eid.RowID, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth, /*eid.wDate,*/ eid.wMType
		FROM cteAllIOUPenaltyDtl eid
		INNER JOIN cteAllIOUPenaltyAgentDtlTran eiadt ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND ISNULL(eiadt.wType,'') = ''
		WHERE --(@pCutOffDate = '' OR eid.wDate <= @pCutOffDate) AND 
		 ISNULL(eiadt.wType, '') = ''
		 AND eid.wMType = @pMType
		 AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0
		 GROUP BY eid.RowID, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth, /*eid.wDate,*/ eid.wMType
	), cteAllIOUPenalty AS (
		SELECT wAgentCodeIn, wCurrCode, wYearMth, wRefNo, wRemark, wCurDateTime, RowID, wActionType, wMType FROM dbo.eIOUPenalty AS eip
		UNION ALL
		SELECT wAgentCodeIn, wCurrCode, wYearMth, wRefNo, wRemark, wCurDateTime, RowID, wActionType, wMType FROM arch.vwIOUPenalty AS vip WHERE @sUseArchIOUPenalty = 'Y'
     ), 
	cteAllIOUPenaltySettle AS (
	   SELECT wCompNo, wUpdBy, wSettleRID, wPenaltyRID FROM dbo.eIOUPenaltySettle AS eips
	   UNION ALL
	   SELECT wCompNo, wUpdBy, wSettleRID, wPenaltyRID FROM arch.vwIOUPenaltySettle AS vips WHERE @sUseArchIOUPenalty = 'Y'
     ),
	cteFreezePenaltyRtnLst AS (
		SELECT 
			eiadt.wAgentCodeIn, p.wAgentCodeIn as wIOUAgentCodeIn, p.wCurrCode, p2.wYearMth, p2.wRefNo, eiadt.wAmount, s.wCompNo, s.wUpdBy,p.wRemark,p.wCurDateTime
		FROM cteAllIOUPenaltySettle AS s
		INNER JOIN cteAllIOUPenalty AS p ON p.RowID = s.wSettleRID
		INNER JOIN cteAllIOUPenaltyAgentDtlTran eiadt ON p.RowID = eiadt.wPenaltySettleRID AND eiadt.wType = 'ADJ'
		--INNER JOIN cteFreezePenalty AS cfp ON cfp.wPenaltyRID = eiadt.wPenaltyRID
		INNER JOIN cteFreezePenaltyDtl eid ON eid.RowID = eiadt.wPenaltyDtlRID
		INNER JOIN cteAllIOUPenalty AS p2 ON p2.RowID = s.wPenaltyRID
		WHERE p2.wActionType = ''
			AND (@pFromDate is null or p.wCurDateTime>=@pFromDate)
			AND (@pToDate is null or p.wCurDateTime<=@pToDate)
			And p.wMType = @pMType
			And p2.wMType = @pMType
	), cteFreezePenaltyTotalRtn AS (
		SELECT 
			cfprl.wAgentCodeIn, cfprl.wIOUAgentCodeIn, cfprl.wCurrCode, cfprl.wYearMth, cfprl.wRefNo, SUM(cfprl.wAmount) AS wTotAmount
		FROM cteFreezePenaltyRtnLst cfprl
		GROUP BY cfprl.wAgentCodeIn, cfprl.wIOUAgentCodeIn, cfprl.wCurrCode, cfprl.wYearMth, cfprl.wRefNo
	)
	SELECT cfprl.wAgentCodeIn, ma.wCName AS wAgentCName, ma.wAgentCode_Display, cfprl.wIOUAgentCodeIn AS wIOUAgentCodeIn, iouma.wAgentCode_Display AS wIOUAgentCode_Display,
		 iouma.wCName AS wIOUAgentCName,cfprl.wRefNo,cfprl.wYearMth,
		 cfprl.wCurrCode, /*p.wDate AS wDate, p.wCurDateTime, eid.wDate AS wPenaltyDate,*/cfptr.wTotAmount,cfprl.wAmount,cfprl.wRemark,cfprl.wCurDateTime
	FROM cteFreezePenaltyRtnLst cfprl
		LEFT JOIN cteFreezePenaltyTotalRtn cfptr 
			ON cfprl.wAgentCodeIn = cfptr.wAgentCodeIn AND cfprl.wIOUAgentCodeIn = cfptr.wIOUAgentCodeIn 
			AND cfprl.wCurrCode = cfptr.wCurrCode AND cfprl.wYearMth = cfptr.wYearMth AND cfprl.wRefNo = cfptr.wRefNo
		INNER JOIN dbo.mAgent AS ma ON cfprl.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCompany AS c ON c.wCompNo = cfprl.wCompNo
		LEFT JOIN dbo.mAgent AS iouma ON cfprl.wIOUAgentCodeIn = iouma.wAgentCodeIn
		--left join mUsr as u on u.RowID=cfprl.wUpdBy
		Left Join @sLineGrpLst g on g.wLineGrp IN ( ma.wLineGrp,ma.wViewGrp)	--20170516 R#30577 加上wLineGrp處理
	WHERE (@pCompNo = 0 or cfprl.wCompNo=@pCompNo)
		--AND (@pAgentCodeIn='' or a.wAgentCodeIn=@pAgentCodeIn)
		And (@pAgentCodeIn = '' or ma.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))
		And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		And (@pLocation='' or c.wLocation = @pLocation)
		And (@pLocationGrp='' or c.wLocationGrp = @pLocationGrp)
		AND (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
		
	--GROUP BY eiadt.wAgentCodeIn, ma.wCName, ma.wAgentCode_Display, iouma.wAgentCodeIn, iouma.wAgentCode_Display,
	--	 iouma.wCName,p2.wRefNo,p2.wYearMth, p.wCurrCode
	--Order by ma.wSort1, ma.wSort2, ma.wSort3, p.wCompNo, p.wCurDateTime, p.wDate, p.wShift, p.RowID, p2.wRefNo, p.wYearMth;
	ORDER BY cfprl.wRefNo, cfprl.wYearMth, ma.wAgentCode_Display

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
		
END

GO
