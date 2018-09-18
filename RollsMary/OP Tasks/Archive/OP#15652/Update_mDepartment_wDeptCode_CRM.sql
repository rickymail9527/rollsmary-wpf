Select	
--UPDATE m  
--SET wDeptCode_CRM = 
	(CASE  
		WHEN wCName = N'24小時熱線部' THEN '24H'
		WHEN wCName = N'人力資源部' THEN 'HR'
		WHEN wCName = N'市場及貴賓部' THEN 'VIP'
		WHEN wCName = N'市場拓展部' THEN 'MD'
		WHEN wCName = N'市場策劃部' THEN 'MS'
		WHEN wCName = N'市場傳播部' THEN 'MC'
		WHEN wCName = N'信貸部' THEN 'CR'
		WHEN wCName = N'保安部' THEN 'SEC'
		WHEN wCName = N'客戶服務部' THEN 'CS'
		WHEN wCName = N'活動統籌及推廣部' THEN 'EV'
		WHEN wCName = N'海外貴賓市場拓展部' THEN 'OD'
		WHEN wCName = N'財務部' THEN 'FIN'
		WHEN wCName = N'採購及資源部' THEN 'PC'
		WHEN wCName = N'場面培訓部' THEN 'HOST'
		WHEN wCName = N'貴賓服務及客戶關係發展部' THEN 'VIP'
		WHEN wCName = N'會計部' THEN 'ACC'
		WHEN wCName = N'會籍部' THEN 'MEM'
		WHEN wCName = N'資訊科技部' THEN 'IT'
		WHEN wCName = N'賬房' THEN 'CAGE'
		WHEN wCName = N'賬房監控及培訓部' THEN 'CAGE-TRAIN'
		WHEN wCName = N'營運部' THEN 'OP'
		ELSE '' 
	END) 
AS crm_dept_code, wCName, wDeptCode_CRM, *
FROM mDepartment m
where m.wActive = 'A' AND m.wUserLineGrp = ''