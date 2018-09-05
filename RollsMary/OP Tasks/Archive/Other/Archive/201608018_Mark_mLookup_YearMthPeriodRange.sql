/*
	Add yearmth period range for business report filter.
*/

IF (
		SELECT COUNT(1)
		FROM dbo.mLookUp mlu
		WHERE mlu.wType = 'PERIOD_OPT'
		) = 0
BEGIN
	INSERT INTO dbo.mLookUp (
		wType,
		wCode,
		wSeqNo,
		wTitle,
		wDescr,
		wActive,
		wUpdBy,
		wUpdDt,
		wUserLineGrp,
		wParentCode,
		wCanEdit,
		wCanSelect
		)
	VALUES (
		'PERIOD_OPT', -- wType - varchar(15)
		'6', -- wCode - varchar(30)
		4, -- wSeqNo - smallint
		N'¥»¤ë + 6­Ó¤ë', -- wTitle - nvarchar(50)
		N'', -- wDescr - nvarchar(500)
		'Y', -- wActive - char(1)
		1000000000, -- wUpdBy - bigint
		GETDATE(), -- wUpdDt - datetime2
		N'', -- wUserLineGrp - nvarchar(10)
		NULL, -- wParentCode - varchar(15)
		'N', -- wCanEdit - char(1)
		'Y' -- wCanSelect - char(1)
		)
	INSERT INTO dbo.mLookUp (
		wType,
		wCode,
		wSeqNo,
		wTitle,
		wDescr,
		wActive,
		wUpdBy,
		wUpdDt,
		wUserLineGrp,
		wParentCode,
		wCanEdit,
		wCanSelect
		)
	VALUES (
		'PERIOD_OPT', -- wType - varchar(15)
		'3', -- wCode - varchar(30)
		3, -- wSeqNo - smallint
		N'¥»¤ë + 3­Ó¤ë', -- wTitle - nvarchar(50)
		N'', -- wDescr - nvarchar(500)
		'Y', -- wActive - char(1)
		1000000000, -- wUpdBy - bigint
		GETDATE(), -- wUpdDt - datetime2
		N'', -- wUserLineGrp - nvarchar(10)
		NULL, -- wParentCode - varchar(15)
		'N', -- wCanEdit - char(1)
		'Y' -- wCanSelect - char(1)
		)
	INSERT INTO dbo.mLookUp (
		wType,
		wCode,
		wSeqNo,
		wTitle,
		wDescr,
		wActive,
		wUpdBy,
		wUpdDt,
		wUserLineGrp,
		wParentCode,
		wCanEdit,
		wCanSelect
		)
	VALUES (
		'PERIOD_OPT', -- wType - varchar(15)
		'1', -- wCode - varchar(30)
		2, -- wSeqNo - smallint
		N'¥»¤ë + 1­Ó¤ë', -- wTitle - nvarchar(50)
		N'', -- wDescr - nvarchar(500)
		'Y', -- wActive - char(1)
		1000000000, -- wUpdBy - bigint
		GETDATE(), -- wUpdDt - datetime2
		N'', -- wUserLineGrp - nvarchar(10)
		NULL, -- wParentCode - varchar(15)
		'N', -- wCanEdit - char(1)
		'Y' -- wCanSelect - char(1)
		)
	INSERT INTO dbo.mLookUp (
		wType,
		wCode,
		wSeqNo,
		wTitle,
		wDescr,
		wActive,
		wUpdBy,
		wUpdDt,
		wUserLineGrp,
		wParentCode,
		wCanEdit,
		wCanSelect
		)
	VALUES (
		'PERIOD_OPT', -- wType - varchar(15)
		'0', -- wCode - varchar(30)
		1, -- wSeqNo - smallint
		N'¥»¤ë', -- wTitle - nvarchar(50)
		N'', -- wDescr - nvarchar(500)
		'Y', -- wActive - char(1)
		1000000000, -- wUpdBy - bigint
		GETDATE(), -- wUpdDt - datetime2
		N'', -- wUserLineGrp - nvarchar(10)
		NULL, -- wParentCode - varchar(15)
		'N', -- wCanEdit - char(1)
		'Y' -- wCanSelect - char(1)
		)
END
 