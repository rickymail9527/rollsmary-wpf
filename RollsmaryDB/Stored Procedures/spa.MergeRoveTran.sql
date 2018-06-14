SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*****  戶口 > 巨額報表合併 *****/
CREATE PROCEDURE [spa].[MergeRoveTran]
	(
	  @pMasterRowID BIGINT,
	  @pToMergeRowIDs VARCHAR(8000),
	  @pUpdBy BIGINT,
	  @pMainCompNo INT,	  
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;
	    --SET FMTONLY OFF;

		DECLARE
			@sBeginTranCount INT,
			@sMasterRowID BIGINT,
			@sToMergeRowIDs VARCHAR(8000),
			@sThisTableName VARCHAR(50),
			@sRowID BIGINT,
			@sCntDate INT,
			@sCntCompNo INT,
			@sMasterTranXML XML,
			@sToMergeDtlXML XML,
			@sUpdBy BIGINT = @pUpdBy;

		SET @sMasterRowID = @pMasterRowID;
		SET @sToMergeRowIDs = @pToMergeRowIDs;

		SET @sCntDate = (
						  SELECT
							COUNT(DISTINCT wDate)
						  FROM
							dbo.eRoveTran AS ert
						  WHERE
							ert.wTranNo = @sMasterRowID
							OR ert.wTranNo IN ( SELECT
													item
												FROM
													dbo.fnSplit(@sToMergeRowIDs, ',') )
						);

		SET @sCntCompNo = (
							SELECT
								COUNT(DISTINCT ert.wCompNo)
							FROM
								dbo.eRoveTran AS ert
							WHERE
								ert.wTranNo = @sMasterRowID
								OR ert.wTranNo IN ( SELECT
														item
													FROM
														dbo.fnSplit(@sToMergeRowIDs, ',') )
						  );

		IF @sCntDate <> 1
			BEGIN
				SET @pErrMsg = 'global_msgTransactionDateErr';
				RETURN;
			END;

		IF @sCntCompNo <> 1
			BEGIN
				SET @pErrMsg = 'global_msgCompNoErr';
				RETURN;
			END;

		SET @sMasterTranXML = (
								SELECT
									ert.RowID,
									ert.wCompNo,
									ert.wAgentCodeIn,
									ert.wTranNo,
									ert.wCustomerRid,
									ert.wCurDateTime,
									ert.wUpdBy,
									ert.wUpdDt,
									ert.wAuthBy,
									ert.wStatus,
									ert.wIsVoid,
									ert.wIsBlacklist,
									ert.wDate,
									ert.wCompName,
									ert.wRoomName,
									ert.wMembershipNo,
									ert.wAgentCName,
									ert.wAgentEName,
									ert.wAgentLastName,
									ert.wAgentFirstName,
									ert.wAgentIDNo,
									ert.wAgentLicenseNo,
									ert.wGender,
									ert.wCustCName,
									ert.wCustEName,
									ert.wCustLastName,
									ert.wCustFirstName,
									ert.wCustIDType,
									ert.wCustIDNationality,
									ert.wCustIDExpiryDate,
									ert.wCustIDNo,
									ert.wOccupation,
									ert.wAddress,
									ert.wCountry,
									ert.wSourceOfFund,
									ert.wOtherSourceOfFund,
									ert.wBirthDate,
									ert.wBirthPlace,
									ert.wRemark,
									ert.wStaffNo,
									ert.wReviewedBy,
									ert.wReviewedByStaffNo,
									ert.wReviewedByStaffTitle,
									ert.wReviewDate,
									ert.wReportNo,
									ert.wIsSamePerson
								FROM
									dbo.eRoveTran AS ert
								WHERE
									ert.RowID = @sMasterRowID
							  FOR
								XML	RAW('Record'),
									TYPE,
									ROOT('DataSet')
							  );

		SET @sToMergeDtlXML = (
								SELECT
									ertd.RowID,
									ertd.wCompNo,
									ertd.wAgentCodeIn,
									ertd.wCustomerRid,
									ertd.wTranNo,
									ertd.wTranType,
									ertd.wTenderType,
									ertd.wType,
									ertd.wAmount,
									ertd.wBankConc,
									ertd.wTicketRefNo,
									ertd.wRelName,
									ertd.wFundTransfer,
									ertd.wRefTable,
									ertd.wRefRIDs,
									ertd.wCurDateTime,
									ertd.wUpdBy,
									ertd.wUpdDt,
									ertd.wAuthBy,
									ertd.wIsVoid,
									RecordState = 'I'
								FROM
									dbo.eRoveTranDtl AS ertd
								WHERE
									ertd.wTranNo = @sMasterRowID
									OR ertd.wTranNo IN ( SELECT
															item
														 FROM
															dbo.fnSplit(@sToMergeRowIDs, ',') )
							  FOR
								XML	RAW('Record'),
									TYPE,
									ROOT('DataSet')
							  );

		SET @sBeginTranCount = @@trancount;

		BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking	
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			EXEC spa.SetRoveTran @sMasterTranXML, 'I', @pMainCompNo, @sUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRowID OUTPUT; 
			EXEC spa.SetRoveTranDtl @sToMergeDtlXML, @pMainCompNo, @sRowID, @sUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT, 'N';

    -- Void Old Tran Records
			UPDATE
				dbo.eRoveTran
			SET	
				wIsVoid = 'Y'
			FROM
				dbo.eRoveTran AS ert
			WHERE
				ert.RowID = @sMasterRowID
				OR ert.RowID IN ( SELECT
									item
								  FROM
									dbo.fnSplit(@sToMergeRowIDs, ',') );

			SELECT
				@sRowID AS RowID;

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

			PRINT @sCatchErrorMessage;
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			SELECT
				@pErrMsg;
			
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
	END;

GO
