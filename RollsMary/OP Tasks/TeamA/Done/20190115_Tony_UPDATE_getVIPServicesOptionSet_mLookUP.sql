
 	UPDATE ml SET wtitle=N'遞送'
--	SELECT *
	FROM dbo.mLookUp ml
	WHERE  wType ='Serv_SubCatgy' 		
	AND wActive ='Y' AND ml.wCode='0206' AND ml.wTitle=N'遞送/代購/繳費'

-------------------------------------
	 UPDATE ml SET wtitle=N'軟件設置'
--	SELECT *
	FROM dbo.mLookUp ml
	WHERE  wType ='Serv_SubCatgy' 		
	AND wActive ='Y' AND ml.wCode='0301'  AND ml.wTitle=N'軟件設置/電子帳號'

-------------------------------------
	 UPDATE ml SET wtitle=N'購物事宜'
--	SELECT *
	FROM dbo.mLookUp ml
	WHERE  wType ='Serv_SubCatgy' 		
	AND wActive ='Y' AND ml.wCode='0302' AND ml.wTitle=N'陪同購物'

-------------------------------------
	 UPDATE ml SET wtitle=N'優惠兌換'
--	SELECT *
	FROM dbo.mLookUp ml
	WHERE  wType ='Serv_SubCatgy' 		
	AND wActive ='Y' AND ml.wCode='0305' AND ml.wTitle=N'兌換'

-------------------------------------
	 UPDATE ml SET wtitle=N'辦理'
--	SELECT *
	FROM dbo.mLookUp ml
	WHERE  wType ='Serv_SubCatgy' 		
	AND wActive ='Y' AND ml.wCode='0307' AND ml.wTitle=N'手續辦理'

-------------------------------------
	 UPDATE ml SET wtitle=N'政府部門'
--	SELECT *
	FROM dbo.mLookUp ml
	WHERE  wType ='Serv_SubCatgy' 		
	AND wActive ='Y' AND ml.wCode='0308' AND ml.wTitle=N'政府部門/第三方機構'

-------------------------------------