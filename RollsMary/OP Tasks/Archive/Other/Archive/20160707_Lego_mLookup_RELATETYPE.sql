
insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)

select 'CRM_RELATETYPE' as wType, '' as wCode, 0 as wSeqNo, N'' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect
union all
select 'CRM_RELATETYPE' as wType, 'CUST' as wCode, 0 as wSeqNo, N'客人' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect
union all
select 'CRM_RELATETYPE' as wType, 'AUTH' as wCode, 1 as wSeqNo, N'授權人' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect

