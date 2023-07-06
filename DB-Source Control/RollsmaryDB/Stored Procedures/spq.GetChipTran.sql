SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTran]
/*
 版面： 存單管理，存卡管理
 --2020-03-30_18:30:02 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
 --2020-04-30_15:23 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
 --2020-06-01 OP#38394,HIDE前外團櫃,之前用Rowid排除,改為統一方法
-- exec [spq].[GetChipTran] '','', '','macau','',0,'HKD','2015-06-23 10:50:04', '2015-06-25 17:51:46.3169829','B','','O','','N','Y','',1,30
-- exec [spq].[GetChipTran] '','', '','macau','',0,'HKD','2015-06-23 10:50:04', '2015-06-25 17:51:46.3169829','B','','O','','N','N','',1,30
	exec [spq].[GetChipTran] 
	null,
	'', 
	'',
	'philippines',
	'', 
	33,
	'3300000001',
	'HKD',
	null,
	null,
	'I',
	' ',
	'',
	'',
	'N',
	'N',
	'N',
	'A',
	1,
	2000
*/
    @pAgentCodeIn VARCHAR(14) ,
    @pAgentCName NVARCHAR(30) ,
    @pLineGrp NVARCHAR(10) ,
    @pLocation VARCHAR(50) ,
    @pLocationGrp VARCHAR(15) ,
    @pCompNo INT ,
	@pCageCodeIn VARCHAR(14) ,
    @pCurrCode CHAR(3) ,
    @pFmDate DATETIME2 ,
    @pToDate DATETIME2 ,
    @pType CHAR(1) ,--'I'/'B'  I存單管理,  B存卡管理
    @pTranType VARCHAR(2) ,
    @pStatus CHAR(1) ,
    @pDepositor NVARCHAR(30) ,
	@pIsInternal VARCHAR(1) = 'Y', --'Y'/'N', Y指顯示內部卡流水帳， N指不顯示內部卡流水帳
	@pIsIncForeignGrp VARCHAR(1) = 'Y', --'Y'/ 'N', Y指包括外團數，N指不包括外團數
	@pIsShowBPlay_B VARCHAR(1) = 'N', -- 'A'/'Y'/'N' --------------Y = 出一條龍/B數存單 N = 唔出 A = 咩都出
    @pSort VARCHAR(200) ,
    @pPageNum INT ,
    @pPageSize INT,
	@pIsSysTran VARCHAR(5) = 'N' ----'Y'/'N', N＝顯示非系統操作　Y＝顯示全部
AS
    BEGIN
/*	
	-- For dbml
	DECLARE @result TABLE
    (	
		wRecordCount		INT,
		RowID	bigint	not NULL,
		wCompLocation	varchar(50)	NULL,
		wCompLocationGrp	varchar(15)	NULL,
		wCompNo	int	not NULL,
		wCageCodeIn	varchar(14)	not NULL,
		wDate	date	not NULL,
		wCurDateTime	datetime2	not NULL,
		wShift	char(1)	not NULL,
		wOrgDate	datetime2	not NULL,
		wCounter	varchar(2)	not NULL,
		wTranType	varchar(2)	not NULL,
		wAgentCodeIn	varchar(14)	not NULL,
		wDepositor	NVARCHAR(30)	NULL,
		wRefNo	varchar(15)	NULL,
		wChipCode	varchar(10)	not NULL,
		wCashChip	numeric	not NULL,
		wNNChip	numeric	not NULL,
		wCashChip_ToNew	numeric	NULL,
		wNNChip_ToNew	numeric	NULL,
		wStoreType	varchar(10)	NULL,
		wType	char(1)	NULL,
		wRemark	nvarchar(1500)	NULL,
		wStatus	char(1)	NULL,
		wLastSettleDate	date	NULL,
		wTotSetAmt_Cash	numeric	NULL,
		wTotSetAmt_NN	numeric	NULL,
		wGrpTotAmt_Cash	numeric	NULL,
		wLocGrpTotAmt_Cash	numeric	NULL,
		wPeriodCodeIn	varchar(14)	NULL,
		wPrtPage	int	NULL,
		wPrtRow	int	NULL,
		wLinkRefNo	varchar(15)	NULL,
		wMonthlyRowID	bigint	NULL,
		wGuid	varchar(30)	NULL,
		wUpdBy	bigint	NULL,
		wUpdDt	datetime2	NULL,
		wIsInternal	char(1)	not NULL,
		wIsTransfer	char(1)	not NULL,
		wInterestYearMth	varchar(6)	NULL,
		wIsInterest	char(1)	not NULL,
		wAuthBy	bigint	NULL,
		wCompCName	nvarchar(30)	not NULL,
		wCurrCode	varchar(3)	NULL,
		wCurrCName	nvarchar(20)	not NULL,
		wFxRate	numeric	NULL,
		wToken	varchar(40)	NULL,
		wIOURefNo	varchar(15)	NULL,
		wTotalAmount	NUMERIC		NULL,
		wSysRemark	nvarchar(1500)	NULL,
		wAgentCode	nvarchar(20)	not NULL,
		wAgentCode_Old	nvarchar(20)	NULL,
		wAgentCode_Src	nvarchar(20)	NULL,
		wAgentCName	nvarchar(50)	NULL,
		wAgentEName	nvarchar(40)	NULL,
		wUpLvlAgentCodeIn	varchar(14)	NULL,
		wAllLevelAgentCodeIn	varchar(200)	NULL,
		wLineGrp	nvarchar(10)	NULL,
		wViewGrp	nvarchar(10)	NULL,
		wTel	nvarchar(150)	NULL,
		wUpdByCName	nvarchar(30)	NULL,
		wCashPendingAmount	NUMERIC		NULL,
		wNNPendingAmount	NUMERIC		NULL,
		wAgentCode_Display	nvarchar(30)	NULL,
		wTotalPendingAmount	NUMERIC		NULL,
		wTotalSetAmt	NUMERIC		NULL,
		wNewRefNo	VARCHAR(10)		NULL,
		wAuthCName	nvarchar(30)	NULL,
		wCustomerRowID	bigint	NULL,
		wIsForeignGrp	VARCHAR(5)		NULL,
		wCageCName	nvarchar(30)	not NULL,
		wIsSysTran	VARCHAR(5)		NULL,
		wCanWithdraw varchar(1) not null,
		wRelatedRefNo VarChar(50),
		wBatchGuid			VARCHAR(30),
		wPlayType	VarChar(15),
		wDept Nvarchar(50)
    )

	SELECT * FROM @result					
	return;
	--*/
        SET NOCOUNT ON;

        --DECLARE @sUseArch VARCHAR(1)
	    --SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFmDate, '1900-01-01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheChipTran VARCHAR(1);

		SET @sTable = 'eChipTran';
		SET @sDateTime = ISNULL(@pFmDate, '1900-01-01') ;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheChipTran OUTPUT; 	

        DECLARE @dFirstRow AS INT ,
            @dLastRow AS INT;

        SET @pPageSize = ISNULL(@pPageSize, 0);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        SET @pLocationGrp = ISNULL(@pLocationGrp, '')
        SET @pLineGrp = ISNULL(@pLineGrp, '')
        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '')
        SET @pAgentCName = ISNULL(@pAgentCName, '')
        SET @pCurrCode = ISNULL(@pCurrCode, '')
        SET @pStatus = ISNULL(@pStatus, '')
        SET @pTranType = ISNULL(@pTranType, '')
        SET @pDepositor = ISNULL(@pDepositor, '')
		SET @pIsInternal = ISNULL(@pIsInternal, 'Y')
		SET @pIsIncForeignGrp = ISNULL(@pIsIncForeignGrp, 'Y')
		SET @pIsShowBPlay_B = ISNULL(@pIsShowBPlay_B, 'N')
		SET @pIsSysTran = ISNULL(@pIsSysTran, 'N')

		--外線團
		SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
		INTO #sCompanyLineGrp
		FROM dbo.mCompanyLineGrp AS mclg 
		WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
		ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

		--default sorting
        IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     mFunctionSort
                               WHERE    wFunctionCd = CASE WHEN @pType = 'I' THEN 'CHIPTRAN_I_LST' ELSE 'CHIPTRAN_B_LST' END
                             )
            END

        IF @pPageSize <= 0
            SET @pPageSize = 0;

        SELECT  @dFirstRow = ( @pPageNum - 1 ) * @pPageSize + 1 ,
                @dLastRow = @pPageNum * @pPageSize;

        WITH    cteComp
                  AS ( SELECT   mCompany.wCompNo ,
								mc.wCageCodeIn ,
                                mCompany.wLocation ,
                                mCompany.wLocationGrp ,
                                mCompany.wCName , 
								mc.wCName AS wCageCName
                       FROM     dbo.mCage AS mc(NOLOCK)
								INNER JOIN mCompany(NOLOCK) ON mCompany.wCompNo = mc.wCompNo
                       WHERE    mCompany.wStatus = 'A'
								AND mc.wStatus = 'A'
                                AND ( ISNULL(@pLocationGrp, '') = ''
                                      OR mCompany.wLocationGrp = @pLocationGrp
                                    )
                                AND ( @pCompNo = 0
                                      OR mCompany.wCompNo = @pCompNo
                                    )
                                AND ( mCompany.wLocation = @pLocation
                                      OR ISNULL(@pLocation, '') = ''
                                    )
								AND ( mc.wCageCodeIn = @pCageCodeIn
                                      OR ISNULL(@pCageCodeIn, '') = ''
                                    )
                     ),
				cteForeignGrp 
					AS(
						SELECT
							wLineGrp,
							wCompNo,
							wCageCodeIn
						FROM
							mCompanyLineGrp(NOLOCK)
						WHERE
							wLineGrp <> ''
							AND wHaveCounter = 1
							AND wExpireYearMth = ''
							AND ( @pCompNo = 0
								  OR ( wCompNo = @pCompNo ) )
							AND ( wCageCodeIn = @pCageCodeIn
								  OR ISNULL(@pCageCodeIn, '') = '' )
					),
                cteAgent
                  AS ( SELECT   wAgentCodeIn ,
                                wAgentCode,
                                wAgentCode_Old ,
                                wAgentCode_Src ,
                                wAgentCode_Display,
                                wCName ,
                                wEName ,
                                wUpLvlAgentCodeIn ,
                                wAllLevelAgentCodeIn ,
                                wLineGrp ,
                                wViewGrp ,
                                wTel
                       FROM     mAgent(NOLOCK)
                       WHERE    ( @pLineGrp = ''
                                      OR wLineGrp = @pLineGrp
									  OR wViewGrp = @pLineGrp   --2017-4-24  R#30577 加上LineGrp處理
                                    )
								AND ( @pAgentCodeIn = ''
                                      OR wAgentCodeIn = @pAgentCodeIn
                                    )
                                AND ( @pAgentCName = ''
                                      OR wCName LIKE @pAgentCName + '%'
                                    )             
					),
				cteAllChipTranMapping AS (
					SELECT RowID, wChipTranRid, wType FROM dbo.eChipTranMapping AS ect WITH (nolock)
					UNION ALL
					SELECT RowID, wChipTranRid, wType FROM arch.vwChipTranMapping AS vct WITH (nolock) 
				),
				cteAllChipTran AS (
					SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
					wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
					wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
					wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
					wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
					wLineGrp, wIsSysTran = CASE WHEN (CHARINDEX('STC', ect.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ect.wGuid) > 0) THEN 'N' ELSE 'Y' END
					FROM dbo.eChipTran AS ect WITH (nolock)
					UNION ALL
					SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
					wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
					wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
					wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
					wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
					wLineGrp, wIsSysTran = CASE WHEN (CHARINDEX('STC', vct.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vct.wGuid) > 0) THEN 'N' ELSE 'Y' END
					FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
				),
                cteChipTran
                  AS ( SELECT   ct.RowID ,
                                ct.wCompNo ,
                                ct.wAgentCodeIn ,
                                ct.wAuthBy ,
                                ct.wCustomerRid ,
                                ct.wCurrCode ,
                                ct.wCageCodeIn ,
                                ct.wDate ,
                                ct.wCurDateTime ,
                                ct.wShift ,
                                ct.wIsInternal ,
                                ct.wIsTransfer ,
                                ct.wOrgDate ,
                                ct.wCounter ,
                                ct.wTranType ,
                                ct.wRefNo ,
                                ct.wChipCode ,
                                ct.wCashChip ,
                                ct.wNNChip ,
                                ct.wCashChip_ToNew ,
                                ct.wNNChip_ToNew ,
                                ct.wStoreType ,
                                ct.wType ,
                                ct.wRemark ,
                                ct.wStatus ,
                                ct.wLastSettleDate ,
                                ct.wTotSetAmt_Cash ,
                                ct.wTotSetAmt_NN ,
                                ct.wGrpTotAmt_Cash ,
                                ct.wLocGrpTotAmt_Cash ,
                                ct.wPeriodCodeIn ,
                                ct.wPrtPage ,
                                ct.wPrtRow ,
                                ct.wLinkRefNo ,
                                ct.wMonthlyRowID ,
                                ct.wGuid ,
                                ct.wUpdBy ,
                                ct.wUpdDt ,
                                ct.wInterestYearMth ,
                                ct.wIsInterest ,
                                ct.wFxRate ,
                                ct.wToken ,
                                ct.wIOURefNo ,
                                ct.wSysRemark ,
								ct.wLineGrp ,
                                c.wLocation AS wCompLocation ,
                                c.wLocationGrp AS wCompLocationGrp ,
                                c.wCName AS wCompCName ,
								c.wCageCName,
								ct.wIsSysTran
                       FROM     cteAllChipTran ct ( NOLOCK )
                                INNER JOIN cteComp c ON ct.wCompNo = c.wCompNo AND c.wCageCodeIn = ct.wCageCodeIn
								INNER JOIN mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
								LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
								OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
									WHERE a.wLineGrp = mclg.wLineGrp
										AND ct.wCompNo = mclg.wCompNo 
										AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg2
                       WHERE    ( @pCurrCode = ''
                                  OR ct.wCurrCode = @pCurrCode
                                )
                                AND ( ( @pFmDate IS NULL
                                        AND @pToDate IS NULL
                                      )
                                      OR ct.wCurDateTime BETWEEN @pFmDate AND @pToDate
                                    )
                                AND ( @pAgentCodeIn = ''
                                      OR ct.wAgentCodeIn = @pAgentCodeIn
                                    )
                                AND ( @pStatus = ''
                                      OR ct.wStatus = @pStatus
                                    )
                                AND ( @pTranType = ''
                                      OR ct.wTranType = @pTranType
                                    )
                                AND ct.wType = @pType
								AND ( @pIsInternal = 'Y' 
								      OR ct.wIsInternal = @pIsInternal
									)	
								AND ct.wIsInterest = 'N'
								----2020-03-30_18:30:02 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
								--AND ct.RowID NOT IN(2900097939,2900097940,2900097942,2900097945,2900097946,2900097923,2900097924,2900097925,2900097926,2900097927,2900097928,2900097929,2900097930,2900097931,2900097932,2900097933,2900097934,2900097935,2900097936,2900097937,2900097938,2900097941,2900097943,2900097944,2900097947,2900097948,2900097949,86000001428898,86000001428899,86000001428900,86000001428901,86000001428902,86000001428903,86000001428904,86000001428905,86000001428906,86000001428907,86000001428908,86000001428909,86000001428910,86000001428911,86000001428912,86000001428913,86000001428914,86000001428915,86000001428916,86000001428917,86000001428918,86000001428919,86000001428920,86000001428921,86000001428922,86000001428923,86000001428924,86000001428925,86000001428926,86000001428927,86000001428928,86000001428929,86000001428930,86000001428931,86000001428932,86000001428933,86000001428934,86000001428935,86000001428936)
								----2020-04-30_15:23 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
								--AND NOT(ct.RowID >= 25000002133115 AND ct.RowID <= 25000002133253)
								AND NOT ((ISNULL(a.wLineGrp,'') = 'R' OR ISNULL(a.wLineGrp,'') = N'OW線' OR ISNULL(a.wLineGrp,'') = 'F') AND mclg2.RowID IS NOT NULL)  --2020-06-01 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
				 ),
				cteChipTranMapping AS (
					--控制存單出唔出
					SELECT 
						ct.*,
						CASE WHEN ct.wType = 'I' AND ct.wStatus = 'O' AND ct.wTranType = 'CS' AND ectm.RowID IS NULL THEN 'Y' ELSE 'N' END AS wCanWithdraw
					FROM cteChipTran ct 
					LEFT JOIN cteAllChipTranMapping ectm
					ON ct.RowID = ectm.wChipTranRid
					AND ectm.wType IN ('BPlay_B','ROLLING_I')
					WHERE @pIsShowBPlay_B = 'A'
						OR ct.wTranType = 'B'
						OR (@pIsShowBPlay_B = 'Y' AND ectm.RowID IS NOT NULL)
						OR (@pIsShowBPlay_B = 'N' AND ectm.RowID IS NULL)
				),
				cte_temp_eChipTranMapping_BPlayFilter AS (	SELECT 
																wChipTranRid as wChipTranRid,
																wRefNo as wRefNo
															FROM eChipTranMapping 
															WHERE eChipTranMapping.wType = 'BPLAY_B'
				),
				cte_tempTable_eRollingCentreDtl AS (SELECT DISTINCT wBatchGuid, wRefNo 
												FROM dbo.eRollingCentreDtl  
												WHERE dbo.eRollingCentreDtl.wType = 'ECHIP_I' 
												AND (dbo.eRollingCentreDtl.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
				),
                cteData
                  AS ( SELECT   ct.RowID ,
                                ct.wCompLocation ,
                                ct.wCompLocationGrp ,
                                ct.wCompNo ,
                                ct.wCageCodeIn ,
                                ct.wDate ,
                                ct.wCurDateTime ,
                                ct.wShift ,
                                ct.wOrgDate ,
                                ct.wCounter ,
                                ct.wTranType ,
                                ct.wAgentCodeIn ,
                                ISNULL(mc.wCustCName, N'') AS wDepositor ,
                                ct.wRefNo ,
                                ct.wChipCode ,
                                ct.wCashChip ,
                                ct.wNNChip ,
                                ct.wCashChip_ToNew ,
                                ct.wNNChip_ToNew ,
                                ct.wStoreType ,
                                ct.wType ,
                                ct.wRemark ,
                                ct.wStatus ,
                                ct.wLastSettleDate ,
                                ct.wTotSetAmt_Cash ,
                                ct.wTotSetAmt_NN ,
								(CASE WHEN @pLineGrp = '' THEN  ct.wGrpTotAmt_Cash ELSE ct.wTotSetAmt_Cash END) AS wGrpTotAmt_Cash,
                                ct.wLocGrpTotAmt_Cash ,
                                ct.wPeriodCodeIn ,
                                ct.wPrtPage ,
                                ct.wPrtRow ,
                                ct.wLinkRefNo ,
                                ct.wMonthlyRowID ,
                                ct.wGuid ,
                                ct.wUpdBy ,
                                ct.wUpdDt ,
                                ct.wIsInternal ,
                                ct.wIsTransfer ,
                                ct.wInterestYearMth ,
                                ct.wIsInterest ,
                                ct.wAuthBy ,
                                ct.wCompCName ,
                                ct.wCurrCode ,
                                cu.wCName AS wCurrCName ,
                                ct.wFxRate ,
                                ct.wToken ,
                                ct.wIOURefNo ,
                                ct.wCashChip + ct.wNNChip AS wTotalAmount ,
                                ct.wSysRemark ,
                                a.wAgentCode ,
                                a.wAgentCode_Old ,
                                a.wAgentCode_Src ,
                                a.wCName AS wAgentCName ,
                                a.wEName AS wAgentEName ,
                                a.wUpLvlAgentCodeIn ,
                                a.wAllLevelAgentCodeIn ,
                                a.wLineGrp ,
                                a.wViewGrp ,
                                a.wTel ,
                                u.wCName AS wUpdByCName ,
                                ct.wCashChip - ct.wTotSetAmt_Cash AS wCashPendingAmount ,
                                ct.wNNChip - ct.wTotSetAmt_NN AS wNNPendingAmount ,
                                a.wAgentCode_Display ,
                                CASE WHEN ct.wType = 'I'
                                          AND ct.wTranType = 'CR' THEN 0
                                     ELSE ( ct.wCashChip + ct.wNNChip
                                            - ct.wTotSetAmt_NN
                                            - ct.wTotSetAmt_Cash )
                                END AS wTotalPendingAmount ,
                                ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN AS wTotalSetAmt ,
                                CAST(NULL AS VARCHAR(10)) AS wNewRefNo ,
                                uu.wCName AS wAuthCName ,
                                ct.wCustomerRid AS wCustomerRowID ,
								(CASE WHEN (f.wLineGrp IS NULL) THEN 'N' ELSE 'Y' END) AS wIsForeignGrp,
								ct.wCageCName,
								ct.wIsSysTran,
								wCanWithdraw,
								(CASE
									WHEN SUBSTRING(ISNULL(table_erc.wRefNo,temp_ectm.wRefNo), 1, 1) ='A' THEN ISNULL(table_erc.wRefNo,'')
									WHEN SUBSTRING(ISNULL(table_erc.wRefNo,temp_ectm.wRefNo), 1, 1) ='B' THEN ISNULL(temp_ectm.wRefNo,'')
									ELSE null
								END ) AS wRelatedRefNo,		
								ISNULL(table_erc.wBatchGuid, '') AS wBatchGuid,
								ISNULL(SUBSTRING(table_erc.wRefNo, 1, 1),
								SUBSTRING(temp_ectm.wRefNo, 1, 1)) AS wPlayType,
								mlu.wTitle AS wDept

                       FROM     cteChipTranMapping ct
                                INNER JOIN cteAgent a ( NOLOCK ) ON ct.wAgentCodeIn = a.wAgentCodeIn
								LEFT OUTER JOIN cteForeignGrp AS f ON ct.wCompNo = f.wCompNo AND f.wCageCodeIn = ct.wCageCodeIn AND a.wLineGrp = f.wLineGrp
                                LEFT OUTER JOIN dbo.mUsr AS u WITH ( NOLOCK ) ON ct.wUpdBy = u.RowID
                                LEFT OUTER JOIN dbo.mUsr AS uu WITH ( NOLOCK ) ON ct.wAuthBy = uu.RowID
                                LEFT OUTER JOIN dbo.mCustomer AS mc ON ct.wCustomerRid = mc.RowID
                                LEFT OUTER JOIN dbo.mCurrency AS cu ON ct.wCurrCode = cu.wCurrCode
								LEFT JOIN cte_tempTable_eRollingCentreDtl as temp_ercd
										ON ct.wRefNo = temp_ercd.wRefNo 
								LEFT JOIN  dbo.eRollingCentre as table_erc
										ON table_erc.wBatchGuid = temp_ercd.wBatchGuid
								LEFT JOIN  cte_temp_eChipTranMapping_BPlayFilter as temp_ectm
										ON temp_ectm.wChipTranRid =  ct.RowID 

								LEFT JOIN dbo.mLookUp mlu ON
									mlu.wType = 'DEPT'
									AND mlu.wUserLineGrp = ''
									AND u.wDept = mlu.wCode

                       WHERE    (@pDepositor = '' OR mc.wCustCName LIKE '%' + @pDepositor + '%')
								AND ((@pLineGrp <> '' AND f.wLineGrp = @pLineGrp AND f.wCompNo IS NOT NULL)  OR  -- 2017-4-24 R#30577 加上LineGrp處理 ->加上@pLineGrp <>  '' ，因為登入的@pLineGrp為外線時，如果不加上這一句，會查不到記錄.
										(@pLineGrp = '' 
										AND (@pIsIncForeignGrp = 'Y' OR (@pIsIncForeignGrp = 'N' AND f.wLineGrp IS NULL)))
									)
								AND (@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran)	--2020-06-02_16:14:36 經作者確認Local 用Live的還原@pIsSysTran，曾修改By Nick(因為外線唔會有IsSysTran ACS\nick.chow 2019-07-16 17:57)		
                     ),
                cteCnt
                  AS ( SELECT   COUNT(cd.RowID) AS wRecordCount
                       FROM     cteData cd
                     )
			SELECT  *
            FROM    cteData cd ,
                    cteCnt cc			
            ORDER BY   -- Sort More than one, First Sort = 1, Next Sort > 1
                    CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) = 1
                         THEN cd.wCurDateTime
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurDateTime|', @pSort)  = 1
                         THEN cd.wCurDateTime
                    END,
					 CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort)  = 1
                         THEN cd.wRefNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRefNo|', @pSort)  = 1
                         THEN cd.wRefNo
                    END,
					CASE WHEN CHARINDEX('|wAgentCode_DESC|',@pSort)  = 1
						THEN cd.wAgentCode
					END DESC,
					CASE WHEN CHARINDEX('|wAgentCode|', @pSort)  = 1
						THEN cd.wAgentCode
					END,
					CASE WHEN CHARINDEX('|wCashChip_DESC|',@pSort)  = 1
						THEN cd.wCashChip
					END DESC,
					CASE WHEN CHARINDEX('|wCashChip|', @pSort)  = 1
						THEN cd.wCashChip
					END,
					CASE WHEN CHARINDEX('|wGrpTotAmt_Cash_DESC|',@pSort)  = 1
						THEN cd.wGrpTotAmt_Cash
					END DESC,
					CASE WHEN CHARINDEX('|wGrpTotAmt_Cash|', @pSort)  = 1
						THEN cd.wGrpTotAmt_Cash
					END,
					CASE WHEN CHARINDEX('|wTotalAmount_DESC|', @pSort)  = 1
						THEN cd.wTotalAmount
					END DESC,
						CASE WHEN CHARINDEX('|wTotalAmount|', @pSort)  = 1
						THEN cd.wTotalAmount
					END,
					CASE WHEN CHARINDEX('|wDate_DESC|',@pSort)  = 1
						THEN cd.wDate
					END DESC,
					CASE WHEN CHARINDEX('|wDate|', @pSort)  = 1
						THEN cd.wDate
					END,
					-- Sort  more than one
					CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) > 1
                         THEN cd.wCurDateTime
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCurDateTime|', @pSort)  > 1
                         THEN cd.wCurDateTime
                    END,
					 CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort) > 1
                         THEN cd.wRefNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wRefNo|', @pSort)  > 1
                         THEN cd.wRefNo
                    END,
					CASE WHEN CHARINDEX('|wAgentCode_DESC|',@pSort)  > 1
						THEN cd.wAgentCode
					END DESC,
					CASE WHEN CHARINDEX('|wAgentCode|', @pSort)  > 1
						THEN cd.wAgentCode
					END,
					CASE WHEN CHARINDEX('|wCashChip_DESC|',@pSort)  > 1
						THEN cd.wCashChip
					END DESC,
					CASE WHEN CHARINDEX('|wCashChip|', @pSort)  > 1
						THEN cd.wCashChip
					END,
					CASE WHEN CHARINDEX('|wGrpTotAmt_Cash_DESC|',@pSort)  > 1
						THEN cd.wGrpTotAmt_Cash
					END DESC,
					CASE WHEN CHARINDEX('|wGrpTotAmt_Cash|', @pSort)  > 1
						THEN cd.wGrpTotAmt_Cash
					END,
					CASE WHEN CHARINDEX('|wTotalAmount_DESC|', @pSort)  > 1
						THEN cd.wTotalAmount
					END DESC,
						CASE WHEN CHARINDEX('|wTotalAmount|', @pSort)  > 1
						THEN cd.wTotalAmount
					END,
					CASE WHEN CHARINDEX('|wDate_DESC|',@pSort) > 1
						THEN cd.wDate
					END DESC,
					CASE WHEN CHARINDEX('|wDate|', @pSort)  > 1
						THEN cd.wDate
					END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE )
    END


	IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL
	    DROP TABLE #sCompanyLineGrp;


GO
