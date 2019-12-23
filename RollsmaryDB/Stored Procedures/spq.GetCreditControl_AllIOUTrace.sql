SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_AllIOUTrace]
    (
      -- Remark: this sp include IOU, 營運, 海外 Transcation flow (借 and 還)
	/*		
		exec spqGetAgentSummary_AllIOUTrace '2100030038', '', 'N', null, '|IOU||CIOU|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'Y', null, '|Y|'		-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'N', null, '|IOU||CIOU||F||Y|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'N', '10/22/2013', '|F|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010600', '', 'Y', '01/01/2013', '|Y|'	-- ZX1	
		exec [spq].[GetAgentSummary_AllIOUTrace] @pAgentCodeIn='1000010180',@pDnAgentCodeIn='',@pShow2ndShareIOU='Y',@pStartDateTime=NULL,@pIncludeTraceType='|IOU||CIOU|'
		exec [dbo].[spqGetAgentSummary_AllIOUTrace] @pAgentCodeIn='1600032087',@pDnAgentCodeIn='',@pShow2ndShareIOU='Y',@pStartDateTime=NULL,@pIncludeTraceType='|IOU||CIOU|'
	*/@pAgentCodeIn AS VARCHAR(14) ,
      @pDnAgentCodeIn AS VARCHAR(14) ,
      @pShow2ndShareIOU AS VARCHAR(1) ,
      @pStartDateTime DATETIME = NULL ,--- if StartDateTime is null, then get approximately 50
      @pIncludeTraceType AS VARCHAR(30) ,
      @pSort VARCHAR(200) ,
      @pPageNum AS INT ,
      @pPageSize AS INT
	)
	--exec [spq].[GetCreditControl_AllIOUTrace]  '1000010180','','N','20180104','|IOU||CIOU||Y||F|','',1,20
AS
    BEGIN
        SET NOCOUNT ON

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pStartDateTime, '1900-01-01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheIOUTran VARCHAR(1),
				@sUseArcheSpecialIOUTran VARCHAR(1);
		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@pStartDateTime, '1900-01-01') ;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheIOUTran OUTPUT;

		SET @sTable = 'eSpecialIOUTran';		
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSpecialIOUTran OUTPUT;
							
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = ''
                          THEN '|wCurDateTime_DESC|'
                          ELSE @pSort
                     END
        SET @pPageSize = ISNULL(@pPageSize, 0);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        IF @pPageSize <= 0
            SET @pPageSize = 0;

        CREATE TABLE #sTmpLevelList
            (
              wAgentCodeIn VARCHAR(14) ,
              wLvlAgentCodeIn VARCHAR(14) ,
              wShareLevel INT UNIQUE CLUSTERED ( wAgentCodeIn )
            )

        CREATE TABLE #sTmpIOUList
            (
              RowID INT IDENTITY(1, 1) ,
              wCompNo INT ,
			  wCageCodeIn varchar(14),
              wCurDateTime DATETIME ,
              wTranType VARCHAR(5) ,
              wIOUTypeDesc NVARCHAR(10) ,
              wTypeDesc NVARCHAR(5) ,
              wAgentCodeIn VARCHAR(14) ,
              wCustomerRid BIGINT ,
              wRefNo VARCHAR(15) ,
              wCurrCode VARCHAR(3) ,
              wAmount NUMERIC(18, 4) DEFAULT 0 ,
              wAmountHKD NUMERIC(18, 4) DEFAULT 0 ,
              wSiteDesc NVARCHAR(20) ,
              wRemark NVARCHAR(500) ,
              wUpdBy BIGINT ,
              wCageTotal NUMERIC(18, 4) DEFAULT 0 ,
              wGroupTotal NUMERIC(18, 4) DEFAULT 0 ,
              wGroupAllTotal NUMERIC(18, 4) DEFAULT 0 ,
              wIsVoid VARCHAR(1) ,
              wVoidRid BIGINT ,
              wSettleCompNo INT ,
              wCompCName NVARCHAR(30) ,
              wAgentCode_Display NVARCHAR(30) ,
              wAgentCName NVARCHAR(50) ,
              wCustCName NVARCHAR(30) ,
			  wIsCertification CHAR(1),
			  wPlaceCustCName NVARCHAR(50),
              wUserCName NVARCHAR(30) ,
              wGroupAllTotal_Real NUMERIC(18, 4) DEFAULT 0,
			  
            )

	/* for edmx 
	declare @vTmpIOUList Table (
		RowID int identity(1,1),
		wCompNo int,
		wCurDateTime datetime,
		wTranType NVARCHAR(5),
		wIOUTypeDesc NVARCHAR(10),
		wTypeDesc NVARCHAR(5),
		wAgentCodeIn varchar(14),
		wCustomerRid bigint,
		wRefNo NVARCHAR(15), 
		wCurrCode VARCHAR(3),
		wAmount numeric(18, 4) default 0,
		wAmountHKD numeric(18, 4) default 0,
		wSiteDesc NVARCHAR(20),
		wRemark NVARCHAR(500),
		wUpdBy bigint,
		wCageTotal numeric(18, 4) default 0,
		wGroupTotal numeric(18, 4) default 0,
		wGroupAllTotal numeric(18, 4) default 0,		
		wIsVoid varchar(1),
		wVoidRid bigint, 
		wSettleCompNo int,		
		wCompCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(50),
		wCustCName NVARCHAR(30),
		wIsCertification	CHAR(1),
		wPlaceCustCName	NVARCHAR(50),
		wUserCName NVARCHAR(30),
		wGroupAllTotal_Real numeric(18, 4) default 0,
		wRecordCount int
    )
	select * from @vTmpIOUList;return;
	--*/
	--------------------------------------------------------------------------------------------------------------------------------
        DECLARE @sDefaultMainCompNo INT
		DECLARE @sDefaultMainCageCodeIn varchar(14)
        DECLARE @sYearMth VARCHAR(6) ,
            @sStartDateTime DATETIME
        DECLARE @sRequestAgentShareLevel INT
        DECLARE @sBFIOUBalace NUMERIC(18, 6)
        DECLARE @sIncludeSpecialTran VARCHAR(1)
        DECLARE @sAgentLevel INT
		DECLARE @sPlaceCustCName NVARCHAR(500)
	--Add for Coding #814 SHR mode not correct
	-- SHR_MODE ---------------------------------------------------------------- 
        DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'

        IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
            BEGIN
                SET @sSHRInterfaceOn = 'Y';
            END
        ELSE
            BEGIN
                SET @sSHRInterfaceOn = 'N';
            END

	----------------------------------------------------------------------------
	---
        SET @sIncludeSpecialTran = 'Y';
        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '')

		Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'

        SELECT  @sYearMth = wYear + wMonth
        FROM    mSettlePeriod s
                INNER JOIN ( SELECT wDate
                             FROM   eCompShift
                             WHERE  wCompNo = @sDefaultMainCompNo
									AND wCageCodeIn = @sDefaultMainCageCodeIn
                                    AND wComplete = 0
                           ) f ON f.wDate BETWEEN s.wStartDate AND s.wEndDate
                                  AND s.wCompNo = @sDefaultMainCompNo
								  AND s.wCageCodeIn = @sDefaultMainCageCodeIn

        SELECT  @sRequestAgentShareLevel = wShareLevel
        FROM    mAgent
        WHERE   wAgentCodeIn = @pAgentCodeIn

	-- if ShareLevel is null, means the agentlevel is 1, then include ALL IOU (include 2nd ShareIOU)
        IF ( @sRequestAgentShareLevel IS NULL )
            BEGIN
                SET @pShow2ndShareIOU = 'Y'
            END

	-- AgentLevel of @pAgentCodeIn
        SELECT  @sAgentLevel = wAgentLevel
        FROM    mAgent
        WHERE   wAgentCodeIn = @pAgentCodeIn

	---- Get all Agent
	--Insert into #sTmpLevelList
	--	SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', @pDnAgentCodeIn, @pAgentCodeIn, 0, 'N')
	------------------------------------------------------------------------------------------------------------------------------------
	--Add for Coding #814 SHR mode not correct
	--ADD SHR　mode
        IF @sSHRInterfaceOn = 'N'
            BEGIN
                INSERT  INTO #sTmpLevelList
                        SELECT  wAgentCodeIn ,
                                wLvlAgentCodeIn ,
                                wShareLevel
                        FROM    dbo.fnGetLevelListWithFilter(NULL, @sYearMth,
                                                             'N', 'N',
                                                             @pDnAgentCodeIn,
                                                             @pAgentCodeIn, 0,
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
                        FROM    dbo.fnGetLevelListWithFilter(NULL, @sYearMth,
                                                             'N', 'N', '',
                                                             @pAgentCodeIn,
                                                             '0', 'Y')
                        GROUP BY wAgentCodeIn ,
                                wLvlAgentCodeIn ,
                                wShareLevel

                PRINT @sSHRInterfaceOn
            END

	--Select * from #sTmpLevelList;return;
	--------------------------------------------------------------------------------------------------------------------------------
	-- if @pStartDateTime is null, then get approximately 50 record (if filter 2nd-ShareIOU)
        IF ( @pStartDateTime IS NULL )
            BEGIN
		--	;

  --              WITH    TmpAllIOUDateTime
  --                        AS (
		--	-- IOU
  --                             SELECT TOP 50
  --                                      wCurDateTime = ISNULL(e.wCheckOutDateTime,
  --                                                            e.wCurDateTime)
  --                             FROM     eIOUTran e WITH ( NOLOCK )
  --                                      INNER JOIN mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = e.wAgentCodeIn
  --                             WHERE    e.wAgentCodeIn IN ( SELECT
  --                                                            wAgentCodeIn
  --                                                          FROM
  --                                                            #sTmpLevelList )
  --                                      AND ( e.wTranType IN ( 'IO', 'CIO',
  --                                                            'IR', 'CIR' )
  --                                            OR ( e.wTranType IN ( 'SO', 'SR' )
  --                                                 AND ag2.wShareLevel = @sRequestAgentShareLevel
  --                                               )
  --                                            OR @pShow2ndShareIOU = 'Y'
  --                                          )
  --                                      AND ( ( PATINDEX('%|IOU|%',
  --                                                       @pIncludeTraceType) > 0
  --                                              AND e.wIOUType = 'IOU'
  --                                            )
  --                                            OR ( PATINDEX('%|CIOU|%',
  --                                                          @pIncludeTraceType) > 0
  --                                                 AND e.wIOUType = 'CH'
  --                                                 AND ( ( @sSHRInterfaceOn = 'N'
  --                                                         AND e.wAgentCodeIn = @pAgentCodeIn
  --                                                       )
  --                                                       OR @sSHRInterfaceOn = 'Y'
  --                                                     )
  --                                               )
  --                                          )
  --                             ORDER BY wCurDateTime DESC
  --                             UNION ALL
			
		--	-- 營運, 海外
  --                             SELECT TOP 50
  --                                      e.wCurDateTime
  --                             FROM     eSpecialIOUTran e WITH ( NOLOCK )
  --                                      INNER JOIN mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = e.wAgentCodeIn
  --                             WHERE    e.wAgentCodeIn IN ( SELECT
  --                                                            wAgentCodeIn
  --                                                          FROM
  --                                                            #sTmpLevelList )
  --                                      AND ( e.wTranType IN ( 'IO', 'CIO',
  --                                                            'IR', 'CIR' )
  --                                            OR ( e.wTranType IN ( 'SO', 'SR',
  --                                                            'TSO', 'TSR',
  --                                                            'CWO', 'CWR' )
  --                                                 AND ag2.wShareLevel = @sRequestAgentShareLevel
  --                                               )
  --                                            OR @pShow2ndShareIOU = 'Y'
  --                                          )
  --                                      AND @sIncludeSpecialTran = 'Y'
  --                                      AND ( ( PATINDEX('%|F|%',
  --                                                       @pIncludeTraceType) > 0
  --                                              AND e.wType = 'F'
  --                                            )
  --                                            OR ( PATINDEX('%|Y|%',
  --                                                          @pIncludeTraceType) > 0
  --                                                 AND e.wType = 'Y'
  --                                               )
  --                                          )
  --                             ORDER BY wCurDateTime DESC
  --                           )
  --                  --Select wCurDateTime From TmpAllIOUDateTime Order by wCurDatetime desc
		--SELECT TOP 50
              SET  @pStartDateTime = DATEADD(YEAR,-2,dbo.fnUTC8Now())
        --FROM    TmpAllIOUDateTime
        --GROUP BY wCurDateTime
        --ORDER BY wCurDateTime DESC
            END
			--Select @pStartDateTime;return;
			--------------------------------------------------------------------------------------------------------------------------------		
			--- Get B/F Balance of IOU
			;

        WITH    cteAllIOUTran AS (
				SELECT RowID, wTranType, wIOUType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wCheckOutDateTime
				FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
				UNION ALL
				SELECT RowID, wTranType, wIOUType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wCheckOutDateTime  
				FROM arch.vwIOUTran AS vit WITH ( NOLOCK ) WHERE @sUseArcheIOUTran = 'Y'
			 ), cteAllSpecialIOUTran AS (
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt 
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt  
				FROM arch.vwSpecialIOUTran AS vsit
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
                       WHERE    CONVERT(DATE, e.wCurDateTime) >= @pStartDateTime
                                AND e.wTranType LIKE '%R%'
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND ( ( PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
                                        AND e.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND e.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND e.wAgentCodeIn = @pAgentCodeIn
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
                       WHERE    CONVERT(DATE, e.wCurDateTime) >= @pStartDateTime
                                AND e.wTranType LIKE '%R%'
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @pIncludeTraceType) > 0
                                        AND e.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @pIncludeTraceType) > 0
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
                                INNER JOIN mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
                                LEFT JOIN TmpIOUAfterRtnList ir ON ir.wTranType = iou.wTranType
                                                              AND ir.wRefNo = iou.wRefNo
                                                              AND ir.wAgentCodeIn = iou.wAgentCodeIn
                                                              AND ir.wIOUType = 'IOU'
                       WHERE    iou.wAgentCodeIn IN ( SELECT  wAgentCodeIn
                                                      FROM    #sTmpLevelList )
                                AND iou.wTranType IN ( 'SO', 'IO', 'CIO','PO' )
                                AND ( iou.wTranType IN ( 'IO', 'CIO' )
                                      OR ( iou.wTranType IN ( 'SO' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @pShow2ndShareIOU = 'Y'
                                    )
                                AND ( iou.wStatus = 'O'
                                      OR CONVERT(DATE, iou.wLastSettleDate) >= @pStartDateTime
                                    )
                                AND CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,
                                                         iou.wCurDateTime)) < @pStartDateTime
                                AND ( ( PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
                                        AND iou.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND iou.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND iou.wAgentCodeIn = @pAgentCodeIn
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
                                INNER JOIN mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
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
                                      OR CONVERT(DATE, iou.wLastSettleDate) >= @pStartDateTime
                                    )
                                AND CONVERT(DATE, iou.wCurDateTime) < @pStartDateTime
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @pIncludeTraceType) > 0
                                        AND iou.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @pIncludeTraceType) > 0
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
				FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
				UNION ALL
				SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wCurrCode, wCheckOutDateTime, wIOUType  
				FROM arch.vwIOUTran AS vit WITH ( NOLOCK ) WHERE @sUseArcheIOUTran = 'Y'
			 ),
			cteAllSpecialIOUTran AS (
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wSettleCurrCode, wCheckOutDateTime, wIOUType
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wTranType, wType, wRefNo, wAgentCodeIn, wAmount, wAmountHKD, wCurDateTime, wTotSetAmtHKD, wStatus,
				wLastSettleDate, wTotSetAmt, wSettleCurrCode, wCheckOutDateTime, wIOUType 
				FROM arch.vwSpecialIOUTran AS vsit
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
                                                     e.wCurDateTime)) >= @pStartDateTime
                                AND e.wTranType LIKE '%O%'
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND ( ( PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
                                        AND e.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND e.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND e.wAgentCodeIn = @pAgentCodeIn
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
                                                     e.wCurDateTime)) >= @pStartDateTime
                                AND e.wTranType LIKE '%O%'
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @pIncludeTraceType) > 0
                                        AND e.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @pIncludeTraceType) > 0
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
                                INNER JOIN mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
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
                                      OR @pShow2ndShareIOU = 'Y'
                                    )
			--And (iou.wStatus = 'O' or convert(date, CASE WHEN iou.wCheckOutDateTime > iou.wLastSettleDate THEN iou.wCheckOutDateTime ELSE iou.wLastSettleDate END) >= @pStartDateTime)
                                AND CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,
                                                         iou.wCurDateTime)) < @pStartDateTime
                                AND ( ( PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
                                        AND iou.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND iou.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND iou.wAgentCodeIn = @pAgentCodeIn
                                                 )
                                                 OR @sSHRInterfaceOn = 'Y'
                                               )
                                         )
                                    )
                       UNION
                       SELECT   iou.wRefNo
                       FROM     cteAllSpecialIOUTran iou WITH ( NOLOCK )
                                INNER JOIN mAgent ag2 WITH ( NOLOCK ) ON ag2.wAgentCodeIn = iou.wAgentCodeIn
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
                                      OR @pShow2ndShareIOU = 'Y'
                                    )
			--And (iou.wStatus = 'O' or convert(date, CASE WHEN iou.wCheckOutDateTime > iou.wLastSettleDate THEN iou.wCheckOutDateTime ELSE iou.wLastSettleDate END) >= @pStartDateTime)
                                AND CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,
                                                         iou.wCurDateTime)) < @pStartDateTime
                                AND ( ( PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
                                        AND iou.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND iou.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND iou.wAgentCodeIn = @pAgentCodeIn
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
		-----------------------------------------------------------------------------------------------------
		--Select @sBFIOUBalace;return;
		--------------------------------------------------------------------------------------------------------------------------------	
		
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
		--exec [spq].[GetCurrList] '', 'HKD', '', ''
		SELECT * FROM [dbo].[fnGetCurrList_All]('HKD', '', '', '')
		--------------------------------------------------------------------------

        ;WITH    cteAllIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wIOUType, wAgentCodeIn, wCustomerRid,
				wRefNo, wCurrCode, wAmount, wAmountHKD, wCageTotal, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo , eit.wFxRate, eit.wRateType
				FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wIOUType, wAgentCodeIn, wCustomerRid,
				wRefNo, wCurrCode, wAmount, wAmountHKD, wCageTotal, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo , vit.wFxRate,vit.wRateType
				FROM arch.vwIOUTran AS vit WITH ( NOLOCK ) WHERE @sUseArcheIOUTran = 'Y'
			 ), cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wType, wAgentCodeIn, wCustomerRid,
				wRefNo, wSettleCurrCode, wAmount, wAmountHKD, wBetLocation, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo, wSite, esit.wFxRate,esit.wRateType,esit.wCurrCode
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCheckOutDateTime, wCurDateTime, wTranType, wType, wAgentCodeIn, wCustomerRid,
				wRefNo, wSettleCurrCode, wAmount, wAmountHKD, wBetLocation, wRemark, wUpdBy, wGroupTotal, wGroupAllTotal, wIsVoid,
				wVoidRid, wSettleCompNo, wSite , vsit.wFxRate,vsit.wRateType,vsit.wCurrCode
				FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArcheSpecialIOUTran = 'Y'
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
									    WHEN e.wTranType IN ( 'PO', 'PR' )
                                       THEN 'Poker Marker'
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
                                INNER JOIN mAgent ag2 WITH ( NOLOCK ) 
								ON ag2.wAgentCodeIn = e.wAgentCodeIn
								INNER JOIN #tmpCurrRate curr
								ON curr.wCurrCode = 'HKD'
								AND curr.wToCurrCode = e.wCurrCode
								LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory ich
								ON ich.wIOURefNo = e.wRefNo AND wIOURefTable = 'eIOUTran'
                       WHERE    CONVERT(DATE, ISNULL(e.wCheckOutDateTime,
                                                     e.wCurDateTime)) >= @pStartDateTime
                                AND e.wAgentCodeIn IN ( SELECT
                                                              wAgentCodeIn
                                                        FROM  #sTmpLevelList )
                                AND ( e.wTranType IN ( 'IO', 'CIO', 'IR',
                                                       'CIR' )
                                      OR ( e.wTranType IN ( 'SO', 'SR' )
                                           AND ag2.wShareLevel = @sRequestAgentShareLevel
                                         )
                                      OR @pShow2ndShareIOU = 'Y'
                                    )
                                AND ( ( PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
                                        AND e.wIOUType = 'IOU'
                                      )
                                      OR ( PATINDEX('%|CIOU|%',
                                                    @pIncludeTraceType) > 0
                                           AND e.wIOUType = 'CH'
                                           AND ( ( @sSHRInterfaceOn = 'N'
                                                   AND e.wAgentCodeIn = @pAgentCodeIn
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
                                INNER JOIN mAgent ag2 WITH ( NOLOCK ) 
								ON ag2.wAgentCodeIn = s.wAgentCodeIn
								INNER JOIN #tmpCurrRate curr
								ON curr.wCurrCode = 'HKD'
								LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory ich
									ON ich.wIOURefNo = s.wRefNo AND wIOURefTable = 'eSpecialIOUTran'
								AND curr.wToCurrCode = s.wCurrCode
                                LEFT JOIN ( SELECT  wType ,
                                                    wCode ,
                                                    wTitle
                                            FROM    mLookUp WITH ( NOLOCK )
                                            WHERE   wType IN ('IOUSITE','F_GAMESITE')
                                          ) u ON u.wCode = s.wSite
                       WHERE    CONVERT(DATE, s.wCurDateTime) >= @pStartDateTime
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
                                      OR @pShow2ndShareIOU = 'Y'
                                    )
                                AND @sIncludeSpecialTran = 'Y'
                                AND ( ( PATINDEX('%|F|%', @pIncludeTraceType) > 0
                                        AND s.wType = 'F'
                                      )
                                      OR ( PATINDEX('%|Y|%',
                                                    @pIncludeTraceType) > 0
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
                            wAmount = CONVERT(NUMERIC(18, 4), f.wAmount) ,
                            wAmountHKD = CONVERT(NUMERIC(18, 4), f.wAmountHKD) ,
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
                            LEFT JOIN mCompany c WITH ( NOLOCK ) ON c.wCompNo = f.wCompNo
							LEFT JOIN mCage cg WITH ( NOLOCK ) ON cg.wCageCodeIn = f.wCageCodeIn
                            LEFT JOIN mAgent a WITH ( NOLOCK ) ON a.wAgentCodeIn = f.wAgentCodeIn
                            LEFT JOIN mUsr u WITH ( NOLOCK ) ON u.RowID = f.wUpdBy
                            LEFT JOIN mCustomer cust WITH ( NOLOCK ) ON cust.RowID = f.wCustomerRid
                    ORDER BY CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) = 1
                                  THEN wCurDateTime
                             END DESC ,
                            CASE WHEN CHARINDEX('|wCurDateTime|', @pSort) = 1
                                 THEN wCurDateTime
                            END ,
                            CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) = 1
                                 THEN c.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCompCName|', @pSort) = 1
                                 THEN c.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) = 1
                                 THEN f.wCurrCode
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCurrCode|', @pSort) = 1
                                 THEN f.wCurrCode
                            END ,
                            CASE WHEN CHARINDEX('|wTranType_DESC|', @pSort) = 1
                                 THEN wTranType
                            END DESC ,
                            CASE WHEN CHARINDEX('|wTranType|', @pSort) = 1
                                 THEN wTranType
                            END ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc_DESC|', @pSort) = 1
                                 THEN wIOUTypeDesc
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc|', @pSort) = 1
                                 THEN wIOUTypeDesc
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCName_DESC|', @pSort) = 1
                                 THEN a.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @pSort) = 1
                                 THEN a.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCustCName_DESC|', @pSort) = 1
                                 THEN cust.wCustCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCustCName|', @pSort) = 1
                                 THEN cust.wCustCName
                            END ,
                            CASE WHEN CHARINDEX('|wAmountHKD_DESC|', @pSort) = 1
                                 THEN wAmountHKD
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmountHKD|', @pSort) = 1
                                 THEN wAmountHKD
                            END ,
                            CASE WHEN CHARINDEX('|wAmount_DESC|', @pSort) = 1
                                 THEN wAmount
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmount|', @pSort) = 1
                                 THEN wAmount
                            END,
							CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) > 1
                                  THEN wCurDateTime
                             END DESC ,
                            CASE WHEN CHARINDEX('|wCurDateTime|', @pSort) > 1
                                 THEN wCurDateTime
                            END ,
                            CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) > 1
                                 THEN c.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCompCName|', @pSort) > 1
                                 THEN c.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) > 1
                                 THEN f.wCurrCode
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCurrCode|', @pSort) > 1
                                 THEN f.wCurrCode
                            END ,
                            CASE WHEN CHARINDEX('|wTranType_DESC|', @pSort) > 1
                                 THEN wTranType
                            END DESC ,
                            CASE WHEN CHARINDEX('|wTranType|', @pSort) > 1
                                 THEN wTranType
                            END ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc_DESC|', @pSort) > 1
                                 THEN wIOUTypeDesc
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUTypeDesc|', @pSort) > 1
                                 THEN wIOUTypeDesc
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCName_DESC|', @pSort) > 1
                                 THEN a.wCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @pSort) > 1
                                 THEN a.wCName
                            END ,
                            CASE WHEN CHARINDEX('|wCustCName_DESC|', @pSort) > 1
                                 THEN cust.wCustCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wCustCName|', @pSort) > 1
                                 THEN cust.wCustCName
                            END ,
                            CASE WHEN CHARINDEX('|wAmountHKD_DESC|', @pSort) > 1
                                 THEN wAmountHKD
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmountHKD|', @pSort) > 1
                                 THEN wAmountHKD
                            END ,
                            CASE WHEN CHARINDEX('|wAmount_DESC|', @pSort) > 1
                                 THEN wAmount
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAmount|', @pSort) > 1
                                 THEN wAmount
                            END
            OPTION  ( RECOMPILE )												
                    --ORDER BY wCurDateTime DESC

		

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
                    ( wAmountHKD * ( CASE WHEN wTranType LIKE '%R%' THEN -1
                                          ELSE 1
                                     END ) ) AS wAmount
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
                SET     wGroupAllTotal_Real = @sGroupAllTotal_Real
                WHERE   RowID = @sUpdRowID;

		---
                FETCH NEXT
		FROM curTran
		INTO @sUpdRowID, @sAmount
            END

        CLOSE curTran

        DEALLOCATE curTran

	------------------------------------------------------------------------------------------
	--Select @sBFIOUBalace, @pStartDateTime, @pShow2ndShareIOU;
	--SELECT *
	--FROM #sTmpIOUList

	;
        WITH    cteCnt
                  AS ( SELECT   COUNT(cd.RowID) AS wRecordCount
                       FROM     #sTmpIOUList cd
                     )
            SELECT  *
            FROM    #sTmpIOUList cd ,
                    cteCnt cc
            ORDER BY cd.RowID
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;

	--Select *
	--			From eIOUTran e
	--			inner join #sTmpLevelList v on v.wAgentCodeIn = e.wAgentCodeIn 
	--			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wAgentCodeIn
	--			Where 
	--				Convert(date, e.wCurDateTime) >= @pStartDateTime
	--				And e.wTranType like '%R%'
	--				--And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
	--				And (e.wTranType In ('IR','CIR') or (e.wTranType IN ('SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
	--	SELECT *
	--			FROM eIOUTran iou
	--			inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
	--			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wAgentCodeIn
	--			WHERE convert(date, iou.wCurDateTime) >= @pStartDateTime
	--				And (iou.wTranType In ('IO','CIO') or (iou.wTranType IN ('SO') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
        IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
            DROP TABLE #sTmpLevelList

        IF OBJECT_ID('tempdb..#sTmpIOUList') IS NOT NULL
            DROP TABLE #sTmpIOUList
		IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate
    END



GO
