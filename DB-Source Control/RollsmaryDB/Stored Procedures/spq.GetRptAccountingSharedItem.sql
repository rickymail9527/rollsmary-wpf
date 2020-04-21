SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Marcus
-- Procedure Name: [spq].[GetRptAccountingSharedItem]
------------------------------------------------------------------------------------------------------------------------
 CREATE	PROCEDURE [spq].[GetRptAccountingSharedItem] (@pYearMth VARCHAR(6),@pLocationGrp VARCHAR(30))
/*
		版面: 各項攤分表

		exec spq.GetRptAccountingSharedItem '201801','mac01'

	*/
AS
SET NOCOUNT ON;

BEGIN

    DECLARE
    --@pYearMth VARCHAR(6) = '201801',
    --"賬房包佣+消費折現沉殿數"
    @sCage_ExpDiscount NUMERIC(18, 4);

    -- waiting to a table value to select
    SET @sCage_ExpDiscount =
    (
        SELECT SUM(am.wAmt)
        FROM [RollsMary].[dbo].[eAccountingMisc] am
            INNER JOIN dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE ami.wItemCd = 'CAGE_EXPDISCOUNT'
              --AND am.wYearMth = @pYearMth AND ami.wLocationGrp='mac01'
			  AND am.wYearMth = @pYearMth AND ami.wLocationGrp=@pLocationGrp
              AND am.wStatus = 'A'
    );


    ;
    WITH cteCompValue
    AS -- each company rolling A play value 
    (SELECT wCompNo,
            SUM(wRollingAPlayHKD) AS wRollingAPlayHKD
     FROM RollsMary.dbo.mAgentBalRollingMonth
     WHERE wYearMth = @pYearMth
     GROUP BY wCompNo),
         cteColTitleAndValue1
    AS (SELECT SUM(am.wAmt) AS 'wAmt',
               ami.wItemCd,
               ami.wSeqNo,
               (
                   SELECT 1
               ) AS 'wType'
        FROM RollsMary.dbo.eAccountingMisc am
            INNER JOIN RollsMary.dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE (
                  ami.wItemCd = 'UO'
                  OR ami.wItemCd = 'STARMOONTRAVEL'
                  OR ami.wItemCd = 'ENERGYTRAVEL'
                  OR ami.wItemCd = 'NEWMACTRAVEL'
                  OR ami.wItemCd = 'CITSTRAVEL'
                  OR ami.wItemCd = 'HOUMEITRAVEL'
                  OR ami.wItemCd = 'EGLTRAVEL'
              )
              AND am.wYearMth = @pYearMth
              AND ami.wType = 'MISC'
              AND am.wStatus = 'A'
              AND
              (
                  wCompNo = 1001
                  OR wCompNo = 1002
                  OR wCompNo = 5001
                  OR wCompNo = 95
              )
			     --AND ami.wLocationGrp = 'mac01'
              AND ami.wLocationGrp = @pLocationGrp
			  --
              AND
              (
                  ami.wExpiryYearMth = ''
                  OR ami.wExpiryYearMth >= @pYearMth
              )
        GROUP BY ami.wItemCd,
                 ami.wSeqNo),
         --SELECT *
         --FROM cteGetColTitleAndValue1;
         cteColTitleAndValue2 -- CONSUMERBAG and value
    AS (SELECT am.wAmt,
               (
                   SELECT 'CONSUMERBAG'
               ) AS 'wItemCd',
               (
                   SELECT 80
               ) AS 'wSeqNo',
               (
                   SELECT 1
               ) AS 'wType'
        FROM RollsMary.dbo.eAccountingMisc am
            INNER JOIN RollsMary.dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE (
                  ami.wItemCd = 'CUSTOMERBAG'
                  OR ami.wItemCd = 'STAFFBAG'
              )
              AND am.wYearMth = @pYearMth
              AND ami.wType = 'EXPENSEBAG'
              AND am.wStatus = 'A'
              --AND ami.wLocationGrp = 'mac01'
			  AND ami.wLocationGrp = @pLocationGrp
              AND
              (
                  ami.wExpiryYearMth = ''
                  OR ami.wExpiryYearMth >= @pYearMth
              )),
         --SELECT *
         --FROM cteColTitleAndValue2;
         cteColTitleAndValue3 --EXPIREDM and value
    AS (SELECT am.wAmt,
               (
                   SELECT 'EXPIREDM'
               ) AS 'wItemCd',
               (
                   SELECT 90
               ) AS 'wSeqNo',
               (
                   SELECT 1
               ) AS 'wType'
        FROM RollsMary.dbo.eAccountingMisc am
            INNER JOIN RollsMary.dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE (
                  ami.wItemCd = 'SETTLEDEXPIRYIOU_SHARE'
                  OR ami.wItemCd = 'SETTLEDEXPIRYIOU_GROUP'
              )
              AND am.wYearMth = @pYearMth
              AND ami.wType = 'IOU'
              AND am.wStatus = 'A'
              AND
              (
                  ami.wExpiryYearMth = ''
                  OR ami.wExpiryYearMth >= @pYearMth
              )),
         --SELECT *
         --FROM cteColTitleAndValue3;
         -- plan to add "集團, 中土及業務發展人工" cteColTitleAndValue4
         cteColTitleAndValue4
    AS (SELECT am.wAmt,
               (
                   SELECT 'GROUP_BUSINESS_DEV_WAGE'
               ) AS 'wItemCd',
               (
                   SELECT 100
               ) AS 'wSeqNo',
               (
                   SELECT 1
               ) AS 'wType'
        FROM RollsMary.dbo.eAccountingMisc am
            INNER JOIN RollsMary.dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE (ami.wType = 'STAFFWAGE' and ami.wGroup='STAFF_SALARY')
              AND am.wYearMth = @pYearMth
              AND
              (
                  am.wCompNo = 1051
                  OR am.wCompNo = 1052
                  OR am.wCompNo = 1053
              )
              AND am.wStatus = 'A'
              --AND ami.wLocationGrp = 'mac01'
			  AND ami.wLocationGrp = @pLocationGrp
              AND
              (
                  ami.wExpiryYearMth = ''
                  OR ami.wExpiryYearMth >= @pYearMth
              )),
         cteColTitleAndValue5 -- TRAVELPROFIT,COMMADJ,EXPCARD and value
    AS (SELECT am.wAmt,
               ami.wItemCd,
               (ami.wSeqNo * 10) AS 'wSeqNo',
               (
                   SELECT 1
               ) AS 'wType'
        FROM RollsMary.dbo.eAccountingMisc am
            INNER JOIN RollsMary.dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE (
                  ami.wItemCd = 'TRAVELPROFIT'
                  OR ami.wItemCd = 'COMMADJ'
                  OR ami.wItemCd = 'EXPCARD'
              )
              AND am.wYearMth = @pYearMth
              AND ami.wType = 'MISC'
              AND am.wStatus = 'A'
              AND wCompNo = 95
			  --AND ami.wLocationGrp = 'mac01'
              AND ami.wLocationGrp = @pLocationGrp
              AND
              (
                  ami.wExpiryYearMth = ''
                  OR ami.wExpiryYearMth >= @pYearMth
              )),
         cteColTitleAndValue6 -- BFROOMEXP and value
    AS (SELECT am.wAmt,
               (
                   SELECT 'BFROOMEXP'
               ) AS 'wItemCd',
               (
                   SELECT 150
               ) AS 'wSeqNo',
               (
                   SELECT 1
               ) AS 'wType'
        FROM RollsMary.dbo.eAccountingMisc am
            INNER JOIN RollsMary.dbo.mAccountingMiscItem ami
                ON am.wAccountingMiscItemRid = ami.RowID
        WHERE (
                  ami.wItemCd = 'BTM'
                  OR ami.wItemCd = 'EXPCARD1'
                  OR ami.wItemCd = 'EXPCARD2'
                  OR ami.wItemCd = 'BFROOMEXP'
              )
              AND am.wYearMth = @pYearMth
              AND ami.wType = 'MISC'
              AND am.wStatus = 'A'
              AND wCompNo = 95
              --AND ami.wLocationGrp = 'mac01'
			  AND ami.wLocationGrp = @pLocationGrp
              AND
              (
                  ami.wExpiryYearMth = ''
                  OR ami.wExpiryYearMth >= @pYearMth
              )),
         cteColTitleAndValue7 -- BpCdAndBalValue and value
    AS (SELECT @sCage_ExpDiscount AS 'wAmt',
               (
                   SELECT 'CAGE_EXPDISCOUNT'
               ) AS 'wItemCd',
               (
                   SELECT 1
               ) AS 'wSeqNo',
               (
                   SELECT 2
               ) AS 'wType'),
         cteCompValue2
    AS (SELECT t.wRollingAPlayHKD,
               CAST(c.wCompNo AS VARCHAR) AS 'wItemCd',
               c.wSortSeq AS 'wSeqNo',
               (
                   SELECT 3
               ) AS 'wType'
        FROM RollsMary.dbo.mCompany AS c
            INNER JOIN cteCompValue AS t
                ON c.wCompNo = t.wCompNo
         --WHERE c.wLocation = 'macau'
         --      AND c.wStatus = 'A'
         ),
         cteGetCompletedData
    AS (SELECT ISNULL(SUM(wAmt), 0) AS wAmt,
               wItemCd,
               wSeqNo,
               wType
        FROM cteColTitleAndValue1
        GROUP BY wItemCd,
                 wSeqNo,
                 wType
        UNION
        SELECT ISNULL(SUM(wAmt), 0) AS wAmt,
               wItemCd,
               wSeqNo,
               wType
        FROM cteColTitleAndValue2
        GROUP BY wItemCd,
                 wSeqNo,
                 wType
        UNION
        SELECT ISNULL(SUM(wAmt), 0) AS wAmt,
               wItemCd,
               wSeqNo,
               wType
        FROM cteColTitleAndValue3
        GROUP BY wItemCd,
                 wSeqNo,
                 wType
        UNION
        SELECT ISNULL(SUM(wAmt), 0) AS wAmt,
               wItemCd,
               wSeqNo,
               wType
        FROM cteColTitleAndValue4
        GROUP BY wItemCd,
                 wSeqNo,
                 wType
        UNION
        SELECT ISNULL(SUM(wAmt), 0) AS wAmt,
               wItemCd,
               wSeqNo,
               wType
        FROM cteColTitleAndValue5
        GROUP BY wItemCd,
                 wSeqNo,
                 wType
        UNION
        SELECT ISNULL(SUM(wAmt), 0) AS wAmt,
               wItemCd,
               wSeqNo,
               wType
        FROM cteColTitleAndValue6
        GROUP BY wItemCd,
                 wSeqNo,
                 wType
        UNION
        SELECT ISNULL(wAmt, 0) AS wAmt,
               wItemCd,
               wSeqNo,
               wType
        FROM cteColTitleAndValue7
        UNION
        SELECT *
        FROM cteCompValue2)

    -- type 1  = first data of per col
    -- type 2  = BpCdAndBalValue 
    -- type 3  = comp& BpCdAndBalValue 
    SELECT *
    FROM cteGetCompletedData
    ORDER BY wType,
             wSeqNo;



END;
GO
