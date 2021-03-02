	/****2- eRoveTran ****/
CREATE PROCEDURE [spa].[SetRoveTran]
    (
	 @pXML XML,
	 @pActionType CHAR(1), -- I/U/D
	 @pMainCompNo INT,
	 @pUpdBy BIGINT,
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT,
	 @pReturnRID BIGINT OUTPUT
	
    )
AS
    BEGIN
	
	/*
		版面：戶口 > 巨額報表管理
	*/
	   SET NOCOUNT ON;
	   DECLARE
		  @sThisTableName VARCHAR(50) = 'eRoveTran', -- For RowID
		  @sBeginTranCount INT = 0,
		  @sRecCount INT = 0,
		  @sRuningIndex INT = 1,
		  @sRowID BIGINT = 0,
		  @sCnt INT = 0,
		  @sCntAgentNull INT = 0,
		  @sCntCustNull INT = 0,
		  @sDocHandle INT,
		  @sCustomerRid BIGINT,
		  @sCustName NVARCHAR(30),
		  @sXMLStr NVARCHAR(MAX);
	        	        
	   SET @sBeginTranCount = @@trancount;
	   SELECT
		  @pErrCode = 0,
		  @pErrMsg = '';
	    
	   EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
		--EXEC [spa].[SetCustomer_Entity] @pXML,@pMainCompNo,@pNonceToken,@sThisTableName,@pErrCode OUTPUT,@pErrMsg OUTPUT,@sCustomerRid OUTPUT;
	    
	    --  eRoveTran
	   SELECT
		  wRowNum = ROW_NUMBER() OVER ( ORDER BY wCurDateTime ),
		  *
	   INTO
		  #sDataSetRoveTran
	   FROM
		  OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID	BIGINT, 
			 wCompNo	INT, 
			 wAgentCodeIn	VARCHAR (14), 
			 wTranNo	VARCHAR (14), 
			 wCustomerRid	BIGINT, 
			 wCurDateTime	DATETIME2 (7), 
			 wUpdBy	BIGINT, 
			 wUpdDt	DATETIME2 (7), 
			 wAuthBy	BIGINT, 
			 wStatus	CHAR (1), 
			 wIsVoid	CHAR (1), 
			 wIsBlacklist	CHAR (1), 
			 wDate	DATE,
			 wCompName	NVARCHAR (50), 
			 wRoomName	NVARCHAR (50), 
			 wMembershipNo	VARCHAR (50), 
			 wAgentCName	NVARCHAR (30), 
			 wAgentEName	NVARCHAR (40), 
			 wAgentLastName	NVARCHAR (30), 
			 wAgentFirstName	NVARCHAR (30), 
			 wAgentIDNo	VARCHAR (50), 
			 wAgentLicenseNo	VARCHAR (50), 
			 wGender	CHAR (1), 
			 wCustCName	NVARCHAR (30), 
			 wCustEName	NVARCHAR (40), 
			 wCustLastName	NVARCHAR (30), 
			 wCustFirstName	NVARCHAR (30), 
			 wCustIDType	VARCHAR (10), 
			 wCustIDNationality	VARCHAR (30), 
			 wCustIDExpiryDate	DATE, 
			 wCustIDNo	VARCHAR (30), 
			 wOccupation	NVARCHAR (30), 
			 wAddress	NVARCHAR (200), 
			 wCountry	VARCHAR (20), 
			 wSourceOfFund	VARCHAR (10), 
			 wOtherSourceOfFund	NVARCHAR (50), 
			 wBirthDate	DATE, 
			 wBirthPlace	VARCHAR (20), 
			 wRemark	NVARCHAR (200), 
			 wStaffNo	VARCHAR (30), 
			 wReviewedBy	NVARCHAR (40), 
			 wReviewedByStaffNo	VARCHAR (30), 
			 wReviewedByStaffTitle	NVARCHAR (40), 
			 wReviewDate	DATE, 
			 wReportNo	VARCHAR (30),
			 wIsSamePerson	  CHAR (1)
	    );
	    
	   SELECT
		  @sCnt = COUNT(*)
	   FROM
		  #sDataSetRoveTran;
	   SELECT
		  @sCntAgentNull = COUNT(*)
	   FROM
		  #sDataSetRoveTran
	   WHERE
		  ISNULL(wAgentCodeIn, '') = '';
	   SELECT
		  @sCntCustNull = COUNT(*)
	   FROM
		  #sDataSetRoveTran
	   WHERE
		  ISNULL(wCustomerRid, '') = '';		  
        --SELECT
        --    @sCustName = wCustName
        --FROM
        --    #sDataSetRoveTran;
	   IF @sCnt = 0
		  SET @pErrMsg = 'err_NOT_RECORD';
	   ELSE
		  IF @sCntAgentNull > 0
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
	        
				    IF @pActionType = 'I'
					   BEGIN
					-- Set RowID by Sequence
						  UPDATE
							 #sDataSetRoveTran
						  SET
							 RowID = 0;
						  SELECT
							 @sRecCount = COUNT(*)
						  FROM
							 #sDataSetRoveTran;
						  WHILE @sRuningIndex <= @sRecCount
							 BEGIN
								EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
								UPDATE
								    #sDataSetRoveTran
								SET
								    RowID = @sRowID,
								    wTranNo = CAST(@sRowID AS VARCHAR(14)),
								    wUpdBy = @pUpdBy
								WHERE
								    wRowNum = @sRuningIndex;

								SET @pReturnRID = @sRowID;

								SET @sRuningIndex = @sRuningIndex + 1;
							 END;    		        
				
					-- MAIN Logic here, example here is inserting dataset to eRoveTran
						  INSERT	INTO [dbo].eRoveTran
								( RowID,
								  wCompNo,
								  wAgentCodeIn,
								  wTranNo,
								  wCustomerRid,
								  wCurDateTime,
								  wUpdBy,
								  wUpdDt,
								  wAuthBy,
								  wStatus,
								  wIsVoid,
								  wIsBlacklist,
								  wDate,
								  wCompName,
								  wRoomName,
								  wMembershipNo,
								  wAgentCName,
								  wAgentEName,
								  wAgentLastName,
								  wAgentFirstName,
								  wAgentIDNo,
								  wAgentLicenseNo,
								  wGender,
								  wCustCName,
								  wCustEName,
								  wCustLastName,
								  wCustFirstName,
								  wCustIDType,
								  wCustIDNationality,
								  wCustIDExpiryDate,
								  wCustIDNo,
								  wOccupation,
								  wAddress,
								  wCountry,
								  wSourceOfFund,
								  wOtherSourceOfFund,
								  wBirthDate,
								  wBirthPlace,
								  wRemark,
								  wStaffNo,
								  wReviewedBy,
								  wReviewedByStaffNo,
								  wReviewedByStaffTitle,
								  wReviewDate,
								  wReportNo,
								  wIsSamePerson )
								SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('eRoveTran','','N','N','N','') to get below string
								    RowID,
								    wCompNo,
								    wAgentCodeIn,
								    wTranNo,
								    wCustomerRid,
								    wCurDateTime,
								    wUpdBy,
								    wUpdDt,
								    wAuthBy,
								    wStatus,
								    wIsVoid,
								    wIsBlacklist,
								    wDate,
								    wCompName,
								    wRoomName,
								    wMembershipNo,
								    wAgentCName,
								    wAgentEName,
								    wAgentLastName,
								    wAgentFirstName,
								    wAgentIDNo,
								    wAgentLicenseNo,
								    wGender,
								    wCustCName,
								    wCustEName,
								    wCustLastName,
								    wCustFirstName,
								    wCustIDType,
								    wCustIDNationality,
								    wCustIDExpiryDate,
								    wCustIDNo,
								    wOccupation,
								    wAddress,
								    wCountry,
								    wSourceOfFund,
								    wOtherSourceOfFund,
								    wBirthDate,
								    wBirthPlace,
								    wRemark,
								    wStaffNo,
								    wReviewedBy,
								    wReviewedByStaffNo,
								    wReviewedByStaffTitle,
								    wReviewDate,
								    wReportNo,
								    wIsSamePerson
								FROM
								    #sDataSetRoveTran
								WHERE
								    wAgentCodeIn IS NOT NULL;
					   END;
				    ELSE
					   IF @pActionType = 'U'
						  BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
							 UPDATE
								r
							 SET	-- Can use dbo.fnGetAllFieldNameInTable('eRoveTran','','N','N','Y','tmp') to get below string
								wCompNo = tmp.wCompNo,
								wAgentCodeIn = tmp.wAgentCodeIn,
								wCustomerRid = tmp.wCustomerRid,
								wCurDateTime = tmp.wCurDateTime,
								wUpdBy = tmp.wUpdBy,
								wUpdDt = tmp.wUpdDt,
								wAuthBy = tmp.wAuthBy,
								wStatus = tmp.wStatus,
								wIsVoid = tmp.wIsVoid,
								wIsBlacklist = tmp.wIsBlacklist,
								wDate = tmp.wDate,
								wCompName = tmp.wCompName,
								wRoomName = tmp.wRoomName,
								wMembershipNo = tmp.wMembershipNo,
								wAgentCName = tmp.wAgentCName,
								wAgentEName = tmp.wAgentEName,
								wAgentLastName = tmp.wAgentLastName,
								wAgentFirstName = tmp.wAgentFirstName,
								wAgentIDNo = tmp.wAgentIDNo,
								wAgentLicenseNo = tmp.wAgentLicenseNo,
								wGender = tmp.wGender,
								wCustCName = tmp.wCustCName,
								wCustEName = tmp.wCustEName,
								wCustLastName = tmp.wCustLastName,
								wCustFirstName = tmp.wCustFirstName,
								wCustIDType = tmp.wCustIDType,
								wCustIDNationality = tmp.wCustIDNationality,
								wCustIDExpiryDate = tmp.wCustIDExpiryDate,
								wCustIDNo = tmp.wCustIDNo,
								wOccupation = tmp.wOccupation,
								wAddress = tmp.wAddress,
								wCountry = tmp.wCountry,
								wSourceOfFund = tmp.wSourceOfFund,
								wOtherSourceOfFund = tmp.wOtherSourceOfFund,
								wBirthDate = tmp.wBirthDate,
								wBirthPlace = tmp.wBirthPlace,
								wRemark = tmp.wRemark,
								wStaffNo = tmp.wStaffNo,
								wReviewedBy = tmp.wReviewedBy,
								wReviewedByStaffNo = tmp.wReviewedByStaffNo,
								wReviewedByStaffTitle = tmp.wReviewedByStaffTitle,
								wReviewDate = tmp.wReviewDate,
								wReportNo = tmp.wReportNo,
								r.wIsSamePerson = tmp.wIsSamePerson
							 FROM
								[dbo].[eRoveTran] r
								INNER JOIN #sDataSetRoveTran tmp
								ON r.RowID = tmp.RowID;

							 SELECT
								@pReturnRID = tmp.RowID
							 FROM
								[dbo].[eRoveTran] r
								INNER JOIN #sDataSetRoveTran tmp
								ON r.RowID = tmp.RowID;

					--UPDATE 
					--	mc
					--SET wCustCName = @sCustName
					--FROM
					--	 dbo.mCustomer mc
					--WHERE mc.RowID = @sCustomerRid
						  END;
					   ELSE
						  IF @pActionType = 'D'
							 BEGIN
								UPDATE
								    [dbo].[eRoveTran]
								SET
								    wIsVoid = 'Y'
								FROM
								    [dbo].[eRoveTran] r
								    INNER JOIN #sDataSetRoveTran tmp
								    ON r.RowID = tmp.RowID;

								SELECT
								    @pReturnRID = tmp.RowID
								FROM
								    [dbo].[eRoveTran] r
								    INNER JOIN #sDataSetRoveTran tmp
								    ON r.RowID = tmp.RowID;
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
					   @sErrorNum INT,
					   @sCatchErrorMessage NVARCHAR(4000),
					   @xstate INT,
					   @sProcedureName VARCHAR(100),
					   @sRtnCodeLog INT,
					   @sErrMessageLog NVARCHAR(4000);
	        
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
					   AND ( @xstate = 1
						    OR @xstate = -1 )
					   BEGIN
					-- transaction created within this sp
						  ROLLBACK;
					   END;
	        
				-- Write Log
				    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				END CATCH;
	
				EXEC sp_xml_removedocument @sDocHandle;
			 END;
    END;