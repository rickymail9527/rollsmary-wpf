-- OP#6602, 加回戶口收短信電話
----------------------------------
	/*
		 Select ma.wagentcodein, ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, *  from magent ma
		 Where wtype ='agent' and wAgentCode_Src In (N'001卡2', N'0761', N'0761營', N'0762256', N'076369', N'0765678', N'076888', N'076888營', 
		  N'07699999', N'3761', N'67813639', N'UM1', N'076966', N'0769669營', N'QA316',N'0761818')
	*/
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+639178735076', ma.wTelSMS_Roll = '+639178735076',ma.wTelSMS_IOU = '+639178735076', ma.wTelSMS_Exp = '+639178735076'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In (N'001卡2')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+639178079100,+85365986305', ma.wTelSMS_Roll = '+639178079100,+85365986305',ma.wTelSMS_IOU = '+639178079100,+85365986305', ma.wTelSMS_Exp = '+639178079100,+85365986305'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'0761')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85363733956,+85363885888', ma.wTelSMS_Roll = '+85363733956,+85363885888',ma.wTelSMS_IOU = '+85363733956,+85363885888', ma.wTelSMS_Exp = '+85363733956,+85363885888'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'0761營')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '', ma.wTelSMS_Roll = '',ma.wTelSMS_IOU = '', ma.wTelSMS_Exp = ''
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'0762256')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+639051888888,+639178735076,+639065307966,+639178079100,+639178334899,+85363006136,+85365986305', 
	--ma.wTelSMS_Roll = '+639051888888,+639178735076,+639065307966,+639178079100,+639178334899,+85363006136,+85365986305', 
	--ma.wTelSMS_IOU = '+639051888888,+639178735076,+639065307966,+639178079100,+639178334899,+85363006136,+85365986305', 
	--ma.wTelSMS_Exp = '+639051888888,+639178735076,+639065307966,+639178079100,+639178334899,+85363006136,+85365986305' 
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'076369')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '', ma.wTelSMS_Roll = '',ma.wTelSMS_IOU = '', ma.wTelSMS_Exp = ''
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'0765678')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85363001878,+85363006136,+85363385888', ma.wTelSMS_Roll = '+85363001878,+85363006136,+85363385888',ma.wTelSMS_IOU = '+85363001878,+85363006136,+85363385888', ma.wTelSMS_Exp = '+85363001878,+85363006136,+85363385888'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'076888')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85363001878,+85363385888', ma.wTelSMS_Roll = '+85363001878,+85363385888',ma.wTelSMS_IOU = '+85363001878,+85363385888', ma.wTelSMS_Exp = '+85363001878,+85363385888'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'076888營')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85363001878,+85363385888,+639178079100,+639178334899,+85363006136', 
	--ma.wTelSMS_Roll = '+85363001878,+85363385888,+639178079100,+639178334899,+85363006136', 
	--ma.wTelSMS_IOU = '+85363001878,+85363385888,+639178079100,+639178334899,+85363006136', 
	--ma.wTelSMS_Exp = '+85363001878,+85363385888,+639178079100,+639178334899,+85363006136'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'07699999')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+639051888888', ma.wTelSMS_Roll = '+639051888888',ma.wTelSMS_IOU = '+639051888888', ma.wTelSMS_Exp = '+639051888888'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'3761')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+8618909130252,+85363865928', ma.wTelSMS_Roll = '+8618909130252,+85363865928',ma.wTelSMS_IOU = '+8618909130252,+85363865928', ma.wTelSMS_Exp = '+8618909130252,+85363865928'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'67813639')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85363001878,+85363006136', ma.wTelSMS_Roll = '+85363001878,+853630061368',ma.wTelSMS_IOU = '+85363001878,+85363006136', ma.wTelSMS_Exp = '+85363001878,+85363006136'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'UM1')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+639178079100,+85365986305,+85256992121', ma.wTelSMS_Roll = '+639178079100,+85365986305,+85256992121',ma.wTelSMS_IOU = '+639178079100,+85365986305,+85256992121', ma.wTelSMS_Exp = '+639178079100,+85365986305,+85256992121'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'076966')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85362993288,+85363001878,+85363385888', ma.wTelSMS_Roll = '+85362993288,+85363001878,+85363385888',ma.wTelSMS_IOU = '+85362993288,+85363001878,+85363385888', ma.wTelSMS_Exp = '+85362993288,+85363001878,+85363385888'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'0769669營')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85362993288,+85363166316', ma.wTelSMS_Roll = '+85362993288,+85363166316',ma.wTelSMS_IOU = '+85362993288,+85363166316', ma.wTelSMS_Exp = '+85362993288,+85363166316'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'QA316')
	)
	----
	SELECT ma.wAgentCode_Display,ma.wCName,ma.wTelSMS,ma.wTelSMS_Roll,ma.wTelSMS_IOU,ma.wTelSMS_Exp, * 
	--UPDATE ma SET ma.wTelSMS = '+85362993288,+85365723255', ma.wTelSMS_Roll = '+85362993288,+85365723255',ma.wTelSMS_IOU = '+85362993288,+85365723255', ma.wTelSMS_Exp = '+85362993288,+85365723255'
	FROM dbo.mAgent ma WHERE ma.wAgentCodeIn IN (
		 Select wAgentCodeIn from magent 
		 Where wtype ='agent' and wAgentCode_Src In ( N'0761818')
	)

-----------------------------
	CREATE TABLE #tmpUsrSMSTel(
	 RowID bigint,
	 wAgentCodeIn varchar(14),
	 wCustomerRid bigint,
	 wType varchar(10),
	 wUserLineGrp nvarchar(10),
	 wDialCode varchar(5),
	 wTel varchar(20),
	 wSMSGrp varchar(50),
	 wManageLvlAgentCodeIn varchar(14),
	 wSeq int,
	 RecordState char(1)
	)

	--是但揀個齊grp 既agent select sms_grp
	SELECT eus.wSMSGrp
	INTO #tmpSMSGrp 
	FROM dbo.eUsrSMSTel eus 
	WHERE eus.wAgentCodeIn IN (
		'2600020732'
	)
	AND eus.wSMSGrp LIKE '%SMS_GRP_%'
	GROUP BY eus.wSMSGrp

	SELECT * FROM #tmpSMSGrp ts

	DELETE eus
	FROM dbo.eUsrSMSTel eus 
	WHERE eus.wAgentCodeIn IN (
		'1000034739',
		'1000010276',
		'9500026152',
		'1000014391',
		'3300020011',
		'2600020977',
		'1000031415',
		'9500026471',
		'2600020978',
		'3600020017',
		'1600040202',
		'2600020026',
		'5000033099',
		'9500026154',
		'1000055377',
		'2500033472'
	)
	AND eus.wSMSGrp LIKE '%SMS_GRP_%'
	AND eus.wTel != '62993288'

	DECLARE @sSMSGrp varchar(50)

	DECLARE @sUsrSMSTelXml xml

	DECLARE cuSMSGrp CURSOR FORWARD_ONLY
	FOR
	SELECT wSMSGrp
	FROM #tmpSMSGrp tr
	ORDER BY wSMSGrp

	OPEN cuSMSGrp

	FETCH NEXT
	FROM cuSMSGrp
	INTO @sSMSGrp

	WHILE (@@FETCH_STATUS = 0)
	BEGIN

	--(AA) 001組 卡2	卡卡灣(衛軍)		1000034739	男	+639178735076
		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178735076',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1000034739'
	--(AK) 076組 1	衛軍				1000010276	男	'+63-9178079100,'+853-65986305,
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178079100',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1000010276'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','65986305',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1000010276'
	--(AK) 076組 1營	衛軍(洲際公司)	9500026152	男	+85363733956,+85363885888
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63733956',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '9500026152'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63885888',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '9500026152'
	--(AK) 076組 2256	衛軍			1000014391	男	
	--(AK) 076組 369	衛軍				3300020011	男	"'+63-9051888888'+63-9178735076,+63-9065307966,+63-9178079100'+63-9178334899'+853-63006136'+853-65986305"
		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9051888888',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3300020011'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178735076',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3300020011'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9065307966',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3300020011'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178079100',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3300020011'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178334899',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3300020011'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63006136',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3300020011'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','65986305',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3300020011'
	--(AK) 076組 5678	衛軍			2600020977	男	
	--(AK) 076組 888	衛軍				1000031415	男	85363001878'+853-63006136'+853-63385888
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63001878',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1000031415'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63006136',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1000031415'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63385888',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1000031415'
	--(AK) 076組 888營	衛軍-聯發AB	9500026471	男	+85363001878,+85363385888
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63001878',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '9500026471'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63385888',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '9500026471'
	--(AK) 076組 99999	衛軍			2600020978	男	+85363001878,+85363385888'+63-9178079100'+63-9178334899'+853-63006136
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63001878',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2600020978'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63385888',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2600020978'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178079100',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2600020978'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178334899',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2600020978'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63006136',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2600020978'
	--(JA) 376組 1	衛軍(洲際)		3600020017	男	+639051888888
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9051888888',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '3600020017'
	--(ZZ) 678組 13639	衛軍			1600040202	男	+8618909130252'+853-63865928
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'86','18909130252',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1600040202'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63865928',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1600040202'
	--UM1	衛軍						2600020026	男	'85363001878'+853-63006136'
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63001878',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2600020026'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63006136',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2600020026'
	--(AK) 076組 966	馬浩芸			5000033099	男	'+63-9178079100'+853-65986305'+852-56992121
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'63','9178079100',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '5000033099'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','65986305',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '5000033099'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'852','56992121',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '5000033099'
	--(AK) 076組 9669營	馬銘(洲際公司 9500026154	男	+85363001878,+85363385888,
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63001878',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '9500026154'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63385888',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '9500026154'
	--QA316	馬銘						1000055377	男	63166316
		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','63166316',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '1000055377'
	--(AK) 076組 1818	2500033472	馬海濤		男	+85362993288,+85365723255
	INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','62993288',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2500033472'

		INSERT INTO #tmpUsrSMSTel
		SELECT 0,ma.wAgentCodeIn,NULL,'AGENT',NULL,'853','65723255',@sSMSGrp,NULL,0,'I' FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = '2500033472'


		fetch next from cuSMSGrp into @sSMSGrp
	END

	CLOSE cuSMSGrp

	DEALLOCATE cuSMSGrp

	SELECT * FROM #tmpUsrSMSTel

	SET @sUsrSMSTelXml = 
	(SELECT * FROM #tmpUsrSMSTel tus
	FOR XML RAW('Record'), ROOT('DataSet'))

	SELECT @sUsrSMSTelXml

	EXEC [spa].[SetUsrSMSTel]
			@pXML		    = @sUsrSMSTelXml,
			@pMainCompNo	= 10,
			@pNonceToken	= null, 
			@pErrCode		= null,
			@pErrMsg		= null,
			@pRtnTable		= 'N'


	DROP TABLE #tmpSMSGrp

	DROP TABLE #tmpUsrSMSTel