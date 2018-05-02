IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_CRM_BAR_V2') = 0 BEGIN
INSERT INTO dbo.mSysTable ( wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp )
SELECT 'IS_CRM_BAR_V2', 'Is CRM Bar V2', 'N', 'SYS', 0, 0, ''
end