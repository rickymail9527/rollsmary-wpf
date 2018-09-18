
IF NOT EXISTS(select * from mLookUp where wType ='MDCOMP' AND wCode ='OTHER' AND wSeqNo = 12)
BEGIN
	INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wCanEdit, wCanSelect)
	VALUES ('MDCOMP', 'OTHER', 12, N'其他', '', 'Y', 1000000000,  getdate(), '','N','Y' )
END

