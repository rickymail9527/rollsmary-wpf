
insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)

select 'CRM_REST_CLASS' as wType, '0' as wCode, 0 as wSeqNo, N'豪華級' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect
union all
select 'CRM_REST_CLASS' as wType, '1' as wCode, 1 as wSeqNo, N'第一級' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect
union all
select 'CRM_REST_CLASS' as wType, '2' as wCode, 2 as wSeqNo, N'第二級' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect

