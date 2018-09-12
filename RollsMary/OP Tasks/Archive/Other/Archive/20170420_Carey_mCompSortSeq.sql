CREATE TABLE #tmpCompSort(
	wCompNo int,
	wSortSeq int
)

INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (10,10)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (15,999)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (16,90)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (18,50)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (19,999)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (21,110)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (22,999)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (23,130)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (24,999)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (25,145)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (26,140)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (27,180)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (28,150)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (29,120)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (30,230)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (31,210)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (33,240)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (34,250)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (35,190)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (36,270)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (37,280)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (38,300)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (39,260)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (40,30)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (41,290)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (42,200)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (50,40)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (51,220)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (60,999)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (61,60)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (62,20)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (70,70)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (80,160)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (85,170)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (86,100)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (90,80)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (95,991)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (96,992)
INSERT INTO #tmpCompSort(wCompNo,wSortSeq) VALUES (97,993)

--SELECT tcs.wSortSeq,mc.*
UPDATE mc SET mc.wSortSeq = tcs.wSortSeq
FROM dbo.mCompany mc
INNER JOIN #tmpCompSort tcs ON mc.wCompNo = tcs.wCompNo

DROP TABLE #tmpCompSort

SELECT * FROM dbo.mCompany mc ORDER BY mc.wSortSeq