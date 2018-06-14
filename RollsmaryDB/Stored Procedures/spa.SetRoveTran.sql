SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****2- eRoveTran ****/
CREATE PROCEDURE [spa].[SetRoveTran] (
    @pXML		  XML,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pUpdBy	  BIGINT,
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT,
    @pReturnRID  BIGINT		 OUTPUT
)
AS
BEGIN
	RETURN -- Off by jacky confirm by LUIS 2018-03-20
    /*
		版面：戶口 > 巨額報表管理
	*/
    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50)  = 'eRoveTran', -- For RowID
	   @sBeginTranCount INT		   = 0,
	   @sRecCount		INT		   = 0,
	   @sRuningIndex	INT		   = 1,
	   @sRowID		BIGINT	   = 0,
	   @sCnt			INT		   = 0,
	   @sCntAgentNull	INT		   = 0,
	   @sCntCustNull	INT		   = 0,
	   @sDocHandle		INT,
	   @sCustomerRid	BIGINT,
	   @sCustName		NVARCHAR(30),
	   @sXMLStr		NVARCHAR(MAX),
	   @sSeqNo		VARCHAR(15)  = 0,
	   @sSeqCompNo		INT;

    --SELECT RowID = @sRowID; RETURN;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    --EXEC [spa].[SetCustomer_Entity] @pXML,@pMainCompNo,@pNonceToken,@sThisTableName,@pErrCode OUTPUT,@pErrMsg OUTPUT,@sCustomerRid OUTPUT;

    --  eRoveTran
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wCurDateTime),
	   *
    INTO #sDataSetRoveTran
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wCompNo INT,
			  wAgentCodeIn VARCHAR(14),
			  wTranNo VARCHAR(14),
			  wCurDateTime DATETIME2,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wAuthBy BIGINT,
			  wStatus CHAR(1),
			  wIsVoid CHAR(1),
			  wDate DATE,
			  wTranTime DATETIME2,
			  wRovePlayerRowId BIGINT,
			  wRoveAgentRowId BIGINT,
			  wSourceOfFund VARCHAR(50),
			  wOtherSourceOfFund NVARCHAR(50),
			  wRemark NVARCHAR(200),
			  wStaffNo VARCHAR(30),
			  wReviewedBy NVARCHAR(40),
			  wReviewedByStaffNo VARCHAR(30),
			  wReviewedByStaffTitle NVARCHAR(40),
			  wReviewDate DATE,
			  wReportNo VARCHAR(30),
			  wHasThirdParty CHAR(1)
		   );

    SELECT @sCnt = COUNT(*)FROM #sDataSetRoveTran;
    SELECT @sCntAgentNull = COUNT(*)FROM #sDataSetRoveTran WHERE ISNULL(wAgentCodeIn, '') = '';
    --SELECT @sCntCustNull = COUNT(*)FROM #sDataSetRoveTran WHERE ISNULL(wCustomerRid, '') = '';
    --SELECT
    --    @sCustName = wCustName
    --FROM
    --    #sDataSetRoveTran;
    IF @sCnt = 0
	   SET @pErrMsg = 'err_NOT_RECORD';
    ELSE IF @sCntAgentNull > 0
		   SET @pErrMsg = 'err_AGENTCODEIN_EMPTY';
    ELSE
    BEGIN
	   -- better don't put everything within try, for example
	   -- getting mSysTable value
	   -- getting currency, period, mCompany ...

	   BEGIN TRY
		  -- Try to make the transaction scope as small as possible to reduce locking

		  IF @sBeginTranCount = 0
		  BEGIN
			 BEGIN TRAN;
		  END;

		  --EXEC [spa].[SetCustomer_Entity] @pXML, @pMainCompNo, @pNonceToken, 'vwRoveTran',
		  --    @pErrCode OUTPUT, @pErrMsg OUTPUT, @sCustomerRid OUTPUT;
		  --UPDATE
		  --    #sDataSetRoveTran
		  --SET
		  --    wCustomerRid = @sCustomerRid;
		  IF (@pActionType IN ('U', 'D'))
		  BEGIN
			 IF EXISTS (SELECT 1 FROM dbo.eRoveTran r INNER JOIN #sDataSetRoveTran tmp ON r.RowID = tmp.RowID WHERE r.wStatus = 'C')
			 BEGIN
				SET @pErrCode = 999;
				RAISERROR('The Report is printed.', 16, 1);
			 END;
		  END;

		  IF @pActionType = 'I'
		  BEGIN
			 -- Set RowID by Sequence
			 UPDATE #sDataSetRoveTran SET RowID = 0;
			 SELECT @sRecCount = COUNT(*)FROM #sDataSetRoveTran;
			 WHILE @sRuningIndex <= @sRecCount
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

				UPDATE #sDataSetRoveTran
				SET
				    RowID = @sRowID,
				    wTranNo = CAST(@sRowID AS VARCHAR(14)),
				    wUpdBy = @pUpdBy
				WHERE wRowNum = @sRuningIndex;

				SET @pReturnRID = @sRowID;

				SET @sRuningIndex = @sRuningIndex + 1;
			 END;

			 -- MAIN Logic here, example here is inserting dataset to eRoveTran
			 INSERT INTO dbo.eRoveTran (	 RowID,
									 wCompNo,
									 wAgentCodeIn,
									 wTranNo,
									 wCurDateTime,
									 wUpdBy,
									 wUpdDt,
									 wAuthBy,
									 wStatus,
									 wIsVoid,
									 wDate,
									 wTranTime,
									 wRovePlayerRowId,
									 wRoveAgentRowId,
									 wSourceOfFund,
									 wOtherSourceOfFund,
									 wRemark,
									 wStaffNo,
									 wReviewedBy,
									 wReviewedByStaffNo,
									 wReviewedByStaffTitle,
									 wReviewDate,
									 wReportNo,
									 wHasThirdParty
								  )
			 SELECT
				-- Can use select dbo.fnGetAllFieldNameInTable('eRoveTran','','N','N','Y','tmp') to get below string
				RowID,
				wCompNo,
				wAgentCodeIn,
				wTranNo,
				wCurDateTime,
				wUpdBy,
				wUpdDt,
				wAuthBy,
				wStatus,
				wIsVoid,
				wDate,
				wTranTime,
				wRovePlayerRowId,
				wRoveAgentRowId,
				wSourceOfFund,
				wOtherSourceOfFund,
				wRemark,
				wStaffNo,
				wReviewedBy,
				wReviewedByStaffNo,
				wReviewedByStaffTitle,
				wReviewDate,
				wReportNo,
				wHasThirdParty
			 FROM #sDataSetRoveTran
			 WHERE wAgentCodeIn IS NOT NULL;
		  END;
		  ELSE IF @pActionType = 'U'
		  BEGIN

			 SELECT @sRecCount = COUNT(*)FROM #sDataSetRoveTran;
			 SET @sRuningIndex = 1;

			 WHILE @sRuningIndex <= @sRecCount
			 BEGIN
				IF EXISTS (   SELECT 1
						    FROM dbo.eRoveTran r
						    INNER JOIN #sDataSetRoveTran tmp ON r.RowID = tmp.RowID
						    WHERE r.wStatus = 'O'
								AND tmp.wStatus = 'C'
								AND wRowNum = @sRuningIndex
						)
				BEGIN

				    IF EXISTS (   SELECT 1
							   FROM dbo.eRoveIdentity AS eri
							   INNER JOIN #sDataSetRoveTran AS sdsrt ON eri.RowID = sdsrt.wRoveAgentRowId
															    OR eri.RowID = sdsrt.wRovePlayerRowId
							   WHERE (   eri.wCName = ''
									   OR eri.wEName = ''
									   OR eri.wELastName = ''
									   OR eri.wEFirstName = ''
									   OR eri.wGender = ''
									   OR eri.wIDType = ''
									   OR (	eri.wOtherIDType = ''
											AND eri.wIDType = 'OTHER'
										 )
									   OR eri.wIDIssuePlace = ''
									   OR eri.wIDExpiryDate IS NULL
									   OR (eri.wIDExpiryDate < sdsrt.wDate)
									   OR eri.wIDNo = ''
									   OR eri.wNationality = ''
									   OR eri.wOccupation = ''
									   OR eri.wProfessionType = ''
									   -- OR (	eri.wOtherProfessionType = ''
									   --AND eri.wProfessionType = '99'
									   --)
									   OR eri.wCountry = ''
									   OR eri.wProvince = ''
									   --OR eri.wCity = ''
									   OR eri.wStreet = ''
									   --OR eri.wDoorNo = ''
									   --OR eri.wBuilding = ''
									   --OR eri.wFloor = ''
									   --OR eri.wFlat = ''
									   OR eri.wBirthDate IS NULL
									   OR eri.wBirthPlace = ''
								    )
						    )
				    BEGIN
					   RAISERROR('Some Fields are missing', 16, 1);
				    END;

				    IF EXISTS (   (SELECT 1
							   FROM dbo.eRoveTran r
							   INNER JOIN #sDataSetRoveTran tmp ON r.RowID = tmp.RowID
							   WHERE wRowNum = @sRuningIndex
								    AND tmp.wStaffNo = ''
								    AND tmp.wCompNo NOT IN (18, 22, 60, 61, 70))
						    )
				    BEGIN
					   RAISERROR('Staff No is missing', 16, 1);
				    END;

				    SELECT @sSeqCompNo = wCompNo FROM #sDataSetRoveTran WHERE wRowNum = @sRuningIndex;

				    --EXEC dbo.spaGetRowID
				    --@pCompNo = @sSeqCompNo,	    -- int
				    --@pTableName = @sThisTableName, -- varchar(50)
				    --@pNoOfRecord = 1,		    -- int
				    --@rtn = @sSeqNo OUTPUT; -- bigint

				    EXEC dbo.spaGetAutoGenRefNo
					   @pCompNo = @sSeqCompNo, -- int
					   @pLocationGrp = '',	  -- varchar(15)
					   @pType = 'ROVE',		  -- varchar(20)
					   @rtn = @sSeqNo OUTPUT; -- varchar(15)


				    UPDATE eri
				    SET
					   eri.wStatus = 'S',
					   eri.wUpdBy = @pUpdBy,
					   eri.wUpdDt = sdsrt.wUpdDt,
					   eri.wDocRowIdID = (	SELECT TOP 1
										    ed.RowID
										FROM RollsMary_Doc.dbo.eDocument AS ed
										WHERE ((	 ed.wRefTable = 'mAgent'
												 AND ed.wRefRID = eri.wAgentCodeIn
											  )
											  OR (   ed.wRefTable = 'mCustomer'
												    AND ed.wRefRID = eri.wCustomerRid
											  )
											 )
											 AND ed.wType = 'ID'
											 AND ed.wStatus = 'A'
											 AND ed.wSizeType = 'O'
										ORDER BY ed.wUpdDt DESC
									 ),
					   eri.wDocRowIdPassport = (	 SELECT TOP 1
												ed.RowID
											 FROM RollsMary_Doc.dbo.eDocument AS ed
											 WHERE ((	  ed.wRefTable = 'mAgent'
													  AND ed.wRefRID = eri.wAgentCodeIn
												   )
												   OR (	ed.wRefTable = 'mCustomer'
														AND ed.wRefRID = eri.wCustomerRid
												   )
												  )
												  AND ed.wType = 'PASSPORT'
												  AND ed.wStatus = 'A'
												  AND ed.wSizeType = 'O'
											 ORDER BY ed.wUpdDt DESC
										  )
				    FROM dbo.eRoveIdentity AS eri
				    INNER JOIN #sDataSetRoveTran AS sdsrt ON eri.RowID = sdsrt.wRoveAgentRowId
													OR eri.RowID = sdsrt.wRovePlayerRowId
				    WHERE eri.wStatus = 'A';

				    UPDATE tmp SET tmp.wReportNo = CAST(@sSeqNo AS VARCHAR(30))FROM #sDataSetRoveTran tmp WHERE wRowNum = @sRuningIndex;
				END;

				SET @sRuningIndex = @sRuningIndex + 1;
			 END;

			 -- Comment field(s) not allow to update
			 -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			 UPDATE r
			 SET -- Can use dbo.fnGetAllFieldNameInTable('eRoveTran','','N','N','Y','tmp') to get below string
				r.wCompNo = tmp.wCompNo,
				r.wAgentCodeIn = tmp.wAgentCodeIn,
				r.wTranNo = tmp.wTranNo,
				r.wUpdBy = tmp.wUpdBy,
				r.wUpdDt = tmp.wUpdDt,
				r.wAuthBy = tmp.wAuthBy,
				r.wStatus = tmp.wStatus,
				r.wIsVoid = tmp.wIsVoid,
				r.wDate = tmp.wDate,
				r.wTranTime = tmp.wTranTime,
				r.wRovePlayerRowId = tmp.wRovePlayerRowId,
				r.wRoveAgentRowId = tmp.wRoveAgentRowId,
				r.wSourceOfFund = tmp.wSourceOfFund,
				r.wOtherSourceOfFund = tmp.wOtherSourceOfFund,
				r.wRemark = tmp.wRemark,
				r.wStaffNo = tmp.wStaffNo,
				r.wReviewedBy = tmp.wReviewedBy,
				r.wReviewedByStaffNo = tmp.wReviewedByStaffNo,
				r.wReviewedByStaffTitle = tmp.wReviewedByStaffTitle,
				r.wReviewDate = tmp.wReviewDate,
				r.wReportNo = tmp.wReportNo,
				r.wHasThirdParty = tmp.wHasThirdParty
			 FROM dbo.eRoveTran r
			 INNER JOIN #sDataSetRoveTran tmp ON r.RowID = tmp.RowID;

			 SELECT @pReturnRID = tmp.RowID FROM dbo.eRoveTran r INNER JOIN #sDataSetRoveTran tmp ON r.RowID = tmp.RowID;

		  --UPDATE 
		  --	mc
		  --SET wCustCName = @sCustName
		  --FROM
		  --	 dbo.mCustomer mc
		  --WHERE mc.RowID = @sCustomerRid
		  END;
		  ELSE IF @pActionType = 'D'
		  BEGIN
			 UPDATE dbo.eRoveTran SET wIsVoid = 'Y' FROM dbo.eRoveTran r INNER JOIN #sDataSetRoveTran tmp ON r.RowID = tmp.RowID;

			 SELECT @pReturnRID = tmp.RowID FROM dbo.eRoveTran r INNER JOIN #sDataSetRoveTran tmp ON r.RowID = tmp.RowID;
		  -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
		  --SET @pErrCode = 1;
		  --RAISERROR ('Deleted operation is not allowed', 16, 1);
		  END;

		  -- Return RowID affected
		  --SELECT
		  --    @pReturnRID = @sCustomerRid;

		  --SELECT
		  --    @pReturnRID = RowID
		  --FROM
		  --    #sDataSetRoveTran;

		  IF @sBeginTranCount = 0
			AND @@trancount > 0
		  BEGIN
			 COMMIT;
		  END;

	   END TRY
	   BEGIN CATCH
		  DECLARE
			 @sErrorNum		 INT,
			 @sCatchErrorMessage NVARCHAR(4000),
			 @xstate			 INT,
			 @sProcedureName	 VARCHAR(100),
			 @sRtnCodeLog		 INT,
			 @sErrMessageLog	 NVARCHAR(4000);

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
END;









GO
