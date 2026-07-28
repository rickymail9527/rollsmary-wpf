-- ============================================================
-- 币种最小种子（自治闭环 · 非生产）
-- docs/系统演练/模拟/币种最小种子.sql
-- 依赖：mCompany/mCage/mSettlePeriod 已有；util.spzCreateCurrencyRec
-- 说明：源 SP 按 wCurrCode 全局唯一建 mCurrency（不按公司分多行）
-- ============================================================
SET NOCOUNT ON;

-- Comp=10 默认厅柜 + 当前月期 即可；Preview='N' 落库
BEGIN TRY
  EXEC util.spzCreateCurrencyRec 10, 'HKD', N'港幣', 'HKD', 1, 1, '202607', 'HKD', 'N';
END TRY BEGIN CATCH PRINT CONCAT('HKD: ', ERROR_MESSAGE()); END CATCH

BEGIN TRY
  EXEC util.spzCreateCurrencyRec 10, 'CNY', N'人民幣', 'CNY', 1.1, 0.909091, '202607', 'HKD', 'N';
END TRY BEGIN CATCH PRINT CONCAT('CNY: ', ERROR_MESSAGE()); END CATCH

BEGIN TRY
  EXEC util.spzCreateCurrencyRec 10, 'MOP', N'澳門幣', 'MOP', 0.97, 1.03, '202607', 'HKD', 'N';
END TRY BEGIN CATCH PRINT CONCAT('MOP: ', ERROR_MESSAGE()); END CATCH

SELECT 'mCurrency' AS t, COUNT(*) AS n FROM dbo.mCurrency
UNION ALL SELECT 'mCurrencyPeriod', COUNT(*) FROM dbo.mCurrencyPeriod;
SELECT wCurrCode, wCName, wCompNo, wCageCodeIn FROM dbo.mCurrency ORDER BY wCurrCode;
SELECT wCurrCode, wToCurrCode, wYearMth, wFxRate, wFxRateDivide
FROM dbo.mCurrencyPeriod ORDER BY wCurrCode, wYearMth;
GO
