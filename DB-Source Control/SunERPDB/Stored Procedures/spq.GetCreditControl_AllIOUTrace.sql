SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_AllIOUTrace]
    (

	 
	  @pAgentCodeIn AS VARCHAR(14) ,
      @pDnAgentCodeIn AS VARCHAR(14) ,
      @pShow2ndShareIOU AS VARCHAR(1) ,
      @pStartDateTime DATETIME = NULL ,--- filter 時間 if StartDateTime is null, then get approximately 50
      @pIncludeTraceType AS VARCHAR(30) , --filter for 類型 (Remarks: IOU, CIOU - M數, F - 海外, Y - 營運)
	  @pCustName AS NVARCHAR(30) , --filter for 借款人
      @pSort VARCHAR(200) ,
      @pPageNum AS INT ,
      @pPageSize AS INT

	  /*
	   --exec [spq].[GetCreditControl_AllIOUTrace]  '1000010317','','N','','|IOU||CIOU||Y||F|',N'','',1,20
      -- Remark: this sp include IOU, 營運, 海外 Transcation flow (借 and 還)
	  2021-08-05 OP#43347 場面實名客人: 此欄名稱改為場面實名

	  */
	)
	
AS
    BEGIN
        SET NOCOUNT ON
		/*
			CREATE TABLE @resultTable(
			  
			  CompNo INT ,
			  CageCodeIn varchar(14),
			  AgentCodeIn VARCHAR(14),
              CrtTimestamp DATETIME2(7) ,  --記錄時間
              CompCName NVARCHAR(30) , --公司
			  RefNo VARCHAR(15) , --單號碼
              IOUTypeDesc NVARCHAR(10) , --類型
			  AgentCName NVARCHAR(50) , --戶口姓名
			  CustCName NVARCHAR(30) , --借款人
			  AmountHKD NUMERIC(18, 4) DEFAULT 0 , --HKD金額
			  GroupAllTotalReal NUMERIC(18, 4), -- 折萛為港幣已簽貸款
              CurrCode VARCHAR(3) , --貨幣
			  Amount NUMERIC(18, 4) DEFAULT 0 ,  --金額
			  UpdByCName NVARCHAR(30) ,  --經手人
			  Remark NVARCHAR(1500) , --備註
              UpdBy BIGINT,
			  PitTranRealCustCName	NVARCHAR(1000), -- add on 05/08/2021 OP#43347 場面實名客人: 此欄名稱改為場面實名
			  RecordCount INT
              
			)
		
		*/
		DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn ,
				  @sDnAgentCodeIn VARCHAR(14) = @pDnAgentCodeIn ,
				  @sShow2ndShareIOU VARCHAR(1) = @pShow2ndShareIOU ,
				  @sStartDateTime DATETIME = @pStartDateTime,
				  @sIncludeTraceType VARCHAR(30) = @pIncludeTraceType ,
				  @sCustName NVARCHAR(30) = @pCustName ,
				  @sSort VARCHAR(200) = CASE WHEN ISNULL(@pSort, '') = ''
											THEN '|wCurDateTime_DESC|'
										ELSE @pSort
										END,
				 @sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
				@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
		
		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheIOUTran VARCHAR(1),
				@sUseArcheSpecialIOUTran VARCHAR(1);
		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@sStartDateTime, '1900-01-01') ;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheIOUTran OUTPUT;

		SET @sTable = 'eSpecialIOUTran';		
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;
							
       
        CREATE TABLE #sTmpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wShareLevel INT UNIQUE CLUSTERED ( wAgentCodeIn )
            )

        CREATE TABLE #sTmpIOUList
            (
              RowID INT IDENTITY(1, 1) ,
              CompNo INT ,
			  CageCodeIn varchar(14),
              CurDateTime DATETIME ,
              TranType VARCHAR(5) ,
              IOUTypeDesc NVARCHAR(10) ,
              TypeDesc NVARCHAR(5) ,
              AgentCodeIn VARCHAR(14) ,
              CustomerRid BIGINT ,
              RefNo VARCHAR(15) ,
              CurrCode VARCHAR(3) ,
              Amount NUMERIC(18, 4) DEFAULT 0 ,
              AmountHKD NUMERIC(18, 4) DEFAULT 0 ,
              SiteDesc NVARCHAR(20) ,
              Remark NVARCHAR(1500) ,
              UpdBy BIGINT ,
              CageTotal NUMERIC(18, 4) DEFAULT 0 ,
              GroupTotal NUMERIC(18, 4) DEFAULT 0 ,
              GroupAllTotal NUMERIC(18, 4) DEFAULT 0 ,
              IsVoid VARCHAR(1) ,
              VoidRid BIGINT ,
              SettleCompNo INT ,
              CompCName NVARCHAR(30) ,
              AgentCode_Display NVARCHAR(30) ,
              AgentCName NVARCHAR(50) ,
              CustCName NVARCHAR(30) ,
			  IsCertification CHAR(1),
			  PlaceCustCName NVARCHAR(50),
              UpdByCName NVARCHAR(30) ,
              GroupAllTotal_Real NUMERIC(18, 4) DEFAULT 0,
			  
            )

		-- add on 05/08/2021 OP#43347
		CREATE TABLE #sPitTranRealCustCNames (
			IOURefNo		VARCHAR(20), 
			PitTranRealCustCName	NVARCHAR(1000)
		)

	
        DECLARE @sDefaultMainCompNo INT
		DECLARE @sDefaultMainCageCodeIn varchar(14)
        DECLARE @sYearMth VARCHAR(6) 
        DECLARE @sRequestAgentShareLevel INT
        DECLARE @sBFIOUBalace NUMERIC(18, 6)
        DECLARE @sIncludeSpecialTran VARCHAR(1)
        DECLARE @sAgentLevel INT
		DECLARE @sPlaceCustCName NVARCHAR(500)
	--Add for Coding #814 SHR mode not correct
	-- SHR_MODE ---------------------------------------------------------------- 
        DECLARE @sSHRInterfaceOn VARCHAR(1)
		SET @sSHRInterfaceOn = RollsMary.dbo.fnSHRInterfaceOn(@sAgentCodeIn)
        

	----------------------------------------------------------------------------
	---
        SET @sIncludeSpecialTran = 'Y';
        SET @sDefaultMainCompNo = RollsMary.dbo.fnGetMainCompNo(NULL, '')

		Select @sDefaultMainCageCodeIn = wCageCodeIn From RollsMary.dbo.mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'

        SELECT  @sYearMth = wYear + wMonth
        FROM    RollsMary.dbo.mSettlePeriod s
                INNER JOIN ( SELECT wDate
                             FROM   RollsMary.dbo.eCompShift
                             WHERE  wCompNo = @sDefaultMainCompNo
									AND wCageCodeIn = @sDefaultMainCageCodeIn
                                    AND wComplete = 0
                           ) f ON f.wDate BETWEEN s.wStartDate AND s.wEndDate
                                  AND s.wCompNo = @sDefaultMainCompNo
								  AND s.wCageCodeIn = @sDefaultMainCageCodeIn

        SELECT  @sRequestAgentShareLevel = wShareLevel
        FROM    RollsMary.dbo.mAgent
        WHERE   wAgentCodeIn = @sAgentCodeIn

	-- if ShareLevel is null, means the agentlevel is 1, then include ALL IOU (include 2nd ShareIOU)
        IF ( @sRequestAgentShareLevel IS NULL )
            BEGIN
                SET @sShow2ndShareIOU = 'Y'
            END

	-- AgentLevel of @pAgentCodeIn
        SELECT  @sAgentLevel = wAgentLevel
        FROM    RollsMary.dbo.mAgent
        WHERE   wAgentCodeIn = @sAgentCodeIn


	------------------------------------------------------------------------------------------------------------------------------------
	--Add for Coding #814 SHR mode not correct
	--ADD SHR　mode
        IF @sSHRInterfaceOn = 'N'
            BEGIN
                INSERT  INTO #sTmpLevelList
                        SELECT  wAgentCodeIn ,
                                wLvlAgentCodeIn ,
                                wShareLevel
                        FROM    RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth,
                                                             'N', 'N',
                                                             @sDnAgentCodeIn,
                                                             @sAgentCodeIn, 0,
                                                             'N')
                        GROUP BY wAgentCodeIn ,
                                wLvlAgentCodeIn ,
                                wShareLevel

                PRINT @sSHRInterfaceOn
            END
        ELSE
            BEGIN
		-------------SHR--MODE-------------------
                INSERT  INTO #sTmpLevelList
                        SELECT  wAgentCodeIn ,
                                wLvlAgentCodeIn ,
                                0 AS wShareLevel
                        FROM    RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth,
                                                             'N', 'N', '',
                                                             @sAgentCodeIn,
                                                             '0', 'Y')
                        GROUP BY wAgentCodeIn ,
                                wLvlAgentCodeIn ,
                                wShareLevel

                PRINT @sSHRInterfaceOn
            END



	-- if @pStartDateTime is null, then get approximately 50 record (if filter 2nd-ShareIOU)
	SET @sStartDateTime = ISNULL(@sStartDateTime, DATEADD(YEAR,-2,dbo.fnUTC8Now()));

			--- Get B/F Balance of IOU
			
			

       
        WITH    cteAllIOUTran AS (
				SELECT RowID, wTranType, wIOUType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wCheckOutDateTime
				FROM Rollsmary.dbo.eIOUTran AS eit WITH ( NOLOCK )
				UNION ALL
				SELECT RowID, wTranType, wIOUType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wCheckOutDateTime  
				FROM Rollsmary.arch.vwIOUTran AS vit WITH ( NOLOCK ) WHERE @sUseArcheIOUTran = 'Y'
			 ), cteAllSpecialIOUTran AS (
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt 
				FROM Rollsmary.dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt  
				FROM Rollsmary.arch.vwSpecialIOUTran AS vsit
			 ),
			 TmpIOUAfterRtnList
                  AS ( SELECT   'IOU' AS wIOUType ,
                                REPLACE(e.wTranType, 'R', 'O') AS wTranType ,
                                '' AS wType ,
                                e.wRefNo ,
                                e.wAgentCodeIn ,
                                SUM(e.wAmount) AS wAfterSettleAmt ,
                                SUM(e.wAmountHKD) AS wAfterSettleAmtHKD
                       FROM     cteAllIOUTran e
                       WHERE    CONVERT(DATE, e.wCurDateTime) >= @sStartDateTime
                                AND e.wTranType LIKE '%R%'
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND ( ( PATINDEX('%|IOU|%', @sIncludeTraceType) > 0
                                        AND e.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND e.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND e.wAgentCodeIn = @sAgentCodeIn
                                                 )
                                                 OR @sSHRInterfaceOn = 'Y'
                                               )
                                         )
                                    )
                       GROUP BY e.wTranType ,
                                e.wRefNo ,
                                e.wAgentCodeIn
                       UNION ALL
                       SELECT   'SP' AS wIOUType ,
                                REPLACE(e.wTranType, 'R', 'O') AS wTranType ,
                                wType ,
                                e.wRefNo ,
                                e.wAgentCodeIn ,
                                SUM(e.wAmount) AS wAfterSettleAmt ,
                                SUM(e.wAmountHKD) AS wAfterSettleAmtHKD
                       FROM     cteAllSpecialIOUTran e WITH ( NOLOCK )
                       WHERE    CONVERT(DATE, e.wCurDateTime) >= @sStartDateTime
                                AND e.wTranType LIKE '%R%'
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @sIncludeTraceType) > 0
                                        AND e.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @sIncludeTraceType) > 0
                                           AND e.wType = 'Y'
                                         )
                                    )
                       GROUP BY e.wTranType ,
                                e.wType ,
                                e.wRefNo ,
                                e.wAgentCodeIn
                     ),
                TmpBFBal_IOU
                  AS (
		-- IOU
                       SELECT   SUM(( iou.wAmountHKD
                                      - ISNULL(iou.wTotSetAmtHKD, 0)
                                      + ISNULL(ir.wAfterSettleAmtHKD, 0) )) AS wOutstandingHKD ,
                                SUM(( iou.wAmount - ISNULL(iou.wTotSetAmt, 0)
                                      + ISNULL(ir.wAfterSettleAmt, 0) )) AS wOutstanding
                       FROM     cteAllIOUTran iou
                                INNER JOIN Rollsmary.dbo.mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
                                LEFT JOIN TmpIOUAfterRtnList ir ON ir.wTranType = iou.wTranType
                                                              AND ir.wRefNo = iou.wRefNo
                                                              AND ir.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND ir.wIOUType = 'IOU'
                       WHERE    iou.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                      FROM    #sTmpLevelList )
                                AND iou.wTranType IN ( 'SO', 'IO', 'CIO' )
                                AND ( iou.wTranType IN ( 'IO', 'CIO' )
                                      OR ( iou.wTranType IN ( 'SO' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @pShow2ndShareIOU = 'Y'
                                    )
                                AND ( iou.wStatus = 'O'
                                      OR CONVERT(DATE, iou.wLastSettleDate) >= @sStartDateTime
                                    )
                                AND CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,
                                                         iou.wCurDateTime)) < @sStartDateTime
                                AND ( ( PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
                                        AND iou.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND iou.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND iou.wAgentCodeIn = @sAgentCodeIn
                                                 )
                                                 OR @sSHRInterfaceOn = 'Y'
                                               )
                                         )
                                    )
                     ),
                TmpBFBal_SIOU
                  AS (
		-- Special IOU
                       SELECT   SUM(( iou.wAmountHKD
                                      - ISNULL(iou.wTotSetAmtHKD, 0)
                                      + ISNULL(ir.wAfterSettleAmt, 0) )) AS wOutstandingHKD ,
                                SUM(( iou.wAmount - ISNULL(iou.wTotSetAmt, 0)
                                      + ISNULL(ir.wAfterSettleAmt, 0) )) AS wOutstanding
                       FROM     cteAllSpecialIOUTran iou WITH ( NOLOCK )
                                INNER JOIN Rollsmary.dbo.mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
                                LEFT JOIN TmpIOUAfterRtnList ir ON ir.wTranType = iou.wTranType
                                                              AND ir.wRefNo = iou.wRefNo
                                                              AND ir.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND ir.wIOUType = 'SP'
                       WHERE    iou.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                      FROM    #sTmpLevelList )
                                AND iou.wTranType IN ( 'SO', 'IO', 'CIO',
                                                       'TSO', 'CWO' )
                                AND ( iou.wTranType IN ( 'IO', 'CIO' )
                                      OR ( iou.wTranType IN ( 'SO', 'TSO',
                                                              'CWO' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @pShow2ndShareIOU = 'Y'
                                    )
                                AND ( iou.wStatus = 'O'
                                      OR CONVERT(DATE, iou.wLastSettleDate) >= @sStartDateTime
                                    )
                                AND CONVERT(DATE, iou.wCurDateTime) < @sStartDateTime
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @sIncludeTraceType) > 0
                                        AND iou.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @sIncludeTraceType) > 0
                                           AND iou.wType = 'Y'
                                         )
                                    )
                     )
            SELECT  @sBFIOUBalace = SUM(ISNULL(s.wOutstandingHKD, 0)
                                        + ISNULL(s1.wOutstandingHKD, 0))
            FROM    TmpBFBal_IOU s
                    CROSS JOIN TmpBFBal_SIOU s1;
			
			
	
        SET @sBFIOUBalace = ( CASE WHEN @sBFIOUBalace IS NULL THEN 0
                                   ELSE @sBFIOUBalace
                              END );
		------------Get 如果Check Out 前 已還錢的 而中途時間 已Cut Off 會把已還款的數 加在 已簽貸款 然後只顯示借錢 Record
		;

         WITH    cteAllIOUTran AS (
				SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wCurrCode, wCheckOutDateTime, wIOUType 
				FROM Rollsmary.dbo.eIOUTran AS eit WITH ( NOLOCK )
				UNION ALL
				SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wCurrCode, wCheckOutDateTime, wIOUType  
				FROM Rollsmary.arch.vwIOUTran AS vit WITH ( NOLOCK ) WHERE @sUseArcheIOUTran = 'Y'
			 ),
			cteAllSpecialIOUTran AS (
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wSettleCurrCode, wCheckOutDateTime, wIOUType
				FROM Rollsmary.dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wSettleCurrCode, wCheckOutDateTime, wIOUType 
				FROM Rollsmary.arch.vwSpecialIOUTran AS vsit
			),
			 TmpIOUAfterOwnList
                  AS ( SELECT   'IOU' AS wIOUType ,
                                REPLACE(e.wTranType, 'O', 'R') AS wTranType ,
                                '' AS wType ,
                                e.wRefNo ,
                                e.wAgentCodeIn ,
                                e.wCurrCode ,
                                SUM(e.wAmountHKD) AS wAfterOwnAmtHKD ,
                                SUM(e.wAmount) AS wAfterOwnAmt
                       FROM     cteAllIOUTran e
                       WHERE    CONVERT(DATE, ISNULL(e.wCheckOutDateTime,
													e.wCurDateTime)) >= @sStartDateTime
							AND e.wTranType LIKE '%O%'
							AND e.wAgentCodeIn IN ( SELECT
															wAgentCodeIn
													FROM  #sTmpLevelList )
							AND ( ( PATINDEX('%|IOU|%', @sIncludeTraceType) > 0
									AND e.wIOUType = 'IOU'
									)
									OR ( PATINDEX('%|CIOU|%',
												@sIncludeTraceType) > 0
										AND e.wIOUType = 'CH'
										AND ( ( @sSHRInterfaceOn = 'N'
												AND e.wAgentCodeIn = @sAgentCodeIn
												)
												OR @sSHRInterfaceOn = 'Y'
											)
										)
								)
							AND CONVERT(DATE, ISNULL(e.wCheckOutDateTime,
														e.wCurDateTime)) > e.wLastSettleDate

                       GROUP BY e.wTranType ,
                                e.wRefNo ,
                                e.wAgentCodeIn ,
                                e.wCurrCode
                       UNION ALL
                       SELECT   'SP' AS wIOUType ,
                                REPLACE(e.wTranType, 'O', 'R') AS wTranType ,
                                wType ,
                                e.wRefNo ,
                                e.wAgentCodeIn ,
                                e.wSettleCurrCode AS wCurrCode ,
                                SUM(e.wAmountHKD) AS wAfterOwnAmtHKD ,
                                SUM(e.wAmount) AS wAfterOwnAmt
                       FROM     cteAllSpecialIOUTran e WITH ( NOLOCK )
					   WHERE    CONVERT(DATE, ISNULL(e.wCheckOutDateTime,
                                                     e.wCurDateTime)) >= @sStartDateTime
                                AND e.wTranType LIKE '%O%'
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @sIncludeTraceType) > 0
                                        AND e.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @sIncludeTraceType) > 0
                                           AND e.wType = 'Y'
                                         )
                                    )
                                AND CONVERT(DATE, ISNULL(e.wCheckOutDateTime,
                                                         e.wCurDateTime)) > e.wLastSettleDate
                       GROUP BY e.wTranType ,
                                e.wType ,
                                e.wRefNo ,
                                e.wAgentCodeIn ,
                                e.wSettleCurrCode
                     ),
                TmpBFBal_IOU
                  AS (
		-- IOU
                       SELECT   iou.wRefNo
                       FROM     cteAllIOUTran iou
                                INNER JOIN RollsMary.dbo.mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
                                INNER JOIN TmpIOUAfterOwnList ir ON ir.wTranType = iou.wTranType
                                                              AND ir.wRefNo = iou.wRefNo
                                                              AND ir.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND ir.wIOUType = 'IOU'
                       WHERE    iou.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                      FROM    #sTmpLevelList )
                                AND iou.wTranType IN ( 'SR', 'IR', 'CIR','PR' )
                                AND ( iou.wTranType IN ( 'IR', 'CIR' )
                                      OR ( iou.wTranType IN ( 'SR' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @sShow2ndShareIOU = 'Y'
                                    )
			
                                AND CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,
                                                         iou.wCurDateTime)) < @sStartDateTime
                                AND ( ( PATINDEX('%|IOU|%', @sIncludeTraceType) > 0
                                        AND iou.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @sIncludeTraceType) > 0
                                           AND iou.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND iou.wAgentCodeIn = @sAgentCodeIn
                                                 )
                                                 OR @sSHRInterfaceOn = 'Y'
                                               )
                                         )
                                    )
                       UNION
                       SELECT   iou.wRefNo
                       FROM     cteAllSpecialIOUTran iou WITH ( NOLOCK )
                                INNER JOIN RollsMary.dbo.mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
                                INNER JOIN TmpIOUAfterOwnList ir ON ir.wTranType = iou.wTranType
                                                              AND ir.wRefNo = iou.wRefNo
                                                              AND ir.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND ir.wIOUType = 'IOU'
                       WHERE    iou.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                      FROM    #sTmpLevelList )
                                AND iou.wTranType IN ( 'SR', 'IR', 'CIR' )
                                AND ( iou.wTranType IN ( 'IR', 'CIR' )
                                      OR ( iou.wTranType IN ( 'SR' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @sShow2ndShareIOU = 'Y'
                                    )
			
                                AND CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,
                                                         iou.wCurDateTime)) < @sStartDateTime
                                AND ( ( PATINDEX('%|IOU|%', @sIncludeTraceType) > 0
                                        AND iou.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @sIncludeTraceType) > 0
                                           AND iou.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND iou.wAgentCodeIn = @sAgentCodeIn
                                                 )
                                                 OR @sSHRInterfaceOn = 'Y'
                                               )
                                         )
                                    )
                     )
            SELECT  @sBFIOUBalace = @sBFIOUBalace
                    + ( ISNULL(SUM(wAfterOwnAmtHKD), 0) * -1 )
            FROM    TmpIOUAfterOwnList
            WHERE   wRefNo IN ( SELECT  tirl.wRefNo
                                FROM    TmpBFBal_IOU tirl )
		
		--Get Currency Rate------------------------------------------------------
		CREATE TABLE #tmpCurrRate
		(
			wCurrCode VARCHAR(3)
			,wCName NVARCHAR(30)
			,wEName VARCHAR(30)
			,wFxRate DECIMAL(18,6)
			,wFxRateDivide DECIMAL(18,6)
			,wFxRate_Mth DECIMAL(18,6)
			,wFxRateDivide_Mth DECIMAL(18,6)
			,wToCurrCode VARCHAR(3)
			,wCurrCodeAvailable CHAR(1)
		)

		INSERT INTO #tmpCurrRate        
		SELECT * FROM RollsMary.[dbo].[fnGetCurrList_All]('HKD', '', '', '')
		--------------------------------------------------------------------------

        ;WITH    cteAllIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wIOUType, wAgentCodeIn, wCustomerRid,
				wRefNo, wCurrCode, wAmount, wAmountHKD, wCageTotal, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo , eit.wFxRate, eit.wRateType
				FROM Rollsmary.dbo.eIOUTran AS eit WITH ( NOLOCK )
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wIOUType, wAgentCodeIn, wCustomerRid,
				wRefNo, wCurrCode, wAmount, wAmountHKD, wCageTotal, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo , vit.wFxRate,vit.wRateType
				FROM Rollsmary.arch.vwIOUTran AS vit WITH ( NOLOCK ) WHERE @sUseArcheIOUTran = 'Y'
			 ), cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wType, wAgentCodeIn, wCustomerRid,
				wRefNo, wSettleCurrCode, wAmount, wAmountHKD, wBetLocation, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo, wSite, esit.wFxRate,esit.wRateType,esit.wCurrCode
				FROM Rollsmary.dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wType, wAgentCodeIn, wCustomerRid,
				wRefNo, wSettleCurrCode, wAmount, wAmountHKD, wBetLocation, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo, wSite , vsit.wFxRate,vsit.wRateType,vsit.wCurrCode
				FROM Rollsmary.arch.vwSpecialIOUTran AS vsit WHERE @sUseArcheSpecialIOUTran = 'Y'
			 ),
		 TmpAllIOU
                  AS (
		-- IOU
                       SELECT   e.wCompNo ,
								e.wCageCodeIn,
                                ISNULL(e.wCheckOutDateTime, e.wCurDateTime) AS wCurDateTime ,
                                e.wTranType ,
                                ( CASE WHEN e.wTranType IN ( 'IO', 'IR' )
                                       THEN 'IOU'
                                       WHEN e.wTranType IN ( 'SO', 'SR' )
                                       THEN N'股本'
                                       WHEN e.wTranType IN ( 'CIO', 'CIR' )
                                       THEN N'公U'
                                       ELSE ''
                                  END ) AS wIOUTypeDesc ,
                                ( CASE WHEN e.wTranType LIKE '%R%' THEN N'還'
                                       ELSE N'借'
                                  END ) AS wTypeDesc ,
                                e.wAgentCodeIn ,
                                e.wCustomerRid ,
                                e.wRefNo ,
                                e.wCurrCode ,
                                e.wAmount ,
                                e.wAmount * CASE WHEN e.wRateType = 'D' THEN (1/curr.wFxRate) ELSE e.wFxRate END AS wAmountHKD ,
                                '' AS wSiteDesc ,
                                e.wRemark ,
                                e.wUpdBy ,
                                e.wCageTotal ,
                                e.wGroupTotal ,
                                e.wGroupAllTotal ,
                                e.wIsVoid ,
                                e.wVoidRid ,
                                e.wSettleCompNo,
								ich.wIsCertification,
								CASE WHEN ich.wIsUpdate = 'Y' THEN ich.wCustomerCName ELSE '' END AS wPlaceCustCName
                       FROM     cteAllIOUTran e
                                INNER JOIN Rollsmary.dbo.mAgent ag2 WITH ( NOLOCK ) 
								ON ag2.wAgentCodeIn = e.wAgentCodeIn
								INNER JOIN #tmpCurrRate curr
								ON curr.wToCurrCode = e.wCurrCode
								LEFT JOIN Rollsmary.dbo.eIOUNewCreditDayUpdateHistory ich
								ON ich.wIOURefNo = e.wRefNo AND wIOURefTable = 'eIOUTran'
                       WHERE    CONVERT(DATE, ISNULL(e.wCheckOutDateTime,
                                                     e.wCurDateTime)) >= @sStartDateTime
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND ( e.wTranType IN ( 'IO', 'CIO', 'IR',
                                                       'CIR' )
                                      OR ( e.wTranType IN ( 'SO', 'SR' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @sShow2ndShareIOU = 'Y'
                                    )
                                AND ( ( PATINDEX('%|IOU|%', @sIncludeTraceType) > 0
                                        AND e.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @sIncludeTraceType) > 0
                                           AND e.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND e.wAgentCodeIn = @sAgentCodeIn
                                                 )
                                                 OR @sSHRInterfaceOn = 'Y'
                                               )
                                         )
                                    )
                       UNION ALL
		
		-- 營運, 海外
                       SELECT   s.wCompNo , s.wCageCodeIn,
                                ISNULL(s.wCheckOutDateTime, s.wCurDateTime) AS wCurDateTime ,
                                s.wTranType ,
                                ( CASE WHEN s.wType = 'Y' THEN N'營運'
                                       WHEN s.wType = 'F' THEN N'海外'
                                       WHEN s.wType = 'C' THEN N'現金'
                                       ELSE ''
                                  END ) AS wIOUTypeDesc ,
                                ( CASE WHEN wTranType LIKE '%R%' THEN N'還'
                                       ELSE N'借'
                                  END ) AS wTypeDesc ,
                                s.wAgentCodeIn ,
                                s.wCustomerRid ,
                                s.wRefNo ,
                                s.wSettleCurrCode AS wCurrCode ,
                                s.wAmount AS wAmount ,
                                s.wAmount * CASE WHEN s.wRateType = 'D' THEN (1/curr.wFxRate) ELSE s.wFxRate END AS wAmountHKD ,
                                ISNULL(( CASE WHEN s.wType = 'F' THEN u.wTitle
                                              ELSE s.wBetLocation
                                         END ), '') AS wSiteDesc ,
                                s.wRemark ,
                                s.wUpdBy ,
                                0 AS wCageTotal ,
                                s.wGroupTotal ,
                                s.wGroupAllTotal ,
                                wIsVoid ,
                                wVoidRid ,
                                wSettleCompNo,
								ich.wIsCertification,
								CASE WHEN ich.wIsUpdate = 'Y' THEN ich.wCustomerCName ELSE '' END AS wPlaceCustCName
					   FROM     cteAllSpecialIOUTran s WITH ( NOLOCK )
                                INNER JOIN Rollsmary.dbo.mAgent ag2 WITH ( NOLOCK ) 
								ON ag2.wAgentCodeIn = s.wAgentCodeIn
								INNER JOIN #tmpCurrRate curr
								ON curr.wToCurrCode = s.wCurrCode
								LEFT JOIN Rollsmary.dbo.eIOUNewCreditDayUpdateHistory ich
									ON ich.wIOURefNo = s.wRefNo AND wIOURefTable = 'eSpecialIOUTran'
								AND curr.wToCurrCode = s.wCurrCode
                                LEFT JOIN ( SELECT  wType ,
                                                    wCode ,
                                                    wTitle
                                            FROM    Rollsmary.dbo.mLookUp WITH ( NOLOCK )
                                            WHERE   wType IN ('IOUSITE','F_GAMESITE')
                                          ) u ON u.wCode = s.wSite
                       WHERE    CONVERT(DATE, s.wCurDateTime) >= @sStartDateTime
                                AND s.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND ( s.wTranType IN ( 'IO', 'CIO', 'IR',
                                                       'CIR' )
                                      OR ( s.wTranType IN ( 'SO', 'TSO', 'SR',
                                                            'TSR', 'CWO',
                                                            'CWR' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @sShow2ndShareIOU = 'Y'
                                    )
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @sIncludeTraceType) > 0
                                        AND s.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @sIncludeTraceType) > 0
                                           AND s.wType = 'Y'
                                         )
                                    )
                     )
            INSERT  INTO #sTmpIOUList
                    SELECT  f.wCompNo , f.wCageCodeIn,
                            f.wCurDateTime ,
                            f.wTranType ,
                            f.wIOUTypeDesc ,
                            f.wTypeDesc ,
                            f.wAgentCodeIn ,
                            f.wCustomerRid ,
                            f.wRefNo ,
                            f.wCurrCode ,
                            Amount = CONVERT(NUMERIC(18, 4), f.wAmount) ,
                            AmountHKD = CONVERT(NUMERIC(18, 4), f.wAmountHKD) ,
                            f.wSiteDesc ,
                            f.wRemark ,
                            f.wUpdBy ,
                            f.wCageTotal ,
                            f.wGroupTotal ,
                            f.wGroupAllTotal ,
                            f.wIsVoid ,
                            f.wVoidRid ,
                            f.wSettleCompNo ,
                            c.wCName AS wCompCName ,
							--cg.wCName AS wCageCName,
                            a.wAgentCode_Display ,
                            a.wCName AS wAgentCName ,
                            cust.wCustCName ,
							isnull(f.wIsCertification, 'N') AS wIsCertification,
							f.wPlaceCustCName,
                            u.wCName AS wUserCName ,
                            0 AS wGroupAllTotal_Real
							
                    FROM    TmpAllIOU f
                            LEFT JOIN RollsMary.dbo.mCompany c WITH ( NOLOCK ) ON c.wCompNo = f.wCompNo
							LEFT JOIN RollsMary.dbo.mCage cg WITH ( NOLOCK ) ON cg.wCageCodeIn = f.wCageCodeIn
                            LEFT JOIN RollsMary.dbo.mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = f.wAgentCodeIn
                            LEFT JOIN RollsMary.dbo.mUsr u WITH ( NOLOCK ) ON u.RowID = f.wUpdBy
                            LEFT JOIN RollsMary.dbo.mCustomer cust WITH ( NOLOCK ) ON cust.RowID = f.wCustomerRid
					WHERE
						(@sCustName = '' OR cust.wCustCName = @sCustName) -- added on 20/11/2020
                    ORDER BY CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @sSort) = 1
                                  THEN wCurDateTime
                             END DESC ,
                            CASE WHEN CHARINDEX('|wCurDateTime|', @sSort) = 1
                                 THEN wCurDateTime
                            END ,
                            CASE WHEN CHARINDEX('|wCompCName_DESC|', @sSort) = 1
                                 THEN c.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCompCName|', @sSort) = 1
                                 THEN c.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCurrCode_DESC|', @sSort) = 1
                                 THEN f.wCurrCode
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCurrCode|', @sSort) = 1
                                 THEN f.wCurrCode
                            END ,
                            CASE WHEN CHARINDEX('|wTranType_DESC|', @sSort) = 1
                                 THEN wTranType
                            END DESC ,
                            CASE WHEN CHARINDEX('|wTranType|', @sSort) = 1
                                 THEN wTranType
                            END ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc_DESC|', @sSort) = 1
                                 THEN wIOUTypeDesc
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc|', @sSort) = 1
                                 THEN wIOUTypeDesc
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCName_DESC|', @sSort) = 1
                                 THEN a.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @sSort) = 1
                                 THEN a.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCustCName_DESC|', @sSort) = 1
                                 THEN cust.wCustCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCustCName|', @sSort) = 1
                                 THEN cust.wCustCName
                            END ,
                            CASE WHEN CHARINDEX('|wAmountHKD_DESC|', @sSort) = 1
                                 THEN wAmountHKD
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmountHKD|', @sSort) = 1
                                 THEN wAmountHKD
                            END ,
                            CASE WHEN CHARINDEX('|wAmount_DESC|', @sSort) = 1
                                 THEN wAmount
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmount|', @sSort) = 1
                                 THEN wAmount
                            END,
							CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @sSort) > 1
                                  THEN wCurDateTime
                             END DESC ,
                            CASE WHEN CHARINDEX('|wCurDateTime|', @sSort) > 1
                                 THEN wCurDateTime
                            END ,
                            CASE WHEN CHARINDEX('|wCompCName_DESC|', @sSort) > 1
                                 THEN c.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCompCName|', @sSort) > 1
                                 THEN c.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCurrCode_DESC|', @sSort) > 1
                                 THEN f.wCurrCode
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCurrCode|', @sSort) > 1
                                 THEN f.wCurrCode
                            END ,
                            CASE WHEN CHARINDEX('|wTranType_DESC|', @sSort) > 1
                                 THEN wTranType
                            END DESC ,
                            CASE WHEN CHARINDEX('|wTranType|', @sSort) > 1
                                 THEN wTranType
                            END ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc_DESC|', @sSort) > 1
                                 THEN wIOUTypeDesc
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc|', @sSort) > 1
                                 THEN wIOUTypeDesc
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCName_DESC|', @sSort) > 1
                                 THEN a.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @sSort) > 1
                                 THEN a.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCustCName_DESC|', @sSort) > 1
                                 THEN cust.wCustCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCustCName|', @sSort) > 1
                                 THEN cust.wCustCName
                            END ,
                            CASE WHEN CHARINDEX('|wAmountHKD_DESC|', @sSort) > 1
                                 THEN wAmountHKD
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmountHKD|', @sSort) > 1
                                 THEN wAmountHKD
                            END ,
                            CASE WHEN CHARINDEX('|wAmount_DESC|', @sSort) > 1
                                 THEN wAmount
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmount|', @sSort) > 1
                                 THEN wAmount
                            END
            OPTION  ( RECOMPILE )												
           
		

	------------------------------------------------------------------------------------------
	-- Calculate wGroupAllTotal_Real From @sBFIOUBalace
        DECLARE @sUpdRowID BIGINT ,
            @sGroupAllTotal_Real NUMERIC(18, 6) ,
            @sAmount NUMERIC(18, 6)

        SET @sGroupAllTotal_Real = @sBFIOUBalace;

	
	---
        DECLARE curTran CURSOR
        FOR
            SELECT  RowID ,
                    ( AmountHKD * ( CASE WHEN TranType LIKE '%R%' THEN -1
                                          ELSE 1
                                     END ) ) AS Amount
            FROM    #sTmpIOUList
            ORDER BY RowID DESC

        OPEN curTran

        FETCH NEXT
	FROM curTran
	INTO @sUpdRowID, @sAmount

        WHILE @@FETCH_STATUS = 0
            BEGIN
		---
                SET @sGroupAllTotal_Real = @sGroupAllTotal_Real + @sAmount;
				
                UPDATE  #sTmpIOUList
                SET     GroupAllTotal_Real = @sGroupAllTotal_Real
                WHERE   RowID = @sUpdRowID;

		---
                FETCH NEXT
		FROM curTran
		INTO @sUpdRowID, @sAmount
            END

        CLOSE curTran

        DEALLOCATE curTran

		-- 
		;WITH cteRefNo AS (
			SELECT
			sr.RefNo
			FROM #sTmpIOUList AS sr 
		), ctePitTranRealCustNameRaw AS (
			SELECT DISTINCT
			ertdi.wIOURefNo AS IOURefNo,
			c.CustName AS PitTranRealCustCName
			FROM cteRefNo sr
			INNER JOIN RollsMary.dbo.eRollTranDtlIOU AS ertdi
				ON ertdi.wIOURefNo = sr.RefNo
			INNER JOIN Rollsmary.dbo.eRollTranDtl ertd
				ON ertd.RowID = ertdi.wReferRID
			INNER JOIN dbo.PitTran pt
				ON pt.RollTranNo = ertd.wTranNo AND pt.RollTranSection = ertd.wSection
			INNER JOIN dbo.PitTranCust ptc
				ON ptc.PitTranRID = pt.RowID
			INNER JOIN dbo.Customer AS c
				ON c.RowID = ptc.ReferRID
			WHERE 
			ptc.CustType = 'CUST' 
			AND ptc.IsCust = 'Y'
			AND pt.RecStatus <> 'D'
		
		)
		INSERT INTO #sPitTranRealCustCNames
		(
			IOURefNo,
			PitTranRealCustCName
		)
		SELECT
		IOURefNo,
		STRING_AGG(PitTranRealCustCName, N', ') AS PitTranRealCustCName
		FROM ctePitTranRealCustNameRaw AS cptrccnr
		GROUP BY cptrccnr.IOURefNo



	
        ;WITH cteResult AS (
			SELECT
			cd.RowID,
			CompNo,
			CageCodeIn,
			AgentCodeIn,
            CurDateTime AS CrtTimestamp, --記錄時間
			ISNULL(CompCName, '') AS CompCName,--公司
			ISNULL(RefNo, '') AS RefNo, --單號碼
			IOUTypeDesc, --類型
			TypeDesc,
			ISNULL(AgentCName, '') AS AgentCName, --戶口姓名
			ISNULL(CustCName, '') AS CustCName, --借款人
			AmountHKD, --HKD金額
			GroupAllTotal_Real AS GroupAllTotalReal, -- 折萛為港幣已簽貸款
			CurrCode, --貨幣
            Amount,--金額
			ISNULL(UpdByCName, '') AS UpdByCName, --經手人
			ISNULL(cd.Remark, '') AS Remark, --備註
			UpdBy,
			ISNULL(PitTranRealCustCName, N'') AS PitTranRealCustCName -- add on 05/08/2021 OP#43347
            FROM #sTmpIOUList cd
			LEFT JOIN #sPitTranRealCustCNames AS sptrccn -- add on 05/08/2021 OP#43347
				ON sptrccn.IOURefNo = cd.RefNo 

		), cteCnt  AS ( 
			SELECT 
			COUNT(cd.RowID) AS wRecordCount
			FROM     #sTmpIOUList cd
        )
        SELECT  
        cd.CompNo,
        cd.CageCodeIn,
        cd.AgentCodeIn,
        cd.CrtTimestamp,
        cd.CompCName,
        cd.RefNo,
        cd.IOUTypeDesc,
        cd.TypeDesc,
        cd.AgentCName,
        cd.CustCName,
        cd.AmountHKD,
        cd.GroupAllTotalReal,
        cd.CurrCode,
        cd.Amount,
        cd.UpdByCName,
        cd.Remark,
        cd.UpdBy,
        cd.PitTranRealCustCName,
        cc.wRecordCount AS RecordCount         
        FROM    cteResult cd,
                cteCnt cc
        ORDER BY cd.RowID
                OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS

		FETCH NEXT @sPageSize ROWS ONLY;

        IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
            DROP TABLE #sTmpLevelList

        IF OBJECT_ID('tempdb..#sTmpIOUList') IS NOT NULL
            DROP TABLE #sTmpIOUList
		IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate
		-- add on 05/08/2021 OP#43347
		IF OBJECT_ID('tempdb..#sPitTranRealCustCNames') IS NOT NULL
			DROP TABLE #sPitTranRealCustCNames;



 END



GO
