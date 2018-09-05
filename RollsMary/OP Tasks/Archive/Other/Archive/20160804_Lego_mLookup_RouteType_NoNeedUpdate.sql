insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
	select 'CRM_ROUTETYPE' as wType, 'S' as wCode, 0 as wSeqNo, N'單程' as wTitle, '' as wDescr,  'Y' as wActive, 
				1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
				null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect
	union all
	select 'CRM_ROUTETYPE' as wType, 'R' as wCode, 1 as wSeqNo, N'來回' as wTitle, '' as wDescr,  'Y' as wActive, 
				1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
				null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect