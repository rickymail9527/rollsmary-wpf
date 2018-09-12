DECLARE 
@sTel varchar(max),
@sSysItemCode varchar(30),
@sSMS_Grp varchar(40),
@sSMS_Type varchar(max),
@sGrpType varchar(20),
@sDesc nvarchar(100),
@sNewRowID bigint,
@sLoopStart int = 1,
@sLoopCount int;


Create table #sInsertDataLst (
RowID int,
wItemCode varchar(30),
wSMS_Grp varchar(40),
wSMS_type varchar(max),
wType varchar(20),
wDesc nvarchar(100)
)

-- Loop to insert sms data
insert into #sInsertDataLst
values
(1, 'OVERSEA_STAFF_SMS', 'SMS_GRP_OVERSEA_STAFF', 'SMS_CUSTWINLOSS_OPEN', 'MANAGE', N'海外部電話, 收客人離場訊息'),
(2, 'MARKETING_STAFF_SMS', 'SMS_GRP_MARKETING_STAFF', 'SMS_CUSTWINLOSS_OPEN', 'MANAGE', N'Marketing部電話, 收客人離場訊息'),
(3, 'OVERSEA_MANAGE_TOURSMS', 'SMS_GRP_OVERSEA_MANAGE_TOUR', 'SMS_FOREIGN_OPEN,SMS_FOREIGN_OPENCONT,SMS_FOREIGN_CLOSE,SMS_FOREIGN_CLOSECONT,SMS_FOREIGN_ADDCAPITAL,SMS_FOREIGN_SETTLE_CU', 'MANAGE', N'管理層電話-收海外團SMS'),
(4, 'XZHighChipBal', 'SMS_GRP_HIGHCHIPBAL', 'SMS_STORE', 'MANAGE', N'街客線存款多於500萬, 發訊息給此號碼'),
(5, 'SHARE_CHANGE_MANAGE_SMS', 'SMS_GRP_SHARE_CHANGE_MANAGE', 'SMS_BECOMESHAREHOLDER,SMS_CAPITAL_S,SMS_CAPITAL_C', 'MANAGE', N'管理層電話-收股本變動SMS'),
(6, 'ITADMIN_SMS', 'SMS_GRP_ITADMIN', '', 'MANAGE', N'IT Admin Sms'),
(7, 'STAFF_CASHROLLSMS', 'SMS_GRP_STAFF_CASHROLLSMS', '', 'MANAGE', N'Staff Need to receive Cash Rolling SMS'),
(8, 'FOREIGN_MANAGE_MARKER_SMS', 'SMS_GRP_FOREIGN_MANAGE_MARKER', 'SMS_IOU_FOREIGN,SMS_IOURTN_FOREIGN', 'MANAGE', N'管理層電話-收海外貸款SMS')

select @sLoopCount = COUNT(*) from #sInsertDataLst

-- Loop and insert data
WHILE (@sLoopStart <= @sLoopCount)
BEGIN
	select @sSysItemCode = wItemCode, @sSMS_Grp = wSMS_Grp, @sSMS_Type = wSMS_type, @sGrpType = wType, @sDesc = wDesc from #sInsertDataLst where RowID = @sLoopStart

	-- eUsrSMSTel
	select @sTel = wValue from mSysTable where wItemCode = @sSysItemCode
	select @sNewRowID = MAX(RowID) from eUsrSMSTel
	--select substring(item, CHARINDEX('+', item)+1, 3) as wDialCode, REPLACE(item, LEFT(item, CHARINDEX('-', item)), '') as wTel, item from dbo.fnSplit(@sTel, ',')

	INSERT INTO eUsrSMSTel
	(RowID,wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn)
	select 
		@sNewRowID + RowID,
		null, 
		null, 
		@sGrpType, 
		'', 
		substring(item, CHARINDEX('+', item)+1, case when CHARINDEX('-', item) = 0 then 3 else CHARINDEX('-', item)-2 end) as wDialCode, 
		REPLACE(REPLACE(item, LEFT(item, case when CHARINDEX('-', item) = 0 then 4 else CHARINDEX('-', item)-2 end), ''), ' ', '') as wTel, 
		@sSMS_Grp, 
		null  
	from dbo.fnSplit(@sTel, ',')
 
	-- eUsrSMSGroupSet
	select @sNewRowID = MAX(RowID) from eUsrSMSGroupSet
	DECLARE @sOutputType varchar(50) = 'APP_UO,SMS_UO';

	if @sGrpType = 'MANAGE' begin
		set @sOutputType = @sOutputType + ',APP_SC';
	end

	INSERT INTO eUsrSMSGroupSet
	(RowID,wSMSGrp, wAgentCodeIn, wCustomerRid, wOutputType, wStatus)
	select
		@sNewRowID + RowID,
		@sSMS_Grp,
		null,
		null,
		item,
		'A'
	from dbo.fnSplit(@sOutputType, ',')

	-- mUsrSMSGroup
	INSERT INTO mUsrSMSGroup
	(wCompNo, wSMSGrp, wSMSType, wType, wDesc, wSeq)
	select
		0,
		@sSMS_Grp,
		item,
		@sGrpType,
		@sDesc,
		1
	from dbo.fnSplit(@sSMS_Type, ',')
	
	set @sLoopStart = @sLoopStart + 1
END


--select * from eUsrSMSTel 
--where wSMSGrp in 
--(
--'SMS_GRP_OVERSEA_STAFF', 
--'SMS_GRP_MARKETING_STAFF',
--'SMS_GRP_OVERSEA_MANAGE_TOUR',
--'SMS_GRP_HIGHCHIPBAL',
--'SMS_GRP_SHARE_CHANGE_MANAGE',
--'SMS_GRP_ITADMIN',
--'SMS_GRP_STAFF_CASHROLLSMS',
--'SMS_GRP_FOREIGN_MANAGE_MARKER'
--)

--select * from eUsrSMSGroupSet 
--where wSMSGrp in 
--(
--'SMS_GRP_OVERSEA_STAFF', 
--'SMS_GRP_MARKETING_STAFF',
--'SMS_GRP_OVERSEA_MANAGE_TOUR',
--'SMS_GRP_HIGHCHIPBAL',
--'SMS_GRP_SHARE_CHANGE_MANAGE',
--'SMS_GRP_ITADMIN',
--'SMS_GRP_STAFF_CASHROLLSMS',
--'SMS_GRP_FOREIGN_MANAGE_MARKER'
--)

--select * from mUsrSMSGroup 
--where wSMSGrp in 
--(
--'SMS_GRP_OVERSEA_STAFF', 
--'SMS_GRP_MARKETING_STAFF',
--'SMS_GRP_OVERSEA_MANAGE_TOUR',
--'SMS_GRP_HIGHCHIPBAL',
--'SMS_GRP_SHARE_CHANGE_MANAGE',
--'SMS_GRP_ITADMIN',
--'SMS_GRP_STAFF_CASHROLLSMS',
--'SMS_GRP_FOREIGN_MANAGE_MARKER'
--)

drop table #sInsertDataLst