SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CombineDuplicateCustomer]
    (
	 @pAgentCodeIn VARCHAR(14) = '',
	 @pGroup VARCHAR(10) = '',
	 @pUpdate VARCHAR(1) = 'N',
	 @pUpdateRelatedTbl VARCHAR(1) = 'N'
    )
AS
    BEGIN
	   SET NOCOUNT ON;

	   DECLARE @sContext_info VARBINARY(128);

	   SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));

	   SET CONTEXT_INFO @sContext_info;

	   DECLARE
		  @sGroup VARCHAR(10) = @pGroup,
		  @sNow DATETIME2(7) = dbo.fnUTC8Now();

	   WITH	 cteInstCard
			   AS (
				   SELECT
				    *
				   FROM
				    dbo.mSettleInstantSet AS msis
				   WHERE
				    wType = 'INST_CARD'
				 ),
			 cteDupCust
			   -- Customers with duplicate records
			   AS (
				   SELECT
				    mc.wAgentCodeIn,
				    mc.wCustCName,
				    MAX(mc.wUpdDt) AS wMAXDT,
				    COUNT(1) AS wCOUNT
				   FROM
				    dbo.mCustomer AS mc WITH ( NOLOCK )
				    LEFT JOIN cteInstCard AS aa
				    ON mc.wAgentCodeIn = aa.wValue
				   WHERE
				    mc.wIsTelbet = 'N'
				    AND mc.wStatus = 'A'
				    AND ISNULL(mc.wGroup, '') = @sGroup
				    AND aa.RowID IS NULL
				    AND ( @pAgentCodeIn = mc.wAgentCodeIn
						OR @pAgentCodeIn = '' )
				   GROUP BY
				    mc.wAgentCodeIn,
				    mc.wCustCName
				   HAVING
				    COUNT(mc.wCustCName) > 1
				 ),
			 cteDupAllCusts
			   --filter with the lastest update date
			   AS (
				   SELECT
				    mc.*
				   FROM
				    dbo.mCustomer AS mc WITH ( NOLOCK )
				    INNER JOIN cteDupCust AS dc
				    ON dc.wAgentCodeIn = mc.wAgentCodeIn
					  AND dc.wCustCName = mc.wCustCName
				   WHERE
				    mc.wIsTelbet = 'N'
				    AND mc.wStatus = 'A'
				    AND ISNULL(mc.wGroup, '') = @sGroup
				    AND dc.wMAXDT = mc.wUpdDt
				 ),
			 cteDocCount
			   AS (
				   SELECT
				    mc.RowID,
				    ISNULL(COUNT(-1), 0) AS DocCount
				   FROM
				    cteDupAllCusts AS mc
				    INNER JOIN RollsMary_Doc.dbo.eDocument AS ed
				    ON ed.wRefTable = 'mCustomer'
					  AND wRefRID = mc.RowID
				   WHERE
				    ed.wType IN ( 'ID', 'PASSPORT' )
				   GROUP BY
				    mc.RowID
				 ),
			 cteChipTranCount
			   AS (
				   SELECT
				    mc.RowID,
				    COUNT(*) AS ChipTranCount
				   FROM
				    cteDupAllCusts AS mc
				    INNER JOIN dbo.eChipTran AS ect WITH ( NOLOCK )
				    ON ect.wCustomerRid = mc.RowID
				   GROUP BY
				    mc.RowID
				 ),
			 cteIOUTranCount
			   AS (
				   SELECT
				    mc.RowID,
				    COUNT(*) AS IOUTranCount
				   FROM
				    cteDupAllCusts AS mc
				    INNER JOIN dbo.eIOUTran AS ei WITH ( NOLOCK )
				    ON ei.wCustomerRid = mc.RowID
				   GROUP BY
				    mc.RowID
				 ),
			 cteTranCount
			   AS (
				   SELECT
				    cctc.RowID,
				    ChipTranCount + IOUTranCount AS TotalTran
				   FROM
				    cteChipTranCount AS cctc
				    LEFT JOIN cteIOUTranCount AS cic
				    ON cctc.RowID = cic.RowID
				 ),
			 cteWithMaxDocCount
			   AS (
				   SELECT
				    MAX(cdc.DocCount) AS MaxDocCount,
				    cdac.wAgentCodeIn,
				    cdac.wCustCName,
				    cdac.RowID
				   FROM
				    cteDupAllCusts AS cdac
				    LEFT JOIN cteDocCount AS cdc
				    ON cdac.RowID = cdc.RowID
				   GROUP BY
				    cdac.wAgentCodeIn,
				    cdac.wCustCName,
				    cdac.RowID
				 ),
			 cteWithMaxTran
			   AS (
				   SELECT
				    MAX(ISNULL(cctc.TotalTran, 0)) AS MaxTotalTran,
				    cdac.wAgentCodeIn,
				    cdac.wCustCName,
				    cdac.RowID
				   FROM
				    cteWithMaxDocCount AS cdac
				    LEFT JOIN cteTranCount AS cctc
				    ON cdac.RowID = cctc.RowID
				   GROUP BY
				    cdac.wAgentCodeIn,
				    cdac.wCustCName,
				    cdac.RowID
				 ),
			 cteResult
			   AS (
				   SELECT
				    MAX(cdac.RowID) AS CustomerRID,
				    cdac.wAgentCodeIn,
				    cdac.wCustCName
				   FROM
				    cteWithMaxTran AS cdac
				   GROUP BY
				    cdac.wAgentCodeIn,
				    cdac.wCustCName
				 )
		  SELECT
			 *
		  INTO
			 #ResultDataSet
		  FROM
			 cteResult;

		  --SELECT  *
    --        FROM    dbo.mCustomer AS mc
    --                        INNER JOIN #ResultDataSet AS cr ON mc.wAgentCodeIn = cr.wAgentCodeIn
    --                                                            AND mc.wCustCName = cr.wCustCName
    --                WHERE   mc.wIsTelbet = 'N'
    --                        AND mc.wStatus = 'A'
    --                        AND ISNULL(mc.wGroup, '') = @sGroup;
		  --RETURN;

	   SELECT
		  mc.RowID,
		  mc.wCompNo,
		  mc.wCageCodeIn,
		  mc.wAgentCodeIn,
		  mc.wCustCName,
		  mc.wCustEName,
		  mc.wNickName,
		  mc.wFeatureRemark,
		  mc.wLikeRemark,
		  mc.wAddress,
		  mc.wOccupation,
		  mc.wPost,
		  mc.wSex,
		  wBirthDate = CASE	WHEN ( ISNULL(mc.wBirthDate, '') = ''
							  AND cr.CustomerRID = mc.RowID ) THEN (
															 SELECT TOP 1
																mc2.wBirthDate
															 FROM
																dbo.mCustomer AS mc2
																INNER JOIN #ResultDataSet AS cr
																ON mc.wAgentCodeIn = mc2.wAgentCodeIn
																   AND mc.wCustCName = mc2.wCustCName
																   AND mc.RowID != mc2.RowID
															 WHERE
																ISNULL(mc2.wBirthDate, '') != ''
															 ORDER BY
																mc2.wUpdDt DESC
														    )
						ELSE mc.wBirthDate
					END,
		  mc.wBirthNationality,
		  mc.wIDType,
		  mc.wIDNationality,
		  mc.wStatus,
		  mc.wType,
		  mc.wUpdBy,
		  mc.wUpdDt,
		  wIDNo = CASE	WHEN (ISNULL(mc.wIDNo, '') = ''
						AND cr.CustomerRID = mc.RowID) THEN (
													  SELECT TOP 1
													   mc2.wIDNo
													  FROM
													   dbo.mCustomer AS mc2
													   INNER JOIN #ResultDataSet AS cr
													   ON mc.wAgentCodeIn = mc2.wAgentCodeIn
														 AND mc.wCustCName = mc2.wCustCName
														 AND mc.RowID != mc2.RowID
													  WHERE
													   ISNULL(mc2.wIDNo, '') != ''
													  ORDER BY
													   mc2.wUpdDt DESC
													)
					ELSE mc.wIDNo
				END,
		  mc.wEliteCodeIn,
		  mc.wGroup,
		  mc.wImportRid,
		  mc.wIsTelbet,
		  mc.wTelbCustomerID,
		  mc.wTelbPw,
		  mc.wTelbSMS,
		  mc.wTelbCreditType,
		  mc.wTelbCredit,
		  mc.wTelbExpireDate,
		  mc.wTelbCurrCode,
		  mc.wTelbWrittenLang,
		  mc.wGameOpUserId,
		  mc.wTelbBPlayRatio,
		  mc.wTelbCustomerNumID,
		  mc.wTelbShadowLoginID,
		  mc.wTelbShadowLoginPw,
		  mc.wCreateDateTime,
		  mc.wTelbNotifyAgent,
		  mc.wIsSysTelbPw,
		  cr.CustomerRID AS wToUpdateRID
	   INTO
		  #WorkingDataSet
	   FROM
		  dbo.mCustomer AS mc
		  INNER JOIN #ResultDataSet AS cr
		  ON mc.wAgentCodeIn = cr.wAgentCodeIn
			AND mc.wCustCName = cr.wCustCName
	   WHERE
		  mc.wIsTelbet = 'N'
		  AND mc.wStatus = 'A'
		  AND ISNULL(mc.wGroup, '') = @sGroup;

	   /*
	   - #ResultDataSet ONLY contains customers which consider as the latest record and using their RowID to update the duplicated records.

	   - #WorkingDataSet contains customers which wToUpdateRID will be assigned, included both latest and duplicated records. 
		  (RowID and wToUpdateRID would be the same if the record is considered as the latest)
	   */

	   -- Declare what EXTRA tables have to be updated here
	   CREATE TABLE #ToDoTableLst
		  (
		    wRowNo BIGINT NOT NULL
					   IDENTITY(1, 1),
		    wTableName VARCHAR(50),
		    wRefCol VARCHAR(50)
		  );

	   INSERT	 #ToDoTableLst
			 ( wTableName, wRefCol )
	   VALUES
			 ( 'eBPlayTran', '' ),
			 ( 'eBPlayTranDtlInOut', '' ),
			 ( 'eCapitalTran', '' ),
			 ( 'eChipTran', '' ),
			 ( 'eCustWinLossTran', '' ),
			 ( 'eForeignTran', '' ),
			 ( 'eForeignTranDtlInOut', '' ),
			 ( 'eIOUTran', '' ),
			 ( 'eMonthlyInterest', '' ),
			 ( 'eOperateTran', '' ),
			 ( 'eSettleTran', '' ),
			 ( 'eSettleTran_TryRun', '' ),
			 ( 'eSettleTranInstant', '' ),
			 ( 'eSpecialIOUTran', '' ),
			 ( 'mForeignTourDtl', '' );

                --SELECT  *
                --FROM    #ToDoTableLst AS tdtl;
           

	   IF ( @pUpdate = 'Y' )
		  BEGIN

			 DECLARE
				@sLoopIdx BIGINT = 1,
				@sCompNo INT = 0,
				@sRowID BIGINT = 0,
				@sTableName VARCHAR(50) = 'eDocument',
				@sBeginTranCount INT = 0,
				@sToDoTableName VARCHAR(50) = '',
				@sToDoRefCol VARCHAR(50) = '',
				@sQuery NVARCHAR(MAX),
				@sLogQuery NVARCHAR(MAX);


			 SET @sBeginTranCount = @@trancount;

			 BEGIN TRY
				  -- Try to make the transaction scope as small as possible to reduce locking
	
				IF @sBeginTranCount = 0
				    BEGIN
					   BEGIN TRAN;
				    END;
					   -- Assign wToUpdateRID and terminate the duplicated records
				UPDATE
				    dbo.mCustomer
				SET
				    dbo.mCustomer.wToUpdateRID = cr.CustomerRID,
				    dbo.mCustomer.wStatus = CASE WHEN cr.CustomerRID != mc.RowID THEN 'T'
										   ELSE 'A'
									   END,
				    dbo.mCustomer.wBirthDate = cr.wBirthDate,
				    dbo.mCustomer.wIDNo = cr.wIDNo
				FROM
				    dbo.mCustomer AS mc
				    INNER JOIN #ResultDataSet AS cr
				    ON mc.wAgentCodeIn = cr.wAgentCodeIn
					  AND mc.wCustCName = cr.wCustCName
				WHERE
				    mc.wIsTelbet = 'N'
				    AND mc.wStatus = 'A'
				    AND ISNULL(mc.wGroup, '') = @sGroup;

					   -- Handle eDocument
				SELECT
				    wRowNum = ROW_NUMBER() OVER ( ORDER BY ed.RowID ),
				    ed.RowID,
				    ed.wCompNo,
				    ed.wCageCodeIn,
				    ed.wRefTable,
				    wRefRID = wds.wToUpdateRID,
				    wFileDataStreamID = NEWID(),
				    ed.wFileData,
				    ed.wDocName,
				    ed.wDocExt,
				    ed.wType,
				    ed.wCategory,
				    ed.wDesc,
				    ed.wStatus,
				    ed.wUpdBy,
				    ed.wUpdDt,
				    ed.wSysRemark
				INTO
				    #ToCopyDataSet
				FROM
				    #WorkingDataSet AS wds
				    LEFT JOIN RollsMary_Doc.dbo.eDocument AS ed
				    ON ed.wRefRID = wds.RowID
					  AND ed.wRefTable = 'mCustomer'
				WHERE
				    ed.wStatus = 'A'
				    AND wds.wToUpdateRID != wds.RowID;

				-- Assign RowID to each new record
				WHILE ( @sLoopIdx <= (
								   SELECT
								    COUNT(*)
								   FROM
								    #ToCopyDataSet
								 ) )
				    BEGIN
					   SELECT
						  @sCompNo = tcds.wCompNo
					   FROM
						  #ToCopyDataSet AS tcds
					   WHERE
						  tcds.wRowNum = @sLoopIdx;

					   EXEC RollsMary_Doc.spa.GetRowID @sCompNo, @sTableName, @sRowID OUTPUT;

					   UPDATE
						  #ToCopyDataSet
					   SET
						  RowID = @sRowID
					   WHERE
						  wRowNum = @sLoopIdx;

					   SET @sLoopIdx = @sLoopIdx + 1;
				    END;

				INSERT  RollsMary_Doc.dbo.eDocument
					   (	RowID,
						wCompNo,
						wCageCodeIn,
						wRefTable,
						wRefRID,
						wFileDataStreamID,
						wFileData,
						wDocName,
						wDocExt,
						wType,
						wCategory,
						wDesc,
						wStatus,
						wUpdBy,
						wUpdDt,
						wSysRemark )
					   SELECT
						  tcds.RowID,
						  tcds.wCompNo,
						  tcds.wCageCodeIn,
						  tcds.wRefTable,
						  tcds.wRefRID,
						  tcds.wFileDataStreamID,
						  tcds.wFileData,
						  tcds.wDocName,
						  tcds.wDocExt,
						  tcds.wType,
						  tcds.wCategory,
						  tcds.wDesc,
						  tcds.wStatus,
						  tcds.wUpdBy,
						  tcds.wUpdDt,
						  tcds.wSysRemark
					   FROM
						  #ToCopyDataSet AS tcds;

				-- Handle other tables                    
				SET @sLoopIdx = 1;

				WHILE ( @sLoopIdx <= (
								   SELECT
								    COUNT(*)
								   FROM
								    #ToDoTableLst
								 ) )
				    BEGIN
					   SELECT
						  @sToDoTableName = tdtl.wTableName,
						  @sToDoRefCol = tdtl.wRefCol
					   FROM
						  #ToDoTableLst AS tdtl
					   WHERE
						  tdtl.wRowNo = @sLoopIdx;

					   IF ( @sToDoRefCol = '' )
						  BEGIN
							 SET @sToDoRefCol = 'wCustomerRID';
						  END;                                    

					   SET @sLogQuery = 'INSERT  INTO dbo.zCombineDuplicateCustomerLog
                                            ( wTableRowID,
                                              wTableName,
                                              wFmCustRID,
                                              wToCustRID,
                                              wUpdDt
                                            )
                                            SELECT  tdtbl.RowID,
                                                    ''' + @sToDoTableName + ''',
                                                    tdtbl.' + @sToDoRefCol + ',
                                                    wds.wToUpdateRID,
                                                    ''' + CAST(@sNow AS VARCHAR(50)) + '''
                                            FROM    ' + @sToDoTableName + ' AS tdtbl
                                                    INNER JOIN #WorkingDataSet AS wds ON wds.RowID = tdtbl.' + @sToDoRefCol + '
                                            WHERE   wds.RowID <> wds.wToUpdateRID';

                                    --PRINT ( @sLogQuery );
					   EXECUTE(@sLogQuery);

					   IF ( @pUpdateRelatedTbl = 'Y' )
						  BEGIN
							 SET @sQuery = 'UPDATE  ' + @sToDoTableName + ' SET ' + @sToDoRefCol + ' = wds.wToUpdateRID						  
								    FROM    ' + @sToDoTableName + '
										  INNER JOIN #WorkingDataSet AS wds ON wds.RowID = ' + @sToDoRefCol + ' WHERE   wds.RowID <> wds.wToUpdateRID';

							 EXECUTE(@sQuery);
						  END;  

					   SET @sLoopIdx = @sLoopIdx + 1;
				    END;
                                  
                    
                    

				IF @sBeginTranCount = 0
				    AND @@trancount > 0
				    BEGIN
					   COMMIT;
				    END;
			 END TRY
			 BEGIN CATCH
				DECLARE
				    @sErrorNum INT,
				    @sCatchErrorMessage VARCHAR(4000),
				    @xstate INT,
				    @sProcedureName VARCHAR(100),
				    @sRtnCodeLog INT,
				    @sErrMessageLog VARCHAR(4000);
	        
				SELECT
				    @sErrorNum = ERROR_NUMBER(),
				    @sCatchErrorMessage = ERROR_MESSAGE(),
				    @xstate = XACT_STATE(),
				    @sProcedureName = OBJECT_NAME(@@PROCID);
			
				SELECT
				    @sErrorNum,
				    @sCatchErrorMessage,
				    @xstate,
				    @sProcedureName;

				IF @sBeginTranCount = 0
				    AND ( @xstate = 1
						OR @xstate = -1 )
				    BEGIN
					   -- transaction created within this sp
					   ROLLBACK;
				    END;
	        
				 -- Write Log
	  			   --EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
			 END CATCH;
        
            
		  END;
	   ELSE
		  BEGIN
			 SELECT
				*
			 FROM
				#WorkingDataSet AS wds
			 ORDER BY
				wds.wAgentCodeIn,
				wds.wCustCName,
				wds.wUpdDt;

			 SET @sLoopIdx = 1;

			 WHILE ( @sLoopIdx <= (
							    SELECT
								COUNT(*)
							    FROM
								#ToDoTableLst
							  ) )
				BEGIN
				    SELECT
					   @sToDoTableName = tdtl.wTableName,
					   @sToDoRefCol = tdtl.wRefCol
				    FROM
					   #ToDoTableLst AS tdtl
				    WHERE
					   tdtl.wRowNo = @sLoopIdx;

				    IF ( @sToDoRefCol = '' )
					   BEGIN
						  SET @sToDoRefCol = 'wCustomerRID';
					   END;

				    SET @sQuery = 'SELECT wTableName = ''' + @sToDoTableName + ''', wds.wToUpdateRID, ' + @sToDoTableName
					   + '.*						  
								    FROM    ' + @sToDoTableName + '
										  INNER JOIN #WorkingDataSet AS wds ON wds.RowID = ' + @sToDoRefCol + ' WHERE   wds.RowID <> wds.wToUpdateRID';

				    EXECUTE(@sQuery);

                        --PRINT ( @sQuery );

				    SET @sLoopIdx = @sLoopIdx + 1;
				END;
		  END;


	   IF OBJECT_ID('tempdb..#WorkingDataSet') IS NOT NULL
		  DROP TABLE #WorkingDataSet;
	   IF OBJECT_ID('tempdb..#ToCopyDataSet') IS NOT NULL
		  DROP TABLE #ToCopyDataSet;
	   IF OBJECT_ID('tempdb..#ResultDataSet') IS NOT NULL
		  DROP TABLE #ResultDataSet;
	   IF OBJECT_ID('tempdb..#ToDoTableLst') IS NOT NULL
		  DROP TABLE #ToDoTableLst;
		  
    END;





GO
