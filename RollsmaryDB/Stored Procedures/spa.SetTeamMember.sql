SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****130- eIOUPenalty ****/
CREATE PROCEDURE [spa].[SetTeamMember] (
    @pXML		  XML,
    @pTeamRID	  BIGINT,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;


    --dbml
    --DECLARE @RtnResult AS TABLE
    --    (
    --      RowID BIGINT ,
    --      wTeamRID BIGINT ,
    --      wUsrRID BIGINT
    --    );
    --SELECT  *
    --FROM    @RtnResult;
    --RETURN;



    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eTeamMembers', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sLoopStart		INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sRecordStatus	VARCHAR(1),
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();


    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    DECLARE @sValidation TABLE (wUser NVARCHAR(50), wUsrRID BIGINT);

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetTeamMember
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wTeamRID BIGINT,
			  wUsrRID BIGINT,
			  wCreateDt DATETIME2,
			  wStatus VARCHAR(1),
			  RecordState VARCHAR(1),
			  wRole VARCHAR(30)
		   );

    --SELECT * FROM #sDataSet_SetTeamMember AS sdsstm;

    --SELECT 1
			 --  FROM #sDataSet_SetTeamMember AS etm
			 --  WHERE etm.wStatus = 'A'
			 --  GROUP BY etm.wTeamRID,
				--	  etm.wUsrRID
			 --  HAVING COUNT(1) > 1

    -- Checking
    INSERT INTO @sValidation (wUser, wUsrRID)
    SELECT ISNULL(mu.wCName, ''), etm.wUsrRID
    FROM #sDataSet_SetTeamMember AS etm
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = etm.wUsrRID
    WHERE etm.wStatus = 'A'
    GROUP BY etm.wTeamRID,
		   etm.wUsrRID,
		   mu.wCName
    HAVING COUNT(1) > 1;

    IF (SELECT COUNT(1) FROM @sValidation AS sv) > 0
    BEGIN
	   SET @pErrCode = 999;
	   SET @pErrMsg = N'同一位組員只能在同一組別出現一次 ';

	   SELECT @pErrMsg = @pErrMsg + '(' + sv.wUser + ') ' FROM @sValidation AS sv;

	   RAISERROR(@pErrMsg, 16, 1);
    END;

    --PRINT 'TEST1';

    INSERT INTO @sValidation (wUser, wUsrRID)
    SELECT DISTINCT ISNULL(mu.wCName, ''), etm.wUsrRID
    FROM #sDataSet_SetTeamMember AS etm
    INNER JOIN dbo.eTeamMembers AS etm2 ON etm2.wUsrRID = etm.wUsrRID
    INNER JOIN dbo.mTeam AS mt ON mt.RowID = etm2.wTeamRID
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = etm.wUsrRID
    WHERE etm2.wStatus = 'A'
		AND etm2.wYearMth = ''
		AND mt.wStatus = 'A'
		AND mt.wYearMth = ''
		AND etm.wTeamRID <> etm2.wTeamRID
		AND etm.wRole <> etm2.wRole
		AND etm.RecordState IN ('I', 'U');

    IF (SELECT COUNT(1) FROM @sValidation AS sv) > 0
    BEGIN
	   SET @pErrCode = 999;
	   SET @pErrMsg = N'同一位組員在不同組別需要同一樣身份 ';

	   SELECT @pErrMsg = @pErrMsg + '(' + sv.wUser + ') ' FROM @sValidation AS sv;

	   RAISERROR(@pErrMsg, 16, 1);
    END;

    UPDATE #sDataSet_SetTeamMember SET wTeamRID = @pTeamRID;

    SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetTeamMember AS sdsstm;


    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= @sRecCount)
	   BEGIN

		  SELECT @sRecordStatus = RecordState FROM #sDataSet_SetTeamMember AS sdsstm WHERE wRowNum = @sLoopStart;

		  IF @sRecordStatus = 'I'
		  BEGIN
			 -- Set RowID by Sequence
			 --UPDATE
			 --#sDataSet_SetTeamMember
			 --SET
			 --RowID = 0;

			 --IF EXISTS (SELECT 1 FROM dbo.eTeamMembers AS etm 
				--	   INNER JOIN #sDataSet_SetTeamMember ON #sDataSet_SetTeamMember.wUsrRID = etm.wUsrRID 
				--	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = #sDataSet_SetTeamMember.wUsrRID
				--	   WHERE wRowNum = @sLoopStart AND etm.wStatus = 'A' AND mu.wDept = 'DEVELPOP')
			 --BEGIN
			 --    SET @pErrCode = 999;
				--SET @pErrMsg = N'MD員工只能屬於一個組別';
				--RAISERROR(@pErrMsg, 16, 1);
			 --END

			 EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			 UPDATE #sDataSet_SetTeamMember SET RowID = @sRowID WHERE wRowNum = @sLoopStart;

			 INSERT INTO dbo.[eTeamMembers] (	 RowID,
										 wTeamRID,
										 wUsrRID,
										 wCreateDt,
										 wStatus,
										 wYearMth,
										 wOrgRID,
										 wRole
									  )
			 SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
				RowID,
				wTeamRID,
				wUsrRID,
				@sNow,
				'A',
				'',
				RowID,
				wRole
			 FROM #sDataSet_SetTeamMember
			 WHERE wRowNum = @sLoopStart;
		  END;
		  ELSE IF @sRecordStatus = 'U'
		  BEGIN

			 UPDATE etm
			 SET etm.wRole = t.wRole
			 FROM #sDataSet_SetTeamMember t
			 INNER JOIN dbo.eTeamMembers etm ON t.RowID = etm.RowID;

		  END;
		  ELSE IF @sRecordStatus = 'D'
		  BEGIN
			 IF (   SELECT COUNT(1)
				   FROM #sDataSet_SetTeamMember sdsstm
				   INNER JOIN dbo.mAgentFollow AS maf ON maf.wTeamRid = sdsstm.wTeamRID
				   INNER JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID
												  AND mafd.wUsrRid = sdsstm.wUsrRID
												  AND sdsstm.wRowNum = @sLoopStart
				   WHERE mafd.wStatus = 'A' AND mafd.wYearMth = ''
			    ) > 0
			 BEGIN
				SET @pErrCode = '1001';
				SET @pErrMsg = N'已有跟進戶口,不能刪除';
				RETURN;
			 --RAISERROR(
			 --	@pErrMsg,
			 --	16,
			 --	1
			 --	);
			 END;

			 UPDATE dbo.eTeamMembers
			 SET wStatus = 'T'
			 FROM dbo.eTeamMembers AS etm
			 INNER JOIN #sDataSet_SetTeamMember AS sdsstm ON sdsstm.wUsrRID = etm.wUsrRID
												    AND sdsstm.wRowNum = @sLoopStart
												    AND sdsstm.wTeamRID = etm.wTeamRID
												    AND etm.RowID = sdsstm.RowID;

		  END;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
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

    EXEC sp_xml_removedocument @sDocHandle;
END;





GO
