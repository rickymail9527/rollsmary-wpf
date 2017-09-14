
CREATE PROCEDURE [spq].[GetBookingRestaurantLst]
    (
      @pRefNo VARCHAR(30) ,
      @pFromDt DATETIME2 ,
      @pToDt DATETIME2 ,
      @pDebitCounterRidXML XML ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pDebitDt DATETIME2 ,
      @pReqDeptCd VARCHAR(30) ,
      @pFollowUpDeptCd VARCHAR(30) ,
      @pBookingRid BIGINT ,
	  @pReqAgentCodeIn AS VARCHAR(14) ,
      @pBookingStatus VARCHAR(5) ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT ,
      @pPageNum INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
		  
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 

		DECLARE @pFromDebitDt DATETIME2,
				@pToDebitDt DATETIME2,
				@sDocHandle INT,
				@pDebitCounterRidCount INT
		
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pDebitCounterRidXML;

		SELECT * 
		INTO #sData_DebitCounterRid
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (SelectionItem BIGINT)

		SET @pDebitCounterRidCount = (SELECT COUNT(1) FROM #sData_DebitCounterRid);
		
        SET @pRefNo = ISNULL(@pRefNo, '');
        SET @pFromDt = ISNULL(@pFromDt, '0001-01-01');
        SET @pToDt = ISNULL(@pToDt, '9999-12-31');  		  
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pFromDebitDt = '0001-01-01';                                    
        SET @pToDebitDt = '9999-12-31';     				  
        IF @pDebitDt IS NOT NULL
            BEGIN
                SET @pFromDebitDt = @pDebitDt;                                    
                SET @pToDebitDt = DATEADD(dd, 1, @pDebitDt);                                  
            END;
        SET @pReqDeptCd = ISNULL(@pReqDeptCd, '');
        SET @pFollowUpDeptCd = ISNULL(@pFollowUpDeptCd, '');
		SET @pReqAgentCodeIn = ISNULL(@pReqAgentCodeIn, '');
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
        SET @pPageSize = ISNULL(@pPageSize, 999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wDebitDt_DESC|'
                          ELSE @pSort
                     END;
           
        WITH    tResult
                  AS ( SELECT   erb.[RowID] ,
                                erb.[wBookingRid] ,
                                erb.[wRestaurantRid] ,
                                erb.[wNoOfPpl] ,
                                erb.[wCrtBy] ,
                                erb.[wCrtDt] ,
                                erb.[wUpdDt] ,
                                erb.[wUpdBy] ,
                                erb.[wBookingStatus] ,
                                erb.[wUnqualifiedRid] ,
                                erb.[wBookingDt] ,
                                eb.[wDebitDt] ,
                                eb.[wRefNo] ,
                                eb.[wDebitCounterRid] AS wDebitServiceCounter ,
                                eb.[wReqDepartment] ,
                                eb.[wReqCounterRid] AS wRequestedServiceCounterid ,
								daAgent.[wAgentCodeIn] ,
                                daAgent.[wAgentCode_Display] ,
                                mrs.[wName] AS wRestName ,
                                sc.[wName] AS wDebitServiceCounterName ,
                                scr.[wName] AS wRequestedServiceCounter ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.[wName]
                                     ELSE usr.[wCName]
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.[wName]
                                     ELSE crusr.[wCName]
                                END AS wCreatedByCName ,
								rqAgent.[wAgentCode_Display] AS wReqAgentCode_Display ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.[wName]
                                     ELSE rqusr.[wCName]
                                END AS wReqUserRidByCName ,
								eb.[wDeptFollwedCd] ,
                                CASE WHEN @pLangCd = 'en-gb' THEN sfusr.[wName]
                                     ELSE sfusr.[wCName]
                                END AS wStaffFollwedRidByCName ,
								eb.[wAsstBooker] ,
								eb.[wAssBookerTel] ,
								erb.[wReserveName] ,
								erb.[wReservePhoneNo] ,
								erb.[wDiningArea] ,
                                erb.[wIsMinCharge] ,
								erb.[wMinCharge] ,
								erb.[wRemark]
                       FROM     ( SELECT    *
                                  FROM      dbo.eBookingRestaurant br
                                  WHERE     ( @pBookingRid < 1
                                              OR wBookingRid = @pBookingRid
                                            )                                            
                                ) erb
                                INNER JOIN dbo.eBooking eb ON eb.RowID = erb.wBookingRid
                                LEFT JOIN dbo.eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter scr ON scr.RowID = eb.wReqCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn                                
                                INNER JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN dbo.[mRestaurant] mrs ON mrs.RowID = erb.wRestaurantRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = erb.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = erb.wCrtBy
								LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
								LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
                       WHERE    ( @pRefNo = ''
                                  OR @pRefNo = eb.wRefNo
                                )
                                AND ( @pFromDebitDt <= erb.wBookingDt
                                      AND @pToDebitDt >= erb.wBookingDt
                                    )
								AND (@pDebitCounterRidCount <= 0
									  OR eb.wDebitCounterRid IN (SELECT SelectionItem FROM #sData_DebitCounterRid)
									)
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pReqDeptCd = ''
                                      OR @pReqDeptCd = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = eb.wDeptFollwedCd
                                    )
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus = erb.wBookingStatus
                                    )
                                AND ( @pReqAgentCodeIn = ''
                                      OR @pReqAgentCodeIn = eb.wReqAgentCodeIn
                                    )
                                AND ( @pFromDt <= erb.wCrtDt
                                      AND @pToDt >= erb.wCrtDt
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort) = 1
                          THEN tResult.wRefNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wRefNo|', @pSort) = 1
                         THEN tResult.wRefNo
                    END ,
                    CASE WHEN CHARINDEX('|wDebitDt_DESC|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDebitDt|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END ,
                    CASE WHEN CHARINDEX('|wBookingDt_DESC|', @pSort) = 1
                         THEN tResult.wBookingDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wBookingDt|', @pSort) = 1
                         THEN tResult.wBookingDt
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );

		EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sData_DebitCounterRid') IS NOT NULL DROP TABLE #sData_DebitCounterRid  
    END;