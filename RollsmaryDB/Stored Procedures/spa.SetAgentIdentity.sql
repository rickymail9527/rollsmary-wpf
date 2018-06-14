SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentIdentity] (
    /*
	   查數易 > 客戶分類
    */

    @pXML		  XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'mAgentIdentity', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sLoopStart		INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    --   DECLARE @sReturnRowID TABLE (
    --   	RowID		BIGINT
    --   )

    --SELECT * FROM @sReturnRowID
    --RETURN

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  mAgentIdentity
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetAgentIdentity
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wDeptRid BIGINT,
			  wType VARCHAR(30),
			  wValue VARCHAR(50),
			  wCurDateTime DATETIME2,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wRemark	NVARCHAR(2000),
			  RecordState VARCHAR(1)
		   );

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   -- Change Insert to Update if record already existing in DB
	   UPDATE sdssai
	   SET
		  sdssai.RowID = mai.RowID,
		  sdssai.RecordState = 'U'
	   FROM #sDataSet_SetAgentIdentity AS sdssai
	   INNER JOIN dbo.mAgentIdentity AS mai ON mai.wAgentCodeIn = sdssai.wAgentCodeIn AND mai.wDeptRid = sdssai.wDeptRid AND mai.wType = sdssai.wType AND sdssai.RecordState = 'I';

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetAgentIdentity))
	   BEGIN
		  IF (SELECT RecordState FROM #sDataSet_SetAgentIdentity WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN

			 INSERT INTO dbo.mAgentIdentity (	 wAgentCodeIn,
										 wDeptRid,
										 wType,
										 wValue,
										 wCurDateTime,
										 wUpdBy,
										 wUpdDt,
										 wRemark
									  )
			 SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('mAgentIdentity','','N','N','N','') to get below string
				wAgentCodeIn,
				wDeptRid,
				wType,
				wValue,
				@sNow,
				wUpdBy,
				@sNow,
				wRemark
			 FROM #sDataSet_SetAgentIdentity
			 WHERE wRowNum = @sLoopStart
			 -- 'STAR' AND 'HEAD' type are saved in mAgentExt
			 AND wType NOT IN ('STAR', 'HEAD')
			 ;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentIdentity WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN

			 UPDATE ct
			 SET
				wAgentCodeIn = tmp.wAgentCodeIn,
				wDeptRid = tmp.wDeptRid,
				wType = tmp.wType,
				wValue = tmp.wValue,
				wCurDateTime = tmp.wCurDateTime,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = @sNow,
				ct.wRemark = tmp.wRemark
			 FROM dbo.mAgentIdentity ct
			 INNER JOIN #sDataSet_SetAgentIdentity tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart
			  -- 'STAR' AND 'HEAD' type are saved in mAgentExt
			 WHERE tmp.wType NOT IN ('STAR', 'HEAD')
			 ;


		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentIdentity WHERE wRowNum = @sLoopStart) = 'D'
		  BEGIN

			 UPDATE ct
			 SET
				wValue = 'N',
				wUpdBy = tmp.wUpdBy,
				wUpdDt = @sNow,
				ct.wRemark = tmp.wRemark
			 FROM dbo.mAgentIdentity ct
			 INNER JOIN #sDataSet_SetAgentIdentity tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart
			  -- 'STAR' AND 'HEAD' type are saved in mAgentExt
			 WHERE tmp.wType NOT IN ('STAR', 'HEAD');

		  END;

		  SET @sLoopStart = @sLoopStart + 1;
	   END;


	   -------------If Exist STAR / HEAD Type UPDATE mAgentExt
	   IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'STAR' AND RecordState = 'I')
	   BEGIN 
		UPDATE et SET wMarketLevelType = 'STAR' 
		FROM dbo.mAgentExt et
		INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE tmp.wType = 'STAR'
	   END;

	   IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'STAR' AND RecordState = 'D')
	   BEGIN 
		UPDATE et SET wMarketLevelType = 'EMPTY' 
		FROM dbo.mAgentExt et
		INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE tmp.wType = 'STAR'
	   END;

	   IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'HEAD' AND RecordState = 'I')
	   BEGIN 
		UPDATE et SET wIsPatron = 'Y' 
		FROM dbo.mAgentExt et
		INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE tmp.wType = 'HEAD'
	   END;

	   IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'HEAD' AND RecordState = 'D')
	   BEGIN 
		UPDATE et SET wIsPatron = 'N' 
		FROM dbo.mAgentExt et
		INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE tmp.wType = 'HEAD'
	   END;

	   -- Return RowID affected
	   SELECT RowID = RowID FROM #sDataSet_SetAgentIdentity;

	   IF @sBeginTranCount = 0 AND @@trancount > 0
	   BEGIN
		  COMMIT;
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

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
END;

GO
