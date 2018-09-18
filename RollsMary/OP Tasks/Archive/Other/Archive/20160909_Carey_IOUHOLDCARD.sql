IF (SELECT count(1) FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSType = 'SMS_IOU_HOLDCARD' AND mus.wSMSGrp = 'SMS_GRP_IOU') < 1 
BEGIN
	INSERT INTO dbo.mUsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    wCompNo,
	    wSMSGrp,
	    wSMSType,
	    wType,
	    wDesc,
	    wSeq
	)
	VALUES
	(
	    -- RowID - bigint
	    0, -- wCompNo - int
	    'SMS_GRP_IOU', -- wSMSGrp - varchar
	    'SMS_IOU_HOLDCARD', -- wSMSType - varchar
	    'AGENT', -- wType - varchar
	    N'凍卡出M', -- wDesc - nvarchar
	    2 -- wSeq - int
	)
END

IF (SELECT count(1) FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSType = 'SMS_IOURTN_HOLDCARD' AND mus.wSMSGrp = 'SMS_GRP_IOU') < 1 
BEGIN
	INSERT INTO dbo.mUsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    wCompNo,
	    wSMSGrp,
	    wSMSType,
	    wType,
	    wDesc,
	    wSeq
	)
	VALUES
	(
	    -- RowID - bigint
	    0, -- wCompNo - int
	    'SMS_GRP_IOU', -- wSMSGrp - varchar
	    'SMS_IOURTN_HOLDCARD', -- wSMSType - varchar
	    'AGENT', -- wType - varchar
	    N'解凍卡回M', -- wDesc - nvarchar
	    2 -- wSeq - int
	)
END

IF (SELECT count(1) FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSType = 'SMS_IOU_HOLDCARD' AND mus.wSMSGrp = 'SMS_GRP_MANAGE_F') < 1 
BEGIN
	INSERT INTO dbo.mUsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    wCompNo,
	    wSMSGrp,
	    wSMSType,
	    wType,
	    wDesc,
	    wSeq
	)
	VALUES
	(
	    -- RowID - bigint
	    0, -- wCompNo - int
	    'SMS_GRP_MANAGE_F', -- wSMSGrp - varchar
	    'SMS_IOU_HOLDCARD', -- wSMSType - varchar
	    'MANAGE', -- wType - varchar
	    N'凍卡出M', -- wDesc - nvarchar
	    1 -- wSeq - int
	)
END

IF (SELECT count(1) FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSType = 'SMS_IOURTN_HOLDCARD' AND mus.wSMSGrp = 'SMS_GRP_MANAGE_F') < 1 
BEGIN
	INSERT INTO dbo.mUsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    wCompNo,
	    wSMSGrp,
	    wSMSType,
	    wType,
	    wDesc,
	    wSeq
	)
	VALUES
	(
	    -- RowID - bigint
	    0, -- wCompNo - int
	    'SMS_GRP_MANAGE_F', -- wSMSGrp - varchar
	    'SMS_IOURTN_HOLDCARD', -- wSMSType - varchar
	    'MANAGE', -- wType - varchar
	    N'解凍卡回M', -- wDesc - nvarchar
	    1 -- wSeq - int
	)
END

IF (SELECT count(1) FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSType = 'SMS_IOU_HOLDCARD' AND mus.wSMSGrp = 'SMS_GRP_MANAGE_CAGESTAFF') < 1 
BEGIN
	INSERT INTO dbo.mUsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    wCompNo,
	    wSMSGrp,
	    wSMSType,
	    wType,
	    wDesc,
	    wSeq
	)
	VALUES
	(
	    -- RowID - bigint
	    0, -- wCompNo - int
	    'SMS_GRP_MANAGE_CAGESTAFF', -- wSMSGrp - varchar
	    'SMS_IOU_HOLDCARD', -- wSMSType - varchar
	    'MANAGE', -- wType - varchar
	    N'凍卡出M', -- wDesc - nvarchar
	    1 -- wSeq - int
	)
END

IF (SELECT count(1) FROM dbo.mUsrSMSGroup mus WHERE mus.wSMSType = 'SMS_IOURTN_HOLDCARD' AND mus.wSMSGrp = 'SMS_GRP_MANAGE_CAGESTAFF') < 1 
BEGIN
	INSERT INTO dbo.mUsrSMSGroup
	(
	    --RowID - this column value is auto-generated
	    wCompNo,
	    wSMSGrp,
	    wSMSType,
	    wType,
	    wDesc,
	    wSeq
	)
	VALUES
	(
	    -- RowID - bigint
	    0, -- wCompNo - int
	    'SMS_GRP_MANAGE_CAGESTAFF', -- wSMSGrp - varchar
	    'SMS_IOURTN_HOLDCARD', -- wSMSType - varchar
	    'MANAGE', -- wType - varchar
	    N'解凍卡回M', -- wDesc - nvarchar
	    1 -- wSeq - int
	)
END
