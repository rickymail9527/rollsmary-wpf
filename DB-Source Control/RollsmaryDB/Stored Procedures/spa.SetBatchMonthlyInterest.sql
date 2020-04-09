SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetBatchMonthlyInterest] (
    @pXML				   XML,
    --LoginInfo--------------------------
    @pCageCodeIn		   VARCHAR(14),
    @pCompNo			   INT,
    @pInputDate		   DATETIME,
    @pInputShift		   VARCHAR(1)	  = '',
    @pPeriodCodeIn		   NVARCHAR(14)  = '',
    @pCounter			   NVARCHAR(2)	  = '1',
    @pLineGrp			   NVARCHAR(10),
    --LoginInfo--------------------------

    @pIsMonthlySendInterest BIT,
    @pMainCompNo		   INT,
    @pMainCageCodeIn	   VARCHAR(14),
    @pMainCounter		   VARCHAR(2),
    @pNonceToken		   VARCHAR(64),
    @pErrCode			   INT		  = 0 OUTPUT,
    @pErrMsg			   NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
	   @sBeginTranCount INT		= 0,
	   @sRecCount		INT		= 0,
	   @sRuningIndex	INT		= 1,
	   @sRowID		BIGINT	= 0,
	   @sStartRID		BIGINT	= 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		= 1,
	   @sNow			DATETIME2 = dbo.fnUTC8Now(),
	   @sSysUsrId		BIGINT;

    DECLARE @sReturnRowID TABLE (RowID BIGINT, wRefNo VARCHAR(15), wYearMth VARCHAR(6));
    --SELECT * FROM @sReturnRowID AS srri; RETURN

    DECLARE @pRtnGuid VARCHAR(30);
    DECLARE @vXML XML;

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sMIDataSet
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wCompNo INT,
			  wCageCodeIn VARCHAR(14),
			  wShift CHAR(1),
			  wAgentCodeIn VARCHAR(14),
			  wAgentCode_Display NVARCHAR(30),
			  wAgentCName NVARCHAR(30),
			  wCapitalTranRid BIGINT,
			  wCurrCode VARCHAR(3),
			  wCustomerRid BIGINT,
			  wRefNo VARCHAR(15),
			  wDepositDateTime DATETIME2(7),
			  wTtlRolling NUMERIC(22, 4),
			  wTtlCapitalAmount NUMERIC(18, 4),
			  wYearMth VARCHAR(6),
			  wOrgPoint NUMERIC(18, 4),
			  wPoint NUMERIC(18, 4),
			  wIsPartialPoint CHAR(1),
			  wOrgInterestAmount NUMERIC(18, 4),
			  wConfrimPoint NUMERIC(18, 4),
			  wInterestDate DATE,
			  wCapitalAmount NUMERIC(18, 4),
			  wRate NUMERIC(7, 4),
			  wInterestAmount NUMERIC(18, 4),
			  wTtlPenalty NUMERIC(18, 4),
			  wOrgChargePenalty NUMERIC(18, 4),
			  wChargePenalty NUMERIC(18, 4),
			  wRealPenalty NUMERIC(18, 4),
			  wRealInterestAmount NUMERIC(18, 4),
			  wConfrimInterestAmount NUMERIC(18, 4),
			  wConfrimPenalty NUMERIC(18, 4),
			  wPeriodCodeIn VARCHAR(14),
			  wCurDateTime DATETIME2(7),
			  wPenaltyID BIGINT,
			  wRemark NVARCHAR(1000),
			  wStatus CHAR(1),
			  wCrtBy BIGINT,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2(7),
			  wGuid VARCHAR(30), 
			  wBFExpAmount NUMERIC(18, 4),
			  wRealBFExpAmount NUMERIC(18, 4), 
			  wChargeBFExpAmount NUMERIC(18, 4),
			  wConfrimBFExpAmount NUMERIC(18, 4),
			  wBFExpCardAmount NUMERIC(18, 4),
			  wRealBFExpCardAmount NUMERIC(18, 4),
			  wChargeBFExpCardAmount NUMERIC(18, 4),
			  wConfrimBFExpCardAmount NUMERIC(18, 4)
		   );

    DECLARE
	   @sFxRate   NUMERIC(12, 6),
	   @sYearMth  VARCHAR(6),
	   @sCurrCode VARCHAR(3);

    SET @sYearMth = CONVERT(VARCHAR(6), GETDATE(), 112);
    SELECT TOP 1 @sCurrCode = wCurrCode FROM #sMIDataSet;

    SET @sFxRate = ISNULL((SELECT TOP 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '') ), 0);

    SELECT @sSysUsrId = mst.wValue FROM dbo.mSysTable AS mst WHERE mst.wItemCode = 'SYSTEM_USER_RID';

    -- select dbo.fnGetAllFieldNameInTable('eMonthlyInterest','emi','N','N','Y','smds')
    -- Get param from select dbo.fnGetAllFieldNameInTable('eMonthlyInterest','','Y','N','N','')
    -- better don't put everything within try, for example
    -- getting mSysTable value
    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   --Checking
	   IF ((	 SELECT COUNT(*)
			 FROM #sMIDataSet dsp
			 INNER JOIN dbo.eMonthlyInterest mi ON dsp.wRefNo = mi.wRefNo
										    AND dsp.wYearMth = mi.wYearMth
			 WHERE (	 mi.wStatus = 'S'
					 AND dsp.wStatus = 'S'
				  )
				  OR (   mi.wStatus = 'P'
					    AND dsp.wStatus = 'P'
					)
				  OR (   mi.wStatus = 'P'
					    AND dsp.wStatus = 'A'
					)
				  OR (   mi.wStatus = 'S'
					    AND dsp.wStatus = 'P'
					)
		  )	> 0
		 )
	   BEGIN
		  SET @pErrCode = '444';
		  SET @pErrMsg = N'月息不能重覆派發';
		  RAISERROR(@pErrMsg, 16, 1);
	   END;

	   INSERT INTO dbo.eMonthlyInterest (	wCompNo,
									wCageCodeIn,
									wShift,
									wAgentCodeIn,
									wCapitalTranRid,
									wCustomerRid,
									wCurrCode,
									wFxRate,
									wRefNo,
									wDepositDateTime,
									wYearMth,
									wTtlCapitalAmount,
									wTtlRolling,
									wOrgPoint,
									wPoint,
									wOrgInterestAmount,
									wConfrimPoint,
									wIsPartialPoint,
									wInterestDate,
									wCapitalAmount,
									wRate,
									wInterestAmount,
									wTtlPenalty,
									wOrgChargePenalty,
									wChargePenalty,
									wRealPenalty,
									wRealInterestAmount,
									wConfrimInterestAmount,
									wConfrimPenalty,
									wPeriodCodeIn,
									wCurDateTime,
									wRemark,
									wStatus,
									wCrtBy,
									wUpdBy,
									wUpdDt,
									wGuid,
									wBFExpAmount,
									wRealBFExpAmount,
									wChargeBFExpAmount,
									wConfrimBFExpAmount,
									wBFExpCardAmount,
									wRealBFExpCardAmount,
									wChargeBFExpCardAmount,
									wConfrimBFExpCardAmount
								 )
	   OUTPUT Inserted.RowID, Inserted.wRefNo, Inserted.wYearMth
	   INTO @sReturnRowID
	   SELECT
		  smds.wCompNo,
		  smds.wCageCodeIn,
		  smds.wShift,
		  smds.wAgentCodeIn,
		  smds.wCapitalTranRid,
		  smds.wCustomerRid,
		  smds.wCurrCode,
		  @sFxRate,
		  smds.wRefNo,
		  smds.wDepositDateTime,
		  smds.wYearMth,
		  smds.wTtlCapitalAmount,
		  smds.wTtlRolling,
		  smds.wOrgPoint,
		  smds.wPoint,
		  smds.wOrgInterestAmount,
		  smds.wConfrimPoint,
		  smds.wIsPartialPoint,
		  smds.wInterestDate,
		  smds.wCapitalAmount,
		  smds.wRate,
		  smds.wInterestAmount,
		  smds.wTtlPenalty,
		  smds.wOrgChargePenalty,
		  smds.wChargePenalty,
		  smds.wRealPenalty,
		  smds.wRealInterestAmount,
		  smds.wConfrimInterestAmount,
		  smds.wConfrimPenalty,
		  smds.wPeriodCodeIn,
		  smds.wCurDateTime,
		  smds.wRemark,
		  smds.wStatus,
		  smds.wCrtBy,
		  smds.wUpdBy,
		  smds.wUpdDt,
		  smds.wGuid,
		  smds.wBFExpAmount,
		  smds.wRealBFExpAmount, 
		  smds.wChargeBFExpAmount,
		  smds.wConfrimBFExpAmount,
		  smds.wBFExpCardAmount,
		  smds.wRealBFExpCardAmount,
		  smds.wChargeBFExpCardAmount,
		  smds.wConfrimBFExpCardAmount
	   FROM #sMIDataSet AS smds
	   WHERE smds.RowID = -1;	   

	   -- Handle existing record
	   UPDATE emi
	   SET
		  emi.wCompNo = smds.wCompNo,
		  emi.wPeriodCodeIn = smds.wPeriodCodeIn,
		  emi.wFxRate = emi.wFxRate,
		  emi.wDepositDateTime = smds.wDepositDateTime,
		  emi.wRate = smds.wRate,
		  emi.wInterestDate = smds.wInterestDate,
		  emi.wYearMth = smds.wYearMth,
		  emi.wOrgPoint = smds.wOrgPoint,
		  emi.wPoint = smds.wPoint,
		  emi.wOrgInterestAmount = smds.wOrgInterestAmount,
		  emi.wConfrimPoint = smds.wConfrimPoint,
		  emi.wCapitalAmount = smds.wCapitalAmount,
		  emi.wInterestAmount = smds.wInterestAmount,
		  emi.wTtlPenalty = smds.wTtlPenalty,
		  emi.wTtlRolling = smds.wTtlRolling,
		  emi.wTtlCapitalAmount = smds.wTtlCapitalAmount,
		  emi.wIsPartialPoint = smds.wIsPartialPoint,
		  emi.wOrgChargePenalty = smds.wOrgChargePenalty,
		  emi.wChargePenalty = smds.wChargePenalty,
		  emi.wRealPenalty = smds.wRealPenalty,
		  emi.wRealInterestAmount = smds.wRealInterestAmount,
		  emi.wConfrimInterestAmount = smds.wConfrimInterestAmount,
		  emi.wConfrimPenalty = smds.wConfrimPenalty,
		  emi.wRemark = smds.wRemark,
		  emi.wStatus = smds.wStatus,
		  emi.wUpdBy = smds.wUpdBy,
		  emi.wUpdDt = smds.wUpdDt,
		  emi.wGuid = smds.wGuid,
		  emi.wBFExpAmount = smds.wBFExpAmount,
		  emi.wRealBFExpAmount = smds.wRealBFExpAmount, 
		  emi.wChargeBFExpAmount = smds.wChargeBFExpAmount,
		  emi.wConfrimBFExpAmount = smds.wConfrimBFExpAmount,
		  emi.wBFExpCardAmount = smds.wBFExpCardAmount,
		  emi.wRealBFExpCardAmount = smds.wRealBFExpCardAmount, 
		  emi.wChargeBFExpCardAmount = smds.wChargeBFExpCardAmount,
		  emi.wConfrimBFExpCardAmount = smds.wConfrimBFExpCardAmount
	   FROM #sMIDataSet AS smds
	   INNER JOIN dbo.eMonthlyInterest AS emi ON emi.RowID = smds.RowID
	   WHERE smds.RowID <> -1;

	   -- Update Inserted RowID to #temp table
	   UPDATE smds
	   SET smds.RowID = rid.RowID
	   FROM #sMIDataSet AS smds
	   INNER JOIN @sReturnRowID rid ON rid.wRefNo = smds.wRefNo AND rid.wYearMth = smds.wYearMth;

	   ----SELECT * FROM #sMIDataSet AS smds;

	   /*********************************************************Perpare Queue Content********************************************************************/
	   SELECT
		  wRowNum = ROW_NUMBER() OVER (ORDER BY smds.RowID),
		  --wQueRID = 0,
		  smds.RowID,
		  smds.wCompNo,
		  smds.wCageCodeIn,
		  smds.wShift,
		  smds.wAgentCodeIn,
		  smds.wAgentCode_Display,
		  smds.wAgentCName,
		  smds.wCapitalTranRid,
		  smds.wCurrCode,
		  smds.wCustomerRid,
		  smds.wRefNo,
		  smds.wDepositDateTime,
		  smds.wTtlRolling,
		  smds.wTtlCapitalAmount,
		  smds.wYearMth,
		  smds.wOrgPoint,
		  smds.wPoint,
		  smds.wIsPartialPoint,
		  smds.wOrgInterestAmount,
		  smds.wConfrimPoint,
		  smds.wInterestDate,
		  smds.wCapitalAmount,
		  smds.wRate,
		  smds.wInterestAmount,
		  smds.wTtlPenalty,
		  smds.wOrgChargePenalty,
		  smds.wChargePenalty,
		  smds.wRealPenalty,
		  smds.wRealInterestAmount,
		  smds.wConfrimInterestAmount,
		  smds.wConfrimPenalty,
		  smds.wPeriodCodeIn,
		  smds.wCurDateTime,
		  smds.wPenaltyID,
		  smds.wRemark,
		  wStatus = 'S',
		  smds.wCrtBy,
		  smds.wUpdBy,
		  smds.wUpdDt,
		  smds.wGuid,
		  smds.wBFExpAmount,
		  smds.wRealBFExpAmount, 
		  smds.wChargeBFExpAmount,
		  smds.wConfrimBFExpAmount,
		  smds.wBFExpCardAmount,
		  smds.wRealBFExpCardAmount,
		  smds.wChargeBFExpCardAmount,
		  smds.wConfrimBFExpCardAmount
	   INTO #sSetQueue
	   FROM #sMIDataSet AS smds
	   WHERE smds.wStatus = 'P';


	   /*********************************************************Set Queue********************************************************************/

	   SELECT @sRecCount = COUNT(*)FROM #sSetQueue AS ssq;

	   EXEC spa.GetRowID_Mut
		  @pCompNo = @pMainCompNo,   -- int
		  @pTableName = 'eQueProcs', -- varchar(50)
		  @pRecNum = @sRecCount,	    -- bigint
		  @pReturnRID = @sRowID OUTPUT; -- bigint

	   SET @sStartRID = @sRowID - (@sRecCount);

	   SELECT
		  @sStartRID + ssq.wRowNum AS RowID,
		  @pMainCompNo AS wCompNo,
		  'MONTHLYINT' AS wProcsType,
		  'spa.SetProcessMonthlyInterest' AS wSpName,
		  N'@pXML=N''' + CAST((	 SELECT
								ssq2.RowID,
								ssq2.wCompNo,
								ssq2.wCageCodeIn,
								ssq2.wShift,
								ssq2.wAgentCodeIn,
								ssq2.wAgentCode_Display,
								ssq2.wAgentCName,
								ssq2.wCapitalTranRid,
								ssq2.wCurrCode,
								ssq2.wCustomerRid,
								ssq2.wRefNo,
								ssq2.wDepositDateTime,
								ssq2.wTtlRolling,
								ssq2.wTtlCapitalAmount,
								ssq2.wYearMth,
								ssq2.wOrgPoint,
								ssq2.wPoint,
								ssq2.wIsPartialPoint,
								ssq2.wOrgInterestAmount,
								ssq2.wConfrimPoint,
								ssq2.wInterestDate,
								ssq2.wCapitalAmount,
								ssq2.wRate,
								ssq2.wInterestAmount,
								ssq2.wTtlPenalty,
								ssq2.wOrgChargePenalty,
								ssq2.wChargePenalty,
								ssq2.wRealPenalty,
								ssq2.wRealInterestAmount,
								ssq2.wConfrimInterestAmount,
								ssq2.wConfrimPenalty,
								ssq2.wPeriodCodeIn,
								ssq2.wCurDateTime,
								ssq2.wPenaltyID,
								ssq2.wRemark,
								ssq2.wStatus,
								ssq2.wCrtBy,
								ssq2.wUpdBy,
								ssq2.wUpdDt,
								ssq2.wGuid,
								ssq2.wBFExpAmount,
								ssq2.wRealBFExpAmount, 
								ssq2.wChargeBFExpAmount,
								ssq2.wConfrimBFExpAmount,
							    ssq2.wBFExpCardAmount,
							    ssq2.wRealBFExpCardAmount,
							    ssq2.wChargeBFExpCardAmount,
							    ssq2.wConfrimBFExpCardAmount
							 FROM #sSetQueue AS ssq2
							 WHERE ssq2.RowID = ssq.RowID
							 FOR XML RAW('Record'), ROOT('DataSet')
						  ) AS NVARCHAR(MAX)) + '''' + N', @pCageCodeIn=''' + @pCageCodeIn + '''' + N', @pCompNo=' + CAST(@pCompNo AS VARCHAR(20)) + N', @pInputDate='''
		  + CAST(@pInputDate AS VARCHAR(19)) + '''' + N', @pInputShift=''' + @pInputShift + '''' + N', @pCounter=''' + @pCounter + '''' + N', @pLineGrp=''' + @pLineGrp + ''''
		  + N', @pIsMonthlySendInterest=' + CAST(@pIsMonthlySendInterest AS VARCHAR(1)) + N', @pActionType=''U''' + N', @pMainCompNo=''' + CAST(@pMainCompNo AS VARCHAR(20)) + ''''
		  + N', @pMainCageCodeIn=''' + @pMainCageCodeIn + '''' + N', @pMainCounter=''' + @pMainCounter + '''' + N', @pNonceToken=''' + ISNULL(@pNonceToken, '') + ''''
		  + ', @pRtnGuid=@pRtnGuid OUTPUT' + ', @pErrCode=@pErrCode OUTPUT' + ', @pErrMsg=@pErrMsg OUTPUT' AS wSpParam,
		  'O' AS wStatus,
		  @sSysUsrId AS wCrtBy,
		  @sNow AS wCrtDt,
		  @sSysUsrId AS wUpdBy,
		  @sNow AS wUpdDt
	   INTO #sQueProcs
	   FROM #sSetQueue AS ssq;

	   --SELECT * FROM #sQueProcs AS sqp;

	   INSERT INTO dbo.eQueProcs (   RowID,
							   wCompNo,
							   wProcsType,
							   wSpName,
							   wSpParam,
							   wStatus,
							   wCrtBy,
							   wCrtDt,
							   wUpdBy,
							   wUpdDt
						    )
	   SELECT
		  sqp.RowID,
		  sqp.wCompNo,
		  sqp.wProcsType,
		  sqp.wSpName,
		  sqp.wSpParam,
		  sqp.wStatus,
		  sqp.wCrtBy,
		  sqp.wCrtDt,
		  sqp.wUpdBy,
		  sqp.wUpdDt
	   FROM #sQueProcs AS sqp;

	   SELECT srri.RowID FROM @sReturnRowID AS srri;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  --ROLLBACK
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

    EXEC sys.sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sMIDataSet') IS NOT NULL
	   DROP TABLE #sMIDataSet;
    IF OBJECT_ID('tempdb..#sQueProcs') IS NOT NULL
	   DROP TABLE #sQueProcs;
    IF OBJECT_ID('tempdb..#sSetQueue') IS NOT NULL
	   DROP TABLE #sSetQueue;
END;

GO
