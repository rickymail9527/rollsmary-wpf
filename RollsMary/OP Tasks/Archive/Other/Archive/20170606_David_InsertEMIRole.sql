DECLARE @sNow	DATETIME2 = dbo.fnUTC8Now(),
		@sRowID BIGINT	  = 0;

EXEC spa.GetRowID 10, 'mRole', @sRowID OUTPUT;

/************************************Role*************************************/
IF
(
	SELECT COUNT(*) FROM mRole WHERE wRoleCd = 'EMI'
) = 0
BEGIN
	INSERT INTO dbo.mRole
	(
		RowID,
		wCompNo,
		wCageCodeIn,
		wRoleCd,
		wTitle,
		wLineGrp,
		wCrtBy,
		wCrtDt,
		wUpdBy,
		wUpdDt,
		wCheckActionMode
	)
	VALUES
	(@sRowID,
	 10 ,
	 '1000000001',
	 'EMI',
	 N'員工月息',
	 N'',
	 1000000000,
	 @sNow,
	 1000000000,
	 @sNow,
	 '1'
	);
END;
ELSE
	PRINT 'Role exists';