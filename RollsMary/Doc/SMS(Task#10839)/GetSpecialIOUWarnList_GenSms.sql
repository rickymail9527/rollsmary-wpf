	-------------------------------------------------------------------------------------------------------------
	-- Generate SMS Message
	if @pGenSMS = 'Y' begin
		Declare @sTemplate_Hdr nvarchar(1000), @sTemplate_Dtl nvarchar(1000), @sSMS nvarchar(4000), @sSMS_Dtl nvarchar(4000), @sSMS_DtlTmp nvarchar(4000)
		Declare @sPrvDate datetime
		Declare @cReportType nvarchar(20), @cAgentCode nvarchar(20), @cAgentCodeIn varchar(14), @cIOUDateStr varchar(10), @cOverDueAmt NUMERIC(18,4), @cMaxOverDueDay int, 
				@cDueDateStr varchar(10), @cLineGrp nvarchar(10), @cCutOffDateStr varchar(10) , @cTotPenalty NUMERIC(18,4), @cShareGrp nvarchar(10),
				@cFreezeAmt NUMERIC(18,4), @cMasterCasinoCreditAmt NUMERIC(18,4), @cMthInterestAmt NUMERIC(18,4), @cBadDebtAmt NUMERIC(18,4), @cCurDatePenalty NUMERIC(18,4),
				@cCurMthPenalty NUMERIC(18,4)
		Declare @cDnAgentCode nvarchar(20), @cDnAgentCName nvarchar(30), @cDnIOUDateStr varchar(10), @cDnIOUAmt NUMERIC(18,4), @cDnOutstandAmt NUMERIC(18,4), @cDnOverDueAmt NUMERIC(18,4),
				@cMaxDnOverdueDay int, @cDnPenalty NUMERIC(18,4)
		Declare @cCompName nvarchar(30), @cRefNo varchar(15), @cOutStandAmt NUMERIC(18,4), @cTSAmt NUMERIC(18,4), @cCWAmt NUMERIC(18,4), @cOverDueDay int, @cPenalty NUMERIC(18,4)	
		Declare @sCompanyGrpName nvarchar(30), @sCompanyGrpId varchar(30), @sPenaltyDecPls int
		Declare @sAcctPhoneNo_LineA varchar(50), @sAcctPhoneNo_LineOther varchar(50), @sDeptmentName nvarchar(40)
		Select @sCompanyGrpName = wValue from mSysTable Where wItemCode ='COMPANY_GROUP'
		Select @sCompanyGrpId = wValue from mSysTable Where wItemCode ='COMPANY_GROUP_ID'
		SET @sPenaltyDecPls = 4;
		SET @sAcctPhoneNo_LineA = '';
		SET @sAcctPhoneNo_LineOther = '';
		if (@sCompanyGrpId = 'SUNCITY' And @pLineGrp = '') begin
			-- SET @sCompanyGrpName = @sCompanyGrpName;
			SET @sPenaltyDecPls = 1;
			IF (@pMType = 'Y') BEGIN	-- 營運
				SET @sAcctPhoneNo_LineA = '+85362390111';
				SET @sAcctPhoneNo_LineOther = '+85362390111';
				SET @sCompanyGrpName = '';
				SET @sDeptmentName = N'營運簽賬查詢熱線';
			END
			ELSE BEGIN
				SET @sAcctPhoneNo_LineA = '+85388911282';
				SET @sAcctPhoneNo_LineOther = '+85388911282';
				SET @sDeptmentName = N'中央信貸部';
			END
		end
		---
		SET @sPrvDate = DATEADD(day, -1, @pDate);
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 未到期簽賬 (戶口/股東) *********/
		if (@pShowOverDue = 'N') begin
			-- (?天後/當天)到期簽賬
			if @pShowSubLevel = 'N' begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>閣下' +
									 (CASE  WHEN @pOverDueDays is NULL THEN N'今天到期' WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'<wMType>簽賬提示: ' + char(13) + 
									 N'<wCompName>-<wAgentCode> 簽賬共 <wTotOutstandAmt> 萬' + char(13) + '<wTSDtl><wCWDtl>' +
									 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上11:00至晚上7:00'
			end
			else begin
				Set @sTemplate_Hdr = N'您好,截到<wWarnDate>' + N'您的下線' + 
									 (CASE  WHEN @pOverDueDays is NULL THEN N'今天到期'WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'<wMType>簽賬提示: ' + char(13) + 
								     N'<SMS_DETAIL>' +
									 (CASE WHEN @pOverDueDays is null THEN N'' WHEN @pOverDueDays = 0 THEN N'' ELSE N'於<wDueDate>到期' + char(13) END) +
									 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
									 N'辦公時間: 早上11:00至晚上7:00'
				Set @sTemplate_Dtl = N'<wCompName>-<wDnAgentCode> <wDnAgentCName> 簽賬共 <wDnOutstandAmt> 萬,'
			end
			-- Generate
			DECLARE smscursor CURSOR FOR
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOutstandAmt, ABS(s.wTotTSAmt), ABS(s.wTotCWAmt),
					   isnull(s.wMaxOverdueDay,0) * (CASE WHEN s.wMaxOverdueDay <0 THEN -1 ELSE 1 END) as wMaxOverdueDay, 
					   convert(varchar(10), s.wDueDate,112) as wDueDateStr, m.wLineGrp, s.wCompName
				From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
					AND s.wTotOutstandAmt <> 0
				Order by s.wReportType, s.wCompName, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cTSAmt, @cCWAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cCompName
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCompName>', isnull(@cCompName,''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				Set @sSMS = REPLACE(@sSMS, '<wWarnDate>', isnull(substring(@sCutOffDateStr,5,2)+N'月'+
				  											     substring(@sCutOffDateStr,7,2)+N'日',''))
				--if (@pOverDueDays != null and @pOverDueDays != 0) begin
				if (@pOverDueDays is not null and @pOverDueDays != 0) begin
					Set @sSMS = REPLACE(@sSMS, '<wOverDueDays>', cast(abs(@pOverDueDays) as varchar))
				end
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				--Select @sSMS; return;
				Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(substring(@cIOUDateStr,5,2)+N'月'+
																substring(@cIOUDateStr,7,2)+N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
				IF (@cTSAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', N'暫存共 '+ dbo.FormatNumber(@cTSAmt, default, default) +N' 萬' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', '') END
				IF (@cCWAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'客人未取共 '+ dbo.FormatNumber(@cCWAmt, default, default) +N' 萬' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
				Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
				Set @sSMS = REPLACE(@sSMS, '<wDueDate>', isnull(substring(@cDueDateStr,5,2)+N'月'+
																substring(@cDueDateStr,7,2)+N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				------------------------------------------------------------------------------------------------------------
				if @pShowSubLevel = 'Y' begin	
					Set @sSMS_Dtl = '';				
					DECLARE smsdtlcursor CURSOR FOR				
						Select s.wCompName, s.wDnAgentCode, s.wDnAgentName, convert(varchar(10), s.wCutOffDate,112), s.wDnOutstandAmt 
						From #sIOUWarnList s
						Where wRecType = 'D' And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
						Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
					OPEN smsdtlcursor;
					FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt
					WHILE @@FETCH_STATUS = 0
					BEGIN
						Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnIOUDate>', isnull(substring(@cDnIOUDateStr,5,2)+N'月'+
																						substring(@cDnIOUDateStr,7,2)+N'日',''))
						Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
						Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
						----
						FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cDnAgentCode, @cDnAgentCName, @cDnIOUDateStr, @cDnOutstandAmt
					END;
					CLOSE smsdtlcursor;
					DEALLOCATE smsdtlcursor;
				end
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cIOUDateStr, @cOutstandAmt, @cTSAmt, @cCWAmt, @cMaxOverDueDay, @cDueDateStr, @cLineGrp, @cCompName
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (戶口) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel = 'N') begin
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期<wMType>簽賬共 <wTotOverDueAmt> 萬,費用共 <wTotPenalty> 萬' + char(13) + 
								 N'<SMS_DETAIL>' + N'<wTSDtl><wCWDtl>' + N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 早上11:00至晚上7:00'
			Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, <wOutStandAmt> 萬, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
			-- Generate
			DECLARE smscursor CURSOR FOR		
				With TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'DD' And wOverDueAmt <> 0 and s.wPenalty > 0 AND s.wOutStandAmt <> 0
				)		
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112) , s.wTotOverDueAmt, ABS(s.wTotTSAmt), ABS(s.wTotCWAmt),
					   s.wTotPenalty, wd.wLineGrp
				From #sIOUWarnList s 					
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTSAmt, @cCWAmt, @cTotPenalty, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(substring(@cCutOffDateStr,5,2)+'月'+
																			substring(@cCutOffDateStr,7,2)+'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wAgentCode>', isnull(@cAgentCode,''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				IF (@cTSAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', N'暫存 '+ dbo.FormatNumber(@cTSAmt, default, default) +N' 萬,' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wTSDtl>', '') END
				IF (@cCWAmt <> 0) BEGIN	Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', N'客人未取 '+ dbo.FormatNumber(@cCWAmt, default, default) +N' 萬,' + char(13))	END
					ELSE BEGIN Set @sSMS = REPLACE(@sSMS, '<wCWDtl>', '') END
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR				
					Select s.wCompName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty
					From #sIOUWarnList s
					Where wRecType = 'DD' And wOverDueAmt <> 0 And s.wPenalty > 0 AND s.wOutstandAmt <> 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverDueDay, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				WHILE @@FETCH_STATUS = 0
				BEGIN
					Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wRefNo>', isnull(@cRefNo, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOutStandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
					--IF (@cTSAmt <> 0) BEGIN	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wTSDtl>', N'暫存 '+ dbo.FormatNumber(@cTSAmt, default, default) +' 萬,')	END
					--ELSE BEGIN Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wTSDtl>', '') END
					--IF (@cCWAmt <> 0) BEGIN	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCWDtl>', N'客人未取 '+ dbo.FormatNumber(@cCWAmt, default, default) +' 萬,')	END
					--ELSE BEGIN Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wCWDtl>', '') END
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
				END;


				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cOverDueAmt, @cTSAmt, @cCWAmt, @cTotPenalty, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
		-----------------------------------------------------------------------------------------------------------
		/*********************************************************************************************************/
		/******* 過期簽賬 (股東) *********/
		else if (@pShowOverDue = 'Y' And @pShowSubLevel = 'Y') begin	
			Set @sTemplate_Hdr = N'您好,截到<wCutOffDate> 您的下線<wMType>簽賬提示:' + char(13) + N'<SMS_DETAIL>' + 
								 N'<wShareGrp> 線本日逾期費用明細如下:' + char(13) + 
								 N'總簽賬: <wTotOutstandAmt> 萬' + char(13) + 
								 --N'長期壞賬: <wBadDebtAmt> 萬' + char(13) +
								 --N'逾期簽賬: <wTotOverDueAmt> 萬' + char(13) + N'凍結數: <wFreezeAmt> 萬' + char(13) +
								 --N'CREDIT: <wMasterCasinoCreditAmt> 萬' + char(13) +								 
								 N'全線本日逾期費用 <wCurDatePenalty> 萬,' + char(13) +
								 N'本月應收費用共 <wCurMthPenalty> 萬,' + char(13) +
								 N'月息存款: <wMthInterestAmt> 萬' + char(13) +
								 -- N'累積費用合共: <wTotPenalty> 萬, ' + char(13) +
								 N'敬請關注!若有疑問,歡迎致電'+ @sCompanyGrpName  + @sDeptmentName + N':<wAcctDeptPhoneNo>' + char(13) +
								 N'辦公時間: 早上11:00至晚上7:00'
			Set @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 連下線簽賬共 <wDnOutstandAmt> 萬, 逾期 <wDnOverDueAmt> 萬(最長 <wMaxDnOverdueDay> 天), ' +
								 N'費用 <wDnPenalty> 萬'
			-- Generate
			DECLARE smscursor CURSOR FOR				
				With TmpShareGrpList as (
					Select vs.wAgentCodeIn, m.wAgentCode as wShareGrp
					From mAgentLevel vs 
						inner join (Select wAgentCodeIn	From #sIOUWarnList s Where wRecType = 'H') a on a.wAgentCodeIn = vs.wAgentCodeIn
						inner join mAgent m on m.wAgentCodeIn = vs.wLvlAgentCodeIn
					Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And vs.wAgentLevel = 2
				)
				,TmpWarnDtl as (
					Select distinct s.wAgentCodeIn, m.wCName as wAgentCName, m.wLineGrp as wLineGrp
					From #sIOUWarnList s inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Where wRecType = 'D' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutStandAmt <> 0
				)
				Select s.wReportType, s.wAgentCode, s.wAgentCodeIn, convert(varchar(10), s.wCutOffDate,112), g.wShareGrp, isnull(s.wTotOutstandAmt, 0), isnull(ABS(s.wTotTSAmt), 0), isnull(ABS(s.wTotCWAmt), 0), isnull(s.wFreezeAmt, 0), 
					   isnull(s.wMasterCasinoCreditAmt, 0), isnull(s.wMthInterestAmt, 0), isnull(s.wBadDebtAmt, 0), isnull(s.wTotOverDueAmt, 0), isnull(s.wCurDatePenalty,0 ), 
					   isnull(s.wCurMthPenalty, 0), isnull(s.wTotPenalty, 0), wd.wLineGrp
				From #sIOUWarnList s
					inner join TmpWarnDtl wd on wd.wAgentCodeIn = s.wAgentCodeIn
					inner join TmpShareGrpList g on g.wAgentCodeIn = s.wAgentCodeIn
				Where wRecType = 'H'
				Order by s.wReportType, s.wSort1, s.wSort2, s.wSort3
			OPEN smscursor;
			FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cTSAmt, @cCWAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										   @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				Set @sSMS = REPLACE(@sTemplate_Hdr, '<wCutOffDate>', isnull(substring(@cCutOffDateStr,5,2)+N'月'+
																			substring(@cCutOffDateStr,7,2)+N'日',''))
				Set @sSMS = REPLACE(@sSMS, '<wShareGrp>', isnull(@cShareGrp,''))
				Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wBadDebtAmt>', dbo.FormatNumber(@cBadDebtAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wFreezeAmt>', dbo.FormatNumber(@cFreezeAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMasterCasinoCreditAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wMthInterestAmt>', dbo.FormatNumber(@cMthInterestAmt, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wCurDatePenalty>', dbo.FormatNumber(@cCurDatePenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wCurMthPenalty>', dbo.FormatNumber(@cCurMthPenalty, default, default))
				-- Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
				Set @sSMS = REPLACE(@sSMS, '<wAcctDeptPhoneNo>', (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END))
				Set @sSMS = REPLACE(@sSMS, '<wMType>', (CASE WHEN @pMType = 'F' THEN N'海外' WHEN @pMType = 'Y' THEN N'營運' ELSE '' END))	
				------------------------------------------------------------------------------------------------------------
				Set @sSMS_Dtl = '';
				DECLARE smsdtlcursor CURSOR FOR
					Select s.wDnAgentCode, s.wDnAgentName, s.wDnOutstandAmt, s.wDnOverDueAmt, s.wMaxOverdueDay, s.wDnPenalty
					From #sIOUWarnList s
					Where wRecType = 'D' And wDnOverDueAmt <> 0 And s.wDnPenalty > 0 AND s.wDnOutstandAmt <> 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn
					Order by s.wReportType, s.wDnMaxOverdueDay, s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
				OPEN smsdtlcursor;
				FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnOutstandAmt, @cDnOverDueAmt, @cMaxDnOverdueDay, @cDnPenalty
				WHILE @@FETCH_STATUS = 0
				BEGIN
					Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wDnAgentCode>', isnull(@cDnAgentCode, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOverDueAmt>', dbo.FormatNumber(@cDnOverDueAmt, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wMaxDnOverdueDay>', dbo.FormatNumber(@cMaxDnOverdueDay, default, default))
					Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty, default, default))
					Set @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + char(13) 
					----
					FETCH NEXT FROM smsdtlcursor INTO @cDnAgentCode, @cDnAgentCName, @cDnOutstandAmt, @cDnOverDueAmt, @cMaxDnOverdueDay, @cDnPenalty
				END;
				CLOSE smsdtlcursor;
				DEALLOCATE smsdtlcursor;
				------------------------------------------------------------------------------------------------------------				
--select @sSMS_Dtl, @sSMS
				Set @sSMS = REPLACE(@sSMS, '<SMS_DETAIL>', isnull(@sSMS_Dtl,''))
				Insert into #sIOUWarnSMS Select @cAgentCodeIn, @cAgentCode, @sSMS, ''
--Select @sSMS
				---
				FETCH NEXT FROM smscursor INTO @cReportType, @cAgentCode, @cAgentCodeIn, @cCutOffDateStr, @cShareGrp, @cOutStandAmt, @cTSAmt, @cCWAmt, @cFreezeAmt, @cMasterCasinoCreditAmt, 
										       @cMthInterestAmt, @cBadDebtAmt, @cOverDueAmt, @cCurDatePenalty, @cCurMthPenalty, @cTotPenalty, @cLineGrp
			END;
			CLOSE smscursor;
			DEALLOCATE smscursor;			
		end
--Select '#sIOUWarnSMS', * from #sIOUWarnSMS;
 
		-----------------------------------------------------------------------------
		--- Update data
		BEGIN TRY
			BEGIN TRAN	
			--- Clear Old Data
			/*
			Delete from eIOUWarn
				From eIOUWarn w
					inner Join mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				Where wDate = @pDate and wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)
					AND (w.wMType = @pMType)
			*/
			Update w set wStatus = 'X'
				From eIOUWarn w
					inner Join mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
					--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
					Left Join @sLineGrpLst g on g.wLineGrp in(ag.wLineGrp,ag.wViewGrp)
				Where wDate = @pDate and wReportType = @sReportType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)		
					And (@pAgentCodeIn = '' or w.wAgentCodeIn = @pAgentCodeIn)
					AND (w.wMType = @pMType)
			--- Update Need Not Send to 'N'
			Update #sIOUWarnSMS Set wNeedNotSend = 'N'
			--- Find Last Status of Warn List of each agent (some agent need to set to Not Send)
			;With TmpWarnList as (
				Select wReportType, wAgentCodeIn, max(wDate) as wLastDate
					From eIOUWarn 
					Where wReportType = @sReportType And wMType = @pMType
					Group by wReportType, wAgentCodeIn, wMType
			)
			Update s Set wNeedNotSend = 'Y'
				From #sIOUWarnSMS s
					Left Join TmpWarnList tw on tw.wReportType = @sReportType And tw.wAgentCodeIn = s.wAgentCodeIn
					Left join eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = tw.wLastDate 
							And iw.wNeedNotSend = 'Y' And iw.wMType = @pMType
				Where iw.RowID is not null
			--- Insert SMS Message (Status - S [Send], O [Have Not Send])
			Insert into eIOUWarn 
				(wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt, wMType)
			Select @pDate, @sReportType, 'H', s.wAgentCodeIn, @pShowOverDue, @pShowSubLevel, @pOverDueDays, s.wMessage, s.wNeedNotSend, null, 'O', @pUpdBy, @sCurDateTime, @pMType
				From #sIOUWarnSMS s
					Left join eIOUWarn iw on iw.wReportType = @sReportType And iw.wAgentCodeIn = s.wAgentCodeIn And iw.wDate = @pDate 
							And iw.wStatus != 'X' And iw.wMType = @pMType
				Where iw.RowID is null
			-----------------------------------------------------------------------------
			COMMIT;			
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
		END CATCH	
	end
	-------------------------------------------------------------------------------------------------------------