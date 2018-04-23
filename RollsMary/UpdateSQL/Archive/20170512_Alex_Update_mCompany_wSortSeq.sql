Select	
--UPDATE m  
--SET wSortSeq = 
	(CASE  
		WHEN wCompNo = 10 THEN 10
		WHEN wCompNo = 15 THEN 390
		WHEN wCompNo = 16 THEN 90
		WHEN wCompNo = 18 THEN 50
		WHEN wCompNo = 19 THEN 380
		WHEN wCompNo = 21 THEN 110
		WHEN wCompNo = 22 THEN 350
		WHEN wCompNo = 23 THEN 130
		WHEN wCompNo = 24 THEN 370
		WHEN wCompNo = 25 THEN 140
		WHEN wCompNo = 26 THEN 360
		WHEN wCompNo = 27 THEN 180
		WHEN wCompNo = 28 THEN 150
		WHEN wCompNo = 29 THEN 120
		WHEN wCompNo = 30 THEN 230
		WHEN wCompNo = 31 THEN 210
		WHEN wCompNo = 33 THEN 240
		WHEN wCompNo = 34 THEN 250
		WHEN wCompNo = 35 THEN 190
		WHEN wCompNo = 36 THEN 270
		WHEN wCompNo = 37 THEN 280
		WHEN wCompNo = 38 THEN 300
		WHEN wCompNo = 39 THEN 260
		WHEN wCompNo = 40 THEN 30
		WHEN wCompNo = 41 THEN 290
		WHEN wCompNo = 42 THEN 200
		WHEN wCompNo = 50 THEN 40
		WHEN wCompNo = 51 THEN 220
		WHEN wCompNo = 60 THEN 340
		WHEN wCompNo = 61 THEN 60
		WHEN wCompNo = 62 THEN 20
		WHEN wCompNo = 70 THEN 70
		WHEN wCompNo = 80 THEN 160
		WHEN wCompNo = 85 THEN 170
		WHEN wCompNo = 86 THEN 100
		WHEN wCompNo = 90 THEN 80
		WHEN wCompNo = 95 THEN 310
		WHEN wCompNo = 96 THEN 330
		WHEN wCompNo = 97 THEN 320
		WHEN wStatus = 'T' THEN 999
		ELSE  wSortSeq
	END) 
AS nwSortSeq, wSortSeq, *
FROM mCompany m