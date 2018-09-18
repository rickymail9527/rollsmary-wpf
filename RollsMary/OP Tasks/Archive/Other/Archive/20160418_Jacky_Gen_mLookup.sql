DELETE 
--SELECT *
FROM dbo.mLookUp 
WHERE wType = 'UserAction'

INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','Read','1',N'查閱','','Y',1000000000,GetDate(),'',null,'N','Y')
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','SEARCH','2',N'查詢','','Y',1000000000,GetDate(),'',null,'N','Y')
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','Login','3',N'登入','','Y',1000000000,GetDate(),'',null,'N','Y')
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','EDIT','4',N'修改','','Y',1000000000,GetDate(),'',null,'N','Y')
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','UPDATE','5',N'更新','','Y',1000000000,GetDate(),'',null,'N','Y')
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','VIEW','6',N'查閱','','Y',1000000000,GetDate(),'',null,'N','Y')
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','EXPORT','7',N'匯出','','Y',1000000000,GetDate(),'',null,'N','Y')
INSERT INTO dbo.mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)VALUES('UserAction','PRINT','8',N'列印','','Y',1000000000,GetDate(),'',null,'N','Y')
