SELECT mclg.wIsTelbSite, * 
--UPDATE mclg SET mclg.wIsTelbSite = 'Y'
FROM dbo.mCompanyLineGrp mclg
WHERE mclg.wCompNo = 39

IF (
		SELECT COUNT(1)
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = N'Telebet_CompNoByZoneCd_H'
		) = 0
BEGIN
	INSERT INTO dbo.mSysTable (
		wItemCode,
		wDesc,
		wValue,
		wType,
		wCompNo,
		wIsEditByUser,
		wLocationGrp
		)
	VALUES (
		N'Telebet_CompNoByZoneCd_H',
		N'Mapping telebet Solaire 3 ZoneCd to CompNo',
		N'39',
		N'SYS',
		0,
		0,
		N''
		)
END

IF (
		SELECT COUNT(1)
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = N'Telebet_ExtNoByCompNo_H'
		) = 0
BEGIN
	INSERT INTO dbo.mSysTable (
		wItemCode,
		wDesc,
		wValue,
		wType,
		wCompNo,
		wIsEditByUser,
		wLocationGrp
		)
	VALUES (
		N'Telebet_ExtNoByCompNo_H',
		N'Mapping telebet Solaire 3 ExtNo range to CompNo ',
		N'39,H,6300,6399',
		N'SYS',
		0,
		0,
		N''
		)
END
