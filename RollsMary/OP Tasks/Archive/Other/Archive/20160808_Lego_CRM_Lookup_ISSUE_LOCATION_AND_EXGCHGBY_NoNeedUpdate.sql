
if not exists(Select * from mCRMLookUp where wType in ('ISSUELOCATION', 'TICK_EXCHG'))
begin 
	insert into mCRMLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
		SELECT 'ISSUELOCATION' AS wType, 'LOCAL' AS wCode, 1 AS wSeqNo, N'本館' as wTitle, '' as wDescr, 'Y' as wActive, 1000000000 as wUpdBy, getdate() as wUpdDt, 
						'' as wUserLineGrp, '' as wParentCode, 'Y' as wCanEdit, 'Y' as wCanSelect
		union all
		SELECT 'ISSUELOCATION' AS wType, 'HKCS' AS wCode, 2 AS wSeqNo, N'香港服務部' as wTitle, '' as wDescr, 'Y' as wActive, 1000000000 as wUpdBy, getdate() as wUpdDt, 
						'' as wUserLineGrp, '' as wParentCode, 'Y' as wCanEdit, 'Y' as wCanSelect

		union all
		SELECT 'ISSUELOCATION' AS wType, 'MOCS' AS wCode, 3 AS wSeqNo, N'澳門碼頭服務部' as wTitle, '' as wDescr, 'Y' as wActive, 1000000000 as wUpdBy, getdate() as wUpdDt, 
						'' as wUserLineGrp, '' as wParentCode, 'Y' as wCanEdit, 'Y' as wCanSelect

		union all
		SELECT 'TICK_EXCHG' AS wType, 'COUPON' AS wCode, 1 AS wSeqNo, N'兌換劵' as wTitle, '' as wDescr, 'Y' as wActive, 1000000000 as wUpdBy, getdate() as wUpdDt, 
						'' as wUserLineGrp, '' as wParentCode, 'Y' as wCanEdit, 'Y' as wCanSelect

		union all
		SELECT 'TICK_EXCHG' AS wType, 'LISBOATICK' AS wCode, 2 AS wSeqNo, N'葡京飛紙' as wTitle, '' as wDescr, 'Y' as wActive, 1000000000 as wUpdBy, getdate() as wUpdDt, 
						'' as wUserLineGrp, '' as wParentCode, 'Y' as wCanEdit, 'Y' as wCanSelect

end