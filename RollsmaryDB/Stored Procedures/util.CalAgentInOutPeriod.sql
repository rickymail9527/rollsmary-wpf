SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	計算AGENT開工週期&停留時間
*/
CREATE PROCEDURE [util].[CalAgentInOutPeriod] (
    /*	
    	
	*/

    @pAgentCodeIn VARCHAR(14),
    @pUpdBy	   BIGINT		  = 1000000000,
    @pToDate	   DATE		  = NULL,
    @pRtnTable	   CHAR(1)	  = 'N',
    @pErrCode	   INT		  OUT,
    @pErrMsg	   NVARCHAR(200) OUT
)
AS
BEGIN
    SET NOCOUNT ON;
    --RETURN
    --TRUNCATE TABLE mAgentInOutPeriod

    --PRINT '@pToDate: ' + CAST(@pToDate AS VARCHAR(10));

    DECLARE
	   @sToday		 DATE	 = dbo.fnUTC8Now(),
	   @sLastOut		 DATE,
	   @sLastIn		 DATE,
	   @sTmpOut		 DATE,
	   @sTmpIn		 DATE,
	   @sRealOut		 DATE,
	   @sOrgCutOff		 DATE,
	   @sOrgCutOffType	 CHAR(1),
	   @sTmpCutOff		 DATE,
	   @sAccTripCnt	 INT		 = 0,
	   @sAccPeriod		 INT		 = 0,
	   @sTmpPeriod		 INT		 = 0,
	   @sAccStayDay	 INT		 = 0,
	   @sAccStayCnt	 INT		 = 0,
	   @sDraftAccStayDay INT		 = 0,
	   @sDraftAccStayCnt INT		 = 0,
	   @sTmpStayDay	 INT		 = 0,
	   @sLoopStart		 BIGINT	 = 1,
	   @sRecordCount	 BIGINT	 = 0,
	   @sUpdDt		 DATETIME2 = dbo.fnUTC8Now();

    --SET @sToday = DATEADD(DAY, 1, @pToDate); -- For Testing Use ONLY, Please comment this line when it's in use.

    IF @@trancount = 0
	   SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE @sBeginTranCount INT = 0;

    WITH cteLastCutOff AS
    (
	   SELECT MAX(maiop.wCutOffDate) AS wLastCutOff
	   FROM dbo.mAgentInOutPeriod AS maiop
	   WHERE maiop.wAgentCodeIn = @pAgentCodeIn
	   GROUP BY maiop.wAgentCodeIn
    )
    SELECT TOP 1
	   @sOrgCutOff = maiop.wCutOffDate,
	   @sOrgCutOffType = maiop.wType,
	   @sDraftAccStayDay = maiop.wInDateCount,
	   @sDraftAccStayCnt = maiop.wInCount
    FROM dbo.mAgentInOutPeriod AS maiop
    INNER JOIN cteLastCutOff AS clco ON clco.wLastCutOff = maiop.wCutOffDate
    WHERE maiop.wAgentCodeIn = @pAgentCodeIn
    ORDER BY maiop.wUpdDt DESC;

    IF (@sOrgCutOffType = 'A')
    BEGIN
	   SET @sDraftAccStayDay = 0;
	   SET @sDraftAccStayCnt = 0;
    END

    --PRINT 'Init @sDraftAccStayDay: ' + CAST(@sDraftAccStayDay AS VARCHAR(30));

    --PRINT '@sOrgCutOff: ' + CAST(ISNULL(@sOrgCutOff, '') AS VARCHAR(10)) + ' | @sOrgCutOffType: ' + CAST(@sOrgCutOffType AS VARCHAR(10));

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sOrgCutOff)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sOrgCutOff;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
    ;WITH cteAllRollTran AS
    (
	   SELECT
		  ert.wAgentCodeIn,
		  ert.wInDateTime,
		  ert.wOutDateTime,
		  ert.wStatus,
		  ert.wUpdDt
	   FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   WHERE ert.wAgentCodeIn = @pAgentCodeIn
		    AND (	  ISNULL(CAST(ert.wOutDateTime AS DATE), @sToday) > @sOrgCutOff
				  OR ISNULL(@sOrgCutOff, '') = ''
			   )
	   UNION ALL
	   SELECT
		  vrt.wAgentCodeIn,
		  vrt.wInDateTime,
		  vrt.wOutDateTime,
		  vrt.wStatus,
		  vrt.wUpdDt
	   FROM arch.vwRollTran AS vrt WITH (NOLOCK)
	   WHERE @sUseArchRollTran = 'Y'
			AND vrt.wAgentCodeIn = @pAgentCodeIn
		    AND (	  ISNULL(CAST(vrt.wOutDateTime AS DATE), @sToday) > @sOrgCutOff
				  OR ISNULL(@sOrgCutOff, '') = ''
			   )
    )
    SELECT
	   ROW_NUMBER() OVER (ORDER BY ert.wInDateTime, ert.wOutDateTime) AS wRowNum,
	   ert.wAgentCodeIn,
	   CAST(ert.wInDateTime AS DATE) AS wInDateTime,
	   CAST(ert.wOutDateTime AS DATE) AS wOutDateTime,
	   ert.wStatus,
	   ert.wUpdDt
    INTO #sTemp
    FROM cteAllRollTran AS ert
    --  WHERE ert.wAgentCodeIn = @pAgentCodeIn
    --AND (
    --	   ISNULL(CAST(ert.wOutDateTime AS DATE), @sToday) > @sOrgCutOff
    --	   OR ISNULL(@sOrgCutOff, '') = ''
    --    )
    ORDER BY ert.wInDateTime,
		   ert.wOutDateTime;

    --SELECT * FROM #sTemp AS st;

    --RETURN;

    SELECT @sRecordCount = COUNT(*)FROM #sTemp AS st;

    IF @sRecordCount = 0
    BEGIN
	   --PRINT 'No Record;';
	   IF @pRtnTable = 'Y'
	   BEGIN
		  SELECT *
		  FROM dbo.mAgentInOutPeriod AS trioc
		  WHERE trioc.wAgentCodeIn = @pAgentCodeIn
		  ORDER BY trioc.wYear,
				 trioc.wMonth;
	   END;

	   IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
		  DROP TABLE #sTemp;

	   RETURN;
    END;

    SELECT
	   @sLastIn = CASE WHEN ISNULL(@sOrgCutOff, '') = '' THEN st.wInDateTime ELSE @sOrgCutOff END,
	   @sLastOut = CASE WHEN ISNULL(@sOrgCutOff, '') = '' THEN st.wOutDateTime ELSE @sOrgCutOff END,
	   @sTmpCutOff = CASE WHEN ISNULL(@sOrgCutOff, '') = '' THEN st.wInDateTime ELSE @sOrgCutOff END,
	   @sOrgCutOff = CASE WHEN ISNULL(@sOrgCutOff, '') = '' THEN st.wInDateTime ELSE @sOrgCutOff END,
	   @sRealOut = CASE WHEN ISNULL(@sOrgCutOff, '') = '' THEN st.wInDateTime ELSE @sOrgCutOff END
    FROM #sTemp AS st
    WHERE st.wRowNum = 1;

    --SELECT @sLastIn, @sLastOut, @sTmpCutOff;


    --SELECT * FROM #sTemp AS st ORDER BY st.wRowNum;

    --RETURN;

    SET @sBeginTranCount = @@trancount;

    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   WHILE @sLoopStart <= @sRecordCount
	   BEGIN

		  SELECT
			 @sTmpIn = st.wInDateTime,
			 @sTmpOut = CASE WHEN ISNULL(st.wOutDateTime, '') = '' AND st.wStatus = 'C' THEN st.wUpdDt WHEN ISNULL(st.wOutDateTime, '') = '' THEN @sToday ELSE st.wOutDateTime END,
			 @sRealOut = CASE WHEN @sRealOut < st.wOutDateTime THEN st.wOutDateTime ELSE @sRealOut END
		  FROM #sTemp AS st
		  WHERE st.wRowNum = @sLoopStart;

		  SELECT @sTmpPeriod = DATEDIFF(DAY, @sLastOut, @sTmpIn) - 1;

		  --PRINT '@sLastOut: ' + CAST(@sLastOut AS VARCHAR(10)) + ' | @sTmpIn: ' + CAST(@sTmpIn AS VARCHAR(10)) + ' | @sTmpOut: ' + CAST(@sTmpOut AS VARCHAR(10));
		  --PRINT 'TmpPeriod: ' + CAST(@sTmpPeriod AS VARCHAR(10));
		  --PRINT '@sRealOut: ' + CAST(@sRealOut AS VARCHAR(10));

		  IF (@sTmpPeriod > 0)
		  BEGIN
			 --PRINT CAST(@sLastOut AS VARCHAR(30)) + ' - ' + CAST(@sTmpIn AS VARCHAR(30)) + ' : ' + CAST(@sTmpPeriod AS VARCHAR(30));

			 SELECT @sTmpStayDay = DATEDIFF(DAY, @sLastIn, @sLastOut) + 1;

			 --PRINT '@sLastIn: ' + CAST(@sLastIn AS VARCHAR(10)) + ' | @sLastOut: ' + CAST(@sLastOut AS VARCHAR(10));
			 --PRINT 'TmpStayDay: ' + CAST(@sTmpStayDay AS VARCHAR(10));

			 SET @sAccStayDay = (CASE WHEN @sOrgCutOff = @sLastOut THEN @sAccStayDay ELSE @sAccStayDay + @sTmpStayDay END) + @sDraftAccStayDay;
			 SET @sAccStayCnt = (CASE WHEN @sOrgCutOff = @sLastOut THEN @sAccStayCnt ELSE @sAccStayCnt + 1 END) + @sDraftAccStayCnt;

			 SET @sDraftAccStayDay = 0;
			 SET @sDraftAccStayCnt = 0;

			 SET @sAccPeriod = @sAccPeriod + @sTmpPeriod;
			 SET @sAccTripCnt = @sAccTripCnt + 1;

			 IF ((FORMAT(@sLastIn, 'yyyyMM')) <> (FORMAT(@sTmpIn, 'yyyyMM')))
			 BEGIN

				SET @sTmpCutOff = @sTmpIn;

				IF ((FORMAT(@sLastOut, 'yyyyMM')) = (FORMAT(@sTmpIn, 'yyyyMM')))
				BEGIN
				    SET @sAccPeriod = @sAccPeriod - @sTmpPeriod;
				    SET @sAccTripCnt = @sAccTripCnt - 1;
				END;

				--PRINT 'LastIn: ' + CAST(@sLastIn AS VARCHAR(30));

				IF (	  SELECT COUNT(*)
					  FROM dbo.mAgentInOutPeriod AS maiop
					  WHERE maiop.wAgentCodeIn = @pAgentCodeIn
						   AND maiop.wYear = FORMAT(@sLastIn, 'yyyy')
						   AND maiop.wMonth = FORMAT(@sLastIn, 'MM')
						   AND maiop.wType = 'A'
				   ) = 0
				BEGIN
				    --PRINT 'INSERT';
				    INSERT INTO dbo.mAgentInOutPeriod (	  wAgentCodeIn,
												  wYear,
												  wMonth,
												  wInDateCount,
												  wOutDateCount,
												  wInCount,
												  wOutCount,
												  wCutOffDate,
												  wUpdBy,
												  wUpdDt
											   )
				    SELECT
					   @pAgentCodeIn,
					   FORMAT(@sLastIn, 'yyyy') AS wYear,
					   FORMAT(@sLastIn, 'MM') AS wMonth,
					   ISNULL(@sAccStayDay, 0) AS wAccStayDay,
					   ISNULL(@sAccPeriod, 0) AS wPeriod,
					   ISNULL(@sAccStayCnt, 0) AS wAccStayCnt,
					   ISNULL(@sAccTripCnt, 0) AS wTrip,
					   @sTmpCutOff AS wCutOff,
					   @pUpdBy,
					   @sUpdDt;
				END;
				ELSE
				BEGIN
				    --PRINT 'UPDATE';
				    UPDATE maiop
				    SET
					   maiop.wInDateCount = maiop.wInDateCount + @sAccStayDay,
					   maiop.wInCount = maiop.wInCount + @sAccStayCnt,
					   maiop.wOutDateCount = maiop.wOutDateCount + @sAccPeriod,
					   maiop.wOutCount = maiop.wOutCount + @sAccTripCnt,
					   maiop.wCutOffDate = @sTmpCutOff,
					   maiop.wUpdBy = @pUpdBy,
					   maiop.wUpdDt = @sUpdDt
				    FROM dbo.mAgentInOutPeriod AS maiop
				    WHERE maiop.wAgentCodeIn = @pAgentCodeIn
						AND maiop.wYear = FORMAT(@sLastIn, 'yyyy')
						AND maiop.wMonth = FORMAT(@sLastIn, 'MM')
						AND maiop.wType = 'A';
				END;

				-----------------------------------------------------------------------------------------
				DELETE maiop
				FROM dbo.mAgentInOutPeriod AS maiop
				WHERE maiop.wAgentCodeIn = @pAgentCodeIn
					 AND maiop.wYear = ''
					 AND maiop.wMonth = ''
					 AND maiop.wType = 'D';
				-----------------------------------------------------------------------------------------


				SET @sAccStayDay = 0;
				SET @sAccStayCnt = 0;

				IF ((FORMAT(@sLastOut, 'yyyyMM')) <> (FORMAT(@sTmpIn, 'yyyyMM')))
				BEGIN
				    SET @sAccPeriod = 0;
				    SET @sAccTripCnt = 0;
				END;
				ELSE
				BEGIN
				    SET @sAccPeriod = @sTmpPeriod;
				    SET @sAccTripCnt = 1;
				END;

			 --PRINT 'Orignal CutOff: ' + CAST(@sTmpCutOff AS VARCHAR(30));

			 END;

			 SET @sLastIn = @sTmpIn;
			 SET @sLastOut = @sTmpOut;

		  END;
		  ELSE
		  BEGIN
			 IF @sTmpOut > @sLastOut
			 BEGIN
				--PRINT '@sLastOut: ' + CAST(@sLastOut AS VARCHAR(30)) + ' -> ' + CAST(@sTmpOut AS VARCHAR(30));

				SET @sLastOut = @sTmpOut;

			 END;
		  END;


		  --PRINT '';

		  SET @sLoopStart = @sLoopStart + 1;
	   END;

	   --PRINT 'The Last LastOut: ' + CAST(@sLastOut AS VARCHAR(30));
	   --PRINT '@sOrgCutOff: ' + CAST(@sOrgCutOff AS VARCHAR(30));
	   --PRINT '@sToday: ' + CAST(@sToday AS VARCHAR(30));

	   --PRINT 'Final @sDraftAccStayDay: ' + CAST(@sDraftAccStayDay AS VARCHAR(30));

	   IF @sLastOut <> @sOrgCutOff
	   BEGIN
		  SELECT @sTmpStayDay = DATEDIFF(DAY, @sLastIn, @sLastOut) + 1;
			  --PRINT '@sLastOut: ' + CAST(@sLastOut AS VARCHAR(10)) + ' | @sLastIn: ' + CAST(@sLastIn AS VARCHAR(10));

			  --PRINT 'Final @sRealOut: ' + CAST(ISNULL(@sRealOut, '') AS VARCHAR(30));

			  /****************************************************************/
			  /**/--SET @sToday = @sLastOut; /** For Testing Only, MUST delete**/
		  /**************************************************************/

		  IF (@sLastOut <> @sToday AND DATEADD(DAY, 1, @sLastOut) <> @sToday)
		  BEGIN
			 SET @sTmpCutOff = @sLastOut;

			 SET @sAccStayDay = @sAccStayDay + @sTmpStayDay + @sDraftAccStayDay;
			 SET @sAccStayCnt = @sAccStayCnt + 1 + @sDraftAccStayCnt;

		  END;
		  ELSE
		  BEGIN
			 SET @sTmpCutOff = @sLastIn;
		  END;

		  --PRINT 'The Last CutOff: ' + CAST(@sTmpCutOff AS VARCHAR(30));

		  IF (   SELECT COUNT(*)
			    FROM dbo.mAgentInOutPeriod AS maiop
			    WHERE maiop.wAgentCodeIn = @pAgentCodeIn
					AND maiop.wYear = FORMAT(@sLastIn, 'yyyy')
					AND maiop.wMonth = FORMAT(@sLastIn, 'MM')
					AND maiop.wType = 'A'
			) = 0
		  BEGIN
			 --PRINT 'Last INSERT';
			 INSERT INTO dbo.mAgentInOutPeriod (   wAgentCodeIn,
										    wYear,
										    wMonth,
										    wInDateCount,
										    wOutDateCount,
										    wInCount,
										    wOutCount,
										    wCutOffDate,
										    wUpdBy,
										    wUpdDt
										)
			 SELECT
				@pAgentCodeIn,
				FORMAT(@sLastIn, 'yyyy') AS wYear,
				FORMAT(@sLastIn, 'MM') AS wMonth,
				ISNULL(@sAccStayDay, 0) AS wAccStayDay,
				ISNULL(@sAccPeriod, 0) AS wPeriod,
				ISNULL(@sAccStayCnt, 0) AS wAccStayCnt,
				ISNULL(@sAccTripCnt, 0) AS wTrip,
				@sTmpCutOff AS wCutOff,
				@pUpdBy,
				@sUpdDt;
		  END;
		  ELSE
		  BEGIN
			 --PRINT 'Last UPDATE';
			 UPDATE maiop
			 SET
				maiop.wInDateCount = maiop.wInDateCount + @sAccStayDay,
				maiop.wInCount = maiop.wInCount + @sAccStayCnt,
				maiop.wOutDateCount = maiop.wOutDateCount + @sAccPeriod,
				maiop.wOutCount = maiop.wOutCount + @sAccTripCnt,
				maiop.wCutOffDate = @sTmpCutOff,
				maiop.wUpdBy = @pUpdBy,
				maiop.wUpdDt = @sUpdDt
			 FROM dbo.mAgentInOutPeriod AS maiop
			 WHERE maiop.wAgentCodeIn = @pAgentCodeIn
				  AND maiop.wYear = FORMAT(@sLastIn, 'yyyy')
				  AND maiop.wMonth = FORMAT(@sLastIn, 'MM')
				  AND maiop.wType = 'A';
		  END;

		  -------------------------------------------------------------------------------------------
		  --DELETE maiop
		  --FROM dbo.mAgentInOutPeriod AS maiop
		  --WHERE maiop.wAgentCodeIn = @pAgentCodeIn
		  --  AND maiop.wYear = ''
		  --  AND maiop.wMonth = ''
		  --  AND maiop.wType = 'D';
		  -------------------------------------------------------------------------------------------

		  IF (@sAccStayDay <> 0)
		  BEGIN
			 -----------------------------------------------------------------------------------------
			 DELETE maiop
			 FROM dbo.mAgentInOutPeriod AS maiop
			 WHERE maiop.wAgentCodeIn = @pAgentCodeIn
				  AND maiop.wYear = ''
				  AND maiop.wMonth = ''
				  AND maiop.wType = 'D';
		  -----------------------------------------------------------------------------------------
		  END;

		  /****************************************************Set Draft***********************************************************/
		  IF (@sLastOut = @sToday OR DATEADD(DAY, 1, @sLastOut) = @sToday)
		  BEGIN
			 DECLARE
				@sDraftStayDay INT = 0,
				@sDraftCutOff	DATE;
			 SET @sDraftStayDay = DATEDIFF(DAY, @sLastIn, @sLastOut) + 1;
			 SET @sDraftCutOff = @sToday; --CASE WHEN @sLastOut <> @sRealOut THEN @sLastIn /*Last In DateTime*/ ELSE @sRealOut END;

			 --IF (@sLastOut = @sRealOut)
			 BEGIN
				IF (	  SELECT COUNT(*)
					  FROM dbo.mAgentInOutPeriod AS maiop
					  WHERE maiop.wAgentCodeIn = @pAgentCodeIn
						   AND maiop.wYear = ''
						   AND maiop.wMonth = ''
						   AND maiop.wType = 'D'
				   ) = 0
				BEGIN
				    --PRINT 'Last Draft INSERT';
				    INSERT INTO dbo.mAgentInOutPeriod (	  wAgentCodeIn,
												  wYear,
												  wMonth,
												  wInDateCount,
												  wOutDateCount,
												  wInCount,
												  wOutCount,
												  wCutOffDate,
												  wUpdBy,
												  wUpdDt,
												  wType
											   )
				    SELECT
					   @pAgentCodeIn,
					   '' AS wYear,
					   '' AS wMonth,
					   ISNULL(@sDraftStayDay, 0) AS wAccStayDay,
					   0 AS wPeriod,
					   0 AS wAccStayCnt,
					   0 AS wTrip,
					   @sDraftCutOff AS wCutOff,
					   @pUpdBy,
					   dbo.fnUTC8Now(),
					   'D';
				END;
				ELSE
				BEGIN
				    --PRINT 'Last Draft UPDATE';
				    UPDATE maiop
				    SET
					   maiop.wInDateCount = maiop.wInDateCount + ISNULL(@sDraftStayDay, 0) - 1,
					   --maiop.wInCount = maiop.wInCount + @sAccStayCnt,
					   --maiop.wOutDateCount = maiop.wOutDateCount + @sAccPeriod,
					   --maiop.wOutCount = maiop.wOutCount + @sAccTripCnt,
					   maiop.wCutOffDate = @sDraftCutOff,
					   maiop.wUpdBy = @pUpdBy,
					   maiop.wUpdDt = dbo.fnUTC8Now()
				    FROM dbo.mAgentInOutPeriod AS maiop
				    WHERE maiop.wAgentCodeIn = @pAgentCodeIn
						AND maiop.wYear = ''
						AND maiop.wMonth = ''
						AND maiop.wType = 'D';
				END;
			 END;
		  END;
	   /****************************************************Set Draft***********************************************************/
	   END;

	   IF @pRtnTable = 'Y'
	   BEGIN
		  SELECT *
		  FROM dbo.mAgentInOutPeriod AS trioc
		  WHERE trioc.wAgentCodeIn = @pAgentCodeIn
		  ORDER BY trioc.wYear,
				 trioc.wMonth;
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

	   --PRINT @pErrMsg;

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

    --PRINT @pErrMsg;
    END CATCH;

    IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
	   DROP TABLE #sTemp;
END;










GO
