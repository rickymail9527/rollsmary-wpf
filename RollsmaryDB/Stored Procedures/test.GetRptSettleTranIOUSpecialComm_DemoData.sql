SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetRptSettleTranIOUSpecialComm_DemoData](
/*
	未有真實數據前的Demo
*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
)
AS
BEGIN
	DECLARE @sRtnReult AS TABLE(
	    wRecType VARCHAR(20),--CUR_COMM:本月應得/EXPIRE_COMM:本月過期  /HOLD_COMM:本月保留/LAST_HOLD_COMM:上月保留
		wOrder INT,
		wYearMth VARCHAR(6),
		wDate datetime,
		wCurDateTime datetime,--簽單日期
		wAgentCodeIn varchar(14),
		wAgentCode_Display nvarchar(40) , --代理名稱 
		wRolling  DECIMAL(18,4),--轉碼數(萬)
		wRefNo varchar(15),  --M單號
		wLocationEName varchar(50),
		wLocationCName nvarchar(50),--地區
		wLocationGrp varchar(15),
		wCompNo int,
		wCompCName nvarchar(30),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),--場館
		wBorrower nvarchar(100),--借款人
		wCurrCode  VARCHAR(3),  --貨幣
		wMarkerAmt DECIMAL(18,4),--簽碼(萬) = Marker
		wSpecialComm DECIMAL(18,4)--M特批佣金
	);

	--demo數據
	INSERT INTO @sRtnReult ( wRecType,
			wOrder ,
	                         wYearMth,
	                         wDate,
	                         wCurDateTime,
	                         wAgentCodeIn,
	                         wAgentCode_Display,
	                         wRolling,
	                         wRefNo,
	                         wLocationEName,
	                         wLocationCName,
	                         wLocationGrp,
	                         wCompNo,
	                         wCompCName,
	                         wCageCodeIn,
	                         wCageCName,
	                         wBorrower,
	                         wCurrCode,
	                         wMarkerAmt,
	                         wSpecialComm )
	VALUES ( 'CUR_COMM',        -- wRecType - varchar(20)
				2,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         10,      -- wRolling - decimal(18, 4)
	         'R1001',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際',       -- wCompCName - nvarchar(30)
	         '1000001',        -- wCageCodeIn - varchar(14)
	         N'星際',       -- wCageCName - nvarchar(30)
	         N'陳大文',       -- wBorrower - nvarchar(100)
	         'CNY',        -- wCurrCode - varchar(3)
	         20.3,      -- wMarkerAmt - decimal(18, 4)
	         30.2       -- wSpecialComm - decimal(18, 4)
	    ),
		( 'CUR_COMM',        -- wRecType - varchar(20)
			2,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         10,      -- wRolling - decimal(18, 4)
	         'R1001',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際',       -- wCompCName - nvarchar(30)
	         '1000001',        -- wCageCodeIn - varchar(14)
	         N'星際',       -- wCageCName - nvarchar(30)
	         N'陳大文',       -- wBorrower - nvarchar(100)
	         'HKD',        -- wCurrCode - varchar(3)
	         3000,      -- wMarkerAmt - decimal(18, 4)
	         2000       -- wSpecialComm - decimal(18, 4)
	    ),
		 ( 'EXPIRE_COMM',        -- wRecType - varchar(20)
			4,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         10,      -- wRolling - decimal(18, 4)
	         'R1001',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際',       -- wCompCName - nvarchar(30)
	         '1000001',        -- wCageCodeIn - varchar(14)
	         N'星際',       -- wCageCName - nvarchar(30)
	         N'陳大文',       -- wBorrower - nvarchar(100)
	         'CNY',        -- wCurrCode - varchar(3)
	         10.2,      -- wMarkerAmt - decimal(18, 4)
	         10.2       -- wSpecialComm - decimal(18, 4)
	    ),( 'EXPIRE_COMM',        -- wRecType - varchar(20)
			4,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         10,      -- wRolling - decimal(18, 4)
	         'R1001',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際',       -- wCompCName - nvarchar(30)
	         '1000001',        -- wCageCodeIn - varchar(14)
	         N'星際',       -- wCageCName - nvarchar(30)
	         N'陳大文',       -- wBorrower - nvarchar(100)
	         'CNY',        -- wCurrCode - varchar(3)
	         10.2,      -- wMarkerAmt - decimal(18, 4)
	         10.2       -- wSpecialComm - decimal(18, 4)
	    )
		,
		 ( 'HOLD_COMM',        -- wRecType - varchar(20)
			 3,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         10,      -- wRolling - decimal(18, 4)
	         'R1005',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際',       -- wCompCName - nvarchar(30)
	         '1000001',        -- wCageCodeIn - varchar(14)
	         N'星際',       -- wCageCName - nvarchar(30)
	         N'陳大文',       -- wBorrower - nvarchar(100)
	         'CNY',        -- wCurrCode - varchar(3)
	         30.3,      -- wMarkerAmt - decimal(18, 4)
	         40.2       -- wSpecialComm - decimal(18, 4)
	    ),
		 ( 'HOLD_COMM',        -- wRecType - varchar(20)
			 3,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         10,      -- wRolling - decimal(18, 4)
	         'R1005',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際',       -- wCompCName - nvarchar(30)
	         '1000001',        -- wCageCodeIn - varchar(14)
	         N'星際',       -- wCageCName - nvarchar(30)
	         N'陳大文',       -- wBorrower - nvarchar(100)
	         'CNY',        -- wCurrCode - varchar(3)
	         30.3,      -- wMarkerAmt - decimal(18, 4)
	         40.2       -- wSpecialComm - decimal(18, 4)
	    ),
		 ( 'LAST_HOLD_COMM',        -- wRecType - varchar(20)
			1,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         20,      -- wRolling - decimal(18, 4)
	         'R1005',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門2',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際2',       -- wCompCName - nvarchar(30)
	         '1000002',        -- wCageCodeIn - varchar(14)
	         N'新葡京',       -- wCageCName - nvarchar(30)
	         N'陳一文',       -- wBorrower - nvarchar(100)
	         'HKD',        -- wCurrCode - varchar(3)
	         40.3,      -- wMarkerAmt - decimal(18, 4)
	         70.2       -- wSpecialComm - decimal(18, 4)
	    ),
		 ( 'LAST_HOLD_COMM',        -- wRecType - varchar(20)
			1,
	         @pYearMth,        -- wYearMth - varchar(6)
	         GETDATE(), -- wDate - datetime
	         GETDATE(), -- wCurDateTime - datetime
	         @pAgentCodeIn,        -- wAgentCodeIn - varchar(14)
	         N'周大文',       -- wAgentCode_Display - nvarchar(40)
	         20,      -- wRolling - decimal(18, 4)
	         'R1005',        -- wRefNo - varchar(15)
	         'marco',        -- wLocationEName - varchar(50)
	         N'澳門2',       -- wLocationCName - nvarchar(50)
	         'marco',        -- wLocationGrp - varchar(15)
	         10,         -- wCompNo - int
	         N'星際2',       -- wCompCName - nvarchar(30)
	         '1000002',        -- wCageCodeIn - varchar(14)
	         N'新葡京',       -- wCageCName - nvarchar(30)
	         N'陳一文',       -- wBorrower - nvarchar(100)
	         'HKD',        -- wCurrCode - varchar(3)
	         40.3,      -- wMarkerAmt - decimal(18, 4)
	         70.2       -- wSpecialComm - decimal(18, 4)
	    )
		

	SELECT * FROM @sRtnReult ORDER BY wOrder;

END	
GO
