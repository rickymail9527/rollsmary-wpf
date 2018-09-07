

CREATE PROCEDURE [spq].[GetSettleTranComplexLst]
    (
      /*	  
		  EXEC spq.GetSettleTranComplexLst
			  @pYearMth = '201608', -- varchar(6)
			  @pUserLineGrp = N'', -- nvarchar(10)
			  @pAgentCodeIn = '', -- varchar(14)
			  @pAgentCName = N'', -- nvarchar(30)
			  @pPaidCompNo = 0, -- int
			  @pPaidCageCodeIn = '', -- varchar(14)
			  @pPaidDateFrom = '2017-03-31 09:18:59', -- datetime
			  @pPaidDateTo = '2017-03-31 09:18:59', -- datetime
			  @pStatus = '', -- varchar(3)
			  @pShowType = '', -- varchar(10)
			  @pIsTryRun = '', -- varchar(1)
			  @pSort = '', -- varchar(200)
			  @pPageSize = 0, -- int
			  @pPageNum = 0, -- int
			  @pMsg = '' -- varchar(100)
	  */	  

	  @pYearMth VARCHAR(6) ,
      @pUserLineGrp NVARCHAR(10) ,
      @pAgentCodeIn VARCHAR(14) ,
      @pAgentCName NVARCHAR(30) ,
      @pPaidCompNo INT ,
	  @pPaidCageCodeIn VARCHAR(14),
      @pPaidDateFrom DATETIME ,
      @pPaidDateTo DATETIME ,
      @pStatus VARCHAR(3) ,
      @pShowType VARCHAR(10) , --BFExp, NoComm, HaveComm
      @pIsTryRun VARCHAR(1) ,
      @pSort VARCHAR(200) ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1 ,
      @pMsg VARCHAR(100) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
	/*
		版面：出糧管理、綜合出糧管理
	*/

	--default sorting
        IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     mFunctionSort
                               WHERE    wFunctionCd = 'SETTLETRANCOMPLEXLST'
                             )
            END

	/*
	--dbml
	DECLARE @sTmp TABLE (
		wYearMth VARCHAR(6),
		wShift CHAR(1),
		wAgentCodeIn VARCHAR(14),
		wStatus CHAR(1),
		wCompNo INT,
		wPaidCompNo INT,
		wPaidDate DATE,
		wPaidShift VARCHAR(1),
		wPaidBy BIGINT,
		wPaidDt DATETIME2(7),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wSettleLineGrp NVARCHAR(10),
		wRecBy NVARCHAR(20),
		wRemark NVARCHAR(500),
		wRemarkCancel NVARCHAR(500),
		wCentralUpdBy BIGINT,
		wAuthBy BIGINT,
		wIVRAuthBy VARCHAR(14),
		wIVRAuthDt DATETIME2(7),
		wCustomerRid BIGINT,
		wGuid VARCHAR(30),
		wAgentCode NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wRealCommissionCutoffHKD numeric(18, 4),
		wSalaryStr nvarchar(500),
		wIOUAmt NUMERIC(18, 4),
		wIOUPenaltyAmt NUMERIC(18,4),
		wBFExpAmt NUMERIC(18, 4),
		wPaidByCName nvarchar(30) ,
		wPaidByEName nvarchar(40),
		wPaidCompCName nvarchar(30),
		wPaidCompEName nvarchar(40),
		wCompCName nvarchar(30),
		wCompEName nvarchar(40),
		wAgentEName nvarchar(40),
		wViewGrp nvarchar(10),
		wAgentCode_Display nvarchar(30),
		wCentralUpdbyCName nvarchar(30),
		wAuthByCName nvarchar(30),
		wIVRAuthByCName nvarchar(30),
		wRecByCName NVARCHAR(30),
		wCnt int
		)

	SELECT * FROM @sTmp

	RETURN;
	--*/
	
	----------------------------------------------------------
        CREATE TABLE #sSettleTranLst
            (
              wYearMth VARCHAR(6) ,
              wShift CHAR(1) ,
              wAgentCodeIn VARCHAR(14) ,
              wStatus CHAR(1) ,
              wPaidCompNo INT ,
              wPaidDate DATE ,
              wPaidShift VARCHAR(1) ,
              wPaidBy BIGINT ,
              wPaidDt DATETIME2(7) ,
              wUpdBy BIGINT ,
              wUpdDt DATETIME2(7) ,
              wSettleLineGrp NVARCHAR(10) ,
              wRecBy NVARCHAR(50) ,
              wRemark NVARCHAR(500) ,
              wRemarkCancel NVARCHAR(500) ,
              wCentralUpdBy BIGINT ,
              wAuthBy BIGINT ,
              wIVRAuthBy VARCHAR(14) ,
              wIVRAuthDt DATETIME2(7) ,
              wCustomerRid BIGINT ,
              wGuid VARCHAR(30) ,
              wAgentCode NVARCHAR(30) ,
              wAgentCName NVARCHAR(30) ,
              wRealCommissionCutoffHKD NUMERIC(18, 4)
            )

		CREATE INDEX sSettleTranLst_idx ON #sSettleTranLst (wAgentCodeIn ASC)

        CREATE TABLE #sTemp
            (
              wGuid VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wCommHKD NUMERIC(18, 4)
            )

        DECLARE @sSettleExcludeLineGrp VARCHAR(30)

	----------------------------------------------------------
	
        DECLARE @sYearMth VARCHAR(6) = @pYearMth,
				@sComplexYearMth VARCHAR(6) = '201512'
		
		-- Get Settle tran data
        IF ( @pYearMth = '' )
            BEGIN
				SELECT @sYearMth = MAX(s.wYear + s.wMonth)
				FROM eCompShift cs
				INNER JOIN mSettlePeriod s
					ON s.wCompNo = cs.wCompNo
						AND s.wCageCodeIn = cs.wCageCodeIn
						AND cs.wDate BETWEEN s.wStartDate AND s.wEndDate
				WHERE wComplete = 0


		--SELECT @pYearMth
                IF ( @pUserLineGrp = '' )
                    BEGIN
                        SELECT TOP 1
                                @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
                        FROM    mCompanyLineGrp mclg
                        WHERE   mclg.wLineGrp = @pUserLineGrp
                                AND mclg.wEffectYearMth <= @sYearMth
                                AND ( mclg.wExpireYearMth = ''
                                      OR mclg.wExpireYearMth >= @sYearMth
                                    )
		--SELECT @sSettleExcludeLineGrp
                    END
            END

        IF ( @pIsTryRun = 'N' )
            BEGIN
                INSERT  INTO #sTemp
                        ( wGuid ,
                          wAgentCodeIn ,
                          wCommHKD
			            )
                        SELECT  est.wGuid ,
                                est.wAgentCodeIn ,
                                SUM(estds.wComm * mcp.wFxRate) AS wCommHKD
                        FROM    dbo.eSettleTran est
                                LEFT JOIN dbo.eSettleTranDtlSum estds ON est.wGuid = estds.wGuid
                                                              AND est.wAgentCodeIn = estds.wAgentCodeIn
                                                              AND estds.wSettleTranNo = est.wSettleTranNo
                                                              AND estds.wTranType = 'H_Paid'
                                LEFT JOIN ( SELECT  *
                                            FROM    dbo.fnGetCurrListByDate('',
                                                              'HKD', NULL) -- use 日rate
                                          ) mcp ON estds.wCurrCode = mcp.wCurr
                        WHERE   ( est.wYearMth = @pYearMth
                                  OR @pYearMth = ''
                                )
                                AND est.wStatus <> 'X'
                        GROUP BY est.wGuid ,
                                est.wAgentCodeIn
 
                INSERT  INTO #sSettleTranLst
                        ( wYearMth ,
                          wShift ,
                          wAgentCodeIn ,
                          wStatus ,
                          wPaidCompNo ,
                          wPaidDate ,
                          wPaidShift ,
                          wPaidBy ,
                          wPaidDt ,
                          wUpdBy ,
                          wUpdDt ,
                          wSettleLineGrp ,
                          wRecBy ,
                          wRemark ,
                          wRemarkCancel ,
                          wCentralUpdBy ,
                          wAuthBy ,
                          wIVRAuthBy ,
                          wIVRAuthDt ,
                          wCustomerRid ,
                          wGuid ,
                          wAgentCode ,
                          wAgentCName ,
                          wRealCommissionCutoffHKD
			            )
                        SELECT  est.wYearMth ,
                                est.wShift ,
                                est.wAgentCodeIn ,
                                est.wStatus ,
                                est.wPaidCompNo ,
                                est.wPaidDate ,
                                est.wPaidShift ,
                                est.wPaidBy ,
                                est.wPaidDt ,
                                est.wUpdBy ,
                                est.wUpdDt ,
                                est.wSettleLineGrp ,
                                est.wRecBy ,
                                est.wRemark ,
                                est.wRemarkCancel ,
                                est.wCentralUpdBy ,
                                est.wAuthBy ,
                                est.wIVRAuthBy ,
                                est.wIVRAuthDt ,
                                est.wCustomerRid ,
                                est.wGuid ,
                                ma.wAgentCode ,
                                ma.wCName AS wAgentCName ,
                                cstds.wCommHKD AS wRealCommissionCutoffHKD
                        FROM    dbo.eSettleTran est
                                INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
                                INNER JOIN #sTemp cstds ON cstds.wGuid = est.wGuid
                                                           AND cstds.wAgentCodeIn = est.wAgentCodeIn
                        WHERE   ( est.wYearMth = @pYearMth
                                  OR @pYearMth = ''
                                )
                                AND est.wYearMth >= @sComplexYearMth
                                AND est.wStatus <> 'X'
                                AND est.wGuid IS NOT NULL
                                AND ( ( ( est.wSettleLineGrp = @pUserLineGrp
                                          OR ma.wViewGrp = @pUserLineGrp
                                        )
                                        AND @pUserLineGrp <> ''
                                      )
                                      OR ( ( @sSettleExcludeLineGrp NOT LIKE '%'
                                             + wSettleLineGrp + '%'
                                             OR wSettleLineGrp = ''
                                           )
                                           AND @pUserLineGrp = ''
                                         )
                                    )
                                AND ( est.wAgentCodeIn = @pAgentCodeIn
                                      OR @pAgentCodeIn = ''
                                    )
                                AND ( ma.wCName = @pAgentCName
                                      OR @pAgentCName = ''
                                    )
                                AND ( est.wPaidCompNo = @pPaidCompNo
                                      OR @pPaidCompNo = 0
                                    )
                                AND ( est.wPaidDt >= @pPaidDateFrom
                                      OR @pPaidDateFrom IS NULL
                                    )
                                AND ( est.wPaidDt <= @pPaidDateTo
                                      OR @pPaidDateTo IS NULL
                                    )
                                AND ( est.wStatus = @pStatus
                                      OR @pStatus = ''
                                    )
                                AND ( ( ( @pShowType = 'BFExp'
                                          AND cstds.wCommHKD < 0
                                        )
                                        OR ( @pShowType = 'NoComm'
                                             AND cstds.wCommHKD = 0
                                           )
                                        OR ( @pShowType = 'HaveComm'
                                             AND cstds.wCommHKD > 0
                                           )
                                      )
                                      OR @pShowType = ''
                                    )
                        GROUP BY est.wYearMth ,
                                est.wShift ,
                                est.wAgentCodeIn ,
                                est.wStatus ,
                                est.wPaidCompNo ,
                                est.wPaidDate ,
                                est.wPaidShift ,
                                est.wPaidBy ,
                                est.wPaidDt ,
                                est.wUpdBy ,
                                est.wUpdDt ,
                                est.wSettleLineGrp ,
                                est.wRecBy ,
                                est.wRemark ,
                                est.wRemarkCancel ,
                                est.wCentralUpdBy ,
                                est.wAuthBy ,
                                est.wIVRAuthBy ,
                                est.wIVRAuthDt ,
                                est.wCustomerRid ,
                                est.wGuid ,
                                ma.wAgentCode ,
                                ma.wCName ,
                                cstds.wCommHKD
            END
        ELSE
            IF ( @pIsTryRun = 'Y' )
                BEGIN
                    INSERT  INTO #sTemp
                            ( wGuid ,
                              wAgentCodeIn ,
                              wCommHKD
			                )
                            SELECT  est.wGuid ,
                                    est.wAgentCodeIn ,
                                    SUM(estds.wComm * mcp.wFxRate) AS wCommHKD
                            FROM    dbo.eSettleTran_TryRun est
                                    LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds ON est.wGuid = estds.wGuid
                                                              AND est.wAgentCodeIn = estds.wAgentCodeIn
                                                              AND estds.wSettleTranNo = est.wSettleTranNo
                                                              AND estds.wTranType = 'H_Paid'
                                    LEFT JOIN ( SELECT  *
                                                FROM    dbo.fnGetCurrListByDate('',
                                                              'HKD', NULL) -- use 日rate
                                              ) mcp ON estds.wCurrCode = mcp.wCurr
                            WHERE   ( est.wYearMth = @pYearMth
                                      OR @pYearMth = ''
                                    )
                                    AND est.wStatus <> 'X'
                            GROUP BY est.wGuid ,
                                    est.wAgentCodeIn

			
                    INSERT  INTO #sSettleTranLst
                            ( wYearMth ,
                              wShift ,
                              wAgentCodeIn ,
                              wStatus ,
                              wPaidCompNo ,
                              wPaidDate ,
                              wPaidShift ,
                              wPaidBy ,
                              wPaidDt ,
                              wUpdBy ,
                              wUpdDt ,
                              wSettleLineGrp ,
                              wRecBy ,
                              wRemark ,
                              wRemarkCancel ,
                              wCentralUpdBy ,
                              wAuthBy ,
                              wIVRAuthBy ,
                              wIVRAuthDt ,
                              wCustomerRid ,
                              wGuid ,
                              wAgentCode ,
                              wAgentCName ,
                              wRealCommissionCutoffHKD
			                )
                            SELECT  est.wYearMth ,
                                    est.wShift ,
                                    est.wAgentCodeIn ,
                                    est.wStatus ,
                                    est.wPaidCompNo ,
                                    est.wPaidDate ,
                                    est.wPaidShift ,
                                    est.wPaidBy ,
                                    est.wPaidDt ,
                                    est.wUpdBy ,
                                    est.wUpdDt ,
                                    est.wSettleLineGrp ,
                                    est.wRecBy ,
                                    est.wRemark ,
                                    est.wRemarkCancel ,
                                    est.wCentralUpdBy ,
                                    est.wAuthBy ,
                                    est.wIVRAuthBy ,
                                    est.wIVRAuthDt ,
                                    est.wCustomerRid ,
                                    est.wGuid ,
                                    ma.wAgentCode ,
                                    ma.wCName AS wAgentCName ,
                                    cstds.wCommHKD AS wRealCommissionCutoffHKD
                            FROM    dbo.eSettleTran_TryRun est
                                    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
                                    INNER JOIN #sTemp cstds ON cstds.wGuid = est.wGuid
                                                              AND cstds.wAgentCodeIn = est.wAgentCodeIn
                            WHERE   ( est.wYearMth = @pYearMth
                                      OR @pYearMth = ''
                                    )
                                    AND est.wYearMth >= @sComplexYearMth
                                    AND est.wStatus <> 'X'
                                    AND est.wGuid IS NOT NULL
                                    AND ( ( ( est.wSettleLineGrp = @pUserLineGrp
                                              OR ma.wViewGrp = @pUserLineGrp
                                            )
                                            AND @pUserLineGrp <> ''
                                          )
                                          OR ( ( @sSettleExcludeLineGrp NOT LIKE '%'
                                                 + wSettleLineGrp + '%'
                                                 OR est.wSettleLineGrp = ''
                                               )
                                               AND @pUserLineGrp = ''
                                             )
                                        )
                                    AND ( est.wAgentCodeIn = @pAgentCodeIn
                                          OR @pAgentCodeIn = ''
                                        )
                                    AND ( ma.wCName = @pAgentCName
                                          OR @pAgentCName = ''
                                        )
                                    AND ( est.wPaidCompNo = @pPaidCompNo
                                          OR @pPaidCompNo = 0
                                        )
                                    AND ( est.wPaidDt >= @pPaidDateFrom
                                          OR @pPaidDateFrom IS NULL
                                        )
                                    AND ( est.wPaidDt <= @pPaidDateTo
                                          OR @pPaidDateTo IS NULL
                                        )
                                    AND ( est.wStatus = @pStatus
                                          OR @pStatus = ''
                                        )
                                    AND ( ( ( @pShowType = 'BFExp'
                                              AND cstds.wCommHKD < 0
                                            )
                                            OR ( @pShowType = 'NoComm'
                                                 AND cstds.wCommHKD = 0
                                               )
                                            OR ( @pShowType = 'HaveComm'
                                                 AND cstds.wCommHKD > 0
                                               )
                                          )
                                          OR @pShowType = ''
                                        )
                            GROUP BY est.wYearMth ,
                                    est.wShift ,
                                    est.wAgentCodeIn ,
                                    est.wStatus ,
                                    est.wPaidCompNo ,
                                    est.wPaidDate ,
                                    est.wPaidShift ,
                                    est.wPaidBy ,
                                    est.wPaidDt ,
                                    est.wUpdBy ,
                                    est.wUpdDt ,
                                    est.wSettleLineGrp ,
                                    est.wRecBy ,
                                    est.wRemark ,
                                    est.wRemarkCancel ,
                                    est.wCentralUpdBy ,
                                    est.wAuthBy ,
                                    est.wIVRAuthBy ,
                                    est.wIVRAuthDt ,
                                    est.wCustomerRid ,
                                    est.wGuid ,
                                    ma.wAgentCode ,
                                    ma.wCName ,
                                    cstds.wCommHKD
                END

	----------------------------------------------------------
	--SELECT * FROM dbo.#sSettleTranLst sstl RETURN;
	-- Response
        IF ( @pIsTryRun = 'N' )
            BEGIN
		
                ;WITH  cte_SettleTran AS (
					SELECT estds.wAgentCodeIn,
						sstl.wYearMth,
						estds.wCurrCode,
						mc.wCName AS wCurrCName,
						SUM(estds.wComm) AS wComm
					FROM eSettleTran sstl
					INNER JOIN #sSettleTranLst estl
						ON sstl.wAgentCodeIn = estl.wAgentCodeIn
							AND sstl.wYearMth = estl.wYearMth
					INNER JOIN dbo.eSettleTranDtlSum estds
						ON sstl.wAgentCodeIn = estds.wAgentCodeIn
							AND estds.wSettleTranNo = sstl.wSettleTranNo
							AND wTranType = 'H_Paid'
					INNER JOIN dbo.mCurrency mc
						ON mc.wCurrCode = estds.wCurrCode
					WHERE sstl.wStatus <> 'X'
					GROUP BY estds.wAgentCodeIn,
						sstl.wYearMth,
						estds.wCurrCode,
						mc.wCName

				), cte_iou AS (
					SELECT iou.wAgentCodeIn,
						SUM(iou.wAmountHKD - iou.wTotSetAmtHKD) AS wIOUAmt
					FROM eIOUTran iou
					INNER JOIN #sSettleTranLst estl
					ON iou.wAgentCodeIn = estl.wAgentCodeIn
					WHERE iou.wTranType IN ('IO', 'SO', 'CIO')
						AND iou.wStatus = 'O'
					GROUP BY iou.wAgentCodeIn

				), cte_IOUPenalty AS (
					SELECT estl.wAgentCodeIn
					,ISNULL(SUM((eip.wInAmtHKD - eip.wTotSettleAmtHKD)),0) AS  wIOUPenalty
					FROM #sSettleTranLst estl
					INNER JOIN dbo.eIOUPenalty eip 
					ON estl.wAgentCodeIn = eip.wAgentCodeIn
					AND ISNULL(eip.wActionType,'') = ''
					AND eip.wStatus = 'O'
					AND eip.wDisable_Permanent != 1
					AND eip.wDisable_Current != 1
					AND ISNULL(eip.wMType,'IOU') = 'IOU'
					GROUP BY estl.wAgentCodeIn
				), cte_bfTran AS (

					SELECT  bft.wAgentCodeIn ,
                            SUM(bft.wInAmtHKD
                                - bft.wTotSetAmtHKD) AS wBFExpAmt
                    FROM    eBFTran bft
					INNER JOIN #sSettleTranLst estl
					ON bft.wAgentCodeIn = estl.wAgentCodeIn
                    WHERE   bft.wItemGrp = 'BFEXP'
                            AND bft.wStatus = 'O'
                    GROUP BY bft.wAgentCodeIn

				),tResult AS ( SELECT   estl.wYearMth ,
                                        estl.wShift ,
                                        estl.wAgentCodeIn ,
                                        estl.wStatus ,
                                        estl.wPaidCompNo ,
                                        estl.wPaidDate ,
                                        estl.wPaidShift ,
                                        estl.wPaidBy ,
                                        estl.wPaidDt ,
                                        estl.wUpdBy ,
                                        estl.wUpdDt ,
                                        estl.wSettleLineGrp ,
                                        estl.wRecBy ,
                                        estl.wRemark ,
                                        estl.wRemarkCancel ,
                                        estl.wCentralUpdBy ,
                                        estl.wAuthBy ,
                                        estl.wIVRAuthBy ,
                                        estl.wIVRAuthDt ,
                                        estl.wCustomerRid ,
                                        estl.wGuid ,
                                        estl.wAgentCode ,
                                        estl.wAgentCName ,
                                        estl.wRealCommissionCutoffHKD ,
                                        (SELECT    CAST(dSum.wCurrCName AS NVARCHAR)
                                                    + ':'
                                                    + CAST(CAST(dSum.wComm
                                                    / 10000 AS NUMERIC(18, 4)) AS NVARCHAR)
                                                    + ' '
                                          FROM      (SELECT * FROM cte_SettleTran sstl
														WHERE sstl.wAgentCodeIn = estl.wAgentCodeIn
														AND sstl.wYearMth = estl.wYearMth
                                                    ) dSum
                                        FOR
                                          XML PATH('')
                                        ) AS wSalaryStr ,
                                        ISNULL(iou.wIOUAmt, 0) AS wIOUAmt ,
										ISNULL(ioup.wIOUPenalty,0) AS wIOUPenaltyAmt,
                                        ISNULL(bfexp.wBFExpAmt, 0) AS wBFExpAmt ,
                                        u.wCName AS wPaidByCName ,
                                        u.wName AS wPaidByEName ,
                                        c.wCName AS wPaidCompCName ,
                                        c.wEName AS wPaidCompEName ,
                                        a.wEName AS wAgentEName ,
                                        a.wViewGrp ,
                                        a.wAgentCode_Display ,
                                        cent.wCName AS wCentralUpdbyCName ,
                                        auth.wCName AS wAuthByCName ,
                                        ivr.wCName AS wIVRAuthByCName ,
                                        ( CASE WHEN estl.wCustomerRid IS NULL
                                               THEN estl.wRecBy
                                               ELSE cust.wCustCName
                                          END ) AS wRecByCName
                               FROM     #sSettleTranLst estl
                                        LEFT JOIN mAgent a ON estl.wAgentCodeIn = a.wAgentCodeIn
                                        LEFT JOIN mUsr u ON estl.wPaidBy = u.RowID
                                        LEFT JOIN cte_iou iou ON iou.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN mCompany c ON estl.wPaidCompNo = c.wCompNo
                                        LEFT JOIN mUsr cent ON estl.wCentralUpdBy = cent.RowID
                                        LEFT JOIN mUsr auth ON estl.wAuthBy = auth.RowID
                                        LEFT JOIN mAgent ivr ON estl.wIVRAuthBy = ivr.wAgentCodeIn
                                        LEFT JOIN mCustomer cust ON estl.wCustomerRid = cust.RowID
                                        LEFT JOIN cte_bfTran bfexp ON bfexp.wAgentCodeIn = estl.wAgentCodeIn
										LEFT JOIN cte_IOUPenalty ioup ON ioup.wAgentCodeIn = estl.wAgentCodeIn
                             ),
                        tCount
                          AS ( SELECT   wCnt = COUNT(*)
                               FROM     tResult
                             )
                    SELECT  t.* ,
                            wCnt
                    FROM    tResult t ,
                            tCount
                    ORDER BY CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) > 0
                                  THEN t.wAgentCode
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode|', @pSort) > 0
                                 THEN t.wAgentCode
                            END ,
							CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) > 0
                                  THEN t.wAgentCode_Display
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort) > 0
                                 THEN t.wAgentCode_Display
                            END ,
                            CASE WHEN CHARINDEX('|wAgentCName_DESC|', @pSort) > 0
                                 THEN t.wAgentCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @pSort) > 0
                                 THEN t.wAgentCName
                            END ,
                            CASE WHEN CHARINDEX('|wYearMth_DESC|', @pSort) > 0
                                 THEN t.wYearMth
                            END DESC ,
                            CASE WHEN CHARINDEX('|wYearMth|', @pSort) > 0
                                 THEN t.wYearMth
                            END ,
                            CASE WHEN CHARINDEX('|wSalaryStr_DESC|', @pSort) > 0
                                 THEN t.wSalaryStr
                            END DESC ,
                            CASE WHEN CHARINDEX('|wSalaryStr|', @pSort) > 0
                                 THEN t.wSalaryStr
                            END ,
                            CASE WHEN CHARINDEX('|wIOUAmt_DESC|', @pSort) > 0
                                 THEN t.wIOUAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUAmt|', @pSort) > 0
                                 THEN t.wIOUAmt
                            END ,
							CASE WHEN CHARINDEX('|wIOUPenaltyAmt|', @pSort) > 0
                                 THEN t.wIOUAmt
                            END ,
                            CASE WHEN CHARINDEX('|wBFExpAmt_DESC|', @pSort) > 0
                                 THEN t.wBFExpAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wBFExpAmt|', @pSort) > 0
                                 THEN t.wBFExpAmt
                            END ,
                            CASE WHEN CHARINDEX('|wPaidByCName_DESC|', @pSort) > 0
                                 THEN t.wPaidByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidByCName|', @pSort) > 0
                                 THEN t.wPaidByCName
                            END ,
                            CASE WHEN CHARINDEX('|wPaidCompCName_DESC|',
                                                @pSort) > 0
                                 THEN t.wPaidCompCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidCompCName|', @pSort) > 0
                                 THEN t.wPaidCompCName
                            END ,
                            CASE WHEN CHARINDEX('|wPaidShift_DESC|', @pSort) > 0
                                 THEN t.wPaidShift
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidShift|', @pSort) > 0
                                 THEN t.wPaidShift
                            END ,
                            CASE WHEN CHARINDEX('|wPaidDt_DESC|', @pSort) > 0
                                 THEN t.wPaidDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidDt|', @pSort) > 0
                                 THEN t.wPaidDt
                            END ,
                            CASE WHEN CHARINDEX('|wRecByCName_DESC|', @pSort) > 0
                                 THEN t.wRecByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wRecByCName|', @pSort) > 0
                                 THEN t.wRecByCName
                            END ,
                            CASE WHEN CHARINDEX('|wAuthByCName_DESC|', @pSort) > 0
                                 THEN t.wAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAuthByCName|', @pSort) > 0
                                 THEN t.wAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName_DESC|',
                                                @pSort) > 0
                                 THEN t.wIVRAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName|', @pSort) > 0
                                 THEN t.wIVRAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt_DESC|', @pSort) > 0
                                 THEN t.wIVRAuthDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt|', @pSort) > 0
                                 THEN t.wIVRAuthDt
                            END
                            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY
                OPTION  ( RECOMPILE )
            END
        ELSE
            BEGIN
		;
                ;WITH  cte_SettleTran AS (
					SELECT estds.wAgentCodeIn,
						sstl.wYearMth,
						estds.wCurrCode,
						mc.wCName AS wCurrCName,
						SUM(estds.wComm) AS wComm
					FROM eSettleTran_TryRun sstl
					INNER JOIN #sSettleTranLst estl
						ON sstl.wAgentCodeIn = estl.wAgentCodeIn
							AND sstl.wYearMth = estl.wYearMth
					INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
						ON sstl.wAgentCodeIn = estds.wAgentCodeIn
							AND estds.wSettleTranNo = sstl.wSettleTranNo
							AND wTranType = 'H_Paid'
					INNER JOIN dbo.mCurrency mc
						ON mc.wCurrCode = estds.wCurrCode
					WHERE sstl.wStatus <> 'X'
					GROUP BY estds.wAgentCodeIn,
						sstl.wYearMth,
						estds.wCurrCode,
						mc.wCName
				), cte_iou AS (
					SELECT iou.wAgentCodeIn,
						SUM(iou.wAmountHKD - iou.wTotSetAmtHKD) AS wIOUAmt
					FROM eIOUTran iou
					INNER JOIN #sSettleTranLst estl
					ON iou.wAgentCodeIn = estl.wAgentCodeIn
					WHERE iou.wTranType IN ('IO', 'SO', 'CIO')
						AND iou.wStatus = 'O'
					GROUP BY iou.wAgentCodeIn

				), cte_IOUPenalty AS (
					SELECT estl.wAgentCodeIn
					,ISNULL(SUM((eip.wInAmtHKD - eip.wTotSettleAmtHKD)),0) AS  wIOUPenalty
					FROM #sSettleTranLst estl
					INNER JOIN dbo.eIOUPenalty eip 
					ON estl.wAgentCodeIn = eip.wAgentCodeIn
					AND ISNULL(eip.wActionType,'') = ''
					AND eip.wStatus = 'O'
					AND eip.wDisable_Permanent != 1
					AND eip.wDisable_Current != 1
					AND ISNULL(eip.wMType,'IOU') = 'IOU'
					GROUP BY estl.wAgentCodeIn
				), cte_bfTran AS (

					SELECT  bft.wAgentCodeIn ,
                            SUM(bft.wInAmtHKD
                                - bft.wTotSetAmtHKD) AS wBFExpAmt
                    FROM    eBFTran bft
					INNER JOIN #sSettleTranLst estl
					ON bft.wAgentCodeIn = estl.wAgentCodeIn
                    WHERE   bft.wItemGrp = 'BFEXP'
                            AND bft.wStatus = 'O'
                    GROUP BY bft.wAgentCodeIn

				),tResult
                          AS ( SELECT   estl.wYearMth ,
                                        estl.wShift ,
                                        estl.wAgentCodeIn ,
                                        estl.wStatus ,
                                        estl.wPaidCompNo ,
                                        estl.wPaidDate ,
                                        estl.wPaidShift ,
                                        estl.wPaidBy ,
                                        estl.wPaidDt ,
                                        estl.wUpdBy ,
                                        estl.wUpdDt ,
                                        estl.wSettleLineGrp ,
                                        estl.wRecBy ,
                                        estl.wRemark ,
                                        estl.wRemarkCancel ,
                                        estl.wCentralUpdBy ,
                                        estl.wAuthBy ,
                                        estl.wIVRAuthBy ,
                                        estl.wIVRAuthDt ,
                                        estl.wCustomerRid ,
                                        estl.wGuid ,
                                        estl.wAgentCode ,
                                        estl.wAgentCName ,
                                        estl.wRealCommissionCutoffHKD ,
                                        ( SELECT    CAST(dSum.wCurrCName AS NVARCHAR)
                                                    + ':'
                                                    + CAST(CAST(dSum.wComm
                                                    / 10000 AS NUMERIC(18, 4)) AS NVARCHAR)
                                                    + ' '
                                          FROM      ( SELECT * FROM cte_SettleTran sstl
														WHERE sstl.wAgentCodeIn = estl.wAgentCodeIn
														AND sstl.wYearMth = estl.wYearMth
                                                    ) dSum
                                        FOR
                                          XML PATH('')
                                        ) AS wSalaryStr ,
                                        ISNULL(iou.wIOUAmt, 0) AS wIOUAmt ,
										ISNULL(ioup.wIOUPenalty,0) AS wIOUPenaltyAmt,
                                        ISNULL(bfexp.wBFExpAmt, 0) AS wBFExpAmt ,
                                        u.wCName AS wPaidByCName ,
                                        u.wName AS wPaidByEName ,
                                        c.wCName AS wPaidCompCName ,
                                        c.wEName AS wPaidCompEName ,
                                        a.wEName AS wAgentEName ,
                                        a.wViewGrp ,
                                        a.wAgentCode_Display ,
                                        cent.wCName AS wCentralUpdbyCName ,
                                        auth.wCName AS wAuthByCName ,
                                        ivr.wCName AS wIVRAuthByCName ,
                                        ( CASE WHEN estl.wCustomerRid IS NULL
                                               THEN estl.wRecBy
                                               ELSE cust.wCustCName
                                          END ) AS wRecByCName
                               FROM     #sSettleTranLst estl
                                        LEFT JOIN mAgent a ON estl.wAgentCodeIn = a.wAgentCodeIn
                                        LEFT JOIN mUsr u ON estl.wPaidBy = u.RowID
                                        LEFT JOIN cte_iou iou ON iou.wAgentCodeIn = estl.wAgentCodeIn
                                        LEFT JOIN mCompany c ON estl.wPaidCompNo = c.wCompNo
                                        LEFT JOIN mUsr cent ON estl.wCentralUpdBy = cent.RowID
                                        LEFT JOIN mUsr auth ON estl.wAuthBy = auth.RowID
                                        LEFT JOIN mAgent ivr ON estl.wIVRAuthBy = ivr.wAgentCodeIn
                                        LEFT JOIN mCustomer cust ON estl.wCustomerRid = cust.RowID
                                        LEFT JOIN cte_bfTran bfexp ON bfexp.wAgentCodeIn = estl.wAgentCodeIn
										LEFT JOIN cte_IOUPenalty ioup ON ioup.wAgentCodeIn = estl.wAgentCodeIn
                             ),
                        tCount
                          AS ( SELECT   wCnt = COUNT(*)
                               FROM     tResult
                             )
                    SELECT  t.* ,
                            wCnt
                    FROM    tResult t ,
                            tCount
                    ORDER BY CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) = 1
                                  THEN t.wAgentCode
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode|', @pSort) = 1
                                 THEN t.wAgentCode
                            END ,
							CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) = 1
                                  THEN t.wAgentCode_Display
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCode_Display|', @pSort) = 1
                                 THEN t.wAgentCode_Display
                            END ,
							CASE WHEN CHARINDEX('|wAgentCName_DESC|', @pSort) = 1
                                  THEN t.wAgentCName
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAgentCName|', @pSort) = 1
                                 THEN t.wAgentCName
                            END ,
							CASE WHEN CHARINDEX('|wYearMth_DESC|', @pSort) = 1
                                 THEN t.wYearMth
                            END DESC ,
                            CASE WHEN CHARINDEX('|wYearMth|', @pSort) = 1
                                 THEN t.wYearMth
                            END ,
							CASE WHEN CHARINDEX('|wSalaryStr_DESC|', @pSort) = 1
                                 THEN t.wSalaryStr
                            END DESC ,
                            CASE WHEN CHARINDEX('|wSalaryStr|', @pSort) = 1
                                 THEN t.wSalaryStr
                            END ,
							CASE WHEN CHARINDEX('|wIOUAmt_DESC|', @pSort) = 1
                                 THEN t.wIOUAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIOUAmt|', @pSort) = 1
                                 THEN t.wIOUAmt
                            END ,
							CASE WHEN CHARINDEX('|wIOUPenaltyAmt|', @pSort) > 0
                                 THEN t.wIOUAmt
                            END ,
							CASE WHEN CHARINDEX('|wBFExpAmt_DESC|', @pSort) = 1
                                 THEN t.wBFExpAmt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wBFExpAmt|', @pSort) = 1
                                 THEN t.wBFExpAmt
                            END ,
							CASE WHEN CHARINDEX('|wPaidByCName_DESC|', @pSort) = 1
                                 THEN t.wPaidByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidByCName|', @pSort) = 1
                                 THEN t.wPaidByCName
                            END ,
                            CASE WHEN CHARINDEX('|wPaidCompCName_DESC|',
                                                @pSort) > 1
                                 THEN t.wPaidCompCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidCompCName|', @pSort) > 1
                                 THEN t.wPaidCompCName
                            END ,
                            CASE WHEN CHARINDEX('|wPaidShift_DESC|', @pSort) > 1
                                 THEN t.wPaidShift
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidShift|', @pSort) > 1
                                 THEN t.wPaidShift
                            END ,
                            CASE WHEN CHARINDEX('|wPaidDt_DESC|', @pSort) > 1
                                 THEN t.wPaidDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wPaidDt|', @pSort) > 1
                                 THEN t.wPaidDt
                            END ,
                            CASE WHEN CHARINDEX('|wRecByCName_DESC|', @pSort) > 1
                                 THEN t.wRecByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wRecByCName|', @pSort) > 1
                                 THEN t.wRecByCName
                            END ,
                            CASE WHEN CHARINDEX('|wAuthByCName_DESC|', @pSort) > 1
                                 THEN t.wAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wAuthByCName|', @pSort) > 1
                                 THEN t.wAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName_DESC|',
                                                @pSort) > 1
                                 THEN t.wIVRAuthByCName
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthByCName|', @pSort) > 1
                                 THEN t.wIVRAuthByCName
                            END ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt_DESC|', @pSort) > 1
                                 THEN t.wIVRAuthDt
                            END DESC ,
                            CASE WHEN CHARINDEX('|wIVRAuthDt|', @pSort) > 1
                                 THEN t.wIVRAuthDt
                            END
                            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY
                OPTION  ( RECOMPILE );
            END;

	----------------------------------------------------------
        IF OBJECT_ID('tempdb..#sSettleTranLst') IS NOT NULL
            DROP TABLE #sSettleTranLst;
        IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
            DROP TABLE #sTemp;
    END;