SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetEReturnMCommSet] (
    @pXML		  XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN

/*
	DECLARE @pxml XML, 
		@pErrCode INT, 
		@pErrMsg NVARCHAR(200);

	SET @pXML = N'<DataSet><Record RowID="3048" wYearMth="201808" wRole="MANAGER" wCommRate="0.9900" wStatus="A" wUpdBy="1000000124" wGroupID="AGENT" wKPIType="RollComm_MD" wUpdDt="2018-07-18 12:55:35.202160" RecordState="U" DeleteVisibility="Visible"/></DataSet>'
	EXEC [spa].[SetEReturnMCommSet] @pxml,10,'',@pErrCode OUTPUT,@pErrMsg OUTPUT
	select @pErrCode,@pErrMsg

*/



    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eReturnMCommSet', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now(),
	   @RecordState CHAR(1);

    DECLARE @sYearMth VARCHAR(6) = '';

    DECLARE @sReturnRowID TABLE (RowID BIGINT);
    --RETURN SELECT * from @sReturnRowID

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetEReturnMCommSet
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wYearMth VARCHAR(6),
			  wRole VARCHAR(30),
			  wCommRate NUMERIC(9, 4),
			  wStatus VARCHAR(1),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2(7),
			  wGroupID NVARCHAR(50),
			  wKPIType VARCHAR(15),
			  wTeamRid BIGINT,
			  RecordState VARCHAR(1)
		   );

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetEReturnMCommSet))
	   BEGIN

	   SELECT @RecordState = RecordState FROM #sDataSet_SetEReturnMCommSet WHERE wRowNum = @sLoopStart;
	   --validation
	   IF (@RecordState = 'I' OR @RecordState = 'U')
	   BEGIN
       
	   	 IF (   SELECT COUNT(*)
				   FROM dbo.eReturnMCommSet AS ermcs
				   INNER JOIN #sDataSet_SetEReturnMCommSet AS sdssermcs ON sdssermcs.wYearMth = ermcs.wYearMth
															    AND sdssermcs.wRole = ermcs.wRole
															    AND sdssermcs.wGroupID = ermcs.wGroupID
															    AND sdssermcs.wKPIType = ermcs.wKPIType
																AND sdssermcs.wTeamRid = ermcs.wTeamRid
				   WHERE sdssermcs.wRowNum = @sLoopStart
					    AND ermcs.wStatus = 'A'
			    ) > 0
			 BEGIN
				SET @pErrCode = 1;
				RAISERROR(N'已有相同的設定', 16, 1);
			 END;

			 SELECT
				@sYearMth = wYearMth
			 FROM #sDataSet_SetEReturnMCommSet
			 WHERE wRowNum = @sLoopStart;

			 IF (@sYearMth < FORMAT(GETDATE(), 'yyyyMM'))
			 BEGIN
				SET @pErrCode = 1;
				RAISERROR(N'不可輸入年份月份小於今天', 16, 1);
			 END;
		end
			--SELECT (CASE WHEN '201901' <= FORMAT(GETDATE(), 'yyyyMM') THEN 'T' ELSE 'F' end);


		  IF (@RecordState = 'I')
		  BEGIN
			 INSERT INTO dbo.eReturnMCommSet (	 [wYearMth],
											 [wRole],
											 [wCommRate],
											 [wStatus],
											 [wUpdBy],
											 [wUpdDt],
											 [wGroupID],
											 [wKPIType],
											 [wTeamRid]
										  )
			 SELECT
				wYearMth,
				wRole,
				wCommRate,
				wStatus,
				wUpdBy,
				@sUpdDt,
				wGroupID,
				wKPIType,
				wTeamRid
			 FROM #sDataSet_SetEReturnMCommSet
			 WHERE wRowNum = @sLoopStart;
		  
		  END;
		  ELSE IF (@RecordState = 'U')
		  BEGIN
			 UPDATE rcs
			 SET
				rcs.wYearMth = ercs.wYearMth,
				rcs.wRole = ercs.wRole,
				rcs.wCommRate = ercs.wCommRate,
				rcs.wStatus = ercs.wStatus,
				rcs.wUpdBy = ercs.wUpdBy,
				rcs.wUpdDt = @sUpdDt,
				rcs.wGroupID = ercs.wGroupID,
				rcs.wKPIType = ercs.wKPIType,
				rcs.wTeamRid = ercs.wTeamRid
			 FROM dbo.eReturnMCommSet rcs
			 INNER JOIN #sDataSet_SetEReturnMCommSet ercs ON rcs.RowID = ercs.RowID;
		  END
		  ELSE IF (@RecordState = 'D')
		  BEGIN
			 UPDATE a SET a.wStatus = 'T' FROM dbo.eReturnMCommSet a INNER JOIN #sDataSet_SetEReturnMCommSet b ON a.RowID = b.RowID;
		  END;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   -- Return RowID affected
	   SELECT RowID = RowID FROM #sDataSet_SetEReturnMCommSet;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

	   RETURN 0;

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

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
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

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;


GO
