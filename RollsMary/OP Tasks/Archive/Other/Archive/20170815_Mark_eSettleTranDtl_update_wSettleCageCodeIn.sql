SELECT TOP 100 CAST(estd.wSettleCompNo AS VARCHAR(2)) + '00000001', estd.wSettleCompNo, *
--UPDATE estd SET estd.wSettleCageCodeIn = CAST(estd.wSettleCompNo AS VARCHAR(2)) + '00000001'
FROM dbo.eSettleTranDtl estd
WHERE ISNULL(estd.wSettleCageCodeIn, '') = ''
And wYearMth In ('201707','201706','201705')