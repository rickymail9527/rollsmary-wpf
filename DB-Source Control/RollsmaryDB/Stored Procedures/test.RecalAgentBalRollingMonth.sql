SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[RecalAgentBalRollingMonth] (
    --EXEC util.RecalAgentBalRollingMonth '', '201510', 0, '', 'Y', 'N'
    @pAgentCodeIn VARCHAR(14) = '',
    @pFYearMth	   VARCHAR(6)		= '',
	@pTYearMth		VARCHAR(6)		= '',
    @pCompNo	   INT		= 0,
    @pCageCodeIn  VARCHAR(14) = '',
    @pPreview	   VARCHAR	= 'Y',
    @pUpdate	   VARCHAR	= 'N'
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    CREATE TABLE #sAgentBalRollingMonth (
	   wAgentCodeIn			    VARCHAR(14)    NOT NULL,
	   wCompNo				    INT		    NOT NULL,
	   wCageCodeIn				    VARCHAR(14)    NOT NULL,
	   wCurrCode				    VARCHAR(3)	    NOT NULL,
	   wYearMth				    VARCHAR(6)	    NOT NULL,
	   wRollingAPlay			    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayHKD			    NUMERIC(22, 4) NOT NULL,
	   wRollingKeyAPlay			    NUMERIC(22, 4) NOT NULL,
	   wRollingKeyAPlayHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingClosedAPlay		    NUMERIC(22, 4) NOT NULL,
	   wRollingClosedAPlayHKD	    NUMERIC(22, 4) NOT NULL,
	   wTelAPlay				    NUMERIC(22, 4) NOT NULL,
	   wTelAPlayHKD			    NUMERIC(22, 4) NOT NULL,
	   wRollingInstantSettledAPlay    NUMERIC(22, 4) NOT NULL,
	   wRollingInstantSettledAPlayHKD NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeC		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeS		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeI		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeCI		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeMI		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeCHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeSHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeIHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeCIHKD	    NUMERIC(22, 4) NOT NULL,
	   wRollingAPlayTypeMIHKD	    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlay			    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayHKD			    NUMERIC(22, 4) NOT NULL,
	   wRollingKeyBPlay			    NUMERIC(22, 4) NOT NULL,
	   wRollingKeyBPlayHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingClosedBPlay		    NUMERIC(22, 4) NOT NULL,
	   wRollingClosedBPlayHKD	    NUMERIC(22, 4) NOT NULL,
	   wTelBPlay				    NUMERIC(22, 4) NOT NULL,
	   wTelBPlayHKD			    NUMERIC(22, 4) NOT NULL,
	   wRollingInstantSettledBPlay    NUMERIC(22, 4) NOT NULL,
	   wRollingInstantSettledBPlayHKD NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeC		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeS		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeI		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeCI		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeMI		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeCHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeSHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeIHKD		    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeCIHKD	    NUMERIC(22, 4) NOT NULL,
	   wRollingBPlayTypeMIHKD	    NUMERIC(22, 4) NOT NULL,
	   wForeignTran			    NUMERIC(22, 4) NOT NULL,
	   wForeignTranHKD			    NUMERIC(22, 4) NOT NULL,
	   wWinLossAPlay			    NUMERIC(22, 4) NOT NULL,
	   wWinLossAPlayHKD			    NUMERIC(22, 4) NOT NULL,
	   wWinLossTelAPlay			    NUMERIC(22, 4) NOT NULL,
	   wWinLossTelAPlayHKD		    NUMERIC(22, 4) NOT NULL,
	   wWinLossBPlay			    NUMERIC(22, 4) NOT NULL,
	   wWinLossBPlayHKD			    NUMERIC(22, 4) NOT NULL,
	   wWinLossTelBPlay			    NUMERIC(22, 4) NOT NULL,
	   wWinLossTelBPlayHKD		    NUMERIC(22, 4) NOT NULL,
	   wWinLossForeign			    NUMERIC(22, 4) NOT NULL,
	   wWinLossForeignHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlay_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeC_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeS_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeMI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeSHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeMIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlay_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeC_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeS_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeMI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeSHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeMIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wEasyBetAPlay      NUMERIC(22, 4) NOT NULL,
		wEasyBetAPlayHKD      NUMERIC(22, 4) NOT NULL,
		wEasyBetBPlay      NUMERIC(22, 4) NOT NULL,
		wEasyBetBPlayHKD      NUMERIC(22, 4) NOT NULL
    );
    -----------------------------------------------

    INSERT INTO #sAgentBalRollingMonth
    SELECT
	   mabrd.wAgentCodeIn,
	   mabrd.wCompNo,
	   mabrd.wCageCodeIn,
	   mabrd.wCurrCode,
	   mabrd.wYearMth,
	   wRollingAPlay = SUM(mabrd.wRollingAPlay) ,
	   wRollingAPlayHKD = SUM(mabrd.wRollingAPlayHKD) ,
	   wRollingKeyAPlay = SUM(mabrd.wRollingKeyAPlay) ,
	   wRollingKeyAPlayHKD = SUM(mabrd.wRollingKeyAPlayHKD) ,
	   wRollingClosedAPlay = SUM(mabrd.wRollingClosedAPlay) ,
	   wRollingClosedAPlayHKD = SUM(mabrd.wRollingClosedAPlayHKD) ,
	   wTelAPlay = SUM(mabrd.wTelAPlay) ,
	   wTelAPlayHKD = SUM(mabrd.wTelAPlayHKD) ,
	   wRollingInstantSettledAPlay = SUM(mabrd.wRollingInstantSettledAPlay) ,
	   wRollingInstantSettledAPlayHKD = SUM(mabrd.wRollingInstantSettledAPlayHKD) ,
	   wRollingAPlayTypeC = SUM(mabrd.wRollingAPlayTypeC) ,
	   wRollingAPlayTypeS = SUM(mabrd.wRollingAPlayTypeS) ,
	   wRollingAPlayTypeI = SUM(mabrd.wRollingAPlayTypeI) ,
	   wRollingAPlayTypeCI = SUM(mabrd.wRollingAPlayTypeCI) ,
	   wRollingAPlayTypeMI = SUM(mabrd.wRollingAPlayTypeMI) ,
	   wRollingAPlayTypeCHKD = SUM(mabrd.wRollingAPlayTypeCHKD) ,
	   wRollingAPlayTypeSHKD = SUM(mabrd.wRollingAPlayTypeSHKD) ,
	   wRollingAPlayTypeIHKD = SUM(mabrd.wRollingAPlayTypeIHKD) ,
	   wRollingAPlayTypeCIHKD = SUM(mabrd.wRollingAPlayTypeCIHKD) ,
	   wRollingAPlayTypeMIHKD = SUM(mabrd.wRollingAPlayTypeMIHKD) ,
	   wRollingBPlay = SUM(mabrd.wRollingBPlay) ,
	   wRollingBPlayHKD = SUM(mabrd.wRollingBPlayHKD) ,
	   wRollingKeyBPlay = SUM(mabrd.wRollingKeyBPlay) ,
	   wRollingKeyBPlayHKD = SUM(mabrd.wRollingKeyBPlayHKD) ,
	   wRollingClosedBPlay = SUM(mabrd.wRollingClosedBPlay) ,
	   wRollingClosedBPlayHKD = SUM(mabrd.wRollingClosedBPlayHKD) ,
	   wTelBPlay = SUM(mabrd.wTelBPlay) ,
	   wTelBPlayHKD = SUM(mabrd.wTelBPlayHKD) ,
	   wRollingInstantSettledBPlay = SUM(mabrd.wRollingInstantSettledBPlay) ,
	   wRollingInstantSettledBPlayHKD = SUM(mabrd.wRollingInstantSettledBPlayHKD) ,
	   wRollingBPlayTypeC = SUM(mabrd.wRollingBPlayTypeC) ,
	   wRollingBPlayTypeS = SUM(mabrd.wRollingBPlayTypeS) ,
	   wRollingBPlayTypeI = SUM(mabrd.wRollingBPlayTypeI) ,
	   wRollingBPlayTypeCI = SUM(mabrd.wRollingBPlayTypeCI) ,
	   wRollingBPlayTypeMI = SUM(mabrd.wRollingBPlayTypeMI) ,
	   wRollingBPlayTypeCHKD = SUM(mabrd.wRollingBPlayTypeCHKD) ,
	   wRollingBPlayTypeSHKD = SUM(mabrd.wRollingBPlayTypeSHKD) ,
	   wRollingBPlayTypeIHKD = SUM(mabrd.wRollingBPlayTypeIHKD) ,
	   wRollingBPlayTypeCIHKD = SUM(mabrd.wRollingBPlayTypeCIHKD) ,
	   wRollingBPlayTypeMIHKD = SUM(mabrd.wRollingBPlayTypeMIHKD) ,
	   wForeignTran = SUM(mabrd.wForeignTran) ,
	   wForeignTranHKD = SUM(mabrd.wForeignTranHKD) ,
	   wWinLossAPlay = SUM(mabrd.wWinLossAPlay) ,
	   wWinLossAPlayHKD = SUM(mabrd.wWinLossAPlayHKD) ,
	   wWinLossTelAPlay = SUM(mabrd.wWinLossTelAPlay) ,
	   wWinLossTelAPlayHKD = SUM(mabrd.wWinLossTelAPlayHKD) ,
	   wWinLossBPlay = SUM(mabrd.wWinLossBPlay) ,
	   wWinLossBPlayHKD = SUM(mabrd.wWinLossBPlayHKD) ,
	   wWinLossTelBPlay = SUM(mabrd.wWinLossTelBPlay) ,
	   wWinLossTelBPlayHKD = SUM(mabrd.wWinLossTelBPlayHKD) ,
	   wWinLossForeign = SUM(mabrd.wWinLossForeign) ,
	   wWinLossForeignHKD = SUM(mabrd.wWinLossForeignHKD) ,
	   wRollingAPlay_WithoutInstant = SUM(mabrd.wRollingAPlay_WithoutInstant) ,
	   wRollingAPlayHKD_WithoutInstant = SUM(mabrd.wRollingAPlayHKD_WithoutInstant) ,
	   wRollingAPlayTypeC_WithoutInstant = SUM(mabrd.wRollingAPlayTypeC_WithoutInstant) ,
	   wRollingAPlayTypeS_WithoutInstant = SUM(mabrd.wRollingAPlayTypeS_WithoutInstant) ,
	   wRollingAPlayTypeI_WithoutInstant = SUM(mabrd.wRollingAPlayTypeI_WithoutInstant) ,
	   wRollingAPlayTypeCI_WithoutInstant = SUM(mabrd.wRollingAPlayTypeCI_WithoutInstant) ,
	   wRollingAPlayTypeMI_WithoutInstant = SUM(mabrd.wRollingAPlayTypeMI_WithoutInstant) ,
	   wRollingAPlayTypeCHKD_WithoutInstant = SUM(mabrd.wRollingAPlayTypeCHKD_WithoutInstant) ,
	   wRollingAPlayTypeSHKD_WithoutInstant = SUM(mabrd.wRollingAPlayTypeSHKD_WithoutInstant) ,
	   wRollingAPlayTypeIHKD_WithoutInstant = SUM(mabrd.wRollingAPlayTypeIHKD_WithoutInstant) ,
	   wRollingAPlayTypeCIHKD_WithoutInstant = SUM(mabrd.wRollingAPlayTypeCIHKD_WithoutInstant) ,
	   wRollingAPlayTypeMIHKD_WithoutInstant = SUM(mabrd.wRollingAPlayTypeMIHKD_WithoutInstant) ,
	   wRollingBPlay_WithoutInstant = SUM(mabrd.wRollingBPlay_WithoutInstant) ,
	   wRollingBPlayHKD_WithoutInstant = SUM(mabrd.wRollingBPlayHKD_WithoutInstant) ,
       wRollingBPlayTypeC_WithoutInstant = SUM(mabrd.wRollingBPlayTypeC_WithoutInstant) ,
	   wRollingBPlayTypeS_WithoutInstant = SUM(mabrd.wRollingBPlayTypeS_WithoutInstant) ,
	   wRollingBPlayTypeI_WithoutInstant = SUM(mabrd.wRollingBPlayTypeI_WithoutInstant) ,
	   wRollingBPlayTypeCI_WithoutInstant = SUM(mabrd.wRollingBPlayTypeCI_WithoutInstant) ,
	   wRollingBPlayTypeMI_WithoutInstant = SUM(mabrd.wRollingBPlayTypeMI_WithoutInstant) ,
	   wRollingBPlayTypeCHKD_WithoutInstant = SUM(mabrd.wRollingBPlayTypeCHKD_WithoutInstant) ,
	   wRollingBPlayTypeSHKD_WithoutInstant = SUM(mabrd.wRollingBPlayTypeSHKD_WithoutInstant) ,
	   wRollingBPlayTypeIHKD_WithoutInstant = SUM(mabrd.wRollingBPlayTypeIHKD_WithoutInstant) ,
	   wRollingBPlayTypeCIHKD_WithoutInstant = SUM(mabrd.wRollingBPlayTypeCIHKD_WithoutInstant) ,
	   wRollingBPlayTypeMIHKD_WithoutInstant = SUM(mabrd.wRollingBPlayTypeMIHKD_WithoutInstant) ,
       wEasyBetAPlay = SUM(mabrd.wEasyBetAPlay) ,
	   wEasyBetAPlayHKD = SUM(mabrd.wEasyBetAPlayHKD) ,
       wEasyBetBPlay = SUM(mabrd.wEasyBetBPlay) ,
	   wEasyBetBPlayHKD = SUM(mabrd.wEasyBetBPlayHKD)
    FROM test.mAgentBalRollingDay mabrd
	WHERE (   @pAgentCodeIn = ''
		    OR mabrd.wAgentCodeIn = @pAgentCodeIn
		)
		AND (   (	ISNULL(@pFYearMth, '') = ''
					  OR mabrd.wYearMth >= @pFYearMth
				)
				    AND (   ISNULL(@pTYearMth, '') = ''
					OR mabrd.wYearMth <= @pTYearMth
				)
			)
		AND (   @pCompNo = 0
			   OR mabrd.wCompNo = @pCompNo
		    )
		AND (   @pCageCodeIn = ''
			   OR mabrd.wCageCodeIn = @pCageCodeIn
		    )
	Group by mabrd.wAgentCodeIn, mabrd.wCompNo, mabrd.wCageCodeIn, mabrd.wCurrCode,mabrd.wYearMth;

    SELECT
	   mabrm.wAgentCodeIn,
	   mabrm.wCompNo,
	   mabrm.wCageCodeIn,
	   mabrm.wCurrCode,
	   mabrm.wYearMth,
	   mabrm.wRollingAPlay,
	   mabrm.wRollingAPlayHKD,
	   mabrm.wRollingKeyAPlay,
	   mabrm.wRollingKeyAPlayHKD,
	   mabrm.wRollingClosedAPlay,
	   mabrm.wRollingClosedAPlayHKD,
	   mabrm.wTelAPlay,
	   mabrm.wTelAPlayHKD,
	   mabrm.wRollingInstantSettledAPlay,
	   mabrm.wRollingInstantSettledAPlayHKD,
	   mabrm.wRollingAPlayTypeC,
	   mabrm.wRollingAPlayTypeS,
	   mabrm.wRollingAPlayTypeI,
	   mabrm.wRollingAPlayTypeCI,
	   mabrm.wRollingAPlayTypeMI,
	   mabrm.wRollingAPlayTypeCHKD,
	   mabrm.wRollingAPlayTypeSHKD,
	   mabrm.wRollingAPlayTypeIHKD,
	   mabrm.wRollingAPlayTypeCIHKD,
	   mabrm.wRollingAPlayTypeMIHKD,
	   mabrm.wRollingBPlay,
	   mabrm.wRollingBPlayHKD,
	   mabrm.wRollingKeyBPlay,
	   mabrm.wRollingKeyBPlayHKD,
	   mabrm.wRollingClosedBPlay,
	   mabrm.wRollingClosedBPlayHKD,
	   mabrm.wTelBPlay,
	   mabrm.wTelBPlayHKD,
	   mabrm.wRollingInstantSettledBPlay,
	   mabrm.wRollingInstantSettledBPlayHKD,
	   mabrm.wRollingBPlayTypeC,
	   mabrm.wRollingBPlayTypeS,
	   mabrm.wRollingBPlayTypeI,
	   mabrm.wRollingBPlayTypeCI,
	   mabrm.wRollingBPlayTypeMI,
	   mabrm.wRollingBPlayTypeCHKD,
	   mabrm.wRollingBPlayTypeSHKD,
	   mabrm.wRollingBPlayTypeIHKD,
	   mabrm.wRollingBPlayTypeCIHKD,
	   mabrm.wRollingBPlayTypeMIHKD,
	   mabrm.wForeignTran,
	   mabrm.wForeignTranHKD,
	   mabrm.wWinLossAPlay,
	   mabrm.wWinLossAPlayHKD,
	   mabrm.wWinLossTelAPlay,
	   mabrm.wWinLossTelAPlayHKD,
	   mabrm.wWinLossBPlay,
	   mabrm.wWinLossBPlayHKD,
	   mabrm.wWinLossTelBPlay,
	   mabrm.wWinLossTelBPlayHKD,
	   mabrm.wWinLossForeign,
	   mabrm.wWinLossForeignHKD,
	   mabrm.wRollingAPlay_WithoutInstant,
		mabrm.wRollingAPlayHKD_WithoutInstant,
		mabrm.wRollingAPlayTypeC_WithoutInstant,
		mabrm.wRollingAPlayTypeS_WithoutInstant,
		mabrm.wRollingAPlayTypeI_WithoutInstant,
		mabrm.wRollingAPlayTypeCI_WithoutInstant,
		mabrm.wRollingAPlayTypeMI_WithoutInstant,
		mabrm.wRollingAPlayTypeCHKD_WithoutInstant,
		mabrm.wRollingAPlayTypeSHKD_WithoutInstant,
		mabrm.wRollingAPlayTypeIHKD_WithoutInstant,
		mabrm.wRollingAPlayTypeCIHKD_WithoutInstant,
		mabrm.wRollingAPlayTypeMIHKD_WithoutInstant,
		mabrm.wRollingBPlay_WithoutInstant,
		mabrm.wRollingBPlayHKD_WithoutInstant,
		mabrm.wRollingBPlayTypeC_WithoutInstant,
		mabrm.wRollingBPlayTypeS_WithoutInstant,
		mabrm.wRollingBPlayTypeI_WithoutInstant,
		mabrm.wRollingBPlayTypeCI_WithoutInstant,
		mabrm.wRollingBPlayTypeMI_WithoutInstant,
		mabrm.wRollingBPlayTypeCHKD_WithoutInstant,
		mabrm.wRollingBPlayTypeSHKD_WithoutInstant,
		mabrm.wRollingBPlayTypeIHKD_WithoutInstant,
		mabrm.wRollingBPlayTypeCIHKD_WithoutInstant,
		mabrm.wRollingBPlayTypeMIHKD_WithoutInstant,
		mabrm.wEasyBetAPlay,
		mabrm.wEasyBetAPlayHKD,
		mabrm.wEasyBetBPlay,
		mabrm.wEasyBetBPlayHKD
    INTO #sOldRecord
    FROM test.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
    WHERE (   @pAgentCodeIn = ''
		    OR mabrm.wAgentCodeIn = @pAgentCodeIn
		)
		AND (   (	ISNULL(@pFYearMth, '') = ''
					  OR mabrm.wYearMth >= @pFYearMth
				)
				    AND (   ISNULL(@pTYearMth, '') = ''
					OR mabrm.wYearMth <= @pTYearMth
				)
			)
		AND (   @pCompNo = 0
			   OR mabrm.wCompNo = @pCompNo
		    )
		AND (   @pCageCodeIn = ''
			   OR mabrm.wCageCodeIn = @pCageCodeIn
		    );

    SELECT *
    INTO #sToDo
    FROM
    (   SELECT
		  'NEW' AS wStatus,
		  *
	   FROM (SELECT * FROM #sAgentBalRollingMonth AS sabrd EXCEPT SELECT * FROM #sOldRecord AS sor) AS T1
	   UNION ALL
	   SELECT
		  'OLD' AS wStatus,
		  *
	   FROM (SELECT * FROM #sOldRecord AS sor EXCEPT SELECT * FROM #sAgentBalRollingMonth AS sabrd) AS T2
    ) AS Preview;

    IF @pPreview = 'Y'
    BEGIN
	   SELECT *
	   FROM #sToDo AS std
	   ORDER BY std.wYearMth,
			  std.wAgentCodeIn,
			  std.wCompNo,
			  std.wCageCodeIn,
			  std.wCurrCode,
			  std.wStatus;
    END;

    IF @pUpdate = 'Y'
    BEGIN
	   DECLARE @sNow DATETIME2;
	   SET @sNow = dbo.fnUTC8Now();

	   DELETE abrm
	   FROM test.mAgentBalRollingMonth AS abrm WITH (NOLOCK)
	   INNER JOIN #sToDo AS std ON std.wAgentCodeIn = abrm.wAgentCodeIn
							 AND std.wCageCodeIn = abrm.wCageCodeIn
							 AND std.wCompNo = abrm.wCompNo
							 AND std.wCurrCode = abrm.wCurrCode
							 AND std.wYearMth = abrm.wYearMth
							 AND std.wStatus = 'OLD';

	   INSERT INTO test.mAgentBalRollingMonth(
									   wAgentCodeIn,
									   wCompNo,
									   wCageCodeIn,
									   wCurrCode,
									   wYearMth,
									   wYear,
									   wRollingAPlay,
									   wRollingAPlayHKD,
									   wRollingKeyAPlay,
									   wRollingKeyAPlayHKD,
									   wRollingClosedAPlay,
									   wRollingClosedAPlayHKD,
									   wTelAPlay,
									   wTelAPlayHKD,
									   wRollingInstantSettledAPlay,
									   wRollingInstantSettledAPlayHKD,
									   wRollingAPlayTypeC,
									   wRollingAPlayTypeS,
									   wRollingAPlayTypeI,
									   wRollingAPlayTypeCI,
									   wRollingAPlayTypeMI,
									   wRollingAPlayTypeCHKD,
									   wRollingAPlayTypeSHKD,
									   wRollingAPlayTypeIHKD,
									   wRollingAPlayTypeCIHKD,
									   wRollingAPlayTypeMIHKD,
									   wRollingBPlay,
									   wRollingBPlayHKD,
									   wRollingKeyBPlay,
									   wRollingKeyBPlayHKD,
									   wRollingClosedBPlay,
									   wRollingClosedBPlayHKD,
									   wTelBPlay,
									   wTelBPlayHKD,
									   wRollingInstantSettledBPlay,
									   wRollingInstantSettledBPlayHKD,
									   wRollingBPlayTypeC,
									   wRollingBPlayTypeS,
									   wRollingBPlayTypeI,
									   wRollingBPlayTypeCI,
									   wRollingBPlayTypeMI,
									   wRollingBPlayTypeCHKD,
									   wRollingBPlayTypeSHKD,
									   wRollingBPlayTypeIHKD,
									   wRollingBPlayTypeCIHKD,
									   wRollingBPlayTypeMIHKD,
									   wForeignTran,
									   wForeignTranHKD,
									   wWinLossAPlay,
									   wWinLossAPlayHKD,
									   wWinLossTelAPlay,
									   wWinLossTelAPlayHKD,
									   wWinLossBPlay,
									   wWinLossBPlayHKD,
									   wWinLossTelBPlay,
									   wWinLossTelBPlayHKD,
									   wWinLossForeign,
									   wWinLossForeignHKD,
									   wUpdDt,
									   wRollingAPlay_WithoutInstant,
										wRollingAPlayHKD_WithoutInstant,
										wRollingAPlayTypeC_WithoutInstant,
										wRollingAPlayTypeS_WithoutInstant,
										wRollingAPlayTypeI_WithoutInstant,
										wRollingAPlayTypeCI_WithoutInstant,
										wRollingAPlayTypeMI_WithoutInstant,
										wRollingAPlayTypeCHKD_WithoutInstant,
										wRollingAPlayTypeSHKD_WithoutInstant,
										wRollingAPlayTypeIHKD_WithoutInstant,
										wRollingAPlayTypeCIHKD_WithoutInstant,
										wRollingAPlayTypeMIHKD_WithoutInstant,
										wRollingBPlay_WithoutInstant,
										wRollingBPlayHKD_WithoutInstant,
										wRollingBPlayTypeC_WithoutInstant,
										wRollingBPlayTypeS_WithoutInstant,
										wRollingBPlayTypeI_WithoutInstant,
										wRollingBPlayTypeCI_WithoutInstant,
										wRollingBPlayTypeMI_WithoutInstant,
										wRollingBPlayTypeCHKD_WithoutInstant,
										wRollingBPlayTypeSHKD_WithoutInstant,
										wRollingBPlayTypeIHKD_WithoutInstant,
										wRollingBPlayTypeCIHKD_WithoutInstant,
										wRollingBPlayTypeMIHKD_WithoutInstant,
										wEasyBetAPlay,
										wEasyBetAPlayHKD,
										wEasyBetBPlay,
										wEasyBetBPlayHKD
								    )
	   SELECT
		  sabrd.wAgentCodeIn,
		  sabrd.wCompNo,
		  sabrd.wCageCodeIn,
		  sabrd.wCurrCode,
		  sabrd.wYearMth,
		  LEFT(sabrd.wYearMth,4),
		  sabrd.wRollingAPlay,
		  sabrd.wRollingAPlayHKD,
		  sabrd.wRollingKeyAPlay,
		  sabrd.wRollingKeyAPlayHKD,
		  sabrd.wRollingClosedAPlay,
		  sabrd.wRollingClosedAPlayHKD,
		  sabrd.wTelAPlay,
		  sabrd.wTelAPlayHKD,
		  sabrd.wRollingInstantSettledAPlay,
		  sabrd.wRollingInstantSettledAPlayHKD,
		  sabrd.wRollingAPlayTypeC,
		  sabrd.wRollingAPlayTypeS,
		  sabrd.wRollingAPlayTypeI,
		  sabrd.wRollingAPlayTypeCI,
		  sabrd.wRollingAPlayTypeMI,
		  sabrd.wRollingAPlayTypeCHKD,
		  sabrd.wRollingAPlayTypeSHKD,
		  sabrd.wRollingAPlayTypeIHKD,
		  sabrd.wRollingAPlayTypeCIHKD,
		  sabrd.wRollingAPlayTypeMIHKD,
		  sabrd.wRollingBPlay,
		  sabrd.wRollingBPlayHKD,
		  sabrd.wRollingKeyBPlay,
		  sabrd.wRollingKeyBPlayHKD,
		  sabrd.wRollingClosedBPlay,
		  sabrd.wRollingClosedBPlayHKD,
		  sabrd.wTelBPlay,
		  sabrd.wTelBPlayHKD,
		  sabrd.wRollingInstantSettledBPlay,
		  sabrd.wRollingInstantSettledBPlayHKD,
		  sabrd.wRollingBPlayTypeC,
		  sabrd.wRollingBPlayTypeS,
		  sabrd.wRollingBPlayTypeI,
		  sabrd.wRollingBPlayTypeCI,
		  sabrd.wRollingBPlayTypeMI,
		  sabrd.wRollingBPlayTypeCHKD,
		  sabrd.wRollingBPlayTypeSHKD,
		  sabrd.wRollingBPlayTypeIHKD,
		  sabrd.wRollingBPlayTypeCIHKD,
		  sabrd.wRollingBPlayTypeMIHKD,
		  sabrd.wForeignTran,
		  sabrd.wForeignTranHKD,
		  sabrd.wWinLossAPlay,
		  sabrd.wWinLossAPlayHKD,
		  sabrd.wWinLossTelAPlay,
		  sabrd.wWinLossTelAPlayHKD,
		  sabrd.wWinLossBPlay,
		  sabrd.wWinLossBPlayHKD,
		  sabrd.wWinLossTelBPlay,
		  sabrd.wWinLossTelBPlayHKD,
		  sabrd.wWinLossForeign,
		  sabrd.wWinLossForeignHKD,
		  @sNow,
		sabrd.wRollingAPlay_WithoutInstant,
		sabrd.wRollingAPlayHKD_WithoutInstant,
		sabrd.wRollingAPlayTypeC_WithoutInstant,
		sabrd.wRollingAPlayTypeS_WithoutInstant,
		sabrd.wRollingAPlayTypeI_WithoutInstant,
		sabrd.wRollingAPlayTypeCI_WithoutInstant,
		sabrd.wRollingAPlayTypeMI_WithoutInstant,
		sabrd.wRollingAPlayTypeCHKD_WithoutInstant,
		sabrd.wRollingAPlayTypeSHKD_WithoutInstant,
		sabrd.wRollingAPlayTypeIHKD_WithoutInstant,
		sabrd.wRollingAPlayTypeCIHKD_WithoutInstant,
		sabrd.wRollingAPlayTypeMIHKD_WithoutInstant,
		sabrd.wRollingBPlay_WithoutInstant,
		sabrd.wRollingBPlayHKD_WithoutInstant,
		sabrd.wRollingBPlayTypeC_WithoutInstant,
		sabrd.wRollingBPlayTypeS_WithoutInstant,
		sabrd.wRollingBPlayTypeI_WithoutInstant,
		sabrd.wRollingBPlayTypeCI_WithoutInstant,
		sabrd.wRollingBPlayTypeMI_WithoutInstant,
		sabrd.wRollingBPlayTypeCHKD_WithoutInstant,
		sabrd.wRollingBPlayTypeSHKD_WithoutInstant,
		sabrd.wRollingBPlayTypeIHKD_WithoutInstant,
		sabrd.wRollingBPlayTypeCIHKD_WithoutInstant,
		sabrd.wRollingBPlayTypeMIHKD_WithoutInstant,
		sabrd.wEasyBetAPlay,
		sabrd.wEasyBetAPlayHKD,
		sabrd.wEasyBetBPlay,
		sabrd.wEasyBetBPlayHKD
	   FROM #sToDo AS sabrd
	   WHERE sabrd.wStatus = 'NEW';
    END;

    IF OBJECT_ID('tempdb..#sAgentBalRollingMonth') IS NOT NULL
	   DROP TABLE #sAgentBalRollingMonth;

    IF OBJECT_ID('tempdb..#sOldRecord') IS NOT NULL
	   DROP TABLE #sOldRecord;

    IF OBJECT_ID('tempdb..#sToDo') IS NOT NULL
	   DROP TABLE #sToDo;
END;


GO
