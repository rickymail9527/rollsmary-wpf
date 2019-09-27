SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetChipTran_Offline]
/*
 版面： 存單管理，存卡管理

-- exec [spq].[GetChipTran] '','', '','macau','',0,'HKD','2015-06-23 10:50:04', '2015-06-25 17:51:46.3169829','B','','O','','N','Y','',1,30
-- exec [spq].[GetChipTran] '','', '','macau','',0,'HKD','2015-06-23 10:50:04', '2015-06-25 17:51:46.3169829','B','','O','','N','N','',1,30
*/
    @pAgentCodeIn VARCHAR(14) ,
    @pAgentCName NVARCHAR(30) ,
    @pLineGrp VARCHAR(50) ,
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
	@pIsShowBPlay_B VARCHAR(1) = 'N', -- 'A'/'Y'/'N'
    @pSort VARCHAR(200) ,
    @pPageNum INT ,
    @pPageSize INT,
	@pIsSysTran VARCHAR(5) = 'N' ----'Y'/'N', Y指只顯示系統操作， N指顯示全部操作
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
		wAgentCName	nvarchar(30)	NULL,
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
		wIsSysTran	VARCHAR(5)		NULL
    )

	SELECT * FROM @result					
	return;
	--*/
        SET NOCOUNT ON;

        --DECLARE @sUseArch VARCHAR(1)
	    --SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(ISNULL(@pFmDate, '1900-01-01'))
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

		--default sorting
        IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     RollsMary.dbo.mFunctionSort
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
                       FROM     RollsMary.dbo.mCage AS mc(NOLOCK)
								INNER JOIN RollsMary.dbo.mCompany(NOLOCK) ON mCompany.wCompNo = mc.wCompNo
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
							RollsMary.dbo.mCompanyLineGrp(NOLOCK)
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
                       FROM     RollsMary.dbo.mAgent(NOLOCK)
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
					SELECT RowID, wChipTranRid, wType FROM RollsMary.dbo.eChipTranMapping AS ect WITH (NOLOCK)
					UNION ALL
					SELECT RowID, wChipTranRid, wType FROM RollsMary.arch.vwChipTranMapping AS vct WITH (NOLOCK) 
					UNION ALL
					SELECT RowID, wChipTranRid, wType FROM RollsMary_Offline.dbo.eChipTranMapping AS ect WITH (NOLOCK)
					UNION ALL
					SELECT RowID, wChipTranRid, wType FROM RollsMary_Offline.arch.vwChipTranMapping AS vct WITH (NOLOCK) 
				),
				cteChipTranMapping AS (
					SELECT 
						DISTINCT
						wChipTranRid,
						wType
					FROM cteAllChipTranMapping ectm
					WHERE 
						(@pIsShowBPlay_B = 'Y' AND ectm.wType = 'BPlay_B')
						OR (@pIsShowBPlay_B = 'N' AND 1 = 0)
				),
				cteAllWriteChipTran AS (
					SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
					wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
					wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
					wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
					wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
					wLineGrp
					FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (NOLOCK)
					UNION ALL
					SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
					wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
					wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
					wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
					wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
					wLineGrp 
					FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (NOLOCK) WHERE @sUseArcheChipTran = 'Y'
				),
				cteAllReadChipTran AS (
					SELECT ect.RowID, ect.wCompNo, ect.wAgentCodeIn, ect.wAuthBy, ect.wCustomerRid, ect.wCurrCode, ect.wCageCodeIn, ect.wDate, ect.wCurDateTime, 
					ect.wShift, ect.wIsInternal, ect.wIsTransfer, ect.wOrgDate, ect.wCounter, ect.wTranType, ect.wRefNo, ect.wChipCode, ect.wCashChip, ect.wNNChip, 
					ect.wCashChip_ToNew, ect.wNNChip_ToNew, ect.wStoreType, ect.wType, ect.wRemark, ect.wStatus, ect.wLastSettleDate, ect.wTotSetAmt_Cash, 
					ect.wTotSetAmt_NN, ect.wGrpTotAmt_Cash, ect.wLocGrpTotAmt_Cash, ect.wPeriodCodeIn, ect.wPrtPage, ect.wPrtRow, ect.wLinkRefNo, 
					ect.wMonthlyRowID, ect.wGuid, ect.wUpdBy, ect.wUpdDt, ect.wInterestYearMth, ect.wIsInterest, ect.wFxRate, ect.wToken, ect.wIOURefNo, ect.wSysRemark, 
					ect.wLineGrp
					FROM RollsMary.dbo.eChipTran AS ect WITH (NOLOCK)
					LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
					WHERE wct.RowID IS NULL
					UNION ALL
					SELECT vct.RowID, vct.wCompNo, vct.wAgentCodeIn, vct.wAuthBy, vct.wCustomerRid, vct.wCurrCode, vct.wCageCodeIn, vct.wDate, vct.wCurDateTime, 
					vct.wShift, vct.wIsInternal, vct.wIsTransfer, vct.wOrgDate, vct.wCounter, vct.wTranType, vct.wRefNo, vct.wChipCode, vct.wCashChip, vct.wNNChip, 
					vct.wCashChip_ToNew, vct.wNNChip_ToNew, vct.wStoreType, vct.wType, vct.wRemark, vct.wStatus, vct.wLastSettleDate, vct.wTotSetAmt_Cash, 
					vct.wTotSetAmt_NN, vct.wGrpTotAmt_Cash, vct.wLocGrpTotAmt_Cash, vct.wPeriodCodeIn, vct.wPrtPage, vct.wPrtRow, vct.wLinkRefNo, 
					vct.wMonthlyRowID, vct.wGuid, vct.wUpdBy, vct.wUpdDt, vct.wInterestYearMth, vct.wIsInterest, vct.wFxRate, vct.wToken, vct.wIOURefNo, vct.wSysRemark, 
					vct.wLineGrp
					FROM RollsMary.arch.vwChipTran AS vct WITH (NOLOCK)
					LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
					WHERE wct.RowID IS NULL
					AND @sUseArcheChipTran = 'Y'
				),
				cteAllChipTran AS (
					SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
					wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
					wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
					wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
					wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
					wLineGrp, wIsSysTran = CASE WHEN (CHARINDEX('STC', wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', wGuid) > 0) THEN 'N' ELSE 'Y' END
					FROM cteAllWriteChipTran
					UNION ALL
					SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
					wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
					wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
					wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
					wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
					wLineGrp, wIsSysTran = CASE WHEN (CHARINDEX('STC', wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', wGuid) > 0) THEN 'N' ELSE 'Y' END
					FROM cteAllReadChipTran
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
								LEFT JOIN cteChipTranMapping ectm ON ectm.wChipTranRid = ct.RowID
                       WHERE    ( @pCurrCode = ''
                                  OR ct.wCurrCode = @pCurrCode
                                )
                                AND ( ( @pFmDate IS NULL
                                        AND @pToDate IS NULL
                                      )
                                      OR ct.wCurDateTime BETWEEN @pFmDate AND @pToDate
                                    )
                                AND ( @pAgentCodeIn = ''
                                      OR wAgentCodeIn = @pAgentCodeIn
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
								AND ( 
										(@pIsShowBPlay_B = 'Y' AND ectm.wChipTranRid IS NOT NULL)
										OR (@pIsShowBPlay_B = 'N' AND ectm.wChipTranRid IS NULL)
										OR @pIsShowBPlay_B = 'A'
									)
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
								ct.wIsSysTran
                       FROM     cteChipTran ct
                                INNER JOIN cteAgent a ( NOLOCK ) ON ct.wAgentCodeIn = a.wAgentCodeIn
								LEFT OUTER JOIN cteForeignGrp AS f ON ct.wCompNo = f.wCompNo AND f.wCageCodeIn = ct.wCageCodeIn AND a.wLineGrp = f.wLineGrp
                                LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH ( NOLOCK ) ON ct.wUpdBy = u.RowID
                                LEFT OUTER JOIN RollsMary.dbo.mUsr AS uu WITH ( NOLOCK ) ON ct.wAuthBy = uu.RowID
                                LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc ON ct.wCustomerRid = mc.RowID
                                LEFT OUTER JOIN RollsMary.dbo.mCurrency AS cu ON ct.wCurrCode = cu.wCurrCode
                       WHERE    (@pDepositor = '' OR mc.wCustCName LIKE '%' + @pDepositor + '%')
								AND ((@pLineGrp <> '' AND f.wLineGrp = @pLineGrp AND f.wCompNo IS NOT NULL)  OR  -- 2017-4-24 R#30577 加上LineGrp處理 ->加上@pLineGrp <>  '' ，因為登入的@pLineGrp為外線時，如果不加上這一句，會查不到記錄.
										(@pLineGrp = '' AND (@pIsIncForeignGrp = 'Y' OR (@pIsIncForeignGrp = 'N' AND f.wLineGrp IS NULL)))
									)			
								AND (@pIsSysTran = 'Y' OR @pIsSysTran = ct.wIsSysTran)		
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


GO
