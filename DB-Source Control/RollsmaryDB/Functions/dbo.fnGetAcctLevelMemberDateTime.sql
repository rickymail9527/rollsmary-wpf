SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  FUNCTION [dbo].[fnGetAcctLevelMemberDateTime]
(
 /* 
  取得降級時間,降級時間改成由月尾最後一天的早上9時改成早上8時.
 用于  OP#32175 spa.CalAgentAccountTypeUpDownV4 --取得即將升級, 保留身份,還是不升級
 
 SELECT [dbo].[fnGetAcctLevelMemberDateTime]('2019-10-21','',1,DEFAULT)  
 SELECT [dbo].[fnGetAcctLevelMemberDateTime]('','201910',1,DEFAULT)
 */
	@pDate  DATE ,
	@pYearMth VARCHAR(6) = '',
	@pAddMonth INT = 1,--如果增加的日期是-1， 则返回2099
	@pEndTime TIME = '23:59:59'
)
RETURNS DATETIME2(7)
AS
BEGIN
	DECLARE @sLongTermDateTime  DATETIME2(7) = '2099-12-31 23:59:59';
	IF @pEndTime IS NULL
	BEGIN
		SET @pEndTime = '23:59:59'
	END
	DECLARE @sEndDateTime DATETIME2(7),@sCurrDateTime DATETIME2(7) = dbo.fnUTC8Now();
	IF @pDate IS NOT NULL
	BEGIN
		SET @sCurrDateTime = DATEADD(DAY, DATEDIFF(DAY, 0, @pDate), CAST(@pEndTime AS VARCHAR(10)));
	END
	ELSE IF ISNULL(@pYearMth,'') <> ''
	BEGIN
		SET @sCurrDateTime = DATEADD(DAY, DATEDIFF(DAY, 0, CAST(@pYearMth + '15' AS DATE)), CAST(@pEndTime AS VARCHAR(10)));
	END

	IF @pAddMonth = -1
	BEGIN
		SET @sEndDateTime = @sLongTermDateTime;
	END
	ELSE
	BEGIN
		SET @sEndDateTime =   DATEADD(DAY,-DAY(DATEADD(MONTH, @pAddMonth + 1, @sCurrDateTime)) ,DATEADD(MONTH, @pAddMonth + 1, @sCurrDateTime)); 
	END


	  RETURN @sEndDateTime;
END
GO
