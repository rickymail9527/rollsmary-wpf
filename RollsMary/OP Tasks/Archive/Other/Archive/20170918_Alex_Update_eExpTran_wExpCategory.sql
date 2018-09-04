Select	
--UPDATE e
--SET wExpCategory = 
	(CASE  
		WHEN wExpCategory = N'食' THEN 'DINE'
		WHEN wExpCategory = N'住' THEN 'STAY'
		WHEN wExpCategory = N'行' THEN 'TRAVEL'
		WHEN wExpCategory = N'購' THEN 'SHOPPING'
		WHEN wExpCategory = N'樂' THEN 'ENTERTAINMENT'
		ELSE wExpCategory
	END) 
AS nwExpCategory, wExpCategory, *
FROM dbo.eExpTran e
where wExpCategory in (N'食',N'住',N'行',N'購',N'樂')