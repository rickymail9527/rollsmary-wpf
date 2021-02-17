SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROC [test].[GetRptRollingSummaryByShareGrp]
	(
	/*
	    --開戶地點轉碼報表
		CompNo (21,25,26 - XX) [銀1, 凱1, 凱2]
		CompNo (85 - ZZ) [新濠鋒]
		CompNo (36,43 - JJ) [COD, OKADA]

		exec  GetRptRollingSummaryByShareGrp '201510',N'XX,ZZ,JJ'
	*/	
	  @pYearMth VARCHAR(6),
	  @pShareGrpStr NVARCHAR(30)
	)
	AS
	SET NOCOUNT ON

	--dbml
	--declare @sRtnList table (
	--	wCompNo				    int,
	--	wCompName		        nvarchar(10),	
	--	wShareGrp			    nvarchar(10) ,
	--	wAgentCodeIn		    nvarchar(14) ,
	--	wAgentCode_Display	    nvarchar(30) ,
	--	wCName                  nvarchar(30), 
	--	wCurrCode               varchar(3), 
	--	wShowType               varchar(10), 
	--	wTotRoll                numeric(18,4), 
	--	wTotRoll_Instant        numeric(18,4), 
	--	wTotRoll_AfterInstant   numeric(18,4) 
	--)
	--select * from  @sRtnList
	--return

	CREATE TABLE #sShareGrp (
		RowID BIGINT NOT NULL IDENTITY(1,1),
		wShareGrp NVARCHAR(10)
	)

	CREATE TABLE #sCompList (
		wShareGrp NVARCHAR(10),
		wCompNo INT NOT NULL
	)

	-----------------------------------
	-- Get ShareGrp List
	INSERT INTO #sShareGrp ( wShareGrp )
		SELECT item FROM dbo.fnSplit(@pShareGrpStr, ',')

	-- Get Comp List
	DECLARE @sShareGrp NVARCHAR(10), @sRecordCount INT, @sCurrentCount INT
    SET @sCurrentCount = 1
	SET @sRecordCount = ISNULL((SELECT MAX(RowID) FROM #sShareGrp), 0)		

	WHILE @sCurrentCount <= @sRecordCount BEGIN
		SELECT @sShareGrp = wShareGrp FROM #sShareGrp WHERE RowID = @sCurrentCount
		--
		IF (@sShareGrp = N'XX') BEGIN
			INSERT INTO #sCompList ( wShareGrp, wCompNo ) 
				SELECT @sShareGrp, item FROM dbo.fnSplit('21,25,26', ',')
		END
		ELSE IF (@sShareGrp = N'ZZ') BEGIN
			INSERT INTO #sCompList ( wShareGrp, wCompNo ) 
				SELECT @sShareGrp, item FROM dbo.fnSplit('85', ',')
		END
		ELSE IF (@sShareGrp = N'JJ') BEGIN
			INSERT INTO #sCompList ( wShareGrp, wCompNo ) 
				SELECT @sShareGrp, item FROM dbo.fnSplit('36,43', ',')
		END
		ELSE IF (@sShareGrp = N'EO') BEGIN
			INSERT INTO #sCompList ( wShareGrp, wCompNo ) 
				SELECT @sShareGrp, item FROM dbo.fnSplit('54', ',')
		END
		--
		SET @sCurrentCount = @sCurrentCount + 1
	END

	;WITH cteAgentlist AS 
	(
		-- Agent 開戶地點 at CompNo
		SELECT 
			a.wAgentCodeIn, a.wAgentCode_Display, a.wAgentCode_Old, a.wCName, a.wShareGrp, a.wCompNo, mg.wCageCodeIn, mc.wCName as wCompName, mg.wCName as wCageName, a.wSort1, a.wSort2, a.wSort3
		FROM mAgent a
			INNER JOIN #sCompList cl ON a.wShareGrp = cl.wShareGrp AND a.wCompNo = cl.wCompNo
			LEFT JOIN dbo.mCompany mc ON mc.wcompno = a.wcompno
			LEFT JOIN dbo.mCage mg ON mc.wCompNo = mg.wCompNo and mg.wCageCodeIn = a.wCageCodeIn
	)
	,cteRollTran AS (
		-- Rolling of Related Agent base on 開戶地點
		SELECT a.wAgentCodeIn, a.wAgentCode_Display, a.wAgentCode_Old, a.wCName, a.wShareGrp, a.wCompNo, a.wCompName, a.wSort1, a.wSort2, a.wSort3, rd.wCurrCode,
			(CASE WHEN ISNULL(r.wShowType,'') IN ('', 'E') THEN 'A' ELSE 'B' END) as wShowType, -- A('','E'), B('B','BX','BG','BE') [A數,好E投A數 || B數,B數偷食,團M數,好E投B數)
			SUM((CASE WHEN rd.wSettleInstantTranNo ='' THEN rr.wRollRatio ELSE 0 END)) AS wTotRoll,	-- Rolling w/o 即出
			SUM(CASE WHEN rd.wSettleInstantTranNo ='' AND rr.wRollTypeCode='C' THEN rr.wRollRatio ELSE 0 END) AS wCashRoll,
			SUM(CASE WHEN rd.wSettleInstantTranNo ='' AND rr.wRollTypeCode='S' THEN rr.wRollRatio ELSE 0 END) AS wShareRoll,
			SUM(CASE WHEN rd.wSettleInstantTranNo ='' AND rr.wRollTypeCode='I' THEN rr.wRollRatio ELSE 0 END) AS wIOURoll,
			SUM(CASE WHEN rd.wSettleInstantTranNo ='' AND rr.wRollTypeCode='CI' THEN rr.wRollRatio ELSE 0 END) AS wCIOURoll,
			SUM(CASE WHEN rd.wSettleInstantTranNo ='' AND rr.wRollTypeCode='MI' THEN rr.wRollRatio ELSE 0 END) AS wMthIntRoll,
			SUM((CASE WHEN rd.wSettleInstantTranNo !='' THEN rr.wRollRatio ELSE 0 END)) AS wTotRoll_Instant, -- Rolling of 即出
			SUM(CASE WHEN rd.wSettleInstantTranNo !='' AND rr.wRollTypeCode='C' THEN rr.wRollRatio ELSE 0 END) AS wCashRoll_Instant,
			SUM(CASE WHEN rd.wSettleInstantTranNo !='' AND rr.wRollTypeCode='S' THEN rr.wRollRatio ELSE 0 END) AS wShareRoll_Instant,
			SUM(CASE WHEN rd.wSettleInstantTranNo !='' AND rr.wRollTypeCode='I' THEN rr.wRollRatio ELSE 0 END) AS wIOURoll_Instant,
			SUM(CASE WHEN rd.wSettleInstantTranNo !='' AND rr.wRollTypeCode='CI' THEN rr.wRollRatio ELSE 0 END) AS wCIOURoll_Instant,
			SUM(CASE WHEN rd.wSettleInstantTranNo !='' AND rr.wRollTypeCode='MI' THEN rr.wRollRatio ELSE 0 END) AS wMthIntRoll_Instant,
			SUM(rr.wRollRatio) AS wTotRoll_AfterInstant, -- Rolling w 即出
			SUM(CASE WHEN rr.wRollTypeCode='C' THEN rr.wRollRatio ELSE 0 END) AS wCashRoll_AfterInstant,
			SUM(CASE WHEN rr.wRollTypeCode='S' THEN rr.wRollRatio ELSE 0 END) AS wShareRoll_AfterInstant,
			SUM(CASE WHEN rr.wRollTypeCode='I' THEN rr.wRollRatio ELSE 0 END) AS wIOURoll_AfterInstant,
			SUM(CASE WHEN rr.wRollTypeCode='CI' THEN rr.wRollRatio ELSE 0 END) AS wCIOURoll_AfterInstant,
			SUM(CASE WHEN rr.wRollTypeCode='MI' THEN rr.wRollRatio ELSE 0 END) AS wMthIntRoll_AfterInstant
		FROM dbo.eRollTranDtlRatio rr
			INNER JOIN dbo.eRollTranDtl rd ON rr.wReferRID=rd.RowID 
			INNER JOIN dbo.eRollTran r ON rd.wTranNo=r.wTranNo
			INNER JOIN cteAgentlist a ON rd.wAgentCodeIn=a.wAgentCodeIn AND rd.wCompNo=a.wCompNo 
		WHERE rd.wYear+rd.wMonth = @pYearMth
		GROUP BY a.wAgentCodeIn, a.wAgentCode_Display, a.wAgentCode_Old, a.wCName, a.wShareGrp, a.wCompNo, a.wCompName, a.wSort1, a.wSort2, a.wSort3, rd.wCurrCode,
				(CASE WHEN ISNULL(r.wShowType,'') IN ('', 'E') THEN 'A' ELSE 'B' END)
	)
	SELECT 
		r.wCompNo, r.wCompName, r.wShareGrp, r.wAgentCodeIn, r.wAgentCode_Display, r.wCName, r.wCurrCode, r.wShowType, r.wTotRoll / 10000, r.wTotRoll_Instant / 10000, r.wTotRoll_AfterInstant / 10000 
	FROM cteRollTran r
	ORDER bY r.wCompNo, r.wSort1, r.wSort2, r.wSort3, r.wCurrCode, r.wShowType

	IF OBJECT_ID('tempdb..#sShareGrp') IS NOT NULL
		DROP TABLE #sShareGrp;
	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList;

GO
