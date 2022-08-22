SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossTranList]
    (
	  /*
		版面:查數易-->最近輸贏數
		exec [spq].[GetCustWinLossTranList] '1000010180','','20160101','20161001','','','',20,1,''
	  */
      @pAgentCodeIn VARCHAR(14) ,
      @pLineGrp AS VARCHAR(2) ,
      @pStartDate AS DATETIME ,
      @pEndDate AS DATETIME ,
      @pPlayType AS VARCHAR(10) ,
      @pChipType AS VARCHAR(1) ,
      @pSort AS VARCHAR(200) ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1 ,
      @pMsg AS NVARCHAR(100) OUTPUT
	)
AS
    BEGIN TRY
        SET NOCOUNT ON;

		DECLARE @sOpNewDbFlow  VARCHAR(1);
		SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();

        SET @pSort = CASE WHEN ISNULL(@pSort, '') = ''
                          THEN '|wStartTime_DESC|'
                          ELSE @pSort
                     END
        SET @pPlayType = ISNULL(@pPlayType, '');

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pStartDate, '1900-01-01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheBPlayTran VARCHAR(1),
				@sUseArcheCustWinLossTran VARCHAR(1),
				@sUseArcheRollTran VARCHAR(1);

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = ISNULL(@pStartDate, '1900-01-01') ;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheBPlayTran OUTPUT;

		SET @sTable = 'eCustWinLossTran';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

		SET @sTable = 'eRollTran';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheRollTran OUTPUT;		

        ;WITH    cteAgentBal
                  AS ( SELECT   mab.wAgentCodeIn ,
                                mab.wCurrCode ,
                                SUM(mab.wStoreCashChip) AS wStoreCashChip ,
                                SUM(mab.wMthInterestAmt) AS wMthInterestAmt
                       FROM     dbo.mAgentBal AS mab
                                INNER JOIN dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
                       GROUP BY mab.wAgentCodeIn ,
                                mab.wCurrCode
                     ),
				cteAllRollTran AS
					(
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
						UNION ALL
						Select RowID, wCardCode, wAgentStaffName, wIsOperateTran, wRefNoBPlay, 
						wTranNo, wAgentCodeIn, wCurrCode, wShowType from dbo.eRollTran WITH (nolock)
					),
				 cteAllBplayTranDtl AS
				 (
					SELECT RowID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd
					UNION ALL
					SELECT RowID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WHERE @sUseArcheBPlayTran = 'Y'
				 ),
				 cteAllCustWinLossTran AS 
				 (
					SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
					wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wRealEndTime, wCurrCode, wAgentType,
					wOperateType, wPlayType, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wRouteUsrID, wRouteSessionID
					FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
					UNION ALL
					SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
					wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wRealEndTime, wCurrCode, wAgentType,
					wOperateType, wPlayType, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wRouteUsrID, wRouteSessionID 
					FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCustWinLossTran = 'Y'
				 ),
				 cteAllOperateTranDtl AS (
					 SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM dbo.eOperateTranDtl AS eotd
					--  UNION ALL
					--  SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
				 ),
				 cteAllRollTranDtlBPlay AS (
					 SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp
					 UNION ALL
					 SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM arch.vwRollTranDtlBPlay AS vrtdbp WHERE @sUseArcheBPlayTran = 'Y'
				 ),
                cteData
                  AS ( SELECT   cwt.RowID ,
                                c.wLocation AS wCompLocation ,
                                c.wLocationGrp AS wCompLocationGrp ,
                                cwt.wCompNo ,
                                cwt.wCageCodeIn ,
                                cwt.wRollTranNo ,
                                cwt.wDate ,
                                ISNULL(mc.wCustCName, N'') AS wCustName ,
                                cwt.wCapitalAmt ,
                                cwt.wCapitalRemark ,
                                cwt.wLeaveRemark ,
                                cwt.wCustRemark ,
                                cwt.wLikeRemark ,
                                cwt.wStartTime ,
                                cwt.wEndTime ,
                                cwt.wWinLoss ,
                                cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) AS wWinLossHKD ,
                                cwt.wTableCodeIn ,
                                cwt.wRealStartTime ,
                                cwt.wCurrCode ,
                                cwt.wFxRate ,
                                cwt.wOperateType ,
                                cwt.wPlayType ,
                                cwt.wRealEndTime ,
                                cwt.wStatus ,
                                cwt.wRemark ,
                                cwt.wUpdBy ,
                                cwt.wUpdDt ,
                                a.wAgentCodeIn ,
                                a.wAgentCode ,
                                rt.wCardCode ,
                                a.wLineGrp ,
                                a.wViewGrp ,
                                a.wCName AS wAgentCName ,
                                a.wEName AS wAgentEName ,
                                a.wCreateDate ,
                                a.wAccountType ,
                                a.wSort1 ,
                                a.wSort2 ,
                                a.wSort3 ,
                                ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt ,
			--,ISNULL(ct.wCapitalAmt, 0) AS wShareAmt		
                                ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip ,
                                cwt.wCustomerRid ,
                                rt.wAgentStaffName ,
                                u.wCName AS wUpdByCName ,
                                c.wCName AS wCompCName ,
                                cwt.wRollingAmt ,
                                cwt.wBatchNo ,
                                a.wAgentCode_Display ,
                                d.wTableCName AS wTableName ,
                                d.wRoomCName ,
                                mc.wEliteCodeIn ,
                                rt.wIsOperateTran ,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS BIGINT) ELSE otd.RowID END) AS wOperateTranDtlRID,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusOperate END) AS wOpStatusOperate,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusPlace END) AS wOpStatusPlace,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wAmount END) AS wOpAmount,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wRolling END) AS wOpRolling,
								(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wWinLoss END) AS wOpWinLoss,
                                cwt.wRouteUsrID ,
                                cwt.wRouteSessionID ,
                                rt.wRefNoBPlay ,
                                bpd.wSeqNo AS wBPlaySeqNo ,
                                cwt.wAgentType
                       FROM     cteAllCustWinLossTran AS cwt
                                LEFT OUTER JOIN cteAllRollTran AS rt WITH (nolock) ON cwt.wRollTranNo = rt.wTranNo
                                LEFT OUTER JOIN cteAllRollTranDtlBPlay AS rbp ON rbp.wTranNo = rt.wTranNo
                                LEFT OUTER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
		--LEFT OUTER JOIN dbo.eCreditTran AS ct
		--	ON rt.wAgentCodeIn = ct.wAgentCodeIn
		--		AND ct.wStatus = 'O'
                                LEFT OUTER JOIN dbo.mUsr AS u WITH ( NOLOCK ) ON u.RowID = cwt.wUpdBy
                                LEFT OUTER JOIN dbo.mCompany AS c WITH ( NOLOCK ) ON c.wCompNo = cwt.wCompNo
                                LEFT OUTER JOIN dbo.mCustomer AS mc ON cwt.wCustomerRid = mc.RowID
                                LEFT OUTER JOIN dbo.mTable AS d WITH ( NOLOCK ) ON d.wTableCodeIn = cwt.wTableCodeIn
                                LEFT OUTER JOIN cteAgentBal AS ab ON rt.wAgentCodeIn = ab.wAgentCodeIn
                                                              AND rt.wCurrCode = ab.wCurrCode
                                LEFT OUTER JOIN cteAllOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo
                                LEFT OUTER JOIN cteAllBplayTranDtl AS bpd ON bpd.RowID = rbp.wBPlayTranDtlRID
                       WHERE    a.wAgentCodeIn = @pAgentCodeIn
                                AND ( @pLineGrp = ''
                                      OR a.wLineGrp = @pLineGrp
                                      OR a.wViewGrp = @pLineGrp
                                    )
                                AND ( cwt.wDate >= ISNULL(@pStartDate,
                                                          '1900-01-01') )
                                AND ( cwt.wDate <= ISNULL(@pEndDate,
                                                          '2099-12-31') )
                                AND ( @pPlayType = ''
                                      OR cwt.wPlayType = @pPlayType
                                    )
                                AND ( @pChipType = ''
                                      OR ( @pChipType = 'A'
                                           AND ISNULL(rt.wShowType, '') IN (
                                           '', 'BX', 'E' )
                                         )
                                      OR ( @pChipType = 'B'
                                           AND ISNULL(rt.wShowType, '') IN (
                                           'B','BG', 'BE' )
                                         )
                                    )
                     ),
                cteCnt
                  AS ( SELECT   COUNT(cd.RowID) AS wCnt
                       FROM     cteData cd
                     )
            SELECT  *
            FROM    cteData cd ,
                    cteCnt cc
            ORDER BY  CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) = 1
                          THEN wStartTime
                     END DESC ,
                    CASE WHEN CHARINDEX('|wStartTime|', @pSort) = 1
                         THEN wStartTime
                    END ,
                    CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) = 1
                         THEN cd.wCompCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCompCName|', @pSort) = 1
                         THEN cd.wCompCName
                    END ,
                    CASE WHEN CHARINDEX('|wCustName_DESC|', @pSort) = 1
                         THEN cd.wCustName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCustName|', @pSort) = 1
                         THEN cd.wCustName
                    END ,
                    CASE WHEN CHARINDEX('|wEndTime_DESC|', @pSort) = 1
                         THEN cd.wEndTime
                    END DESC ,
                    CASE WHEN CHARINDEX('|wEndTime|', @pSort) = 1
                         THEN cd.wEndTime
                    END ,
                    CASE WHEN CHARINDEX('|wWinLossHKD_DESC|', @pSort) = 1
                         THEN cd.wWinLossHKD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLossHKD|', @pSort) = 1
                         THEN cd.wWinLossHKD
                    END ,
                    CASE WHEN CHARINDEX('|wPlayType_DESC|', @pSort) = 1
                         THEN cd.wPlayType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPlayType|', @pSort) = 1
                         THEN cd.wPlayType
                    END ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay_DESC|', @pSort) = 1
                         THEN cd.wRefNoBPlay
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay|', @pSort) = 1
                         THEN cd.wRefNoBPlay
                    END ,
                    CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) = 1
                         THEN cd.wCurrCode
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrCode|', @pSort) = 1 
						THEN cd.wCurrCode
					END ,
                    CASE WHEN CHARINDEX('|wWinLoss_DESC|', @pSort) = 1
                         THEN cd.wWinLoss
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLoss|', @pSort) = 1 
						THEN cd.wWinLoss
                    END , 
					 CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) > 1
                          THEN wStartTime
                     END DESC ,
                    CASE WHEN CHARINDEX('|wStartTime|', @pSort) > 1
                         THEN wStartTime
                    END ,
                    CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) > 1
                         THEN cd.wCompCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCompCName|', @pSort) > 1
                         THEN cd.wCompCName
                    END ,
                    CASE WHEN CHARINDEX('|wCustName_DESC|', @pSort) > 1
                         THEN cd.wCustName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCustName|', @pSort) > 1
                         THEN cd.wCustName
                    END ,
                    CASE WHEN CHARINDEX('|wEndTime_DESC|', @pSort) > 1
                         THEN cd.wEndTime
                    END DESC ,
                    CASE WHEN CHARINDEX('|wEndTime|', @pSort) > 1
                         THEN cd.wEndTime
                    END ,
                    CASE WHEN CHARINDEX('|wWinLossHKD_DESC|', @pSort) > 1
                         THEN cd.wWinLossHKD
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLossHKD|', @pSort) > 1
                         THEN cd.wWinLossHKD
                    END ,
                    CASE WHEN CHARINDEX('|wPlayType_DESC|', @pSort) > 1
                         THEN cd.wPlayType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wPlayType|', @pSort) > 1
                         THEN cd.wPlayType
                    END ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay_DESC|', @pSort) > 1
                         THEN cd.wRefNoBPlay
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRefNoBPlay|', @pSort) > 1
                         THEN cd.wRefNoBPlay
                    END ,
                    CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) > 1
                         THEN cd.wCurrCode
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurrCode|', @pSort) > 1 
						THEN cd.wCurrCode
					END ,
                    CASE WHEN CHARINDEX('|wWinLoss_DESC|', @pSort) > 1
                         THEN cd.wWinLoss
                    END DESC ,
                    CASE WHEN CHARINDEX('|wWinLoss|', @pSort) > 1 
						THEN cd.wWinLoss
                    END															
			--cd.wStartTime DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS					
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE )

        SET @pMsg = ''
    END TRY

    BEGIN CATCH
        SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
        DECLARE @ErrMsg AS NVARCHAR(4000) ,
            @ErrSeverity AS INT ,
            @dRtnCode AS INT;

        SELECT  @ErrMsg = ERROR_MESSAGE() ,
                @ErrSeverity = ERROR_SEVERITY();

        EXEC [spa].[WriteErrorLog]
		--(
            @pMainCompNo = NULL, @pCompNo = NULL,
            @pLogCode = '[spq].[GetCustWinLossTranList]' -- Name of stored procedure or predined event code
            , @pLogInfo = @ErrMsg -- User define log message
            , @pRtnCode = @dRtnCode OUTPUT, @pErrMsg = @ErrMsg OUTPUT;

	--)
        RAISERROR (
			@ErrMsg,
			@ErrSeverity,
			1
			);
    END CATCH
GO
