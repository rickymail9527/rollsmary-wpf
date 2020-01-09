
insert into mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)

select 'CRM_HDL_STATUS' as wType, 'O' as wCode, 0 as wSeqNo, N'未處理' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect
union all
select 'CRM_HDL_STATUS' as wType, 'C' as wCode, 1 as wSeqNo, N'已處理' as wTitle, '' as wDescr,  'Y' as wActive, 
			1000000000 as wUpdBy, getdate() as wUpdDt, 	'' as wUserLineGrp, 
			null as wParentCode, 	'N' as wCanEdit, 	'Y' as wCanSelect

