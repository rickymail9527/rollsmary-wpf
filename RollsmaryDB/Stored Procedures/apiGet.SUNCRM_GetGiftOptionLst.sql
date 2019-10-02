SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetGiftOptionLst]
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @pLangCd VARCHAR(10) = 'zh-TW';

        ------------------------------dbml-------------------------------
        --DECLARE @vResult TABLE (
        --        RowID   BIGINT          NOT NULL,
        --        wType   VARCHAR(50)     NOT NULL,
        --        wCode   VARCHAR(50)     NOT NULL,
        --        wShortCd VARCHAR(50)     NOT NULL,
        --        wTitle  NVARCHAR(50)    NOT NULL,
        --        wParent NVARCHAR(50)    NOT NULL,
        --        wSeqNo  INT             NOT NULL
        --);

        --SELECT * FROM @vResult;
        ----------------------------END dbml-----------------------------

        CREATE TABLE #vResult (
            RowID   BIGINT          NOT NULL,
            wType   VARCHAR(50)     NOT NULL,
            wCode   VARCHAR(50)     NOT NULL,
            wShortCd VARCHAR(50)     NOT NULL,
            wTitle  NVARCHAR(50)    NOT NULL,
            wParent NVARCHAR(50)    NOT NULL,
            wSeqNo  INT             NOT NULL
        );

        -- 扣數櫃台
        INSERT INTO #vResult(wType, RowID, wCode, wShortCd, wTitle, wParent, wSeqNo)
        SELECT wType = 'ServiceCounter',
               RowID,
               wCode,
               wShortCd = '',
               wName,
               wParent = '',
               wSeqNo = ROW_NUMBER() OVER (ORDER BY wSeqNo, RowID)
        FROM CRM.dbo.mServiceCounter
        WHERE wStatus = 'A';

        -- 送禮類別
        INSERT INTO #vResult(wType, RowID, wCode, wShortCd, wTitle, wParent, wSeqNo)
        SELECT wType = 'GIFT_TYPE',
               RowID = 0,
               wCode,
               wShortCd = '',
               wTitle,
               wParent = '',
               wSeqNo
        FROM CRM.dbo.mLookUp
        WHERE wStatus = 'A'
            AND wType = 'GIFT_TYPE'
            AND @pLangCd = wLangCd;

        -- 送禮副類別
        INSERT INTO #vResult(wType, RowID, wCode, wShortCd, wTitle, wParent, wSeqNo)
        SELECT wType = 'GIFT_SUB_TYPE',
               RowID = 0,
               wCode,
               wShortCd = '',
               wTitle,
               wParent = wParentCode,
               wSeqNo = ROW_NUMBER() OVER (PARTITION BY wParentCode ORDER BY wSeqNo)
        FROM CRM.dbo.mLookUp
        WHERE wStatus = 'A'
            AND wType = 'GIFT_SUB_TYPE'
            AND @pLangCd = wLangCd;

        -- 送禮原因
        INSERT INTO #vResult(wType, RowID, wCode, wShortCd, wTitle, wParent, wSeqNo)
        SELECT wType = 'GIFT_REASON',
               RowID = 0,
               wCode,
               wShortCd = '',
               wTitle,
               wParent = wParentCode,
               wSeqNo = ROW_NUMBER() OVER (ORDER BY wSeqNo)
        FROM CRM.dbo.mLookUp
        WHERE wStatus = 'A'
            AND wType = 'GIFT_REASON'
            AND @pLangCd = wLangCd;

        -- 部門
        INSERT INTO #vResult(wType, RowID, wCode, wShortCd, wTitle, wParent, wSeqNo)
        SELECT wType = 'Department',
               RowID,
               wCode,
               wShortCd = wDeptCode_CRM,
               wTitle = IIF(@pLangCd = 'en-GB', wEName, wCName),
               wParent = '',
               wSeqNo = ROW_NUMBER() OVER (ORDER BY wSeqNo, RowID)
        FROM dbo.mDepartment
        WHERE NULLIF(wUserLineGrp, '') IS NULL
            AND wIsRealDept = 'Y'
            AND wActive = 'A';

        -- 貨幣
        CREATE TABLE #vCurrency(
            wCurrCode           VARCHAR(10),
		    wCName              NVARCHAR(50),
		    wEName              VARCHAR(50),
		    wFxRate             NUMERIC(18,6),
		    wFxRateDivide       NUMERIC(18,6),
            wFxRate_Mth         NUMERIC(18,6),
		    wFxRateDivide_Mth   NUMERIC(18,6),
		    wToCurrCode         VARCHAR(10),
            wStatus             CHAR(1)
        );

        INSERT INTO #vCurrency EXEC spq.GetCurrList '', 'HKD', '', '';

        INSERT INTO #vResult(wType, RowID, wCode, wShortCd, wTitle, wParent, wSeqNo)
        SELECT wType = 'Currency',
               RowID = 0,
               wCurrCode,
               wShortCd = '',
               wTitle = IIF(@pLangCd = 'en-GB', wEName, wCName),
               wParent = '',
               wSeqNo = ROW_NUMBER() OVER (ORDER BY wCurrCode)
        FROM #vCurrency;

        SELECT * FROM #vResult;

        IF OBJECT_ID('tempdb..#vCurrency') IS NOT NULL
            DROP TABLE #vCurrency;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
