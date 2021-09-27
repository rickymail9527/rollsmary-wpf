ALTER PROCEDURE [spa].[SetBookingFerry]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT,
	  @pNonceToken VARCHAR(64), 	
	  @pReturnResultSet CHAR(1) = 'N',
	  @pBookingRId BigINT,
	  @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
		--select * from eBookingFerry;
	    DECLARE @sThisTableName VARCHAR(50) = 'eBookingFerry' , -- For RowID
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
        INTO    #sDataSet_SetBookingFerry
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT ,
				wBookingRid BIGINT,
				wClassCd  VARCHAR(30) ,
				wTicketType  VARCHAR(30) ,
				wPaymentMethod  VARCHAR(30) ,
				wRouteRid BIGINT,
				wDepartDt DATETIME2(7),
				wCurrCode VARCHAR(6) ,
				wExpAmt NUMERIC(18,4),
				wQuantity INT,
				wTotalAmt NUMERIC(18,4),
				wCost NUMERIC(18,4),
				wRemark NVARCHAR(500),							
				wUpdBy BIGINT ,
				wUpdDt DATETIME2(7),
				wOrderNo NVARCHAR(20),
				wReceiptNo NVARCHAR(50),
				wUnitAmt NUMERIC(18,4),
				wSeqNo INT,
				wTicketId BIGINT,
				wBookingStatus VARCHAR(5),
				wUseBlackCard CHAR(1),
				wWaived CHAR(1)
			);

		 --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...
	    
		  BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
            
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetBookingFerry
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetBookingFerry;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
							IF @sTicketNo = 0
							BEGIN
								SELECT @sTicketNo = ISNULL(MAX(wTicketId),1000000) From dbo.eBookingFerry 
								SET @sTicketNo = @sTicketNo + 1	
							END
							ELSE
								 SET @sTicketNo = @sTicketNo + 1	

							UPDATE  #sDataSet_SetBookingFerry
                            SET     RowID = @sRowID,
									wBookingRid = @pBookingRId,
									wTicketId = @sTicketNo
                            WHERE   wRowNum = @sRuningIndex;

                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.[eBookingFerry]
                            (
								[RowID],
								[wBookingRid],
								[wClassCd],
								[wTicketType],
								[wPaymentMethod],
								[wRouteRid],
								[wDepartDt],
								[wCurrCode],
								[wExpAmt],
								[wQuantity],
								[wTotalAmt],
								[wCost],
								[wRemark],
								[wCrtBy],
								[wCrtDt],
								[wUpdBy],
								[wUpdDt],
								[wOrderNo],
								[wReceiptNo],
								[wUnitAmt],
								[wSeqNo],
								[wTicketId],
								[wBookingStatus],
								[wUseBlackCard],
								[wWaived]
							)
                            SELECT
	            	            s.RowID,
								s.wBookingRid,
								s.wClassCd,
								s.wTicketType,
								s.wPaymentMethod,
								s.wRouteRid,
								s.wDepartDt,
								s.wCurrCode,
								s.wExpAmt,
								s.wQuantity,
								s.wTotalAmt,
								s.wCost,
								s.wRemark,
								s.wUpdBy,
								@vNow,
								s.wUpdBy,
								@vNow,
								s.wOrderNo,
								s.wReceiptNo,
								s.wUnitAmt,
								s.wSeqNo,
								s.wTicketId,
								s.wBookingStatus,
								s.wUseBlackCard,
								s.wWaived
                            FROM #sDataSet_SetBookingFerry s;

                END;
			ELSE IF @pActionType = 'U'
                BEGIN
                    UPDATE  met
                    SET     
							met.wBookingRid = tmp.wBookingRid ,															
							met.wClassCd = tmp.wClassCd ,
							met.wTicketType = tmp.wTicketType ,
							met.wPaymentMethod= tmp.wPaymentMethod ,
							met.wRouteRid = tmp.wRouteRid ,
							met.wDepartDt = tmp.wDepartDt ,
							met.wCurrCode = tmp.wCurrCode ,
							met.wExpAmt = tmp.wExpAmt ,
							met.wQuantity = tmp.wQuantity ,
							met.wTotalAmt = tmp.wTotalAmt ,
							met.wCost = tmp.wCost ,
							met.wRemark = tmp.wRemark ,
                            met.wUpdBy = tmp.wUpdBy ,
                            met.wUpdDt = @vNow,
							met.wOrderNo = tmp.wOrderNo,
							met.wReceiptNo = tmp.wReceiptNo,
							met.wUnitAmt = tmp.wUnitAmt,
							met.wSeqNo = tmp.wSeqNo,
							met.wBookingStatus = tmp.wBookingStatus,
							met.wUseBlackCard = tmp.wUseBlackCard,
							met.wWaived = tmp.wWaived
                    FROM    dbo.eBookingFerry AS met
                            INNER JOIN #sDataSet_SetBookingFerry tmp ON met.[wBookingRid] = tmp.[wBookingRid]
                    WHERE   met.wBookingRid = tmp.wBookingRid;
                END;
			Else IF @pActionType = 'D'
				BEGIN
					--UPDATE dbo.eBookingFerry
					--SET
					--wStatus ='CL'
					-- Where  RowID IN (SELECT RowID FROM #sDataSet_SetBookingFerry);
					UPDATE ebf
					SET 
						ebf.wBookingStatus = tmp.wBookingStatus,
						ebf.wUpdDt = @vNow,  
						ebf.wUpdBy = tmp.wUpdBy
					FROM dbo.eBookingFerry AS ebf
					INNER JOIN #sDataSet_SetBookingFerry tmp ON ebf.RowID = tmp.RowID;
					
				END;   

			---------------------------------------------------------------------------------------------
			-- Activity Log
			---------------------------------------------------------------------------------------------
			DECLARE 
				@vActivityLogXML AS NVARCHAR(MAX) = '';

			IF @pActionType = 'I' OR @pActionType = 'U' BEGIN
				SET @vActivityLogXML = (
					SELECT
						RowID = 0, wAction = @pActionType, wReqAgentCodeIn = b.wReqAgentCodeIn, wBookingRid = tmp.wBookingRid,
						wCategory = @sThisTableName, 
						wRemark = CONCAT(
							CASE WHEN tmp.wBookingStatus = 'RF' THEN N'<??>' END,
							CASE WHEN ISNULL(tmp.wReceiptNo, '') != '' THEN CONCAT(N'????#', tmp.wReceiptNo, ', ') END,
							CONCAT(r.wRouteFrom, CASE WHEN r.wIsTwoWay = 'Y' THEN '<->' ELSE N'>' END, r.wRouteTo, ', '),
							l.wTitle, ', ',
							CASE WHEN tmp.wDepartDt IS NOT NULL THEN CONCAT(FORMAT(tmp.wDepartDt, 'yyyy-mm-dd'), ', ') END,
							CONCAT(N'???: ', b.wAsstBooker, N', ??: ', b.wAssBookerTel),
							'(', b.wRefNo,')'),
						wIsLatest = 'Y', wIsComplete = 'N', 
						wCrtDt = @vNow, wCrtBy = tmp.wUpdBy, wUpdDt = @vNow, wUpdBy = tmp.wUpdBy
					FROM
						#sDataSet_SetBookingFerry tmp
					INNER JOIN
						dbo.eBooking b ON tmp.wBookingRid = b.RowID
					LEFT JOIN
						dbo.mRoute r ON tmp.wRouteRid = r.RowID
					LEFT JOIN
						dbo.mLookUp l ON tmp.wClassCd = l.wCode AND l.wType = 'FERRY_CLASS' AND l.wLangCd = 'zh-TW'
					FOR XML RAW('Record'), ROOT('DataSet')
				);
			END

			IF @vActivityLogXML != '' BEGIN
				EXEC spa.SetActivityLog @pXML = @vActivityLogXML, -- xml
				    @pActionType = 'I', -- char(1)
				    @pMainCompNo = @pMainCompNo, -- int
				    @pNonceToken = @pNonceToken, -- varchar(64)
				    @pReturnResultSet = 'N', -- char(1)
				    @pErrCode = 0, -- int
				    @pErrMsg = '' -- nvarchar(200)
			END

			---------------------------------------------------------------------------------------------
			-- SetActionAffectedTableLog
			---------------------------------------------------------------------------------------------
			SET @sActionAffectedXML = (
				SELECT
					wActionSp = OBJECT_NAME(@@PROCID), wActionType = @pActionType, wNonceToken = @pNonceToken, 
					wRefTableName = @sThisTableName, wRefRid = tmp.RowID, wType = '', wCrtDt = @vNow
				FROM
					#sDataSet_SetBookingFerry tmp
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
                FROM    #sDataSet_SetBookingFerry;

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

		IF OBJECT_ID('tempdb..#sDataSet_SetBookingFerry') IS NOT NULL
			DROP TABLE #sDataSet_SetBookingFerry

    END;


GO


