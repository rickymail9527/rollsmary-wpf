IF (SELECT count(1) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_VIS_CENTROID') < 1
BEGIN
	INSERT INTO dbo.mSysTable
	(
	    --RowID - this column value is auto-generated
	    wItemCode,
	    wDesc,
	    wValue,
	    wType,
	    wCompNo,
	    wIsEditByUser,
	    wLocationGrp
	)
	VALUES
	(
	    -- RowID - int
	    'IS_VIS_CENTROID', -- wItemCode - varchar
	    N'中央信貸資料庫BUTTON', -- wDesc - nvarchar
	    N'N', -- wValue - nvarchar
	    'SYS', -- wType - varchar
	    0, -- wCompNo - int
	    0, -- wIsEditByUser - smallint
	    '' -- wLocationGrp - varchar
	)
END


