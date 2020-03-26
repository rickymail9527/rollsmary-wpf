
 IF (SELECT COUNT(1) FROM dbo.LookUpItem WHERE RecType='POKER_TABLE_SEAT')=0 BEGIN

	INSERT INTO dbo.LookUpItem
	VALUES
	('POKER_TABLE_SEAT', '1', 1, N'1', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '2', 2, N'2', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '3', 3, N'3', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '5', 5, N'5', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '6', 6, N'6', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '7', 7, N'7', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '8', 8, N'8', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '9', 9, N'9', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '10', 10, N'10', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '11', 11, N'11', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' ),
	('POKER_TABLE_SEAT', '12', 12, N'12', N'','A',1000000000,  SYSDATETIME(), N'','','N','Y' )
 end