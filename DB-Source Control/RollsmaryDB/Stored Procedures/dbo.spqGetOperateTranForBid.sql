SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetOperateTranForBid]
(
    @pOperateCompRID		BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
    @sRatioOccupied		NUMERIC(18, 4);
    WITH cteOperateTranComp
        AS (
        SELECT
               wOperateTranRID,
               wRatio = SUM(wRatio),
               wCompTakenRatio = SUM(CASE WHEN wOperateCompRID = @pOperateCompRID THEN wRatio ELSE 0 END)
        FROM eOperateTranComp
        GROUP BY
                 wOperateTranRID
        )
        --,cteFirstOperateTranDtl
        --    AS (
        --    SELECT
        --           wOperateTranRID,
        --           RowID = MAX(RowID)
        --    FROM eOperateTranDtl
        --    WHERE wStatusOperate IN ('0', '1')
        --    GROUP BY
        --             wOperateTranRID
        --    HAVING COUNT(*) = 1
        --    )
        --,cteOperateTranDtl
        --    AS (
        --    SELECT
        --           otd.*
        --    FROM
        --           eOperateTranDtl otd
        --           INNER JOIN cteFirstOperateTranDtl fil
        --           ON otd.RowID = fil.RowID
        --    )

        SELECT
               ot.RowID,
               otd.wStatusOperate,
               otd.wStatusPlace,
               ISNULL(REPLACE((CASE WHEN ISNULL(a.wAgentCode_Old, '') = '' THEN a.wAgentCode ELSE a.wAGentCode_Old END), a.wShareGrp, '**'), '') AS wAgentCode,
               --IsNull(a.wAgentCode, '') as wAgentCode,
               otd.wWinLoss,
               otd.wRolling,
               otd.wCapitalTempSMSStr,
               otd.wCapitalFxRate,
               otd.wCapitalFxRateDiv,
               otd.wCustFxRate,
               otd.wCustFxRateDiv,
               ot.wIsAllowSubmitRatio,
               ot.wRefNo,
               ot.wCurDateTime,
               ot.wNotifiedComp,
               wCustCName = ISNULL(c.wCustCName, ot.wCustCName),
               wCustRemark = CAST('' AS NVARCHAR(500)),
               wGameSite = lu.wTitle,
               ot.wMutiplyPercentage,
               wCompTakenRatio = ISNULL(otc.wCompTakenRatio, 0),
               wRatioLeft = ot.wMutiplyPercentage - ISNULL(otc.wRatio, 0),
               otd.wTableName,
               ot.wCapitalHKD,
               wPlayType = luPT.wTitle,
               otd.wCustBetRemark,
               c.RowID AS                                                                                                                           wCustRowID,
               ISNULL(otd.wGunterLogin, '') AS                                                                                                      wGunterLogin,
               ISNULL(otd.wGunterPassword, '') AS                                                                                                   wGunterPassword,
               (CASE
                WHEN otd.wStatusOperate = '1'
                  OR (otd.wStatusOperate = '2'
                  AND otd.wStatusPlace = '1')
                THEN (CASE WHEN ot.wIsAllowSubmitRatio = 'Y' THEN N'佔成中' ELSE N'準備中' END)
                WHEN (otd.wStatusOperate = '2'
                  AND otd.wStatusPlace = '2')
                  OR otd.wStatusOperate IN ('3', '5')
                  OR (otd.wStatusOperate = '4'
                  AND otd.wStatusPlace = '1')
                  OR (otd.wStatusOperate = '6'
                  AND otd.wStatusPlace = '1')
                THEN N'開場(續場' + CAST( otd.wSeqNo AS VARCHAR(2) ) + ')'
                WHEN (otd.wStatusOperate = '6'
                  AND otd.wStatusPlace = '2')
                  OR otd.wStatusOperate = '8'
                  OR otd.wStatusOperate = '10'
                THEN N'離場'
                WHEN (otd.wStatusOperate = '4'
                  AND otd.wStatusPlace = '2')
                  OR otd.wStatusOperate = '9'
                THEN N'取消'
                WHEN otd.wStatusOperate = '11'
                THEN N'完成'
                ELSE
                ''
                END) AS                                                                                                                             wStatusName,
               ot.wStartDate,
               ot.wEndDate,
			   curr.wCName AS wCurrCName,
			   otd.wCapital AS wCapital
        FROM
               eOperateTran ot --INNER JOIN cteOperateTranDtl otd
               --ON ot.RowID = otd.wOperateTranRID
               INNER JOIN eOperateTranDtl otd
               ON ot.RowID = otd.wOperateTranRID
			   LEFT JOIN mCurrency curr
			   ON curr.wCurrCode = otd.wCapitalCurrCode
               LEFT JOIN cteOperateTranComp otc
               ON otd.wOperateTranRID = otc.wOperateTranRID
               LEFT JOIN mAgent a
               ON ot.wAgentCodeIn = a.wAgentCodeIn
               LEFT JOIN mCustomer c
               ON ot.wCustomerRID = c.RowID
               LEFT JOIN mLookup lu
               ON lu.wType = 'OPERATESITE'
			   AND lu.wActive = 'Y'
			   AND otd.wGameSite = lu.wCode
               LEFT JOIN mLookup luPT
               ON luPT.wType = 'PLAYTYPE'
			   AND luPT.wActive = 'Y'
			   AND otd.wPlayType = luPT.wCode
        WHERE
        ot.wIsAllowSubmitRatio = 'Y'
	   AND (ot.wStartDate IS NULL	
		  OR ot.wStartDate >= DATEADD(month, -4, GETDATE()) --最近30天
	   )
        --AND ot.wStatus = '1'
/*
	   AND (otd.wStatusOperate <> '9'  --9   已取消
		  --AND otd.wStatusOperate <> '11' --11  已結算
		  --AND ISNULL(otc.wRatio, 0) < ot.wMutiplyPercentage
		  OR otd.wStatusOperate = '1'	--1   佔成中/設定中
		  OR (otd.wStatusOperate = '2'  --2,2 佔成中/設定中
			 AND otd.wStatusPlace = '2'
		  )
	   )
*/
        ORDER BY
            ot.wStatus, otd.wStatusOperate, otd.wStatusPlace desc, ot.wCurDateTime DESC
END



GO
