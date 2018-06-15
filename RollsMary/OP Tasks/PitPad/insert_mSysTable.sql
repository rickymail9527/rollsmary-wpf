if not exists(select * from dbo.mSysTable mst where mst.wItemCode = N'IS_SHOW_CRM_BAR_V2_IPAD' and wType = 'SYS')
BEGIN
insert into dbo.mSysTable values('IS_SHOW_CRM_BAR_V2_IPAD', N'iPad≈„•‹CRM Bar•N¥¿¶±§ÿ', 'N', 'SYS', 0, 0, '')
END