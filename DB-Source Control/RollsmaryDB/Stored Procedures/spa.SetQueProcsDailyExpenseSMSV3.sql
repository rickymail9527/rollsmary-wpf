SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueProcsDailyExpenseSMSV3]
/*
  版面:Job_每日集團消費報表V3
  EXEC [spa].[SetQueProcsDailyExpenseSMSV3] '2019-10-18','1000010180',0,''
*/
	@pDate DATETIME,
	@pAgentCodeIn varchar(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
SET NOCOUNT ON;
	DECLARE @vXML XML,
			@sYear AS VARCHAR(4),
			@sMonth AS VARCHAR(2),
			@sYearMth AS VARCHAR(6),
			@sSettleYearMth AS VARCHAR(6),
			@sDefaultMainCompNo INT,
			@sMthEndCount int,
			@sBeginTranCount INT = 0;

	BEGIN TRY
		IF ISDATE(@pDate) = 0  BEGIN
			SET @pDate = GETDATE()-1;
		END

		--方便到時check是否有run到job
		INSERT INTO SUNERP_Log.dbo.SpLog
		(
			NounceToken,
			SpName,
			SpParam,
			TestMode
		)
		VALUES
		(
			'',            -- NounceToken - varchar(50)
			OBJECT_NAME(@@PROCID),            -- SpName - varchar(100)
			CONCAT('@pDate=', CONVERT(Date,@pDate),',','@pAgentCodeIn=',@pAgentCodeIn),           -- SpParam - nvarchar(max)
			0              -- TestMode - int
		)
    
		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01')

		-- Get Month Period
		SELECT 
			@sYear = ms.wYear, 
			@sMonth = ms.wMonth,
			@sYearMth = ms.wYear + ms.wMonth
		FROM mSettlePeriod ms
		INNER JOIN mCompany c
			ON c.wCompNo = ms.wCompNo
			AND c.wStatus = 'A'
		INNER JOIN (
				select 
					max(cs.wDate) as wDate, cs.wCompNo , cs.wCageCodeIn
				from eCompShift cs
				INNER JOIN dbo.mCage mc
				ON cs.wCompNo = mc.wCompNo
				AND cs.wCageCodeIn = mc.wCageCodeIn
				AND mc.wCageCode = '001'
				where 
					cs.wComplete = 0
					and cs.wCompNo = @sDefaultMainCompNo 
				group by cs.wCompNo, cs.wCageCodeIn) cs
			on ms.wCompNo = cs.wCompNo
			AND ms.wCageCodeIn = cs.wCageCodeIn
		WHERE
			wStartDate <= CONVERT(DATE,cs.wDate)
			AND wEndDate >= CONVERT(DATE,cs.wDate)

		set @sSettleYearMth = case when CONVERT(int,@sMonth) -1 < 1 then CAST(CONVERT(int,@sYear) - 1 AS VARCHAR(4)) else @sYear end +
							  case when CONVERT(int,@sMonth) -1 < 1 then '12' else RIGHT('00'+CAST(CONVERT(int,@sMonth) -1 AS VARCHAR(2)),2)  end

		--- Check if month end exist
		Select @sMthEndCount=COUNT(*)
				From eSettleTran s 
			Where s.wYearMth = @sSettleYearMth And s.wSettleLineGrp=''

		if (@sMthEndCount > 0) begin
			set @sSettleYearMth = @sYearMth
		end

		--SELECT @vXML=
		--	(SELECT 
		--			@pDate as pDate,
		--			@sSettleYearMth AS pSettleYearMth,
		--			@pAgentCodeIn as pAgentCodeIn
		--	FOR XML RAW('Record'), ROOT('DataSet'))


		----select @vXML
		--EXEC [spa].[SetQueProcs] 'DAILYEXPSMS_V3', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
		--IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

		DECLARE @vDate DATE,
		        @vSpName VARCHAR(50),
				@vSpParam NVARCHAR(MAX);

        SET @vDate = @pDate;
		SET @vSpName = 'spq.GetDailyExpRollingAgentList'; 
		SET @vSpParam = '@pAgentCodeIn=''' + @pAgentCodeIn + '''' + 
						', @pDate=''' + CONVERT(VARCHAR(10), @vDate) + '''' +
						', @pSettleYearMth=''' + @sSettleYearMth + ''''
		SELECT @vXML = (
				SELECT @sDefaultMainCompNo AS wCompNo,
					'DAILYEXPSMS_V3' AS wProcsType,
					@vSpName AS wSpName,
					@vSpParam AS wSpParam,
					1000000000 AS wUpdBy
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

		EXEC [spa].[SetQueProcs] 'DAILYEXPSMS_V3',
			@vXML,
			@pErrCode OUTPUT,
			@pErrMsg OUTPUT

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END	

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	 --   IF @sBeginTranCount = 0 BEGIN
		--	IF @xstate <> 0
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	 --   ELSE
      --          THROW;   
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH	
END
GO
