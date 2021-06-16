declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info

SELECT TOP 10  ds.wCageCodeIn,' >> ', mca.wCageCodein, * 
--UPDATE ds set wCageCodeIn = mca.wCageCodeIn 
FROM eCompWinLossTran		ds inner join mCage mca on ds.wCompNo = mca.wCompNo

select TOP 10  ds.wCageCodeIn,' >> ', mca.wCageCodein, * 
--UPDATE ds set wCageCodeIn = mca.wCageCodeIn 
FROM eSettleItemDrinkSet	ds inner join mCage mca on ds.wCompNo = mca.wCompNo

--21MIN
select TOP 10  ds.wCageCodeIn,' >> ', mca.wCageCodein, * 
--UPDATE ds set wCageCodeIn = mca.wCageCodeIn 
FROM eSettleItemSet		ds inner join mCage mca on ds.wCompNo = mca.wCompNo

select TOP 10  ds.wCageCodeIn,' >> ', mca.wCageCodein, * 
--UPDATE ds set wCageCodeIn = mca.wCageCodeIn 
FROM mSettlePeriod		ds inner join mCage mca on ds.wCompNo = mca.wCompNo

select TOP 10  ds.wCageCodeIn,' >> ', mca.wCageCodein, * 
--UPDATE ds set wCageCodeIn = mca.wCageCodeIn 
FROM mTable				ds inner join mCage mca on ds.wCompNo = mca.wCompNo