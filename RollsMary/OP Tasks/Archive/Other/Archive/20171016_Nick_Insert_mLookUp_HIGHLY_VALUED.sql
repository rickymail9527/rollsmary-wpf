IF (SELECT COUNT(*) FROM dbo.mLookUp mlu WHERE mlu.wCode = 'HIGHLY_VALUED') = 0 BEGIN
	INSERT INTO dbo.mLookUp ( wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect )
	VALUES
	( 'AG_ID_DEVELOP', 'HIGHLY_VALUED', 13, N'高度重視', N'高度重視', 'Y', 0, dbo.fnUTC8Now(), N'', '', 'Y', 	'Y')
END