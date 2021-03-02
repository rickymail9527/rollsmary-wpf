IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_OP1324_ON') = 0 BEGIN
INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
SELECT 'IS_OP1324_ON', N'IS OP#1324 On/Off', N'N', 'SYS', 0, 0, '' 
end