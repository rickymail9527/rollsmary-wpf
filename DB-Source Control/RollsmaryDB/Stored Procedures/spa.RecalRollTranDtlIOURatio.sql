SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[RecalRollTranDtlIOURatio] (
	/*
		declare @pErrCode INT,
				@pErrMsg NVARCHAR(200)
		exec [spa].[RecalRollTranDtlIOURatio] '','201902',0,'Y',@pErrCode OUTPUT,@pErrMsg OUTPUT
		Remark:Live發現了eRollTranDtlIOURatio的Ratio和Amount跟eRollTranDtl對不上，是因為wRatio有誤差，fixed的sp修改了sp:[RollsMary].[spa].[SetProcessRollTranDtlIOURatio]
	*/
    @pRollTranNo	  VARCHAR(14),
    @pYearMth		  VARCHAR(6),
    @pTestMode		  INT		 = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pReturnResultSet CHAR(1)		 = 'N',
    @pErrCode		  INT		 = 0 OUTPUT,
    @pErrMsg		  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID			BIGINT	  = 0,
	   @sYear			VARCHAR(4),
	   @sMonth			VARCHAR(2),
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sRollTranDtlList(
		wRollTranDtlRID VARCHAR(14),
		wRollTypeCode	VARCHAR(5),
	)

	CREATE TABLE #sRollTranDtlIOURatio(
		wRowNum			INT,
		RowID			BIGINT,
		wReferRID		BIGINT,
		wRollTypeCode	VARCHAR(5),
		wIOURefNo		VARCHAR(15),
		wRatio			NUMERIC(12,6),
		wAmount			NUMERIC(18,4),
		wArchive		VARCHAR(1),
		wRollRatio      NUMERIC(18,4)
	)

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   IF (ISNULL(@pRollTranNo,'') <> '' AND ISNULL(@pYearMth,'') <> '')
	   BEGIN
		  RAISERROR('Only one parameter can be passed in,pRollTranNo or pYearMth',16,1)
	   END
	   
	   IF (ISNULL(@pRollTranNo,'') = '' AND ISNULL(@pYearMth,'') = '')
	   BEGIN
		  RAISERROR('Please pass parameter pRollTranNo or pYearMth',16,1)
	   END

	   IF ISNULL(@pRollTranNo,'') <> '' 
	   BEGIN
		  INSERT INTO #sRollTranDtlList(wRollTranDtlRID,wRollTypeCode)
		  SELECT ertd.RowID,ertdir.wRollTypeCode
		  FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
		  INNER JOIN dbo.eRollTranDtlIOURatio ertdir WITH(NOLOCK) ON ertdir.wReferRID = ertd.RowID
		  WHERE ertd.wTranNo = @pRollTranNo
		  GROUP BY ertd.RowID,ertdir.wRollTypeCode
		  HAVING SUM(ertdir.wRatio) <> 1
	   END

	   IF ISNULL(@pYearMth,'') <> '' 
	   BEGIN
		  SET @sYear = LEFT(@pYearMth,4)
		  SET @sMonth = RIGHT(@pYearMth,2)

		  INSERT INTO #sRollTranDtlList(wRollTranDtlRID,wRollTypeCode)
		  SELECT ertd.RowID,ertdir.wRollTypeCode
		  FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
		  INNER JOIN dbo.eRollTranDtlIOURatio ertdir WITH(NOLOCK) ON ertdir.wReferRID = ertd.RowID
		  WHERE ertd.wYear = @sYear AND 
			    ertd.wMonth = @sMonth
		  GROUP BY ertd.RowID,ertdir.wRollTypeCode
		  HAVING SUM(ertdir.wRatio) <> 1
	   END

	   INSERT INTO #sRollTranDtlIOURatio
	   (
	       wRowNum,
	       RowID,
	       wReferRID,
	       wRollTypeCode,
	       wIOURefNo,
	       wRatio,
	       wAmount,
	       wArchive,
		   wRollRatio
	   )
	   SELECT ROW_NUMBER() OVER(ORDER BY ertdir.RowID),ertdir.RowID,ertdir.wReferRID,ertdir.wRollTypeCode,ertdir.wIOURefNo,ertdir.wRatio,ertdir.wAmount,ertdir.wArchive,ertdr.wRollRatio
	   FROM dbo.eRollTranDtlIOURatio ertdir
	   INNER JOIN #sRollTranDtlList srtdl ON srtdl.wRollTranDtlRID = ertdir.wReferRID AND srtdl.wRollTypeCode = ertdir.wRollTypeCode
	   INNER JOIN dbo.eRollTranDtlRatio ertdr ON ertdr.wReferRID = ertdir.wReferRID AND ertdr.wRollTypeCode = ertdir.wRollTypeCode

	   ;WITH cteRollTranDtlIOURatioTempMaxRowNum AS(
			SELECT srtdir.wReferRID, srtdir.wRollTypeCode, MAX(srtdir.wRowNum) AS wMaxRowNum
			FROM #sRollTranDtlIOURatio srtdir
			GROUP BY srtdir.wReferRID, srtdir.wRollTypeCode
		),cteRollTranDtlIOURatioTempRatioMaxRowNum AS (
			SELECT srtdir.wReferRID, srtdir.wRollTypeCode, (1 - SUM(srtdir.wRatio)) AS wRatioMaxRowNum
			FROM #sRollTranDtlIOURatio srtdir
			INNER JOIN cteRollTranDtlIOURatioTempMaxRowNum crtdirtmrn ON crtdirtmrn.wReferRID = srtdir.wReferRID AND crtdirtmrn.wRollTypeCode = srtdir.wRollTypeCode
			WHERE srtdir.wRowNum <> crtdirtmrn.wMaxRowNum
			GROUP BY srtdir.wReferRID, srtdir.wRollTypeCode
		)

		UPDATE ertdir
		SET ertdir.wRatio = ISNULL(crtdirtrmrn.wRatioMaxRowNum,1), ertdir.wAmount = srtdir.wRollRatio * ISNULL(crtdirtrmrn.wRatioMaxRowNum,1)
		FROM dbo.eRollTranDtlIOURatio ertdir
		INNER JOIN #sRollTranDtlIOURatio srtdir ON srtdir.RowID = ertdir.RowID
		INNER JOIN cteRollTranDtlIOURatioTempMaxRowNum crtdirtmrn ON crtdirtmrn.wReferRID = srtdir.wReferRID AND crtdirtmrn.wRollTypeCode = srtdir.wRollTypeCode
		LEFT JOIN cteRollTranDtlIOURatioTempRatioMaxRowNum crtdirtrmrn ON crtdirtrmrn.wReferRID = srtdir.wReferRID AND crtdirtrmrn.wRollTypeCode = srtdir.wRollTypeCode
		WHERE srtdir.wRowNum = crtdirtmrn.wMaxRowNum

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  IF @pTestMode = 1
			 ROLLBACK;
		  ELSE
			 COMMIT;
	   END;

	   -- Return RowID List
	   IF @pReturnResultSet = 'Y'
	   BEGIN
			--看到相關所有數據，不只是update的
			;WITH cteRollTranDtlIOURatioTempMaxRowNum AS(
				SELECT srtdir.wReferRID, srtdir.wRollTypeCode, MAX(srtdir.wRowNum) AS wMaxRowNum
				FROM #sRollTranDtlIOURatio srtdir
				GROUP BY srtdir.wReferRID, srtdir.wRollTypeCode
			),cteRollTranDtlIOURatioTempRatioMaxRowNum AS (
				SELECT srtdir.wReferRID, srtdir.wRollTypeCode, (1 - SUM(srtdir.wRatio)) AS wRatioMaxRowNum
				FROM #sRollTranDtlIOURatio srtdir
				INNER JOIN cteRollTranDtlIOURatioTempMaxRowNum crtdirtmrn ON crtdirtmrn.wReferRID = srtdir.wReferRID AND crtdirtmrn.wRollTypeCode = srtdir.wRollTypeCode
				WHERE srtdir.wRowNum <> crtdirtmrn.wMaxRowNum
				GROUP BY srtdir.wReferRID, srtdir.wRollTypeCode
			)
			SELECT ertdir.RowID,ertdir.wReferRID,ertdir.wRollTypeCode,srtdir.wRollRatio,
				   ertdir.wRatio AS wOrgRatio, IIF(srtdir.wRowNum = crtdirtmrn.wMaxRowNum,ISNULL(crtdirtrmrn.wRatioMaxRowNum,1),ertdir.wRatio) AS wNewRatio,
				   ertdir.wAmount AS wOrgAmount, srtdir.wRollRatio * IIF(srtdir.wRowNum = crtdirtmrn.wMaxRowNum,ISNULL(crtdirtrmrn.wRatioMaxRowNum,1),ertdir.wRatio) AS wNewAmount
			FROM dbo.eRollTranDtlIOURatio ertdir
			INNER JOIN #sRollTranDtlIOURatio srtdir ON srtdir.RowID = ertdir.RowID
			INNER JOIN cteRollTranDtlIOURatioTempMaxRowNum crtdirtmrn ON crtdirtmrn.wReferRID = srtdir.wReferRID AND crtdirtmrn.wRollTypeCode = srtdir.wRollTypeCode
			LEFT JOIN cteRollTranDtlIOURatioTempRatioMaxRowNum crtdirtrmrn ON crtdirtrmrn.wReferRID = srtdir.wReferRID AND crtdirtrmrn.wRollTypeCode = srtdir.wRollTypeCode
			ORDER BY ertdir.wReferRID,ertdir.wRollTypeCode,ertdir.RowID
	   END;
    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SET @sErrorNum = ERROR_NUMBER();
	   SET @pErrCode = ERROR_NUMBER();
	   SET @sCatchErrorMessage = ERROR_MESSAGE();
	   SET @xstate = XACT_STATE();
	   SET @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 70001;
	   END;

	   SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
	   BEGIN
		  IF @xstate != 0
			 ROLLBACK;

		  -- Write Log
		  EXEC spa.WriteErrorLog
			 99,
			 99,
			 @sProcedureName,
			 @pErrMsg,
			 @sRtnCodeLog OUTPUT,
			 @sErrMessageLog OUTPUT;
	   END;
	   ELSE
	   BEGIN
		  RAISERROR(@pErrMsg, 16,1);
	   END

    END CATCH;

    IF OBJECT_ID('tempdb..#sRollTranDtlList') IS NOT NULL
	   DROP TABLE #sRollTranDtlList;
	IF OBJECT_ID('tempdb..#sRollTranDtlIOURatio') IS NOT NULL
	   DROP TABLE #sRollTranDtlIOURatio;
END;

GO
