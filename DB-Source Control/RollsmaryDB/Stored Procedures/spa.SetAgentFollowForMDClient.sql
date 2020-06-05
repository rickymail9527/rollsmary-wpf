SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentFollowForMDClient] (
    @pAgentCodeIn VARCHAR(14),
    @pMainCompNo  INT,
    @pUpdBy	   BIGINT,
    @pErrCode	   INT		  = 0 OUTPUT,
    @pErrMsg	   NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE (
	   wAgentCodeIn	  VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wInDateTime		  DATETIME2(7),
	   wCompNo		  INT,
	   wCompCName		  NVARCHAR(30),
	   wRollingKey		  DECIMAL(22, 4),
	   wCurrCode		  VARCHAR(3),
	   wStatus		  NVARCHAR(4),
	   wTeamRid		  BIGINT,
	   wTeamName		  NVARCHAR(40),
	   wUsrRid		  BIGINT,
	   wUsrCName		  NVARCHAR(50),
	   wADAccount		  VARCHAR(40)
    );

    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();
    DECLARE @sBeginTranCount INT = 0;
    DECLARE @sXML XML;

    DECLARE @sReturnRowId TABLE (wRowId BIGINT);

    DECLARE @sTeamMember TABLE (
	   wUsrRid  BIGINT,
	   wTeamRid BIGINT,
	   wDeptRID BIGINT
    );

    DECLARE @sSetStaffFollow TABLE (
	   RowID		    BIGINT,
	   wAgentFollowRid BIGINT,
	   wAgentCodeIn    VARCHAR(14),
	   wDeptRid	    BIGINT,
	   wTeamRid	    BIGINT,
	   wUsrRid	    BIGINT,
	   wStatus	    CHAR(1),
	   wUpdBy		    BIGINT,
	   wUpdDt		    DATETIME2(7),
	   wYearMth	    VARCHAR(6),
	   wIsMainInCharge CHAR(1),
	   RecordState	    CHAR
    );

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

    --獲取市場部的戶口
    CREATE TABLE #sMDAgentLst (
	   wAgentCodeIn VARCHAR(14),
	   wUpdDt	  DATETIME2(7)
    );

    INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

    --只handle市場部戶口
    IF NOT EXISTS (SELECT 1 FROM #sMDAgentLst AS smal WHERE smal.wAgentCodeIn = @pAgentCodeIn)
    BEGIN
	   SET @pErrMsg = N'不是市場部戶口';
	   SET @pErrCode = 100;
	   DROP TABLE #sMDAgentLst;
	   RETURN;
    END;
    --已有員工跟進
    IF EXISTS (   SELECT 1
			   FROM dbo.mAgentFollow AS maf
			   WHERE maf.wAgentCodeIn = @pAgentCodeIn
				    AND maf.wStatus = 'A'
				    AND ISNULL(maf.wYearMth, '') = ''
		    )
    BEGIN
	   SET @pErrMsg = N'已有員工跟進';
	   SET @pErrCode = 200;
	   DROP TABLE #sMDAgentLst;
	   RETURN;
    END;

    ;WITH cteOnDutyTeamMember AS
    (
	   SELECT DISTINCT
		  etm.wUsrRID,
		  etm.wTeamRID,
		  mt.wDeptRID
	   FROM dbo.eShiftUser AS esu
	   INNER JOIN dbo.eTeamMembers AS etm ON etm.wUsrRID = esu.wUserRID
	   INNER JOIN dbo.mTeam AS mt ON mt.RowID = etm.wTeamRID
	   LEFT JOIN dbo.mDepartment AS md ON mt.wDeptRID = md.RowID
	   WHERE etm.wStatus = 'A'
		    AND ISNULL(etm.wYearMth, '') = ''
		    /* Comment for TESTING ONLY, uncomment for UAT & LIVE */
		    AND @sNow
		    BETWEEN esu.wStartDt AND esu.wEndDt
		    AND md.wCode = 'DEVELOP'
    ),
	    cteFollowCnt AS
    (
	   SELECT
		  stm.wUsrRID,
		  stm.wTeamRID,
		  stm.wDeptRID,
		  COUNT(1) AS wFollowCnt
	   FROM dbo.mAgentFollowDtl AS maf
	   INNER JOIN dbo.mAgentFollow AS maf2 ON maf2.RowID = maf.wAgentFollowRid
	   INNER JOIN cteOnDutyTeamMember AS stm ON stm.wTeamRID = maf2.wTeamRid
									    AND stm.wUsrRID = maf.wUsrRid
									    AND stm.wDeptRID = maf2.wDeptRid
	   WHERE maf.wStatus = 'A'
		    AND maf.wYearMth = ''
		    AND maf2.wStatus = 'A'
		    AND maf2.wYearMth = ''
	   GROUP BY stm.wUsrRID,
			  stm.wTeamRID,
			  stm.wDeptRID
    )
    INSERT INTO @sTeamMember
    SELECT TOP 1 cfc.wUsrRID, cfc.wTeamRID, cfc.wDeptRID FROM cteFollowCnt AS cfc ORDER BY cfc.wFollowCnt;

    INSERT INTO @sSetStaffFollow (	  RowID,
							  wAgentFollowRid,
							  wAgentCodeIn,
							  wDeptRid,
							  wTeamRid,
							  wUsrRid,
							  wStatus,
							  wUpdBy,
							  wUpdDt,
							  wYearMth,
							  wIsMainInCharge,
							  RecordState
						   )
    SELECT
	   0,
	   0,
	   @pAgentCodeIn,
	   stm.wDeptRID,
	   stm.wTeamRid,
	   stm.wUsrRid,
	   'A',
	   @pUpdBy,
	   @sNow,
	   '',
	   'N',
	   'I'
    FROM @sTeamMember AS stm;

    --沒有員工跟進
    IF (SELECT COUNT(1)FROM @sSetStaffFollow AS sssf) = 0
    BEGIN
	   SET @pErrMsg = N'沒有員工跟進';
	   SET @pErrCode = 300;
	   DROP TABLE #sMDAgentLst;
	   RETURN;
    END;

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sXML = (SELECT * FROM @sSetStaffFollow AS sssf FOR XML RAW('Record'), ROOT('DataSet'));

	   INSERT INTO @sReturnRowId
	   EXEC spa.SetStaffAgentFollow @sXML, @pMainCompNo, '', @pUpdBy, @pErrCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;

	   IF @pErrCode <> 0
	   BEGIN
		  RAISERROR(@pErrMsg, 16, 1);
	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

	   ;WITH cteAllRollTran AS
	   (
		  SELECT ert.wAgentCodeIn FROM dbo.eRollTran AS ert WITH (NOLOCK)
		  UNION ALL
		  SELECT vrt.wAgentCodeIn FROM arch.vwRollTran AS vrt WITH (NOLOCK)
	   ),
		    cteRollTranCnt AS
	   (
		  SELECT
			 ert.wAgentCodeIn,
			 COUNT(1) AS wRollCnt
		  FROM cteAllRollTran AS ert
		  WHERE ert.wAgentCodeIn = @pAgentCodeIn
		  GROUP BY ert.wAgentCodeIn
	   )
	   SELECT TOP 1
		  ert.wAgentCodeIn,
		  ma.wAgentCode_Display,
		  ert.wInDateTime,
		  ert.wCompNo,
		  mc.wCName AS wCompCName,
		  ert.wRollingKey,
		  ert.wCurrCode,
		  CASE WHEN crtc.wRollCnt = 1 THEN N'首次入場' ELSE N'回流客人' END AS wStatus,
		  sssf.wTeamRid,
		  mt.wName AS wTeamName,
		  sssf.wUsrRid,
		  mu.wCName AS wUsrCName,
		  mu.wADAccount
	   FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = ert.wCompNo
	   INNER JOIN cteRollTranCnt AS crtc ON crtc.wAgentCodeIn = ert.wAgentCodeIn
	   LEFT JOIN @sSetStaffFollow AS sssf ON sssf.wAgentCodeIn = ert.wAgentCodeIn
	   LEFT JOIN dbo.mTeam AS mt ON mt.RowID = sssf.wTeamRid
	   LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sssf.wUsrRid
	   WHERE ert.wAgentCodeIn = @pAgentCodeIn
		    AND ert.wStatus = 'O'
	   ORDER BY ert.wInDateTime DESC;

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

    IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	   DROP TABLE #sMDAgentLst;
END;


GO
