SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCreateRollRatio]
(
	-- exec spzCreateRollRatio 1002963112, 'KEY', 0, 1350000, 0, 0, 'Y'
	@pReferRID bigint,
	@pSetType varchar(10),
	@pCashAmt NUMERIC(18,4),
	@pCapitalAmt NUMERIC(18,4),
	@pIOUAmt NUMERIC(18,4),
	@pCIOUAmt NUMERIC(18,4),
	@pMIOAmt NUMERIC(18,4),
	@pPreview varchar(1)
)
AS
	SET NOCOUNT ON 
	Declare @sTranNo varchar(14), @sCompNo int
	Declare @sCashAmt NUMERIC(18,4), @sCapitalAmt NUMERIC(18,4), @sIOUAmt NUMERIC(18,4), @sCIOUAmt NUMERIC(18,4), @sMIOAmt NUMERIC(18,4), @sRolling NUMERIC(22,4)
	Declare @sCashRatio NUMERIC(18,4), @sCapitalRatio NUMERIC(18,4), @sIOURatio NUMERIC(18,4), @sCIOURatio NUMERIC(18,4), @sMIORatio NUMERIC(18,4)
	declare @sRollTranRowNo bigint, @sRollTranRolling NUMERIC(22,4), @sLastRollTranDtlRowNo bigint, @sRollTranDtlRatioRowNo bigint
	declare @sTotalCash NUMERIC(18,4), @sTotalCapital NUMERIC(18,4), @sTotalIOU NUMERIC(18,4), @sTotalCIOU NUMERIC(18,4), @sTotalMIO NUMERIC(18,4), @sTotalAll NUMERIC(18,4)
	declare @sRollRatioCash NUMERIC(18,4), @sRollRatioCapital NUMERIC(18,4), @sRollRatioIOU NUMERIC(18,4), @sRollRatioCIOU NUMERIC(18,4), @sRollRatioMIO NUMERIC(18,4), @sRowRollTotal NUMERIC(18,4)
	declare @sLastCashRatio NUMERIC(18,4), @sLastCapitalRatio NUMERIC(18,4), @sLastIOURatio NUMERIC(18,4), @sLastCIOURatio NUMERIC(18,4), @sLastMIORatio NUMERIC(18,4)
	declare @sUpdBy bigint, @sUpdDt datetime
	---------------------------------------------------------------------------------------------
	SET @sUpdBy = 1000000000;
	SET @sUpdDt = GETDATE();
	Select @sCompNo = wCompNo, @sTranNo = wTranNo from eRollTranDtl Where RowID=@pReferRID
	IF (@sTranNo is not null)
	BEGIN
		-- Handle case of 加彩
		set @sCashAmt = isnull(@pCashAmt,0);
		set @sCapitalAmt = isnull(@pCapitalAmt,0);
		set @sIOUAmt = isnull(@pIOUAmt,0);
		set @sCIOUAmt = isnull(@pCIOUAmt,0);
		SET @sMIOAmt = ISNULL(@pMIOAmt,0);
		Set @sRolling = @sCashAmt + @sCapitalAmt + @sCIOUAmt + @sCIOUAmt + @sMIOAmt;
		set @sTotalCash = 0; set @sTotalCapital = 0; set @sTotalIOU=0; set @sTotalCIOU=0; SET @sTotalMIO=0;
		--
		if  @pSetType = 'KEY' begin
			select @sTotalCash = isnull(sum(case when rr.wRollTypeCode='C' then rr.wRollInput else 0 end),0) ,
					@sTotalCapital = isnull(sum(case when rr.wRollTypeCode='S' then rr.wRollInput else 0 end),0) ,
					@sTotalIOU = isnull(sum(case when rr.wRollTypeCode='I' then rr.wRollInput else 0 end),0) ,
					@sTotalCIOU  = isnull(sum(case when rr.wRollTypeCode='CI' then rr.wRollInput else 0 end),0),
					@sTotalMIO  = isnull(sum(case when rr.wRollTypeCode='MI' then rr.wRollInput else 0 end),0)
			from eRollTranDtl rd inner join eRollTranDtlRatio rr on rd.RowID=rr.wReferRID 
				where rd.wTranNo =@sTranNo and rd.wSetType='KEY' And rd.RowID != @pReferRID
			-------------------------------------------
			set @sTotalCash = isnull(@sTotalCash,0) + @sCashAmt 
			set @sTotalCapital = ISNULL(@sTotalCapital,0) + @sCapitalAmt 
			set @sTotalIOU = isnull(@sTotalIOU,0) + @sIOUAmt 
			set @sTotalCIOU = isnull(@sTotalCIOU,0) + @sCIOUAmt 
			set @sTotalMIO = isnull(@sTotalMIO,0) + @sMIOAmt 
			set @sTotalAll = @sTotalCash + @sTotalCapital + @sTotalIOU + @sTotalCIOU + @sTotalMIO
			-------------------------------------------
			-- New $$ but only marker, assure the client lose everything and so pure 100% marker rate
			if @sCashAmt = 0 and @sCapitalAmt = 0 begin
				set @sCashRatio = 0
				set @sCapitalRatio = 0
				SET @sMIORatio = 0
				set @sIOURatio = round((@sIOUAmt / (@sIOUAmt + @sCIOUAmt)),2)
				set @sCIOURatio = 1 - @sIOURatio
			end
			else begin				
				set @sCashRatio = round((@sTotalCash / @sTotalAll), 2)
				set @sCapitalRatio = round((@sTotalCapital / @sTotalAll), 2)
				set @sIOURatio = round((@sTotalIOU / @sTotalAll), 2)
				set @sCIOURatio = round((@sTotalCIOU / @sTotalAll), 2)
				set @sMIORatio = round((@sTotalMIO / @sTotalAll), 2)
				
				-- double check the sum of ratio is 100%
				-- if not balance, allocate more to IOU to pay less commission to agent
				if round(@sCashRatio + @sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio, 2) > 1 begin
					if @sCashRatio > 0.1 begin
						set @sCashRatio = 1 - ( @sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
					end
					else if @sCapitalRatio > 0.1 begin
						set @sCapitalRatio = 1 - (@sCashRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
					end
					else if @sIOURatio > 0.1 begin
						set @sIOURatio = 1 - (@sCashRatio + @sCapitalRatio +  @sCIOURatio + @sMIORatio)
					end
					else if @sCIOURatio > 0.1 begin
						set @sCIOURatio = 1 - (@sCashRatio + @sCapitalRatio + @sIOURatio + @sMIORatio)
					END
                    else if @sMIORatio > 0.1 begin
						set @sMIORatio = 1 - (@sCashRatio + @sCapitalRatio + @sIOURatio + @sCIOURatio)
					end
				end
				else if round(@sCashRatio + @sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio, 2) < 1 begin
					if @sIOURatio > 0.1 begin
						set @sIOURatio = 1 - (@sCashRatio + @sCapitalRatio +  @sCIOURatio + @sMIORatio)
					end
					else if @sCIOURatio > 0.1 begin
						set @sCIOURatio = 1 - (@sCashRatio + @sCapitalRatio + @sIOURatio + @sMIORatio)
					end
					else if @sCashRatio > 0.1 begin
						set @sCashRatio = 1 - ( @sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
					end
					else if @sCapitalRatio > 0.1 begin
						set @sCapitalRatio = 1 - (@sCashRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
					END
                    else if @sMIORatio > 0.1 begin
						set @sMIORatio = 1 - (@sCashRatio + @sIOURatio + @sCIOURatio + @sCapitalRatio)
					end
				end
			end	
			---
			set @sRollRatioCash = round(@sRolling * @sCashRatio , -4)
			set @sRollRatioCapital = round(@sRolling * @sCapitalRatio , -4)
			set @sRollRatioIOU = round(@sRolling * @sIOURatio , -4)
			set @sRollRatioCIOU = round(@sRolling * @sCIOURatio , -4)
			set @sRollRatioMIO = round(@sRolling * @sMIORatio , -4)
		end -- end of setType = 'Key'

		-- setType <> 'Key'
		-- Normal type : don't have to calc new ratio, just follow the previous one
		else begin 
			set @sLastRollTranDtlRowNo = (select Max(RowId) from eRollTranDtl where wTranNo = @sTranNo and wSetType = 'KEY')
			-- use the last Tran Ratio
			set @sCashRatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='C')
			set @sCapitalRatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='S')
			set @sIOURatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='I')
			set @sCIOURatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='CI')
			set @sMIORatio = (select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='MI')

			set @sRollRatioCash = round(@sRolling * @sCashRatio , -4)
			set @sRollRatioCapital = round(@sRolling * @sCapitalRatio, -4)
			set @sRollRatioIOU = round(@sRolling * @sIOURatio, -4)
			set @sRollRatioCIOU = round(@sRolling * @sCIOURatio, -4)
			set @sRollRatioMIO = round(@sRolling * @sMIORatio, -4)
		end
		----------------------------------------------------------------------------------------------------
		-- double check ratio amount
		-- if not balance, allocate more to IOU to pay less commission to agent
		if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @sRolling, 0) > 0 begin
			if @sCashRatio > 0.1 begin
				set @sRollRatioCash = @sRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			else if @sCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @sRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			else if @sIOURatio > 0.1 begin
				set @sRollRatioIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			end
			else if @sCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			END
            else if @sMIORatio > 0.1 begin
				set @sRollRatioMIO = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			end
		end
		else if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @sRolling, 0) < 0 begin
			if @sIOURatio > 0.1 begin
				set @sRollRatioIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			end
			else if @sCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			end
			else if @sCashRatio > 0.1 begin
				set @sRollRatioCash = @sRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			else if @sCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @sRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			END
            else if @sMIORatio > 0.1 begin
				set @sRollRatioMIO = @sRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioCapital)
			end
		end
		----------------------------------------------------------------------------------------------------
		IF (@pPreview = 'Y')
		BEGIN		
			Select @sRollTranDtlRatioRowNo, @pReferRID, 'C', @sCashAmt, @sRollRatioCash, @sCashRatio, @sUpdBy, @sUpdDt
			union all
			Select @sRollTranDtlRatioRowNo, @pReferRID, 'S', @sCapitalAmt, @sRollRatioCapital , @sCapitalRatio, @sUpdBy, @sUpdDt
			union all
			Select @sRollTranDtlRatioRowNo, @pReferRID, 'I', @sIOUAmt , @sRollRatioIOU, @sIOURatio, @sUpdBy, @sUpdDt
			union all
			Select @sRollTranDtlRatioRowNo, @pReferRID, 'CI', @sCIOUAmt, @sRollRatioCIOU, @sCIOURatio, @sUpdBy, @sUpdDt
			union all
			Select @sRollTranDtlRatioRowNo, @pReferRID, 'MI', @sMIOAmt, @sRollRatioMIO, @sMIORatio, @sUpdBy, @sUpdDt
		END
		ELSE
		BEGIN	
			If (Select COUNT(*) from eRollTranDtlRatio Where wReferRID=@pReferRID)= 0
			BEGIN
				---
				exec dbo.spaGetRowID @sCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
				insert into dbo.eRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
					values (@sRollTranDtlRatioRowNo, @pReferRID, 'C', @sCashAmt, @sRollRatioCash, @sCashRatio, @sUpdBy, @sUpdDt)
				---
				exec dbo.spaGetRowID @sCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
				insert into dbo.eRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
					values (@sRollTranDtlRatioRowNo, @pReferRID, 'S', @sCapitalAmt, @sRollRatioCapital , @sCapitalRatio, @sUpdBy, @sUpdDt)
				---
				exec dbo.spaGetRowID @sCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
				insert into dbo.eRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
					values (@sRollTranDtlRatioRowNo, @pReferRID, 'I', @sIOUAmt , @sRollRatioIOU, @sIOURatio, @sUpdBy, @sUpdDt)
				---
				exec dbo.spaGetRowID @sCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
				insert into dbo.eRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
					values (@sRollTranDtlRatioRowNo, @pReferRID, 'CI', @sCIOUAmt, @sRollRatioCIOU, @sCIOURatio, @sUpdBy, @sUpdDt)
				---
				exec dbo.spaGetRowID @sCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
				insert into dbo.eRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
					values (@sRollTranDtlRatioRowNo, @pReferRID, 'MI', @sMIOAmt, @sRollRatioMIO, @sMIORatio, @sUpdBy, @sUpdDt)
			END
			ELSE
			BEGIN
				Update eRollTranDtlRatio Set wRollInput=@sCashAmt, wRollRatio=@sRollRatioCash, wRatio=@sCashRatio 
						Where wReferRID = @pReferRID And wRollTypeCode = 'C'
				Update eRollTranDtlRatio Set wRollInput=@sCapitalAmt, wRollRatio=@sRollRatioCapital, wRatio=@sCapitalRatio 
						Where wReferRID = @pReferRID And wRollTypeCode = 'S'
				Update eRollTranDtlRatio Set wRollInput=@sIOUAmt, wRollRatio=@sRollRatioIOU, wRatio=@sIOURatio 
						Where wReferRID = @pReferRID And wRollTypeCode = 'I'
				Update eRollTranDtlRatio Set wRollInput=@sCIOUAmt, wRollRatio=@sRollRatioCIOU, wRatio=@sCIOURatio 
						Where wReferRID = @pReferRID And wRollTypeCode = 'CI'
				Update eRollTranDtlRatio Set wRollInput=@sMIOAmt, wRollRatio=@sRollRatioMIO, wRatio=@sMIORatio 
						Where wReferRID = @pReferRID And wRollTypeCode = 'MI'
			END
		END
	END
	
	






GO
