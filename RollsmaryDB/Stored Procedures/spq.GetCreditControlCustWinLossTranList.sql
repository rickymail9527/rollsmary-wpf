SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- exec [spq].[GetCreditControlCustWinLossTranList] '','','20140101','20160101','','','','',20,1,''
CREATE PROCEDURE [spq].[GetCreditControlCustWinLossTranList]
    (
      @pAgentCodeIn VARCHAR(14) ,
      @pLineGrp AS VARCHAR(2) ,
      @pStartDate AS DATETIME ,
      @pEndDate AS DATETIME ,
      @pPlayType AS VARCHAR(10) ,
      @pChipType AS VARCHAR(1) ,
	  @pIncludeDownLine CHAR(1),
      @pSort AS VARCHAR(200) ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1 ,
      @pMsg AS NVARCHAR(100) OUTPUT
	)
AS
    BEGIN TRY
	--begin
	--Declare @Result table
	--(
	--	RowID bigInt,
	--	wCompLocation nvarchar(30),
	--	wCompLocationGrp varchar(15),
	--	wCompNo	int,
	--	wCageCodeIn varchar(14),
	--	wRollTranNo varchar(14),
	--	wDate date,
	--	wCustName nvarchar(50),
	--	wCapitalAmt numeric(18,4),
	--	wCapitalRemark nvarchar(1000),
	--	wLeaveRemark nvarchar(200),
	--	wCustRemark nvarchar(200),
	--	wLikeRemark nvarchar(200),
	--	wStartTime datetime,
	--	wEndTime	datetime,
	--	wWinLoss numeric(18,4),
	--	wWinLossHKD numeric(18,4),
	--	wTableCodeIn varchar(14),
	--	wRealStartTime datetime,
	--	wCurrCode varchar(3),
	--	wFxRate numeric(12,6),
	--	wOperateType varchar(5),
	--	wPlayType varchar(10),
	--	wRealEndTime datetime,
	--	wStatus char(1),
	--	wRemark nvarchar(200),
	--	wUpdBy bigint,
	--	wUpdDt datetime,
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wCardCode nvarchar(5),
	--	wLineGrp nvarchar(10),
	--	wViewGrp nvarchar(10),
	--	wAgentCName nvarchar(30),
	--	wAgentEName nvarchar(40),
	--	wCreateDate date,
	--	wAccountType varchar(10),
	--	wSort1 nvarchar(20),
	--	wSort2 nvarchar(20),
	--	wSort3 nvarchar(20),
	--	wMthInterestAmt numeric(18,6),
	--	wStoreCashChip numeric(18,6),
	--	wCustomerRid bigint,
	--	wAgentStaffName nvarchar(50),
	--	wUpdByCName nvarchar(30),
	--	wCompCName nvarchar(30),
	--	wCageCName nvarchar(30),
	--	wRollingAmt numeric(18,6),
	--	wBatchNo varchar(14),
	--	wAgentCode_Display nvarchar(30),
	--	wTableName nvarchar(30),
	--	wRoomCName nvarchar(50),
	--	wEliteCodeIn varchar(14),
	--	wIsOperateTran char(1),
	--	wOperateTranDtlRID bigint,
	--	wOpStatusOperate varchar(5),
	--	wOpStatusPlace varchar(5),
	--	wOPAmount numeric(18,4),
	--	wOpRolling numeric(18,4),
	--	wOpWinLoss numeric(18,4),
	--	wRouteUsrID varchar(50),
	--	wRouteSessionID varchar(50),
	--	wRefNoBPlay varchar(200),
	--	wBPlaySeqNo int,
	--	wAgentType varchar(15),
	--	wCnt int
	--)
	-- Select * from @Result

        SET NOCOUNT ON;

        DECLARE @sUseArch VARCHAR(1)
	    SELECT @sUseArch = dbo.fnGetUseArch(@pStartDate)
        
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = ''
                          THEN '|wStartTime_DESC|'
                          ELSE @pSort
                     END
        SET @pPlayType = ISNULL(@pPlayType, '')
		
		CREATE TABLE #sAgentLvl(
			wAgentCodeIn  VARCHAR(14)
		)
		
		DECLARE @sDefaultMainCompNo AS INT
		Declare @sYearMth AS VARCHAR(6)

		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(0, '')
		
		SELECT @sYearMth = dbo.fnGetNowPeriodYearMonth(@sDefaultMainCompNo);
	

	IF (@pIncludeDownLine = 'Y') BEGIN
		INSERT INTO #sAgentLvl
		SELECT mal.wAgentCodeIn
		 FROM  dbo.mAgentLevel mal
		WHERE    mal.wLvlAgentCodeIn = @pAgentCodeIn
				
                AND ( mal.wEffectYearMth <= @sYearMth
                AND ( mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth))
	END
	ELSE BEGIN
		INSERT INTO #sAgentLvl
		SELECT @pAgentCodeIn
	END
		;

        WITH    cteAgentBal
                  AS ( SELECT   mab.wAgentCodeIn ,
                                mab.wCurrCode ,
                                SUM(mab.wStoreCashChip) AS wStoreCashChip ,
                                SUM(mab.wMthInterestAmt) AS wMthInterestAmt
                       FROM     dbo.mAgentBal AS mab
                                INNER JOIN dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
								INNER JOIN dbo.mCage AS cg ON cg.wCageCodeIn = mab.wCageCodeIn
                       GROUP BY mab.wAgentCodeIn ,
                                mab.wCurrCode
                     ),
				 cteAllRollTran AS
					(
						Select wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wRefNoBPlay,wCardCode, wCurrCode, wShowType from arch.vwRollTran WITH (nolock)
						UNION ALL
						Select wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wRefNoBPlay,wCardCode, wCurrCode, wShowType from dbo.eRollTran WITH (nolock)
					),
				cteAllBplayTranDtl
				 AS (
				    SELECT RowID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
				    UNION ALL
				    SELECT RowID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
				 ),
				 cteAllCustWinLossTran AS (
					SELECT ecwlt.RowID, ecwlt.wCompNo, ecwlt.wCageCodeIn, ecwlt.wRollTranNo, ecwlt.wDate, ecwlt.wCapitalAmt, ecwlt.wCapitalRemark, ecwlt.wLeaveRemark, ecwlt.wCustRemark,
					ecwlt.wLikeRemark, ecwlt.wStartTime, ecwlt.wEndTime, ecwlt.wWinLoss, ecwlt.wAgentType, ecwlt.wTableCodeIn, ecwlt.wRealStartTime, ecwlt.wCurrCode, ecwlt.wFxRate, ecwlt.wOperateType,
					ecwlt.wRealEndTime, ecwlt.wStatus, ecwlt.wRemark, ecwlt.wUpdBy, ecwlt.wUpdDt, ecwlt.wPlayType, ecwlt.wCustomerRid, ecwlt.wRollingAmt, ecwlt.wBatchNo, ecwlt.wRouteUsrID, ecwlt.wRouteSessionID 
					FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
					UNION ALL
					SELECT  vcwlt.RowID, vcwlt.wCompNo, vcwlt.wCageCodeIn, vcwlt.wRollTranNo, vcwlt.wDate, vcwlt.wCapitalAmt, vcwlt.wCapitalRemark, vcwlt.wLeaveRemark, vcwlt.wCustRemark,
					vcwlt.wLikeRemark, vcwlt.wStartTime, vcwlt.wEndTime, vcwlt.wWinLoss, vcwlt.wAgentType, vcwlt.wTableCodeIn, vcwlt.wRealStartTime, vcwlt.wCurrCode, vcwlt.wFxRate, vcwlt.wOperateType,
					vcwlt.wRealEndTime, vcwlt.wStatus, vcwlt.wRemark, vcwlt.wUpdBy, vcwlt.wUpdDt, vcwlt.wPlayType, vcwlt.wCustomerRid, vcwlt.wRollingAmt, vcwlt.wBatchNo, vcwlt.wRouteUsrID, vcwlt.wRouteSessionID  
					FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArch = 'Y'
				 ),
				 cteAllOperateTranDtl AS (
				    SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM dbo.eOperateTranDtl AS eotd
				    -- UNION ALL
				    -- SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
				 ),
				 cteAllRollTranDtlBPlay AS (
					 SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp
					 UNION ALL
					 SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM arch.vwRollTranDtlBPlay AS vrtdbp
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
								cg.wCName AS wCageCName,
                                cwt.wRollingAmt ,
                                cwt.wBatchNo ,
                                a.wAgentCode_Display ,
                                d.wTableCName AS wTableName ,
                                d.wRoomCName ,
                                mc.wEliteCodeIn ,
                                rt.wIsOperateTran ,
                                otd.RowID AS wOperateTranDtlRID ,
                                otd.wStatusOperate AS wOpStatusOperate ,
                                otd.wStatusPlace AS wOpStatusPlace ,
                                otd.wAmount AS wOpAmount ,
                                otd.wRolling AS wOpRolling ,
                                otd.wWinLoss AS wOpWinLoss ,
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
								LEFT OUTER JOIN dbo.mCage AS cg WITH ( NOLOCK ) ON cg.wCageCodeIn = cwt.wCageCodeIn
                                LEFT OUTER JOIN dbo.mCustomer AS mc ON cwt.wCustomerRid = mc.RowID
                                LEFT OUTER JOIN dbo.mTable AS d WITH ( NOLOCK ) ON d.wTableCodeIn = cwt.wTableCodeIn
                                LEFT OUTER JOIN cteAgentBal AS ab ON rt.wAgentCodeIn = ab.wAgentCodeIn
                                                              AND rt.wCurrCode = ab.wCurrCode
                                LEFT OUTER JOIN cteAllOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo
                                LEFT OUTER JOIN cteAllBplayTranDtl AS bpd ON bpd.RowID = rbp.wBPlayTranDtlRID
								INNER JOIN #sAgentLvl ml ON a.wAgentCodeIn  = ml.wAgentCodeIn
                       WHERE    
                                 ( @pLineGrp = ''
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
            ORDER BY CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) = 1
                          THEN cd.wStartTime
                     END DESC ,
                    CASE WHEN CHARINDEX('|wStartTime|', @pSort) = 1
                         THEN cd.wStartTime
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
                    END,
CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) > 1
                          THEN cd.wStartTime
                     END DESC ,
                    CASE WHEN CHARINDEX('|wStartTime|', @pSort) > 1
                         THEN cd.wStartTime
                    END ,
                    CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) > 1
                         THEN cd.wCompCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCompCName|', @pSort) > 1
                         THEN cd.wCompCName
                    END ,
					CASE WHEN CHARINDEX('|wCageCName_DESC|', @pSort) > 1
                         THEN cd.wCageCName
                    END ,
					CASE WHEN CHARINDEX('|wCageCName|', @pSort) > 1
                         THEN cd.wCageCName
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

        EXEC spa.WriteErrorLog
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
--end
GO
