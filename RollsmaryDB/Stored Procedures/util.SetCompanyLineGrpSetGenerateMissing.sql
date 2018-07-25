SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetCompanyLineGrpSetGenerateMissing] (
	/*
		----------------------------------------------------------
		-- RollsMary 外線設定

		Basic SP for Get mCompanyLineGrpSet.

		--------------------------------------------------------
		Sample:
		DECLARE @pErrCode INT, @pErrMsg nvarchar(200);
		exec [util].[SetCompanyLineGrpSetGenerateMissing] 'N',@pErrCode output,@pErrMsg output

		SELECT @pErrCode, @pErrMsg

	*/
    @sIsUpdate	   CHAR(1)	= 'N', -- N: select only; Y: insert record,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE
		@sCurLineGrpID		BIGINT,
        @sCurShareGrpID		BIGINT,
		@sCurYearMth		VARCHAR(6),
		@sCount				INT = 0,
		@sXML				XML

	CREATE TABLE #sLineGrpComb (
	   RowID				BIGINT,
	   wLineGrp				NVARCHAR(10),
	   wShareGrp			NVARCHAR(10),
	   wGroupID				NVARCHAR(25)
    )

	CREATE TABLE #sExcludeList (
	   wCompNo				INT,
	   wCageCodeIn			VARCHAR(14),
	   wType				VARCHAR(25),
	   wLineGrp				NVARCHAR(10),
	   wExcludeLineGrp		NVARCHAR(10),
	   wEffectYearMth		VARCHAR(6),
	   wExpireYearMth		VARCHAR(6)
    )

	CREATE TABLE #sTempUpdateList (
	   wCompNo				INT,
	   wCageCodeIn			VARCHAR(14),
	   wType				VARCHAR(25),
	   wLineGrp				NVARCHAR(10),
	   wGroupID				NVARCHAR(20),
	   wEffectYearMth		VARCHAR(6),
	   wExpireYearMth		VARCHAR(6)
    )

    CREATE TABLE #sUpdateList (
	   RowID				BIGINT,
	   wCompNo				INT,
	   wCageCodeIn			VARCHAR(14),
	   wType				VARCHAR(25),
	   wLineGrp				NVARCHAR(10),
	   wGroupID				NVARCHAR(20),
	   wEffectYearMth		VARCHAR(6),
	   wExpireYearMth		VARCHAR(6)
    )

	SELECT @sCurYearMth = MAX(wYear + msp.wMonth) FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = 95

	--Step 1. 取得所有Level 1 (線組)到Level 2 (股東組)的LineGrp及Combination，Generate Group ID
	;WITH cteLineGrp AS 
	(
		SELECT DISTINCT
			ma.wLineGrp,
			ma.wShareGrp
		FROM dbo.mAgent ma
		WHERE ma.wAgentLevel IN (1,2) AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	)
	INSERT INTO #sLineGrpComb 
	(   
		RowID,
		wLineGrp,
		wShareGrp,
		wGroupID
	)
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY clg.wLineGrp), 
		clg.wLineGrp,
		clg.wShareGrp,
		''
	FROM cteLineGrp clg

	;WITH cteAllGroupID AS
	(
		SELECT DISTINCT mclgs.wGroupID FROM dbo.mCompanyLineGrpSet mclgs
	)
	UPDATE slgc
	SET
		slgc.wGroupID = mclgs.wGroupID
	FROM #sLineGrpComb slgc
	INNER JOIN cteAllGroupID mclgs ON LEFT(mclgs.wGroupID,CHARINDEX('-',mclgs.wGroupID)-1) = ISNULL(slgc.wShareGrp, slgc.wLineGrp)

	--Loop LineGrp/ShareGrp which dont have GroupID and Generate
	DECLARE @merge_cursor CURSOR
	DECLARE @curRowID NVARCHAR(20)

	SELECT @sCount = count(1) FROM #sLineGrpComb slgc WHERE ISNULL(slgc.wGroupID,'') = ''

	IF (@sCount > 0)
	BEGIN 
		SELECT 
			@sCurLineGrpID = wSeqNo
		FROM dbo.mSeqNo msn
		WHERE msn.wTableCode = 'mCompanyLineGrpSet_LineGrpID'

		SELECT 
			@sCurShareGrpID = wSeqNo
		FROM dbo.mSeqNo msn
		WHERE msn.wTableCode = 'mCompanyLineGrpSet_ShareGrpID'

		SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT slgc.RowID FROM #sLineGrpComb slgc WHERE ISNULL(slgc.wGroupID,'') = ''
				
		OPEN @merge_cursor
				
		FETCH NEXT FROM @merge_cursor INTO @curRowID
				
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SELECT 
				@sCurLineGrpID = CASE WHEN ISNULL(wShareGrp,'') = '' THEN @sCurLineGrpID + 1 ELSE @sCurLineGrpID END,
				@sCurShareGrpID = CASE WHEN ISNULL(wShareGrp,'') != '' THEN @sCurShareGrpID + 1 ELSE @sCurShareGrpID END
			FROM #sLineGrpComb slgc
			WHERE slgc.RowID = @curRowID
			
			UPDATE slgc
			SET slgc.wGroupID = CONCAT(ISNULL(wShareGrp,wLineGrp), '-', RIGHT('000000'+CAST((CASE WHEN ISNULL(wShareGrp,'') = '' THEN @sCurLineGrpID ELSE @sCurShareGrpID END) AS VARCHAR(3)),6))
			FROM #sLineGrpComb slgc
			WHERE slgc.RowID = @curRowID

			FETCH NEXT FROM @merge_cursor INTO @curRowID
		END
				
		CLOSE @merge_cursor 
		DEALLOCATE @merge_cursor 
	END

	--Step 2 - Generate LineGrp Include
	;WITH cteLineInclude AS
	(
		SELECT
		mc2.wCompNo,
		mc2.wCageCodeIn,
		'LineInclude' AS wType,
		ISNULL(slgc.wShareGrp,slgc.wLineGrp) AS wLineGrp,
		slgc.wGroupID,
		@sCurYearMth AS wEffectYearMth,
		'' AS wExpireYearMth
		FROM
			#sLineGrpComb slgc
		CROSS APPLY dbo.mCage mc2
		WHERE mc2.wStatus = 'A'
		UNION
		SELECT
			mc2.wCompNo,
			mc2.wCageCodeIn,
			'LineInclude' AS wType,
			'' AS wLineGrp,
			slgc.wGroupID,
			@sCurYearMth AS wEffectYearMth,
			'' AS wExpireYearMth
		FROM
			#sLineGrpComb slgc
		CROSS APPLY dbo.mCage mc2
		WHERE mc2.wStatus = 'A'
		UNION
		SELECT
			mc2.wCompNo,
			mc2.wCageCodeIn,
			'LineInclude',
			lg.wLineGrp,
			sg.wGroupID,
			@sCurYearMth AS wEffectYearMth,
			'' AS wExpireYearMth
		FROM
			#sLineGrpComb lg
		INNER JOIN #sLineGrpComb sg ON lg.wLineGrp = sg.wLineGrp AND ISNULL(sg.wShareGrp,'') != ''
		CROSS APPLY dbo.mCage mc2
		WHERE mc2.wStatus = 'A' AND ISNULL(lg.wShareGrp,'') = ''
	)
	INSERT INTO #sTempUpdateList
	        ( 
	          wCompNo ,
	          wCageCodeIn ,
	          wType ,
	          wLineGrp ,
	          wGroupID ,
	          wEffectYearMth ,
	          wExpireYearMth
	        )
	SELECT
		cli.wCompNo,
		cli.wCageCodeIn,
		cli.wType,
		cli.wLineGrp,
		cli.wGroupID,
		cli.wEffectYearMth,
		cli.wExpireYearMth
	FROM cteLineInclude cli

	--Step 2.
	INSERT INTO #sTempUpdateList
	SELECT
		mclg.wCompNo,
		mclg.wCageCodeIn,
		'SettleExclude',
		mclg.wLineGrp,
		stul.wGroupID,
		@sCurYearMth,
		''
	FROM dbo.mCompanyLineGrp mclg
	INNER JOIN #sTempUpdateList stul ON stul.wLineGrp IN (SELECT item FROM dbo.fnSplit(mclg.wSettleExcludeLineGrp,','))
									AND ISNULL(stul.wLineGrp,'') != ''
									AND mclg.wCompNo = stul.wCompNo
									AND mclg.wCageCodeIn = stul.wCageCodeIn
	WHERE mclg.wExpireYearMth = '' AND mclg.wSettleExcludeLineGrp != ''

	INSERT INTO #sTempUpdateList
	SELECT
		mclg.wCompNo,
		mclg.wCageCodeIn,
		'PlaceExclude',
		mclg.wLineGrp,
		stul.wGroupID,
		@sCurYearMth,
		''
	FROM dbo.mCompanyLineGrp mclg
	INNER JOIN #sTempUpdateList stul ON stul.wLineGrp IN (SELECT item FROM dbo.fnSplit(mclg.wPlaceExcludeLineGrp,','))
									AND ISNULL(stul.wLineGrp,'') != ''
									AND mclg.wCompNo = stul.wCompNo
									AND mclg.wCageCodeIn = stul.wCageCodeIn
	WHERE mclg.wExpireYearMth = '' AND mclg.wPlaceExcludeLineGrp != ''

	INSERT INTO #sTempUpdateList
	SELECT
		mclg.wCompNo,
		mclg.wCageCodeIn,
		'CounterExclude',
		mclg.wLineGrp,
		stul.wGroupID,
		@sCurYearMth,
		''
	FROM dbo.mCompanyLineGrp mclg
	INNER JOIN #sTempUpdateList stul ON stul.wLineGrp IN (SELECT item FROM dbo.fnSplit(mclg.wCounterExcludeLineGrp,','))
									AND ISNULL(stul.wLineGrp,'') != ''
									AND mclg.wCompNo = stul.wCompNo
									AND mclg.wCageCodeIn = stul.wCageCodeIn
	WHERE mclg.wExpireYearMth = '' AND mclg.wCounterExcludeLineGrp != ''

	INSERT INTO #sUpdateList 
	(
		RowID,   	          
		wCompNo ,
	    wCageCodeIn ,
	    wType ,
	    wLineGrp ,
	    wGroupID ,
	    wEffectYearMth ,
	    wExpireYearMth
	)
    SELECT
	   ROW_NUMBER() OVER (ORDER BY stul.wCompNo),
	   stul.wCompNo,
	   stul.wCageCodeIn,
	   stul.wType,
	   stul.wLineGrp,
	   stul.wGroupID,
	   stul.wEffectYearMth,
	   stul.wExpireYearMth
    FROM #sTempUpdateList stul
    LEFT JOIN dbo.mCompanyLineGrpSet mclgs ON stul.wCompNo = mclgs.wCompNo
								    AND stul.wCageCodeIn = mclgs.wCageCodeIn
									AND stul.wType = mclgs.wType
								    AND stul.wLineGrp = mclgs.wLineGrp
								    AND stul.wGroupID = mclgs.wGroupID
								    AND ISNULL(mclgs.wExpireYearMth,'') = ''
    WHERE mclgs.RowID IS NULL
	ORDER BY ROW_NUMBER() OVER (ORDER BY stul.wCompNo);

    IF (@sIsUpdate = 'Y')
    BEGIN
	   SET @sXML = (
			SELECT
				RowID,   	          
				wCompNo ,
				wCageCodeIn ,
				wType ,
				wLineGrp ,
				wGroupID ,
				wEffectYearMth ,
				wExpireYearMth
			FROM #sUpdateList sul
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		EXEC [spa].[SetCompanyLineGrpSet] @pXML = @sXML, -- xml
		    @pMainCompNo = 0, -- int
		    @pNonceToken = '', -- varchar(64)
		    @pActionType = 'I', -- char(1)
		    @pErrCode = @pErrCode, -- int
		    @pErrMsg = @pErrMsg -- nvarchar(200)

		SELECT
		  stul.RowID,
		  stul.wCompNo,
		  stul.wCageCodeIn,
		  stul.wType,
		  stul.wLineGrp,
		  stul.wGroupID,
		  stul.wEffectYearMth,
		  stul.wExpireYearMth
	   FROM #sUpdateList stul;

    END;
    ELSE
    BEGIN
	   SELECT
		  stul.RowID,
		  stul.wCompNo,
		  stul.wCageCodeIn,
		  stul.wType,
		  stul.wLineGrp,
		  stul.wGroupID,
		  stul.wEffectYearMth,
		  stul.wExpireYearMth
	   FROM #sUpdateList stul
	   ORDER BY stul.RowID
    END;

    IF OBJECT_ID('tempdb..#sLineGrpComb') IS NOT NULL
	   DROP TABLE #sLineGrpComb;

    IF OBJECT_ID('tempdb..#sUpdateList') IS NOT NULL
	   DROP TABLE #sUpdateList;
END;



GO
