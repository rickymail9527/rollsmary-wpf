SELECT * FROM dbo.mLookUp
--UPDATE dbo.mLookUp SET wTitle = N'出佣回M', wActive = 'T'
WHERE wCode = 'HOLDCOMM' AND wType = 'CCCONTACTLABEL'


INSERT INTO dbo.mLookUp ( wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp,  wParentCode, wCanEdit, wCanSelect)
VALUES  
('CCCONTACTLABEL', 'NORESPONSE', -4, N'沒有方案', N'信貸監控, 聯絡標籤', 'Y', 0, GETDATE(), N'', null, 'N', 'N'),
('CCCONTACTLABEL', '60RETURN', -5, N'60天無回款', N'信貸監控, 聯絡標籤', 'Y', 0, GETDATE(), N'', null, 'N', 'N'),
('CCCONTACTLABEL', 'NOAPPOINTMENT', -6, N'約見不成功', N'信貸監控, 聯絡標籤', 'Y', 0, GETDATE(), N'', null, 'N', 'N'),
('CCCONTACTLABEL', 'CREDITOVER', -7, N'額度屆滿', N'信貸監控, 聯絡標籤', 'Y', 0, GETDATE(), N'', null, 'N', 'N'),
('CCCONTACTLABEL', 'SMALLAMOUNT', -8, N'小額', N'信貸監控, 聯絡標籤', 'Y', 0, GETDATE(), N'', null, 'N', 'N')