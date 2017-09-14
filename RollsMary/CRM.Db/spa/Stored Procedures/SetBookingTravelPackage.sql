CREATE PROCEDURE [spa].[SetBookingTravelPackage]
(
  @pXML XML ,
  @pActionType CHAR(1) , -- I/U/D
  @pMainCompNo INT,
  @pNonceToken VARCHAR(64),
  @pReturnResultSet CHAR(1) = 'N',
  @pBookingRId BigINT,
  @pTravelPackageRid BIGINT OUTPUT,
  @pErrCode INT = 0 OUTPUT ,
  @pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
    BEGIN
        SET NOCOUNT ON;
		--select * from eBookingTravelPackage;
	    DECLARE @sThisTableName VARCHAR(50) = 'eBookingTravelPackage' , -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
			@sTicketNo INT = 0,
			@vNow DATETIME2 = dbo.fnUTC8Now(),
			@sActionAffectedXML NVARCHAR(MAX) = '',
            @sDocHandle INT;
			
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );

		SET @sBeginTranCount = @@trancount;
	   
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;	
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetBookingTravelPackage
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT ,
				wBookingRid BIGINT,				
				wStartDt DATETIME2(7),
				wEndDt DATETIME2(7),
				wDeptCd VARCHAR(30),
				wDestCd VARCHAR(10),
				wPkgTypeCd VARCHAR(30),
				wPaymentMethod VARCHAR(10),
				wCurrCode VARCHAR(10),
				wExpAmt NUMERIC(18,4),
				wTotalAmt NUMERIC(18,4),
				wTotalCost NUMERIC(18,4),
				wRemark NVARCHAR(500),
				wBookingStatus VARCHAR(5),
        wUnqualifiedRid BIGINT,
				wReceiptNo NVARCHAR(50),
				wSeqNo INT,
				wUpdBy BIGINT,
				wUpdDt DATETIME2(7),
				wStatus char(1),
				wTravelAgencyRid BIGINT		
			);		

	-- Required Field Validation Start
		DECLARE @errorMsg varchar(max);
		IF  @pActionType IN ('I', 'U') BEGIN				 
			SELECT  @errorMsg = case 								  
								  when  RTRIM(ISNULL(eb.wPaymentMethod,'')) = ''  then 'Payment Method is Missing'								 				 
								  when  RTRIM(ISNULL(eb.wCurrCode,'')) = ''  then 'Currency is Missing'								 				 
							end
		   FROM #sDataSet_SetBookingTravelPackage eb
		END
		IF @errorMsg <> ''
			THROW 50001, @errorMsg, 1;		
		--- Required Field Validation end

		-- Non Edit field validation

		--IF @pActionType = 'U' 
		--BEGIN
		--SELECT  @errorMsg = case 
		--						  when et.wCurrCode <> temp.wCurrCode  then 'Can not edit currency' 								 				 				 
		--					end
		--   FROM dbo.[eBookingTravelPackage] et
		--   INNER JOIN #sDataSet_SetBookingTravelPackage temp ON temp.RowID=et.RowID
		--END
		--IF @errorMsg <> ''
		--THROW 50001, @errorMsg, 1;

			 BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END; 
            
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                     UPDATE  #sDataSet_SetBookingTravelPackage
						SET     RowID = 0;
						SELECT  @sRecCount = COUNT(*)
						FROM    #sDataSet_SetBookingTravelPackage;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetBookingTravelPackage
                            SET     RowID = @sRowID,
									wBookingRid = @pBookingRId
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;						
					
					SET @pTravelPackageRid = @sRowID;

				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.[eBookingTravelPackage]
                            (
								[RowID],
								[wBookingRid],
							    [wStartDt],
							    [wEndDt],
							    [wDeptCd],
							    [wDestCd],
							    [wPkgTypeCd],
							    [wPaymentMethod],
							    [wCurrCode],
							    [wExpAmt],
							    [wTotalAmt],
							    [wTotalCost],
							    [wRemark],
							    [wBookingStatus],
                  [wUnqualifiedRid],
								[wReceiptNo],
							    [wSeqNo],
								[wCrtBy],
								[wCrtDt],
								[wUpdBy],
								[wUpdDt],
								[wStatus],
								[wTravelAgencyRid]
								
							)
                            SELECT
	            	            s.RowID,
								s.wBookingRid,
								s.wStartDt,
								s.wEndDt,
								s.wDeptCd,
								s.wDestCd,
								s.wPkgTypeCd,
								s.wPaymentMethod,
								s.wCurrCode,
								s.wExpAmt,
								s.wTotalAmt,
								s.wTotalCost,
								s.wRemark,
								s.wBookingStatus,
                ISNULL(s.wUnqualifiedRid, 0),
								s.wReceiptNo,
								s.wSeqNo,
								s.wUpdBy,
								dbo.fnUTC8Now(),
								s.wUpdBy,
								dbo.fnUTC8Now()									,
								s.wStatus,
								ISNULL(s.wTravelAgencyRid,0)
                            FROM #sDataSet_SetBookingTravelPackage s;
  END;
				ELSE
         IF @pActionType = 'U'
                    BEGIN
                UPDATE  met
                        SET				
							met.wStartDt = tmp.wStartDt,
							met.wEndDt = tmp.wEndDt,
							met.wDeptCd = tmp.wDeptCd,
							met.wDestCd = tmp.wDestCd,
							met.wPkgTypeCd = tmp.wPkgTypeCd,
							met.wPaymentMethod = tmp.wPaymentMethod,
							met.wCurrCode = tmp.wCurrCode,
							met.wExpAmt = tmp.wExpAmt,
							met.wTotalAmt = tmp.wTotalAmt,
							met.wTotalCost = tmp.wTotalCost,
							met.wRemark = tmp.wRemark,
							met.wBookingStatus = tmp.wBookingStatus,
              met.wUnqualifiedRid = ISNULL(tmp.wUnqualifiedRid, 0),
							met.wReceiptNo = tmp.wReceiptNo,
							met.wSeqNo = tmp.wSeqNo,  
							met.wUpdBy = tmp.wUpdBy ,
                            met.wUpdDt = dbo.fnUTC8Now(),
							met.wStatus = tmp.wStatus,
							met.wTravelAgencyRid=ISNULL(tmp.wTravelAgencyRid,0)

                        FROM    dbo.eBookingTravelPackage AS met
                                INNER JOIN #sDataSet_SetBookingTravelPackage tmp ON met.[wBookingRid] = tmp.[wBookingRid]
                        WHERE   met.RowID = tmp.RowID;
					
					Update b
					SET wTravePkgRid = -1
					FROM eBooking b
					INNER JOIN #sDataSet_SetBookingTravelPackage tmp ON tmp.RowID = b.wTravePkgRid
					Where tmp.wBookingStatus IN('CL','RF','UQ')


                    END;
			 IF @pActionType = 'D'
				BEGIN
					UPDATE  met
                        SET				
							met.wBookingStatus = 'DL',
							met.wStatus = 'T',
							met.wUpdBy = tmp.wUpdBy,
                            met.wUpdDt = dbo.fnUTC8Now()
                        FROM    dbo.eBookingTravelPackage AS met
                                INNER JOIN #sDataSet_SetBookingTravelPackage tmp ON met.RowID = tmp.RowID
                        WHERE   met.RowID = tmp.RowID;

						DECLARE @BookingRid BIGINT = (SELECT TOP 1 wBookingRid FROM #sDataSet_SetBookingTravelPackage)

						Update ePassengerDetails
					SET wPassengerBookingStatus = 'T',
						wStatus = 'T'
					WHERE wBookingRid = @BookingRid AND wPassengerBookingStatus = 'A'
						Update b
					SET wTravePkgRid = -1
					FROM eBooking b
					INNER JOIN #sDataSet_SetBookingTravelPackage tmp ON tmp.RowID = b.wTravePkgRid
					Where tmp.wBookingStatus IN('CL','RF','UQ')
				END

			---------------------------------------------------------------------------------------------
			-- SetActionAffectedTableLog
			---------------------------------------------------------------------------------------------
			SET @sActionAffectedXML = (
				SELECT
					wActionSp = OBJECT_NAME(@@PROCID), wActionType = @pActionType, wNonceToken = @pNonceToken, 
					wRefTableName = @sThisTableName, wRefRid = tmp.RowID, wType = '', wCrtDt = @vNow
				FROM
					#sDataSet_SetBookingTravelPackage tmp
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			EXEC spa.SetActionAffectedTableLog @sActionAffectedXML, 'I', @pMainCompNo, '', 0, ''


           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

			-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #sDataSet_SetBookingTravelPackage;
           
            RETURN;    
	
        END TRY
        BEGIN CATCH
            DECLARE @vErrorNum INT ,
                @vCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @vProcedureName VARCHAR(100) ,
                @vRtnCodeLog INT ,
                @vErrMessageLog NVARCHAR(4000);
	        
			SET  @vErrorNum = ERROR_NUMBER();
			SET  @vCatchErrorMessage = ERROR_MESSAGE();
			SET  @xstate = XACT_STATE();
			SET  @vProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ',
              @vCatchErrorMessage);
			
			IF @sBeginTranCount = 0 BEGIN
				IF @xstate != 0
					ROLLBACK;
	            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
			END
			ELSE
				THROW;

        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetBookingTravelPackage') IS NOT NULL DROP TABLE #sDataSet_SetBookingTravelPackage
		
    END;