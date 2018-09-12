IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'DEVICE_VIP3BO' AND wCode = 'VIP3BO') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('DEVICE_VIP3BO','VIP3BO','1',N'VIP三寶認證',N'VIP三寶認證','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

