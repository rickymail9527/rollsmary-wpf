
INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
Select 'CCCONTACTLABEL', 'REGULARMEETING', 10, N'例會', N'信貸監控, 聯絡標籤', 'Y', 0, GETDATE(),'',null,'N','Y'
