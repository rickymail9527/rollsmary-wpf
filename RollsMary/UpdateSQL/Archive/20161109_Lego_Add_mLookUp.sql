IF not exists (Select * from mLookUp where wtype='CCCONTACTLABEL' and wCode='LEVEL2AUTH')
begin
	insert into dbo.mLookUp (
		wType,	wCode,	wSeqNo,	wTitle,	wDescr,	wActive,	wUpdBy,	wUpdDt,	wUserLineGrp,	wParentCode,	wCanEdit,	wCanSelect)
	select
		'CCCONTACTLABEL',	
		'LVL2CREDIT', '9', N'二級授信',N'信貸監控,聯絡標籤',	'Y', 0, getdate(), '', 	NULL,	'N',   'N'
end
