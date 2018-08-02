INSERT INTO dbo.mLookUp (wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
Values ('IOU_REJECTED_BY','CREDIT_W',1,N'信貨部Winnie','','Y','10000000019755',SYSDATETIME(),'',NULL,'N','Y'),
('IOU_REJECTED_BY','CREDIT_L',2,N'信貨部Leslie','','Y','10000000019755',SYSDATETIME(),'',NULL,'N','Y'),
('IOU_REJECTED_BY','DEVELOP',3,N'市場部','','Y','10000000019755',SYSDATETIME(),'',NULL,'N','Y'),
('IOU_REJECTED_BY','OTHER',4,N'其他','','Y','10000000019755',SYSDATETIME(),'',NULL,'N','Y');