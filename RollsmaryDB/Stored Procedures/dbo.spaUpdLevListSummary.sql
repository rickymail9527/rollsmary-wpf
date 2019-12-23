SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaUpdLevListSummary]
(
	@pAgentCodeIn	AS VARCHAR(14),
	@pMsg			AS varchar(200) OUTPUT
)
AS
	SET NOCOUNT ON;

	DECLARE @dSHRMode		AS varchar(1) = 'N',
			@dUsrRowId		AS bigint,
			@dCurYearMth	AS varchar(6),
			@dDefMainCompNo AS int,
            @sNow			AS DATETIME2(7)

BEGIN TRY
	SELECT @dSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL';
	SELECT @dUsrRowId = RowID FROM mUsr WHERE wUsrId = 'SYSTEM';
	SET @dCurYearMth = CONVERT(VARCHAR(6), GETDATE(), 112);
	SET @dDefMainCompNo = dbo.fnGetMainCompNo(NULL, '');
	SET @pMsg = 'OK';
    SET @sNow = dbo.fnUTC8Now();

	CREATE TABLE #tbl
	(
		[wAgentCodeIn]		VARCHAR(14) NULL,
		[wLvlAgentCodeIn]	VARCHAR(14) NULL,
		[wType]				varchar(10) NULL,
		[wLevel]			int NULL,
		[wIsShare]			int NULL,
		[wShareLevel]		int NULL,
		[wShareLevel_Grp]	int NULL,
		[wLvlShareLevel]	int NULL,
		[wGroupHasCapital]	bit NULL,
		[wSHRGroup]			varchar(18) NULL,
		[wAgentCodeIn_Grp]  VARCHAR(14) NULL,
		[wEffectYearMth]	VARCHAR(6) NULL
	);

	WITH tAgentLev_GetLev_Share AS (
		-- Need to group because some old setting have two different AgentLevel with same agent
		-- eg get min wagentlevel if same agent have 2 ShareGrp with same sharelevel (早期問題) (eg. AAQ111 [1000031210],  201208)
		SELECT v.wAgentCodeIn, v.wEffectYearMth, v.wExpireYearMth, MIN(v.wAgentLevel) AS wAgentLevel, MAX(v.wShareLevel) AS wShareLevel
			From mAgentLevel AS v 
				-- Find Current ShareLevel of wAgentCodeIn (use Max), 
				-- eg. ZXB227 [4000029663] normal, AAQ111 [1000031210][201208] problem
				INNER JOIN (SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, MAX(wShareLevel) AS wMaxLevel FROM mAgentLevel GROUP BY wAgentCodeIn, wEffectYearMth, wExpireYearMth) AS v2
					ON v2.wAgentCodeIn = v.wAgentCodeIn AND v2.wMaxLevel = v.wShareLevel AND v2.wEffectYearMth = v.wEffectYearMth AND v2.wExpireYearMth = v.wExpireYearMth
			WHERE v.wIsShareGrp ='Y' AND v.wAgentCodeIn = @pAgentCodeIn
			GROUP BY v.wAgentCodeIn, v.wEffectYearMth, v.wExpireYearMth
	)
	--- 其他卡 (公司 & 月結獎金暫存卡 & 過數卡)
	, tOtherAccount AS (
		SELECT wAgentCodeIn, wAgentCodeIn AS wLvlAgentCodeIn, wType
			FROM mAgent WHERE wType IN ('STOREC','STORE','SYS') AND wAgentCodeIn = @pAgentCodeIn
    ), tSelect AS (
		--- 其他卡 (公司 & 月結獎金暫存卡 & 過數卡)
		SELECT o.wAgentCodeIn, o.wLvlAgentCodeIn, o.wType, 0 AS wRequestLevel, 0 AS wShareLevel, 0 AS wShareLevel_Grp, 0 AS wLvlShareLevel, 0 AS wGroupHasCapital
			,(CASE WHEN @dSHRMode = 'Y' THEN o.wLvlAgentCodeIn ELSE '' END) AS wSHRGroup, NULL AS wAgentCodeIn_Grp
			,'' AS wEffectYearMth, '' AS wExpireYearMth
			FROM tOtherAccount AS o
		-- 大股東 (1), 股東組 (2), 股東 (3), 代理 (7)
		-- v.wAgentLevel - g.wAgentLevel (to find 2nd Share Group)
		-- eg. Agent level 5, the Related Share Group's Agent Level is 4 (not sharelevel), the 5-4+2=3 is Share Level
		UNION ALL
		SELECT l.wAgentCodeIn, l.wLvlAgentCodeIn, l.wType,
				-- if Level >3, set to Level 7
				(CASE WHEN (l.wAgentLevel - ISNULL(glv.wAgentLevel,2)+2) > 3 THEN 7 
					  ELSE (l.wAgentLevel - ISNULL(glv.wAgentLevel,2)+2) END) AS wRequestLevel,				
                ISNULL(g.wShareLevel,0) AS wShareLevel, glv.wShareLevel AS wShareLevel_Grp, ISNULL(l.wShareLevel,0) AS wLvlShareLevel,
                l.wGroupHasCapital,	ISNULL(ag.wAgentCodeIn_Grp, ISNULL(l.wLvlAgentCodeIn, '')) AS wSHRGroup, ag.wAgentCodeIn_Grp,
				ISNULL(l.wEffectYearMth, @dCurYearMth) AS wEffectYearMth, ISNULL(l.wExpireYearMth, '') AS wExpireYearMth
			FROM mAgentLevel AS l
				 LEFT OUTER JOIN tAgentLev_GetLev_Share AS g ON g.wAgentCodeIn = l.wAgentCodeIn AND g.wEffectYearMth = l.wEffectYearMth AND g.wExpireYearMth = l.wExpireYearMth
				 LEFT OUTER JOIN mAgentGroup AS ag ON ag.wAgentCodeIn = l.wLvlAgentCodeIn
				-- user to find 2nd Share's Agent at mAgentLevel (eg.1000031530), use for @pBaseOnShareLevel='Y'
				 LEFT OUTER JOIN tAgentLev_GetLev_Share AS glv ON glv.wAgentCodeIn = l.wAgentCodeIn AND glv.wEffectYearMth = l.wEffectYearMth 
								 AND glv.wExpireYearMth = l.wExpireYearMth AND glv.wShareLevel=l.wShareLevel
			WHERE l.wAgentCodeIn = @pAgentCodeIn
	), tPeriod AS (
		SELECT wAgentCodeIn, wLvlAgentCodeIn, wType, wRequestLevel, wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital, wSHRGroup, wAgentCodeIn_Grp,
			  (p.wYear + p.wMonth) AS wEffectYearMth, wExpireYearMth,
			   (CASE WHEN (SELECT COUNT(1)
					FROM eCreditTran AS e 
						INNER JOIN
						(SELECT wAgentCodeIn, MAX(wCurDateTime) AS wInputDateTime FROM eCreditTran 
							WHERE CONVERT(DATE, wCurDateTime) <= p.wEndDate
							GROUP BY wAgentCodeIn) AS c ON e.wAgentCodeIn=c.wAgentCodeIn AND e.wCurDateTime=c.wInputDateTime
					WHERE (e.wCapitalAmt > 0 OR e.wForeignCapitalAmt > 0)
						AND CONVERT(DATE,e.wCurDateTime) <= p.wEndDate AND e.wAgentCodeIn = s.wAgentCodeIn) > 0 THEN 1 ELSE 0 END) AS wIsShare
			FROM tSelect AS s 
				 LEFT OUTER JOIN dbo.mSettlePeriod AS p 
						ON p.wYear + p.wMonth >= s.wEffectYearMth 
						AND p.wYear + p.wMonth <= (CASE WHEN ISNULL(wExpireYearMth,'') = '' THEN @dCurYearMth ELSE wExpireYearMth END)
						AND p.wCompNo = @dDefMainCompNo
	)
	INSERT INTO #tbl
    	(wAgentCodeIn, wLvlAgentCodeIn, wType, wLevel, wIsShare, wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital, wSHRGroup, wAgentCodeIn_Grp, wEffectYearMth)
		--- 其他卡 (公司 & 月結獎金暫存卡 & 過數卡)
		SELECT 
        	wAgentCodeIn, wLvlAgentCodeIn, wType, wRequestLevel, wIsShare, wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital, wSHRGroup, wAgentCodeIn_Grp, wEffectYearMth
        FROM tPeriod;

	DECLARE @trancount	AS int;	
	SET @trancount = @@TRANCOUNT;

	IF @trancount = 0
		BEGIN TRANSACTION;
	ELSE
		SAVE TRANSACTION spaUpdLevListSummary;

	DELETE d
		FROM dbo.eLevListSummary AS d 
			 LEFT OUTER JOIN #tbl AS t ON t.wAgentCodeIn = d.wAgentCodeIn AND t.wLvlAgentCodeIn = d.wLvlAgentCodeIn AND t.wLevel = d.wLevel 
										  AND t.wEffectYearMth = d.wEffectYearMth AND t.wType = d.wType
		WHERE t.wAgentCodeIn IS NULL AND d.wAgentCodeIn = @pAgentCodeIn;

	UPDATE d SET d.wLevel = t.wLevel, d.wIsShare = t.wIsShare, d.wShareLevel = t.wShareLevel, d.wShareLevel_Grp = t.wShareLevel_Grp, d.wLvlShareLevel = t.wLvlShareLevel
		,d.wGroupHasCapital = t.wGroupHasCapital, d.wSHRGroup = t.wSHRGroup, d.wAgentCodeIn_Grp = t.wAgentCodeIn_Grp, d.wUpdBy = @dUsrRowId, d.wUpdDt = @sNow
		FROM #tbl AS t INNER JOIN dbo.eLevListSummary AS d ON t.wAgentCodeIn = d.wAgentCodeIn AND t.wLvlAgentCodeIn = d.wLvlAgentCodeIn AND t.wLevel = d.wLevel 
															  AND t.wEffectYearMth = d.wEffectYearMth AND t.wType = d.wType;

	INSERT INTO dbo.eLevListSummary(wAgentCodeIn, wLvlAgentCodeIn, wType, wLevel, wIsShare, wShareLevel, wShareLevel_Grp, wLvlShareLevel, wGroupHasCapital, wSHRGroup, wAgentCodeIn_Grp
		,wEffectYearMth, wCrtBy, wCrtDt)
		SELECT t.wAgentCodeIn, t.wLvlAgentCodeIn, t.wType, t.wLevel, t.wIsShare, t.wShareLevel, t.wShareLevel_Grp, t.wLvlShareLevel, t.wGroupHasCapital, t.wSHRGroup, t.wAgentCodeIn_Grp,
			t.wEffectYearMth, @dUsrRowId, @sNow
			FROM #tbl AS t 
				 LEFT OUTER JOIN dbo.eLevListSummary AS d ON t.wAgentCodeIn = d.wAgentCodeIn AND t.wLvlAgentCodeIn = d.wLvlAgentCodeIn AND t.wLevel = d.wLevel 
															 AND t.wEffectYearMth = d.wEffectYearMth AND t.wType = d.wType
			WHERE d.wAgentCodeIn IS NULL;

	IF @trancount = 0
	BEGIN
		IF @pMsg = 'OK'
			COMMIT;
		ELSE
			ROLLBACK;
	END
END TRY
BEGIN CATCH
	-- Whoops, there was an error
	DECLARE @xstate int;
	SET @xstate = XACT_STATE();
	IF @xstate = -1
		ROLLBACK;
	IF @xstate = 1 AND @trancount = 0
		ROLLBACK;
	IF @xstate = 1 AND @trancount > 0
		ROLLBACK TRANSACTION spaUpdLevListSummary;

	SET @pMsg = 'SYSTEM_ERROR';
			
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();
	EXEC [spa].[WriteErrorLog]
	--(
		@pMainCompNo	= NULL,
		@pCompNo		= NULL,
		@pLogCode		= N'[dbo].[spaUpdLevListSummary]',  -- Name of stored procedure or predined event code
		@pLogInfo		= @ErrMsg, -- User define log message
		@pRtnCode		= @dRtnCode OUTPUT,
		@pErrMsg		= @ErrMsg OUTPUT;
	--)
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH



GO
