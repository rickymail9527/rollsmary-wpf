SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** mAgentFollow ****/
CREATE PROCEDURE [spa].[SetStaffAgentFollow] (
    /*
		版面: 代理跟進記錄
	*/
    @pXML		  XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pUpdBy	  BIGINT,
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
	   @sHdrTableName	VARCHAR(50) = 'mAgentFollow', -- For RowID
	   @sDtlTableName	VARCHAR(50) = 'mAgentFollowDtl',
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sHdrRowID		BIGINT	  = 0,
	   @sDtlRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now();
    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    -- For dbml 
    /*
	SELECT RowID 
	FROM @sReturnRowID
	return
	--*/

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    BEGIN TRY

	   --  Set_SetUsrSMSTel
	   SELECT
		  wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
		  *
	   INTO #sDataSet_SetStaffFollow
	   FROM
		  OPENXML(@sDocHandle, 'DataSet/Record', 1)
		  WITH (	 RowID BIGINT,
				 wAgentFollowRid BIGINT,
				 wAgentCodeIn VARCHAR(14),
				 wDeptRid BIGINT,
				 wTeamRid BIGINT,
				 wUsrRid BIGINT,
				 wStatus CHAR(1),
				 wUpdBy BIGINT,
				 wUpdDt DATETIME2(7),
				 wYearMth VARCHAR(6),
				 wIsMainInCharge CHAR(1),
				 RecordState CHAR
			  );

	   UPDATE tmp
	   SET wAgentFollowRid = maf.RowID
	   FROM #sDataSet_SetStaffFollow tmp
	   INNER JOIN dbo.mAgentFollow maf ON maf.wAgentCodeIn = tmp.wAgentCodeIn
								   AND maf.wDeptRid = tmp.wDeptRid
								   AND maf.wTeamRid = tmp.wTeamRid
								   AND maf.wStatus = 'A'
								   AND maf.wYearMth = '';

	   UPDATE tmp
	   SET RowID = mafd.RowID
	   FROM #sDataSet_SetStaffFollow tmp
	   INNER JOIN dbo.mAgentFollowDtl mafd ON tmp.wAgentFollowRid = mafd.wAgentFollowRid
									  AND mafd.wUsrRid = tmp.wUsrRid
									  AND mafd.wStatus = 'A'
									  AND mafd.wYearMth = '';

	   --SELECT * FROM #sDataSet_SetStaffFollow;

	   DECLARE @sActiveCount INT = 0;
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetStaffFollow))
	   BEGIN

		  IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN

			 IF ISNULL((SELECT wAgentFollowRid FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart), 0) = 0
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sHdrTableName, @sHdrRowID OUTPUT;

				INSERT INTO dbo.mAgentFollow (   RowID,
										   wCurDateTime,
										   wAgentCodeIn,
										   wDeptRid,
										   wTeamRid,
										   wStatus,
										   wUpdBy,
										   wUpdDt,
										   wYearMth,
										   wOrgRID
									    )
				SELECT
				    @sHdrRowID,
				    @sUpdDt,
				    tmp.wAgentCodeIn,
				    tmp.wDeptRid,
				    tmp.wTeamRid,
				    'A',
				    @pUpdBy,
				    @sUpdDt,
				    '',
				    @sHdrRowID
				FROM #sDataSet_SetStaffFollow tmp
				WHERE wRowNum = @sLoopStart
					 AND ISNULL(wAgentFollowRid, 0) = 0;

				UPDATE tmp
				SET wAgentFollowRid = @sHdrRowID
				FROM #sDataSet_SetStaffFollow tmp
				WHERE wRowNum = @sLoopStart
					 AND ISNULL(wAgentFollowRid, 0) = 0;
			 END;

			 -- Reset Other IsMainInCharge to 'N'
			 UPDATE mafd
			 SET mafd.wIsMainInCharge = 'N'
			 FROM dbo.mAgentFollowDtl AS mafd
			 INNER JOIN #sDataSet_SetStaffFollow AS sdsssf ON sdsssf.wAgentFollowRid = mafd.wAgentFollowRid
			 WHERE sdsssf.wIsMainInCharge = 'Y'
				  AND mafd.wStatus = 'A'
				  AND ISNULL(sdsssf.RowID, 0) = 0
				  AND sdsssf.wRowNum = @sLoopStart;

			 EXEC spa.GetRowID @pMainCompNo, @sDtlTableName, @sDtlRowID OUTPUT;

			 INSERT INTO dbo.mAgentFollowDtl (	  RowID,
										  wAgentFollowRid,
										  wUsrRid,
										  wStatus,
										  wUpdBy,
										  wUpdDt,
										  wYearMth,
										  wOrgRID,
										  wIsMainInCharge
									   )
			 SELECT
				@sDtlRowID,
				wAgentFollowRid,
				tmp.wUsrRid,
				tmp.wStatus,
				@pUpdBy,
				@sUpdDt,
				'',
				@sDtlRowID,
				tmp.wIsMainInCharge
			 FROM #sDataSet_SetStaffFollow tmp
			 WHERE wRowNum = @sLoopStart
				  AND ISNULL(RowID, 0) = 0;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN

			 UPDATE maf
			 SET
				--wCurDateTime = tmp.wCurDateTime,
				wAgentCodeIn = tmp.wAgentCodeIn,
				wDeptRid = tmp.wDeptRid,
				wTeamRid = tmp.wTeamRid,
				wStatus = tmp.wStatus,
				wUpdBy = @pUpdBy,
				wUpdDt = @sUpdDt,
				wYearMth = tmp.wYearMth
			 --wOrgRID = tmp.wOrgRID
			 FROM dbo.mAgentFollow maf
			 INNER JOIN #sDataSet_SetStaffFollow tmp ON maf.RowID = tmp.wAgentFollowRid
			 WHERE tmp.wRowNum = @sLoopStart;

			 -- Reset Other IsMainInCharge to 'N'
			 UPDATE mafd
			 SET mafd.wIsMainInCharge = 'N'
			 FROM dbo.mAgentFollowDtl AS mafd
			 INNER JOIN #sDataSet_SetStaffFollow AS sdsssf ON sdsssf.wAgentFollowRid = mafd.wAgentFollowRid
			 WHERE sdsssf.wIsMainInCharge = 'Y'
				  AND mafd.wStatus = 'A'
				  AND sdsssf.wRowNum = @sLoopStart;

			 UPDATE mafd
			 SET
				wAgentFollowRid = tmp.wAgentFollowRid,
				wUsrRid = tmp.wUsrRid,
				wStatus = tmp.wStatus,
				wIsMainInCharge = tmp.wIsMainInCharge,
				wUpdBy = @pUpdBy,
				wUpdDt = @sUpdDt
			 FROM dbo.mAgentFollowDtl mafd
			 INNER JOIN #sDataSet_SetStaffFollow tmp ON mafd.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'D'
		  BEGIN

			 --Delete mean update wExpireDate to now

			 UPDATE mafd
			 SET
				--wAgentFollowRid = tmp.wAgentFollowRid,
				--   wUsrRid = tmp.wUsrRid,
				wStatus = 'T',
				wIsMainInCharge = 'N',
				wUpdBy = @pUpdBy,
				wUpdDt = @sUpdDt
			 FROM dbo.mAgentFollowDtl mafd
			 INNER JOIN #sDataSet_SetStaffFollow tmp ON mafd.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart;

			 SET @sActiveCount = 0;
			 SELECT @sActiveCount = COUNT(1)
			 FROM #sDataSet_SetStaffFollow sdds
			 INNER JOIN dbo.mAgentFollow maf ON maf.RowID = sdds.wAgentFollowRid
			 LEFT JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID
			 WHERE mafd.wStatus = 'A'
				  AND sdds.RecordState = 'D'
				  AND sdds.wRowNum = @sLoopStart
			 GROUP BY maf.RowID;

			 IF (@sActiveCount < 1)
			 BEGIN
				UPDATE maf
				SET maf.wStatus = 'T'
				FROM #sDataSet_SetStaffFollow sdds
				INNER JOIN dbo.mAgentFollow maf ON maf.RowID = sdds.wAgentFollowRid
				WHERE sdds.wRowNum = @sLoopStart;
			 END;

		  END;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   -- Update AgentFollow To 'T' if there is no available Dtl record
	   BEGIN
	       UPDATE maf SET maf.wStatus = 'T'
		  FROM dbo.mAgentFollow AS maf
		  INNER JOIN #sDataSet_SetStaffFollow AS sdsssf ON sdsssf.wAgentFollowRid = maf.RowID
		  LEFT JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.RowID
										   AND mafd.wStatus = 'A'
										   AND mafd.wYearMth = ''
		  WHERE maf.wStatus = 'A'
			   AND maf.wYearMth = ''
			   AND mafd.RowID IS NULL;
	   END


	   -- Return RowID affected
	   SELECT RowID = RowID FROM #sDataSet_SetStaffFollow;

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
