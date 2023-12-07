		 
IF (SELECT COUNT(1) FROM  CRM.dbo.mLookUp WHERE wType='GIFT_REASON'	AND wCode='12' AND wLangCd='zh-TW')=0 BEGIN
	INSERT INTO CRM.DBO.mLookUp
	(
		wType,
		wCode,
		wParentCode,
		wLangCd,
		wSeqNo,
		wTitle,
		wDescr,
		wStatus,
		wCanEdit,
		wCanSelect,
		wCrtBy,
		wCrtDt,
		wUpdBy,
		wUpdDt
	)
	VALUES
	(   'GIFT_REASON',            -- wType - varchar(50)
		N'12',           -- wCode - nvarchar(50)
		N'',           -- wParentCode - nvarchar(50)
		'zh-TW',            -- wLangCd - varchar(10)
		16,             -- wSeqNo - smallint
		N'娛樂場推廣',           -- wTitle - nvarchar(50)
		N'',           -- wDescr - nvarchar(500)
		'A',            -- wStatus - char(1)
		'N',            -- wCanEdit - char(1)
		'Y',            -- wCanSelect - char(1)
		100000001,             -- wCrtBy - bigint
		SYSDATETIME(), -- wCrtDt - datetime2(7)
		100000001,             -- wUpdBy - bigint
		SYSDATETIME()  -- wUpdDt - datetime2(7)
		)		  
END