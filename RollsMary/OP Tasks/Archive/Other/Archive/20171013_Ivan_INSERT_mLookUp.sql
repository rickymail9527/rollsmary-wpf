
IF NOT EXISTS(
	SELECT * FROM mLookUp WHERE wType = 'AG_ID_DEVELOP' AND wCode='BOSS_SPECIAL'
)
BEGIN
	INSERT INTO mLookUp (wType,wCode,wSeqNo, wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect) VALUES
	('AG_ID_DEVELOP' , 'BOSS_SPECIAL',12, N'¦ÑÁó¯S§å','','Y',0, GETDATE(), '','','Y','Y')
END