SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRefNoOperate_eRollTranRecordInsertXML]
/*
	取得[spa].[eRollTranRecordInsertXML] 所有有可能的新既Rolling 卡的RefNo
*/
	@wTranNo varchar(14),
	@wCompNo int,
	@wAgentCodeIn varchar(14),
	@wCardCode nvarchar(5),
	@wSettleInstantTranNo varchar(20),
	@wCurrCode varchar(3),
	@wChipCode varchar(10),
	@wPlayType varchar(10),
	@wRefNoBPlay VARCHAR(200),
	@pRefNoOperate varchar(400) OUTPUT
AS
BEGIN
	declare @sCompNo int, @sCardCode nvarchar(5), @sAgentCodeIn varchar(14), @sPeriodCodeIn varchar(14), @sDate datetime, @sShift char(1), @sSeqNo int
	DECLARE	@sInBackDayInsert AS BIT  = 0
    declare @sCurrCode varchar(3), @sPlayType varchar(10), @sChipCode varchar(10),@pShowType varchar(3);
	IF ISNULL(@wRefNoBPlay,'') != '' and isnull(@wSettleInstantTranNo ,'')!=''			
	begin
		--print  @wRefNoBPlay
		set @pShowType = ISNULL(@wRefNoBPlay, '')
		set @wRefNoBPlay=''
        -- Lego input xml 用左個wRefNoBplay來儲wShowType
        -- wRefNoBPLay 應該跟番加入去果一場, 如果 set empty 會變左無綁B數單號
        -- 但來到呢一步仲搵 wTranNo, 所以留待下面再 set 番入 @wRefNoBplay
	end
	else
	begin
		SET @pShowType = CASE WHEN ISNULL(@wRefNoBPlay,'') != '' THEN 
							CASE WHEN (
								SELECT isnull(SUM(wRatio+wShareRatio),0) 
								FROM eBPlayTranAgent bta 
								INNER JOIN eBPLayTran bt 
								ON bt.RowID = bta.wBPlayTranRID
								WHERE bt.wRefNo IN (SELECT item FROM dbo.fnSplit(@wRefNoBPlay, ','))
								AND bta.wAgentCodeIn = @wAgentCodeIn) > 0 
							THEN 'B' ELSE 'BX' END
						 ELSE '' END
	end

	if @wTranNo is not null and @wTranNo <> '' and @wTranNo <> '0' begin
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wCardCode, wCompNo, wTranNo from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wAgentCodeIn, wCardCode, wCompNo, wTranNo from dbo.eRollTran WITH (nolock)
		)
		select @sAgentCodeIn=wAgentCodeIn, @sCardCode = wCardCode, @sCompNo = wCompNo
			from cteAllRollTran --WITH(INDEX ())
			where wTranNo = @wTranNo 
	end

	-- 判斷係咪用新既Rolling 卡
	if @sCompNo is null or @sCompNo <> @wCompNo or @sAgentCodeIn <> @wAgentCodeIn or @sCardCode <> @wCardCode 
				or ((@sCurrCode<>@wCurrCode or @sPlayType=@wPlayType or @sChipCode<>@wChipCode) and ISNULL(@wSettleInstantTranNo, '') != '') begin

		if ISNULL(@wSettleInstantTranNo, '') != '' and @pShowType in ('B', 'BX') and isnull(@wTranNo,'')<>''
		begin
			
			;With cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wCardCode, wCompNo, wTranNo, wRefNoOperate from arch.vwRollTran WITH (nolock)
				UNION ALL
				Select RowID, wAgentCodeIn, wCardCode, wCompNo, wTranNo, wRefNoOperate  from dbo.eRollTran WITH (nolock)
			)
			SELECT
        		@pRefNoOperate = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoOperate ELSE '' END--用回原來的refno, no ouput
			FROM 
        		cteAllRollTran rt
			WHERE 
				rt.wTranNo =@wTranNo			
		end
		else
		begin
			;With cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wCardCode, wCompNo, wRefNoOperate, wCurrCode, wChipCode, wPlayType, wStatus from arch.vwRollTran WITH (nolock)
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wCardCode, wCompNo, wRefNoOperate, wCurrCode, wChipCode, wPlayType, wStatus from dbo.eRollTran WITH (nolock)
			)
			SELECT
        		@pRefNoOperate = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoOperate ELSE '' END--用回原來的refno, no ouput
			FROM 
        		cteAllRollTran rt
			LEFT JOIN
        		eRollTranDtlForeign rtdf ON rt.wTranNo = rtdf.wReferRID
			WHERE 
        		wCompNo = @wCompNo and wAgentCodeIn = @wAgentCodeIn and wCardCode = @wCardCode 
				and (ISNULL(@wSettleInstantTranNo, '') = '' or 
						(ISNULL(@wSettleInstantTranNo, '') != '' and wCurrCode =@wCurrCode and wChipCode=@wChipCode and wPlayType=@wPlayType) )
				and wStatus = 'O'

			AND
        		(ISNULL(@wSettleInstantTranNo, '') = '' OR rtdf.RowID IS NULL)
		end
	end

	--declare @pRefNoOperate1 varchar(200)
	--declare @pRefNoOperate2 varchar(200)

	--SELECT
	--	@pRefNoOperate1 = rt.wRefNoOperate
	--FROM 
 --       eRollTran rt
	--WHERE 
	--	rt.wTranNo =@pTranNo


	--SELECT
 --       @pRefNoOperate2 = rt.wRefNoOperate
	--FROM 
 --       eRollTran rt
	--LEFT JOIN
 --       eRollTranDtlForeign rtdf ON rt.wTranNo = rtdf.wReferRID
	--WHERE 
 --       wCompNo = @wCompNo and wAgentCodeIn = @wAgentCodeIn and wCardCode = @wCardCode 
	--	and (ISNULL(@wSettleInstantTranNo, '') = '' or 
	--			(ISNULL(@wSettleInstantTranNo, '') != '' and wCurrCode =@wCurrCode and wChipCode=@wChipCode and wPlayType=@wPlayType) )
	--	and wStatus = 'O'
	--AND
 --       (ISNULL(@wSettleInstantTranNo, '') = '' OR rtdf.RowID IS NULL)
	
	--if @pRefNoOperate1 is null
		
END	
GO
