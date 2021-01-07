SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE	PROCEDURE [spq].[GetAccountingMisc]
    (
      /*
		版面: 會計什項記錄
		
		exec spq.GetAccountingMisc '', 'MISC',  '201802','A'
		exec spq.GetAccountingMisc 'mac01', 'MISC',  '201802','A'
		exec spq.GetAccountingMisc 'philip02', 'MISC',  '201804','A'
		exec spq.GetAccountingMisc 'aust01', 'MISC', '201802','A'
		exec spq.GetAccountingMisc 'kor01', 'MISC',  '201802','A'
		exec spq.GetAccountingMisc 'philip02', 'STAFF_SALARY', '201803','A'
		exec spq.GetAccountingMisc 'mac01', 'EXPENSE', '201901','A'
		exec spq.GetAccountingMisc 'philip02', 'EXPENSE', '201803','A'
		exec spq.GetAccountingMisc 'philip02', 'EXPENSE', '201801','A'
		exec spq.GetAccountingMisc 'viet01', 'EXPENSE', '201801','A'

	*/@pLocationGrp VARCHAR(30) ,
    -- @pType VARCHAR(30) = 'MISC' ,
      @pGroup VARCHAR(30) = 'MISC' ,
      @pYearMth VARCHAR(6) ,
      @pStatus CHAR(1) = 'A' ,
      @pIsReport CHAR(1) = 'N'
    )
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE
    --@sType VARCHAR(30) ,
    --@sIsShowStaffSalaryOnly CHAR(1) = 'Y' ,
            @sIsSkip CHAR(1) = 'N';

    --IF @pType = 'STAFF_SALARY'
    --    BEGIN
    --        SET @sType = 'STAFF_SALARY';
    ----for "會計各館薪金管理"  'Y'=  show [mAccountingMiscItem].[wType] = 'STAFF_SALARY' only
    --        SET @sIsShowStaffSalaryOnly = 'N';
    --    END;
    --ELSE
    --    SET @sType = '';

        IF @pGroup = 'EXPENSE'
            BEGIN
                SET @sIsSkip = 'Y';
            END;

        WITH    cteCompanyLst
                  AS ( SELECT   mc.wLocationGrp ,
                                mc.wCompNo ,
                                mc.wCName AS wCompName ,
                                mc.wSortSeq ,
                                mc.wCurrCode ,
                                '' AS wRollType
                       FROM     dbo.mCompany mc
                       WHERE    mc.wLocationGrp = @pLocationGrp
                                AND mc.wStatus = 'A'
                                AND mc.wCompNo NOT IN ( 15, 62, 24 )
                       UNION
                       SELECT   'philip02' AS wLocationGrp ,
                                m.wCompNo ,
                                m.wCName AS wCompName ,
                                230 AS wSortSeq ,
                                m.wCurrCode ,
                                '' AS wRollType
                       FROM     dbo.mCompany m
                       WHERE    m.wStatus = 'A'
                                AND m.wCompNo = 30
                       UNION
                       SELECT TOP 1
                                b.wLocationGrp ,
                                0 AS wCompNo ,
                                '' AS wCompName ,
                                0 AS wSortSeq ,
                                b.wCurrCode ,
                                '' AS wRollType
                       FROM     dbo.mCompany b
                       WHERE    b.wLocationGrp = @pLocationGrp
                                AND b.wStatus = 'A'
                       UNION
                       SELECT   adc.wLocationGrp ,
                                adc.wCompNo ,
                                adc.wCompCName AS wCompName ,
                                adc.wSortSeq ,
                                adc.wCurrCode ,
                                adc.wRollType
                       FROM     dbo.mAccountingAdditionalComp adc
                       WHERE    adc.wLocationGrp = @pLocationGrp
              --AND ( adc.wGroup = @pType
              --      OR adc.wGroup = @sType
              --    ) 
                                AND adc.wGroup = @pGroup
                                AND adc.wStatus = 'A'
                                AND adc.wEffectYearMth <= @pYearMth
                                AND ( adc.wExpiryYearMth = ''
                                      OR adc.wExpiryYearMth >= @pYearMth
                                    )
                     ),
                cteAccountingMisc
                  AS ( SELECT   ISNULL(acMisc.RowID, 0) AS RowID ,
                                @pYearMth AS wYearMth ,
                                @pLocationGrp AS wLocationGrp ,
                                mc.wCompNo ,
                                ( mc.wCompName + ( CASE WHEN @pLocationGrp = 'mac01' THEN ''
                                                        WHEN ( @pLocationGrp = 'philip02'
                                                               AND @pGroup = 'EXPENSE'
                                                               AND ami.wType = 'ROLLING'
                                                               AND mc.wRollType != ''
                                                             ) THEN ''
                                                        ELSE '(' + mc.wCurrCode + ')'
                                                   END ) ) AS wCompName ,
                                mc.wSortSeq ,
                                ami.RowID AS wAccountingMiscItemRid ,
                                ami.wItemCd AS wAccountingMiscItemCd ,
                                ami.wItemCName wAccountingMiscItemCName ,
                                ami.wType AS wAccountingMiscItemType ,
                                mc.wCurrCode ,
                                mc.wRollType ,
                                ISNULL(acMisc.wAmt, 0) AS wAmt ,
                                ISNULL(acMisc.wStatus, 'A') AS wStatus ,
                                ISNULL(acMisc.wCrtBy, 0) AS wCrtBy ,
                                ISNULL(acMisc.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                ISNULL(acMisc.wUpdby, 0) AS wUpdby ,
                                ISNULL(acMisc.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                'N' AS RecordState ,
                                ( CASE WHEN mc.wCompNo = 0 THEN 'N'
                                       WHEN ( @pLocationGrp = 'philip02'
                                              AND @pGroup = 'EXPENSE'
                                              AND ami.wType = 'ROLLING'
                                              AND mc.wRollType = ''
                                            ) THEN 'N'
											--WHEN @pGroup = 'STAFF_SALARY' AND ami.wType='MISC' AND ami.wItemCd='STAFFSALARY_MARKETING' AND  THEN	'N'
											--WHEN @pGroup = 'STAFF_SALARY' AND ami.wType='STAFFWAGE' AND ami.wItemCd='STAFFWAGE2' THEN	'N'
											--WHEN @pGroup = 'STAFF_SALARY' AND ami.wType='STAFFWAGE' AND ami.wItemCd='STAFFWAGE1' THEN	'N'
										--	WHEN @pGroup = 'STAFF_SALARY'  AND	mc.wCurrCode='CNY' AND ami.wType='STAFFWAGE'  THEN 'N'
                                       ELSE 'Y'
                                  END ) AS wIsShow
                       FROM     dbo.mAccountingMiscItem ami
                                INNER JOIN cteCompanyLst mc ON mc.wLocationGrp = ami.wLocationGrp
                                LEFT JOIN dbo.eAccountingMisc AS acMisc ON acMisc.wAccountingMiscItemRid = ami.RowID
                                                                           AND acMisc.wCompNo = mc.wCompNo
                                                                           AND acMisc.wCurrCode = mc.wCurrCode
                                                                           AND acMisc.wRollType = mc.wRollType
                                                                           AND ( acMisc.wYearMth = @pYearMth )
                                                                           AND ( acMisc.wStatus = @pStatus
                                                                                 OR @pStatus = ''
                                                                               )
                       WHERE    ami.wStatus = 'A'
              --AND ( ami.wType = @pType
              --      OR ami.wType = @sType
              --    )
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                                AND ami.wEffectYearMth <= @pYearMth
                                AND ( ami.wExpiryYearMth = ''
                                      OR ami.wExpiryYearMth >= @pYearMth
                                    )
                                AND mc.wLocationGrp = @pLocationGrp
                                AND ( ami.wType != 'SINGLE_COLUMN'
                                      AND ( ami.wType != 'CURRENCY' )
                                    )
                       UNION ALL
                       SELECT   ISNULL(acMisc.RowID, 0) AS RowID ,
                                @pYearMth AS wYearMth ,
                                @pLocationGrp AS wLocationGrp ,
                                ISNULL(acMisc.wCompNo, 0) AS wCompNo ,
                                ami.wItemCName AS wCompName ,
                                ami.wSeqNo AS wSortSeq ,
                                ami.RowID AS wAccountingMiscItemRid ,
                                ami.wItemCd AS wAccountingMiscItemCd ,
                                ami.wItemCName wAccountingMiscItemCName ,
                                ami.wType AS wAccountingMiscItemType ,
                                ISNULL(acMisc.wCurrCode, 'HKD') AS wCurrCode ,
                                '' AS wRollType ,
                                ISNULL(acMisc.wAmt, 0) AS wAmt ,
                                ISNULL(acMisc.wStatus, 'A') AS wStatus ,
                                ISNULL(acMisc.wCrtBy, 0) AS wCrtBy ,
                                ISNULL(acMisc.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                ISNULL(acMisc.wUpdby, 0) AS wUpdby ,
                                ISNULL(acMisc.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                'N' AS RecordState ,
                                CASE WHEN @pGroup = 'EXPENSE' THEN 'N'
                                     ELSE 'Y'
                                END AS wIsShow
                       FROM     dbo.mAccountingMiscItem ami
                                LEFT JOIN dbo.eAccountingMisc AS acMisc ON acMisc.wAccountingMiscItemRid = ami.RowID
                                                                           AND ( acMisc.wYearMth = @pYearMth )
                                                                           AND ( acMisc.wStatus = @pStatus
                                                                                 OR @pStatus = ''
                                                                               )
                       WHERE    ami.wStatus = 'A'
                                AND ami.wType = 'EXPENSEBAG'
                                AND ami.wEffectYearMth <= @pYearMth
                                AND ( ami.wExpiryYearMth = ''
                                      OR ami.wExpiryYearMth >= @pYearMth
                                    )
                                AND ami.wLocationGrp = @pLocationGrp
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
        --AND @sIsShowStaffSalaryOnly = 'Y'
                       UNION ALL
                       SELECT   ISNULL(acMisc.RowID, 0) AS RowID ,
                                @pYearMth AS wYearMth ,
                                '' AS wLocationGrp ,
                                ISNULL(acMisc.wCompNo, 0) AS wCompNo ,
                                ami.wItemCName AS wCompName ,
                                ami.wSeqNo AS wSortSeq ,
                                ami.RowID AS wAccountingMiscItemRid ,
                                ami.wItemCd AS wAccountingMiscItemCd ,
                                ami.wItemCName wAccountingMiscItemCName ,
                                ami.wType AS wAccountingMiscItemType ,
                                ISNULL(acMisc.wCurrCode, 'HKD') AS wCurrCode ,
                                '' AS wRollType ,
                                ISNULL(acMisc.wAmt, 0) AS wAmt ,
                                ISNULL(acMisc.wStatus, 'A') AS wStatus ,
                                ISNULL(acMisc.wCrtBy, 0) AS wCrtBy ,
                                ISNULL(acMisc.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                ISNULL(acMisc.wUpdby, 0) AS wUpdby ,
                                ISNULL(acMisc.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                'N' AS RecordState ,
                                CASE WHEN @pGroup = 'EXPENSE' THEN 'N'
                                     ELSE 'Y'
                                END AS wIsShow
                       FROM     dbo.mAccountingMiscItem ami
                                LEFT JOIN dbo.eAccountingMisc AS acMisc ON acMisc.wAccountingMiscItemRid = ami.RowID
                                                                           AND ( acMisc.wYearMth = @pYearMth )
                                                                           AND ( acMisc.wStatus = @pStatus
                                                                                 OR @pStatus = ''
                                                                               )
                       WHERE    ami.wStatus = 'A'
              --AND ami.wType = 'IOU'
                                AND ami.wEffectYearMth <= @pYearMth
                                AND ( ami.wExpiryYearMth = ''
                                      OR ami.wExpiryYearMth >= @pYearMth
                                    )
                                AND ami.wLocationGrp = ''
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                                AND ( --@sIsShowStaffSalaryOnly = 'Y'OR
                                      @sIsSkip = 'N' )
                       UNION ALL
                       SELECT   ISNULL(acMisc.RowID, 0) AS RowID ,
                                @pYearMth AS wYearMth ,
                                @pLocationGrp AS wLocationGrp ,
                                ISNULL(acMisc.wCompNo, 0) AS wCompNo ,
                                '' AS wCompName ,
                                ami.wSeqNo AS wSortSeq ,
                                ami.RowID AS wAccountingMiscItemRid ,
                                ami.wItemCd AS wAccountingMiscItemCd ,
                                ami.wItemCName wAccountingMiscItemCName ,
                                ami.wType AS wAccountingMiscItemType ,
                                ISNULL(acMisc.wCurrCode, mc.wCurrCode) AS wCurrCode ,
                                mc.wRollType ,
                                ISNULL(acMisc.wAmt, 0) AS wAmt ,
                                ISNULL(acMisc.wStatus, 'A') AS wStatus ,
                                ISNULL(acMisc.wCrtBy, 0) AS wCrtBy ,
                                ISNULL(acMisc.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                ISNULL(acMisc.wUpdby, 0) AS wUpdby ,
                                ISNULL(acMisc.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                'N' AS RecordState ,
                                CASE WHEN @pGroup = 'EXPENSE' THEN 'Y'
                                     ELSE 'N'
                                END AS wIsShow
                       FROM     dbo.mAccountingMiscItem ami
                                INNER JOIN cteCompanyLst mc ON mc.wLocationGrp = ami.wLocationGrp
                                LEFT JOIN dbo.eAccountingMisc AS acMisc ON acMisc.wAccountingMiscItemRid = ami.RowID
                                                                           AND acMisc.wCompNo = mc.wCompNo
                                                                           AND acMisc.wCurrCode = mc.wCurrCode
                                                                           AND acMisc.wRollType = mc.wRollType
                                                                           AND ( acMisc.wYearMth = @pYearMth )
                                                                           AND ( acMisc.wStatus = @pStatus
                                                                                 OR @pStatus = ''
                                                                               )
                       WHERE    mc.wCompNo = 0
                                AND ami.wLocationGrp = 'philip02'
                                AND ami.wStatus = 'A'
                                AND ami.wType = 'CURRENCY'
                                AND ami.wEffectYearMth <= @pYearMth
                                AND ( ami.wExpiryYearMth = ''
                                      OR ami.wExpiryYearMth >= @pYearMth
                                    )
                                AND ami.wLocationGrp = @pLocationGrp
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                       UNION ALL
                       SELECT   ISNULL(acMisc.RowID, 0) AS RowID ,
                                @pYearMth AS wYearMth ,
                                @pLocationGrp AS wLocationGrp ,
                                ISNULL(acMisc.wCompNo, 0) AS wCompNo ,
                                ami.wItemCName AS wCompName ,
                                ami.wSeqNo AS wSortSeq ,
                                ami.RowID AS wAccountingMiscItemRid ,
                                ami.wItemCd AS wAccountingMiscItemCd ,
                                ami.wItemCName wAccountingMiscItemCName ,
                                ami.wType AS wAccountingMiscItemType ,
                                ISNULL(acMisc.wCurrCode, mc.wCurrCode) AS wCurrCode ,
                                mc.wRollType ,
                                ISNULL(acMisc.wAmt, 0) AS wAmt ,
                                ISNULL(acMisc.wStatus, 'A') AS wStatus ,
                                ISNULL(acMisc.wCrtBy, 0) AS wCrtBy ,
                                ISNULL(acMisc.wCrtDt, SYSDATETIME()) AS wCrtDt ,
                                ISNULL(acMisc.wUpdby, 0) AS wUpdby ,
                                ISNULL(acMisc.wUpdDt, SYSDATETIME()) AS wUpdDt ,
                                'N' AS RecordState ,
                                CASE WHEN @pGroup IN ( 'EXPENSE', 'MISC' ) THEN 'Y'
                                     ELSE 'N'
                                END AS wIsShow
                       FROM     dbo.mAccountingMiscItem ami
                                INNER JOIN cteCompanyLst mc ON mc.wLocationGrp = ami.wLocationGrp
                                LEFT JOIN dbo.eAccountingMisc AS acMisc ON acMisc.wAccountingMiscItemRid = ami.RowID
                                                                           AND acMisc.wCompNo = mc.wCompNo
                                                                           AND acMisc.wCurrCode = mc.wCurrCode
                                                                           AND acMisc.wRollType = mc.wRollType
                                                                           AND ( acMisc.wYearMth = @pYearMth )
                                                                           AND ( acMisc.wStatus = @pStatus
                                                                                 OR @pStatus = ''
                                                                               )
                       WHERE    mc.wCompNo = 0
                                AND ami.wStatus = 'A'
                                AND ami.wType = 'SINGLE_COLUMN'
                                AND ami.wEffectYearMth <= @pYearMth
                                AND ( ami.wExpiryYearMth = ''
                                      OR ami.wExpiryYearMth >= @pYearMth
                                    )
                                AND ami.wLocationGrp = @pLocationGrp
                                AND ( ami.wGroup = @pGroup
                                      OR @pGroup = ''
                                    )
                     )
            SELECT  RowID ,
                    wYearMth ,
                    wLocationGrp ,
                    wCompNo ,
                    wCompName ,
                    CASE WHEN @pGroup = 'MISC'
                              AND wCompNo = 30
                              AND wCurrCode = 'PHP' THEN 400
                         WHEN @pGroup = 'MISC'
                              AND wCompNo = 30
                              AND wCurrCode = 'CNY' THEN 401
                         WHEN @pGroup = 'MISC'
                              AND wCompNo = 30
                              AND wCurrCode = 'HKD' THEN 402
                         ELSE wSortSeq
                    END AS wSortSeq ,
                    wAccountingMiscItemRid ,
                    wAccountingMiscItemCd ,
                    wAccountingMiscItemCName ,
                    wAccountingMiscItemType ,
                    wCurrCode ,
                    wRollType ,
                    wAmt ,
                    wStatus ,
                    wCrtBy ,
                    wCrtDt ,
                    wUpdby ,
                    wUpdDt ,
                    RecordState
    --,
    --wIsShow
            FROM    cteAccountingMisc
            WHERE   wIsShow = 'Y'
            ORDER BY wSortSeq ,
                    wCurrCode;
-- wSeqNo;

    END;

GO
