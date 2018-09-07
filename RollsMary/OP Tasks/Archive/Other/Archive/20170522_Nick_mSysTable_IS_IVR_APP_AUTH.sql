IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_IVR_APP_AUTH') = 0 BEGIN
INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
SELECT 'IS_IVR_APP_AUTH', 'Is IVR App Auth On/Off', 'N', 'SYS', 0, 0, ''
end