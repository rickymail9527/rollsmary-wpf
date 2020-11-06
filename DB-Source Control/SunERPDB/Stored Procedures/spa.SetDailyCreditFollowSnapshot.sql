SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDailyCreditFollowSnapshot]
	-- OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)
	@pDate				DATE,
	@pAgentCodeIn		VARCHAR(14),
	@pTryRun			VARCHAR(1)
AS
BEGIN
	DECLARE 
		@sBeginTranCount		INT = 0,
		@sDate					DATE = @pDate,
		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sTryRun				VARCHAR(1) = ISNULL(@pTryRun, 'Y'),
		@sMaxTagDate			DATE,
		@sFunctionFilterRid		BIGINT,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
		@sIsCurrent				CHAR(1);

	IF (@sDate IS NULL) 
	BEGIN
		SET @sDate = @sNow
	END

	SET @sIsCurrent = CASE WHEN CAST(@sNow AS DATE) = @sDate THEN 'Y' ELSE 'N' END
    
	CREATE TABLE #sAgentList
	(
		AgentCodeIn		VARCHAR(14)	
	)

	CREATE TABLE #sAgent_IOU
	(
		AgentCodeIn			VARCHAR(14),
		RecType				CHAR(1),
		CurrCode			VARCHAR(3),
		TranType			VARCHAR(1),
		ReturnType			VARCHAR(1),
		Amt					NUMERIC(22,4),
		OverdueAmt			NUMERIC(22,4),
		FreezeAmt			NUMERIC(22,4) DEFAULT 0,
		PenaltyRtnAmt		NUMERIC(22,4) DEFAULT 0,
		AmtHKD				NUMERIC(22,4),
		OverdueAmtHKD		NUMERIC(22,4),
		FreezeAmtHKD		NUMERIC(22,4) DEFAULT 0,
		PenaltyRtnAmtHKD	NUMERIC(22,4) DEFAULT 0
	)


	CREATE TABLE #sTmpCreditFollow
	(
		RecDate				DATE,
		AgentCodeIn			VARCHAR(14),
		CreditTeamRID		BIGINT,
		CreditFollowRID		BIGINT,
		RecStatus			CHAR(1),
		IsSolutionFail		CHAR(1),
		RecType				CHAR(1),
		CurrCode			VARCHAR(3),
		TranType			VARCHAR(1),
		ReturnType			VARCHAR(1),
		Amt					NUMERIC(22,4),
		OverdueAmt			NUMERIC(22,4),
		FreezeAmt			NUMERIC(22,4),
		PenaltyRtnAmt		NUMERIC(22,4),
		AmtHKD				NUMERIC(22,4),
		OverdueAmtHKD		NUMERIC(22,4),
		FreezeAmtHKD		NUMERIC(22,4),
		PenaltyRtnAmtHKD	NUMERIC(22,4),
		CrtTimestamp		DATETIME2(7),
		DataType			VARCHAR(5)
	)

	CREATE TABLE #sTeamList (
		AgentCodeIn				VARCHAR(14),
		TeamRid					BIGINT,
		TeamName				NVARCHAR(100),
		UsrRid					BIGINT,
		UsrName					NVARCHAR(30),
		IsDownLine				CHAR(1) DEFAULT 'N'
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)

	CREATE TABLE #sTmpFollowDnAgentList (
		AgentCodeIn			VARCHAR(14),
		LvlAgentCodeIn		VARCHAR(14)
	)


	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sDate)

	BEGIN TRY
		-- Get Agent List (MaxTagDate)
		SELECT 
			@sMaxTagDate = MAX(ccts.TagDate),
			@sFunctionFilterRid = ccts.FunctionFilterRid
		FROM dbo.CreditControlTagSnapshot ccts
		INNER JOIN dbo.FunctionFilter ff
			ON ccts.FunctionFilterRid = ff.RowID
		WHERE 
			ff.SeqNo = -1
		GROUP BY ccts.FunctionFilterRid

		INSERT INTO #sAgentList
		(
			AgentCodeIn
		)
		SELECT 
			ccts.AgentCodeIn
		FROM dbo.CreditControlTagSnapshot ccts
		WHERE 
			ccts.FunctionFilterRid = @sFunctionFilterRid
			AND ccts.TagDate = @sMaxTagDate
			AND (ccts.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')

		-- get 借既data
		INSERT INTO #sAgent_IOU
		(
			AgentCodeIn,
			RecType,
			CurrCode,
			TranType,
			ReturnType,
			Amt,
			OverdueAmt,
			FreezeAmt,
			AmtHKD,
			OverdueAmtHKD,
			FreezeAmtHKD
		)
		SELECT 
			sal.AgentCodeIn,
			CASE WHEN mai.wMType = 'IOU' THEN 'M' ELSE mai.wMType END,			
			mai.wCurrCode,
			'O',
			'',
			SUM(mai.wOutstanding),
			SUM(CASE WHEN mai.wOverdue = 'Y' THEN mai.wOutstanding ELSE 0 END),
			SUM(mai.wFreezeAmt),
			SUM(mai.wOutstanding * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1)),
			SUM(CASE WHEN mai.wOverdue = 'Y' THEN mai.wOutstanding ELSE 0 END * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1)),
			SUM(mai.wFreezeAmt * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1))
		FROM RollsMary.dbo.mAgentIOU mai WITH (NOLOCK)
		INNER JOIN #sAgentList sal
			ON sal.AgentCodeIn = mai.wAgentCodeIn
		LEFT JOIN #sCurrRate_IOU scr 
			ON mai.wCurrCode = scr.CurrCode
		WHERE 
			mai.wMType IN ('IOU', 'Y', 'F')
		GROUP BY
			mai.wMType,             
			sal.AgentCodeIn,
			mai.wCurrCode

		
		INSERT INTO #sAgent_IOU
		(
			AgentCodeIn,
			RecType,
			CurrCode,
			TranType,
			ReturnType,
			Amt,
			OverdueAmt,
			PenaltyRtnAmt,
			AmtHKD,
			OverdueAmtHKD,
			PenaltyRtnAmtHKD
		)
		SELECT 
			eit.wAgentCodeIn,
			'M',
			eit.wCurrCode,
			'R',
			eit.wReturnType,
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN eit.wAmount ELSE 0 END),
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN 0 ELSE eit.wAmount END),
			SUM(eit.wPenaltyRtnAmount),
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN eit.wAmount ELSE 0 END * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)),
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN 0 ELSE eit.wAmount END * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)),
			SUM(eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1))
		FROM Rollsmary.dbo.eIOUTran eit
		INNER JOIN #sAgentList sal
			ON sal.AgentCodeIn = eit.wAgentCodeIn
		LEFT JOIN #sCurrRate_IOU scr 
			ON eit.wCurrCode = scr.CurrCode
		WHERE 
			eit.wIOUType <> 'CH'
			AND RIGHT(eit.wTranType, 1) = 'R'	
			AND eit.wReturnType IN ('C', 'S', 'T')
			AND eit.wDate = @sDate
		GROUP BY 
			eit.wAgentCodeIn,
			eit.wCurrCode,
			eit.wReturnType


		;WITH cteTmpSpecIOUList AS (
			SELECT 
				esit.wAgentCodeIn,
				esit.wDate,
				esit.wRefNo,
				esit.wCurrCode,
				esit.wFxRate,
				esit.wReturnType,
				esit.wRateType,
				esit.wAmount,
				esit.wPenaltyRtnAmount
			FROM RollsMary.dbo.eSpecialIOUTran esit
			INNER JOIN #sAgentList sal
				ON sal.AgentCodeIn = esit.wAgentCodeIn
			WHERE 
				esit.wIOUType <> 'CH'
				AND RIGHT(esit.wTranType, 1) = 'R'
				AND esit.wReturnType IN ('C', 'S', 'T')
				AND esit.wDate = @sDate
		),
		cteSpecIOUList AS (
			SELECT 
				ctil.wAgentCodeIn,
				esit.wType,
				ctil.wDate,
				ctil.wRefNo,
				ctil.wCurrCode,
				ctil.wFxRate,
				ctil.wReturnType,
				ctil.wRateType,
				ctil.wAmount,
				ctil.wPenaltyRtnAmount,
				esit.wCheckOutDateTime AS wOrgDate,
				esit.wCreditDay
			FROM cteTmpSpecIOUList ctil
			INNER JOIN RollsMary.dbo.eSpecialIOUTran esit
				ON esit.wAgentCodeIn = ctil.wAgentCodeIn
				AND esit.wRefNo = ctil.wRefNo
				AND RIGHT(esit.wTranType, 1) = 'O'
		)
		INSERT INTO #sAgent_IOU
		(
			AgentCodeIn,
			RecType,
			CurrCode,
			TranType,
			ReturnType,
			Amt,
			OverdueAmt,
			PenaltyRtnAmt,
			AmtHKD,
			OverdueAmtHKD,
			PenaltyRtnAmtHKD
		)
		SELECT 
			eit.wAgentCodeIn,
			eit.wType,
			eit.wCurrCode,
			'R',
			eit.wReturnType,
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN eit.wAmount ELSE 0 END),
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN 0 ELSE eit.wAmount END),
			SUM(eit.wPenaltyRtnAmount),
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN eit.wAmount ELSE 0 END * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)),
			SUM(CASE WHEN DATEADD(DAY, eit.wCreditDay, eit.wOrgDate) >= eit.wDate THEN 0 ELSE eit.wAmount END * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)),
			SUM(eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1))
		FROM cteSpecIOUList eit
		LEFT JOIN #sCurrRate_IOU scr 
			ON eit.wCurrCode = scr.CurrCode
		GROUP BY 
			eit.wAgentCodeIn,
			eit.wType,
			eit.wCurrCode,
			eit.wReturnType


		-- 拎Team
		;WITH cteCreditTeam AS (
			SELECT 
				ct.RowID AS TeamRid,
				ct.TeamName,
				ctm.UserRID
			FROM dbo.CreditTeam ct
			INNER JOIN dbo.CreditTeamMember ctm
				ON ctm.TeamRid = ct.RowID
			WHERE 
				ctm.RecStatus = 'A'
				AND ct.RecStatus = 'A'
		)
		INSERT INTO #sTeamList
		(
			AgentCodeIn,
			TeamRid,
			TeamName,
			UsrRid,
			UsrName
		)
		SELECT 
			DISTINCT
			af.AgentCodeIn,
			ISNULL(ctm.TeamRid, 0),
			ISNULL(ctm.TeamName, ''),
			afd.UsrRid,
			mu.wCName AS UserName
		FROM dbo.AgentFollow af	
		INNER JOIN RollsMary.dbo.mDepartment md
			ON md.wUserLineGrp = ''
			AND md.wCode = 'CENTRALCREDIT'
			AND af.DeptRid = md.RowID
		INNER JOIN dbo.AgentFollowDtl afd
			ON afd.AgentFollowRid = af.OrgRID
			AND afd.YearMth = ''
			AND afd.[Status] = 'A'
			AND afd.IsMainInCharge = 'Y'
		INNER JOIN RollsMary.dbo.mUsr mu
			ON afd.UsrRid = mu.RowID
		LEFT JOIN cteCreditTeam ctm
			ON ctm.UserRID = mu.RowID
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'

		-- 拎佢地既下線
		INSERT INTO #sTmpFollowDnAgentList
		(
			AgentCodeIn,
			LvlAgentCodeIn
		)
		SELECT 
			mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM #sTeamList sal
		INNER JOIN Rollsmary.dbo.mAgentLevel mal
			ON sal.AgentCodeIn = mal.wLvlAgentCodeIn
			AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
			AND mal.wExpireYearMth = ''

		-- Del有跟進人既Agent
		;WITH cteDnFollowedAgent AS (
			SELECT af.AgentCodeIn
			FROM dbo.AgentFollow af	
			INNER JOIN RollsMary.dbo.mDepartment md
				ON md.wUserLineGrp = ''
				AND md.wCode = 'CENTRALCREDIT'
				AND af.DeptRid = md.RowID
			INNER JOIN dbo.AgentFollowDtl afd
				ON afd.AgentFollowRid = af.OrgRID
				AND afd.YearMth = ''
				AND afd.[Status] = 'A'
				AND afd.IsMainInCharge = 'Y'
			INNER JOIN #sTmpFollowDnAgentList stfdal
				ON stfdal.AgentCodeIn = af.AgentCodeIn
		)			
		DELETE stfdal
		FROM #sTmpFollowDnAgentList stfdal
		INNER JOIN cteDnFollowedAgent cdf
			ON cdf.AgentCodeIn = stfdal.AgentCodeIn

		-- 加入跟進人名同Team
		INSERT INTO #sTeamList
		(
			AgentCodeIn,
			TeamRid,
			TeamName,
			UsrRid,
			UsrName,
			IsDownLine
		)
		SELECT 
			DISTINCT
			stfdal.AgentCodeIn,
			stl.TeamRid,
			stl.TeamName + '*',
			stl.UsrRid,
			stl.UsrName + '*',
			'Y'
		FROM #sTeamList stl
		INNER JOIN #sTmpFollowDnAgentList stfdal
			ON stfdal.LvlAgentCodeIn = stl.AgentCodeIn


		INSERT INTO #sTmpCreditFollow
		(
		    RecDate,
		    AgentCodeIn,
		    CreditTeamRID,
		    CreditFollowRID,
		    RecStatus,
		    IsSolutionFail,
		    RecType,
		    CurrCode,
		    TranType,
		    ReturnType,
		    Amt,
		    OverdueAmt,
		    FreezeAmt,
		    PenaltyRtnAmt,
		    AmtHKD,
		    OverdueAmtHKD,
		    FreezeAmtHKD,
		    PenaltyRtnAmtHKD,
		    CrtTimestamp,
		    DataType
		)
		SELECT 
			@sDate AS RecDate,
			sal.AgentCodeIn,
			ISNULL(stl.TeamRid, 0),
			ISNULL(stl.UsrRid, 0),
			'N',			
			CASE WHEN ISNULL(ccs.SolutionStatus, '') = 'FAIL' THEN 'Y' ELSE 'N' END AS IsSolutionFail,
			ISNULL(sai.RecType, 0),
			ISNULL(sai.CurrCode, 'HKD'),
			ISNULL(sai.TranType, 'O'),
			ISNULL(sai.ReturnType, ''),
			ISNULL(sai.Amt, 0),
			ISNULL(sai.OverdueAmt, 0),
			ISNULL(sai.FreezeAmt, 0),
			ISNULL(sai.PenaltyRtnAmt, 0),
			ISNULL(sai.AmtHKD, 0),
			ISNULL(sai.OverdueAmtHKD, 0),
			ISNULL(sai.FreezeAmtHKD, 0),
			ISNULL(sai.PenaltyRtnAmtHKD, 0),
			@sNow AS CrtTimestamp,
			CASE WHEN @sIsCurrent = 'Y' THEN 'LIVE' ELSE 'DATE' END AS DataType
		FROM #sAgentList sal
		LEFT JOIN #sAgent_IOU sai
			ON sai.AgentCodeIn = sal.AgentCodeIn
		LEFT JOIN #sTeamList stl
			ON stl.AgentCodeIn = sai.AgentCodeIn
		LEFT JOIN dbo.CreditControlSolution ccs
			ON ccs.AgentCodeIn = sai.AgentCodeIn
			AND ccs.RecStatus = 'A'

	
		UPDATE stcf SET stcf.RecStatus = 'F'
		FROM #sTmpCreditFollow stcf
		INNER JOIN dbo.CreditControlContact ccc
			ON ccc.AgentCodeIn = stcf.AgentCodeIn
			AND ccc.RecStatus = 'A'
			AND ccc.NextFollowDate > @sDate

		;WITH cteNoticeStatusList AS (
			SELECT
				DISTINCT
				ROW_NUMBER() OVER (PARTITION BY ccn.AgentCodeIn ORDER BY ccn.CrtTimestamp DESC) AS RowNum,
				ccn.AgentCodeIn,
				ccn.ApprovalStatus
			FROM dbo.CreditControlNotice ccn
			INNER JOIN #sAgentList sal
				ON sal.AgentCodeIn = ccn.AgentCodeIn
			WHERE 
				ccn.NoticeDate = @sDate
		)
		UPDATE stcf SET stcf.RecStatus = 'W'
		FROM #sTmpCreditFollow stcf
		INNER JOIN cteNoticeStatusList cnsl
			ON cnsl.AgentCodeIn = stcf.AgentCodeIn
			AND cnsl.RowNum = 1
		WHERE 
			stcf.RecStatus = 'F'
			AND cnsl.ApprovalStatus <> 'A'

		
		IF (@sTryRun = 'N')
		BEGIN
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			IF @sIsCurrent = 'Y'
			BEGIN
				IF (SELECT COUNT(*) FROM dbo.CreditFollowSnapshot cfs WHERE cfs.DataType = 'DATE' AND cfs.RecDate = DATEADD(DAY, -1, @sDate)) = 0
				BEGIN
					INSERT dbo.CreditFollowSnapshot
					(
						RecDate,
						AgentCodeIn,
						CreditTeamRID,
						CreditFollowRID,
						RecStatus,
						IsSolutionFail,
						RecType,
						CurrCode,
						TranType,
						ReturnType,
						Amt,
						OverdueAmt,
						FreezeAmt,
						PenaltyRtnAmt,
						AmtHKD,
						OverdueAmtHKD,
						FreezeAmtHKD,
						PenaltyRtnAmtHKD,
						CrtTimestamp,
						DataType
					)
					SELECT
                        cfs.RecDate,
                        cfs.AgentCodeIn,
                        cfs.CreditTeamRID,
                        cfs.CreditFollowRID,
                        cfs.RecStatus,
                        cfs.IsSolutionFail,
                        cfs.RecType,
                        cfs.CurrCode,
                        cfs.TranType,
                        cfs.ReturnType,
                        cfs.Amt,
                        cfs.OverdueAmt,
                        cfs.FreezeAmt,
                        cfs.PenaltyRtnAmt,
                        cfs.AmtHKD,
                        cfs.OverdueAmtHKD,
                        cfs.FreezeAmtHKD,
                        cfs.PenaltyRtnAmtHKD,
                        cfs.CrtTimestamp,
                        'DATE'
					FROM dbo.CreditFollowSnapshot cfs
					WHERE cfs.DataType = 'LIVE'
				END

				DELETE cfs
				FROM dbo.CreditFollowSnapshot cfs
				WHERE cfs.DataType = 'LIVE'
			END

			INSERT dbo.CreditFollowSnapshot
			(
			    RecDate,
			    AgentCodeIn,
			    CreditTeamRID,
			    CreditFollowRID,
			    RecStatus,
			    IsSolutionFail,
			    RecType,
			    CurrCode,
			    TranType,
			    ReturnType,
			    Amt,
			    OverdueAmt,
			    FreezeAmt,
			    PenaltyRtnAmt,
			    AmtHKD,
			    OverdueAmtHKD,
			    FreezeAmtHKD,
			    PenaltyRtnAmtHKD,
			    CrtTimestamp,
			    DataType
			)
			SELECT 
				stcf.RecDate,
                stcf.AgentCodeIn,
                stcf.CreditTeamRID,
                stcf.CreditFollowRID,
                stcf.RecStatus,
                stcf.IsSolutionFail,
                stcf.RecType,
                stcf.CurrCode,
                stcf.TranType,
                stcf.ReturnType,
                stcf.Amt,
                stcf.OverdueAmt,
                stcf.FreezeAmt,
                stcf.PenaltyRtnAmt,
                stcf.AmtHKD,
                stcf.OverdueAmtHKD,
                stcf.FreezeAmtHKD,
                stcf.PenaltyRtnAmtHKD,
                stcf.CrtTimestamp,
                stcf.DataType
			FROM #sTmpCreditFollow stcf

			IF @sBeginTranCount = 0 AND @@trancount > 0 
			BEGIN
				COMMIT;
			END	
		END
		
		SELECT 
			stcf.RecDate,
            stcf.AgentCodeIn,
            stcf.CreditTeamRID,
            stcf.CreditFollowRID,
            stcf.RecStatus,
            stcf.IsSolutionFail,
            stcf.RecType,
            stcf.CurrCode,
            stcf.TranType,
            stcf.ReturnType,
            stcf.Amt,
            stcf.OverdueAmt,
            stcf.FreezeAmt,
            stcf.PenaltyRtnAmt,
            stcf.AmtHKD,
            stcf.OverdueAmtHKD,
            stcf.FreezeAmtHKD,
            stcf.PenaltyRtnAmtHKD,
            stcf.CrtTimestamp,
            stcf.DataType
		FROM #sTmpCreditFollow stcf
		 			
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        SET @sErrorMessage = @sCatchErrorMessage;

        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList

	IF OBJECT_ID('tempdb..#sAgent_IOU') IS NOT NULL
		DROP TABLE #sAgent_IOU

	IF OBJECT_ID('tempdb..#sTmpCreditFollow') IS NOT NULL
		DROP TABLE #sTmpCreditFollow

	IF OBJECT_ID('tempdb..#sTeamList') IS NOT NULL
		DROP TABLE #sTeamList

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU

	IF OBJECT_ID('tempdb..#sTmpFollowDnAgentList') IS NOT NULL
		DROP TABLE #sTmpFollowDnAgentList
END

GO
