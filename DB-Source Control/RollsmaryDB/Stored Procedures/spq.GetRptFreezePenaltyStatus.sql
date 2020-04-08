SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	凍M拆息現況報表
*/
CREATE PROCEDURE [spq].[GetRptFreezePenaltyStatus]
(
	/*
		版面:	凍M拆息現況報表

		exec dbo.spqGetIOUPenaltyStatus N'', '2013', '02', 'N', N'', 'A', 'IOU'
		exec dbo.spqGetIOUPenaltyStatus '', '2013', '02', 'N', '', '', 'IOU'
		exec dbo.spqGetIOUPenaltyStatus '', '2013', '02', 'N', '', '', 'IOU'
		exec dbo.spqGetIOUPenaltyStatus '', '2014', '04', 'N', '', '', 'IOU'
		exec dbo.spqGetIOUPenaltyStatus '', '2014', '02', 'N', '', '', 'IOU'
		exec dbo.spqGetIOUPenaltyStatus '', '2013', '02', 'Y', '', '', 'Y'
		exec dbo.spqGetIOUPenaltyStatus '', '2014', '04', 'N', 'ZU', '', 'IOU'
	*/
	@pAgentCodeIn varchar(14) = '',
	@pYear varchar(4), 
	@pMonth varchar(2),
	--@pShowSettle varchar(1),		-- Y/N
	@pLineGrp nvarchar(10),
	@pShowLineGrp nvarchar(10) = '',		-- 只顯示 one line Group (A-Z)	
	@pMType varchar(10),			-- IOU =Month End IOU, F=海外, Y=營運
	@pShowSubLevel 	varchar(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pCutOffDate datetime2(7) = '',
	@pUsePeriod varchar(1) = 'N',
	@pIncludeInactiveAccount VARCHAR(1) = 'N' 
)
AS
BEGIN
	SET NOCOUNT ON

DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	Declare @sInclude smallint, @sYearMth varchar(6)
	Declare @sCutOffDate Datetime, @sBase int

/*	DECLARE @sRtnTable TABLE(
		wAgentCodeIn varchar(14), 
		wAgentCName nvarchar(50), 
		wAgentCode_Display nvarchar(30),
		wIOUAgentCodeIn varchar(14),
		wIOUAgentCName nvarchar(30), 
		wIOUAgentCode_Display nvarchar(30), 
		wRefNo varchar(15),
		wYearMth varchar(6), 
		wCurrCode varchar(3),
		wOutStandingAmt numeric(18,4), 
		wTotPenaltyAmount numeric(18,4), 
		wTotSettleAmount numeric(18,4),
		wAmount numeric(18,4), 
		wRemark nvarchar(500),
		wCurDateTime datetime2(7),
		wLocation varchar(50)
	)

	SELECT * FROM @sRtnTable srt
	RETURN   --*/
	---
	SET @sYearMth = @pYear + @pMonth;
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
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
    
	--參考[spq].[GetRptMarkerTran] 單一/下線
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'N', '', @pAgentCodeIn, '0', 'Y') vs 
				Left Join dbo.mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
			where
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn And vs.wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') And vs.wLvlAgentCodeIn = @pAgentCodeIn))
	END
	ELSE
	BEGIN
		--INSERT INTO #sTmpLevelList Select @pAgentCodeIn as wAgentCodeIn, @pAgentCodeIn as wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
		IF (@pAgentCodeIn = '') 
		BEGIN
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel From dbo.mAgentLevel vs
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		END
		ELSE 
		BEGIN
			Insert into #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
			where
				((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		END
	END

	/*
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, '201302', 'N', 'N', '', '1000010016', '0', 'Y') vs 
			Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
	*/
	--------------------------------------------------------------------------------------

	--SELECT eiadt.wAgentCodeIn, ma.wCName AS wAgentCName, ma.wAgentCode_Display, iouma.wAgentCodeIn, iouma.wCName AS wIOUAgentCName,ei.wRefNo,eid.wYearMth, wOutStandingAmt, SUM(eiadt.wAmount) AS wTotAmount
	--	 FROM dbo.eIOUPenaltyDtl eid
	--	 INNER JOIN dbo.eIOUPenaltyAgentDtlTran eiadt ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND ISNULL(eiadt.wType,'') = ''
	--	 INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eiadt.wAgentCodeIn
	--	 INNER JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wAgentCodeIn = eiadt.wAgentCodeIn AND ectfd.wIOURid = eid.wIOURid
	--	 INNER JOIN etcIOUTran ei ON ei.RowID = eid.wIOURid
	--	 INNER JOIN dbo.mAgent iouma ON iouma.wAgentCodeIn = ei.wAgentCodeIn
	--	 WHERE eid.wYearMth = @pYear + @pMonth
	--	 And (@pAgentCodeIn = '' or ma.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))
	--	 And (@pShowLineGrp = '' or ma.wLineGrp = @pShowLineGrp)
	--	 AND (@pCutOffDate = '' OR eid.wDate <= @pCutOffDate)
	;WITH cteAllIOUPenaltyAgentDtlTran AS (
	   SELECT wPenaltyRID, wPenaltyDtlRID, wType, wFreezeDtlRID, wAgentCodeIn, wAmount, wPenaltySettleRID, wCurDateTime FROM dbo.eIOUPenaltyAgentDtlTran AS eipadt
	   UNION ALL
	   SELECT wPenaltyRID, wPenaltyDtlRID, wType, wFreezeDtlRID, wAgentCodeIn, wAmount, wPenaltySettleRID, wCurDateTime FROM arch.vwIOUPenaltyAgentDtlTran AS vipadt
	),
	cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wTranType, wIOUType, wAgentCodeIn, wAmount, wTotSetAmt, wCurrCode, wCompNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wTranType, wIOUType, wAgentCodeIn, wAmount, wTotSetAmt, wCurrCode, wCompNo FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wTranType, wIOUType, wAgentCodeIn, wAmount, wTotSetAmt, wCompNo, wCurrCode FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wRefNo, wTranType, wIOUType, wAgentCodeIn, wAmount, wTotSetAmt, wCompNo, wCurrCode FROM arch.vwSpecialIOUTran AS vsit
	),
	cteIOUTran AS (
		SELECT ei.RowID, ei.wRefNo, ei.wTranType, ei.wIOUType, ei.wAgentCodeIn, ma.wCName, ma.wAgentCode_Display, ei.wAmount, ei.wTotSetAmt, ei.wCurrCode, 
		(ei.wAmount - ei.wTotSetAmt) AS wOutStandingAmt, ei.wCompNo
		FROM cteAllIOUTran ei
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ei.wAgentCodeIn
		WHERE @pMType = 'IOU'

		UNION ALL 

		SELECT ei.RowID, ei.wRefNo, ei.wTranType, ei.wIOUType, ei.wAgentCodeIn, ma.wCName, ma.wAgentCode_Display, ei.wAmount, ei.wTotSetAmt, ei.wCurrCode,
		(ei.wAmount - ei.wTotSetAmt) AS wOutStandingAmt, ei.wCompNo
		FROM cteAllSpecialIOUTran ei
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ei.wAgentCodeIn
		WHERE @pMType <> 'IOU'
	), cteAllIOUPenaltyDtl AS (
		 SELECT RowID, wPenaltyRID, wIOURid, wYearMth, wDate, wMType FROM dbo.eIOUPenaltyDtl AS eipd
		 UNION ALL
		 SELECT RowID, wPenaltyRID, wIOURid, wYearMth, wDate, wMType FROM arch.vwIOUPenaltyDtl AS vipd
	), cteFreezePenaltyDtl AS (
		SELECT eid.RowID, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth, eid.wDate, eid.wMType
		FROM cteAllIOUPenaltyDtl eid
		INNER JOIN cteAllIOUPenaltyAgentDtlTran eiadt ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND eiadt.wType <> 'ADJ' AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0
		WHERE (@pCutOffDate = '' OR eid.wDate <= @pCutOffDate)
		 AND eiadt.wType <> 'ADJ'
		 AND eid.wMType = @pMType
		 AND ISNULL(eiadt.wFreezeDtlRID,0) <> 0
		 GROUP BY eid.RowID, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth, eid.wDate, eid.wMType
	),cteFreezeAgentPenalty AS (
		 SELECT eiadt.wAgentCodeIn, ma.wCName AS wAgentCName, ma.wAgentCode_Display, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth, SUM(eiadt.wAmount) AS wTotPenaltyAmount
		 FROM cteFreezePenaltyDtl eid
		 INNER JOIN cteAllIOUPenaltyAgentDtlTran eiadt ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND eiadt.wType <> 'ADJ'
		 INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eiadt.wAgentCodeIn
		 --INNER JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wAgentCodeIn = eiadt.wAgentCodeIn AND ectfd.wIOURid = eid.wIOURid
		 LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN ( ma.wLineGrp,ma.wViewGrp)	--20170516 R#30577 加上wLineGrp處理
		 WHERE 
		 --eid.wYearMth = @pYear + @pMonth
		 --And 
		 (@pAgentCodeIn = '' or ma.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))
		 And (@pShowLineGrp = '' or ma.wLineGrp = @pShowLineGrp)
		 AND (@pCutOffDate = '' OR eid.wDate <= @pCutOffDate)
		 AND eiadt.wType <> 'ADJ'
		 AND eid.wMType = @pMType
		 AND ((@sInclude=0 AND g.wLineGrp IS NULL) OR (@sInclude=1 AND g.wLineGrp IS NOT NULL)) --20170516 R#30577 加上wLineGrp處理
		 GROUP BY eiadt.wAgentCodeIn, ma.wCName, ma.wAgentCode_Display, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth
	), cteAllIOUPenalty AS 
     (
		SELECT RowID, wRemark FROM dbo.eIOUPenalty AS eip
		UNION ALL
		SELECT RowID, wRemark FROM arch.vwIOUPenalty AS vip
     ), cteFreezeAgentPenaltyRtn AS (
		SELECT eiadt.wAgentCodeIn, ma.wCName AS wAgentCName, ma.wAgentCode_Display, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth, SUM(eiadt.wAmount) AS wAmount, ei.wRemark,eiadt.wCurDateTime
		 FROM cteFreezePenaltyDtl eid
		 INNER JOIN cteAllIOUPenaltyAgentDtlTran eiadt ON eiadt.wPenaltyRID = eid.wPenaltyRID AND eid.RowID = eiadt.wPenaltyDtlRID AND ISNULL(eiadt.wType,'') = 'ADJ'
		 INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eiadt.wAgentCodeIn
		 INNER JOIN cteAllIOUPenalty ei ON ei.RowID = eiadt.wPenaltySettleRID
		 --INNER JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wAgentCodeIn = eiadt.wAgentCodeIn AND ectfd.wIOURid = eid.wIOURid
		 WHERE 
		 --eid.wYearMth = @pYear + @pMonth
		 --And 
		 (@pAgentCodeIn = '' or ma.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))
		 And (@pShowLineGrp = '' or ma.wLineGrp = @pShowLineGrp)
		 AND (@pCutOffDate = '' OR eiadt.wCurDateTime <= @pCutOffDate)
		 AND ISNULL(eiadt.wType, '') = 'ADJ'
		 AND eid.wMType = @pMType
		 GROUP BY eiadt.wAgentCodeIn, ma.wCName, ma.wAgentCode_Display, eid.wPenaltyRID, eid.wIOURid, eid.wYearMth, ei.wRemark,eiadt.wCurDateTime
	),cteFreezeAgentPenaltyRtnTotal AS (
		SELECT cfapr.wAgentCodeIn,cfapr.wPenaltyRID,cfapr.wIOURid,cfapr.wYearMth,SUM(cfapr.wAmount) AS wTotSettleAmount 
		FROM cteFreezeAgentPenaltyRtn cfapr
		GROUP BY cfapr.wAgentCodeIn, cfapr.wPenaltyRID, cfapr.wIOURid, cfapr.wYearMth
	)
	SELECT efap.wAgentCodeIn, efap.wAgentCName, efap.wAgentCode_Display, iouma.wAgentCodeIn AS wIOUAgentCodeIn, iouma.wCName AS wIOUAgentCName, iouma.wAgentCode_Display AS wIOUAgentCode_Display, 
	ei.wRefNo,efap.wYearMth, ei.wCurrCode, ei.wOutStandingAmt, efap.wTotPenaltyAmount, ISNULL(efaprt.wTotSettleAmount,0) AS wTotSettleAmount, efapr.wAmount, efapr.wRemark,efapr.wCurDateTime, mc.wLocation
	FROM cteFreezeAgentPenalty efap
	LEFT JOIN cteFreezeAgentPenaltyRtn efapr ON efap.wYearMth = efapr.wYearMth AND efap.wPenaltyRID = efapr.wPenaltyRID AND efap.wIOURid = efapr.wIOURid AND efap.wAgentCodeIn = efapr.wAgentCodeIn
	LEFT JOIN cteFreezeAgentPenaltyRtnTotal efaprt ON efap.wYearMth = efaprt.wYearMth AND efap.wPenaltyRID = efaprt.wPenaltyRID AND efap.wIOURid = efaprt.wIOURid AND efap.wAgentCodeIn = efaprt.wAgentCodeIn
	INNER JOIN cteIOUTran ei ON ei.RowID = efap.wIOURid
	INNER JOIN dbo.mAgent iouma ON iouma.wAgentCodeIn = ei.wAgentCodeIn
	INNER JOIN dbo.mCompany mc ON ei.wCompNo = mc.wCompNo
	WHERE 
		((efap.wYearMth = @pYear + @pMonth AND @pUsePeriod = 'Y') OR @pUsePeriod = 'N') AND
		ei.RowID = efap.wIOURid
		AND efap.wTotPenaltyAmount <> ISNULL(efaprt.wTotSettleAmount,0)
		AND (iouma.wStatus='A' OR @pIncludeInactiveAccount='Y')

	ORDER BY efap.wPenaltyRID,ei.wRefNo, efap.wAgentCodeIn, efap.wYearMth


	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
		
END



GO
