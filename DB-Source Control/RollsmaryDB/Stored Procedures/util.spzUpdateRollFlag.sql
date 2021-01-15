SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzUpdateRollFlag]
(
	/*
		exec util.spzUpdateRollFlag '201503', 'N'
		exec util.spzUpdateRollFlag '201503', 'Y'
	*/
	@pYearMth varchar(6),
	@pUpdate		VARCHAR = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	----
	Create table #sRollTranDtl (
		wTranNo varchar(14) null,
		wSeqNo int null,
		wIsLocalCapitalOrg char(1) null,
		wIsMthInterestRollOrg char(1) null,
		wIsLocalCapital char(1) null,
		wIsMthInterestRoll char(1) null,
		wIsChange char(1) null,
		wSetType varchar(5),
		wRowID bigint,
		wYearMth varchar(6)
	);
	------------------------------------------------------
	Declare @sTranNo varchar(14), @sSeqNo int, @sIsLocalCapitalOrg char(1), @sIsMthInterestRollOrg char(1), @sSetType varchar(5), @sRowID bigint  
	Declare @sYearMth varchar(6), @sCur_TranNo varchar(14), @sCur_IsLocalCapital char(1), @sCur_IsMthInterestRoll char(1), @sIsChange char(1)
	----
	DECLARE cuTran CURSOR	
	FOR 
		With cteRollKey as (
			select wTranNo from eRollTranDtl where 
				wSetType='KEY' And wYear+wMonth >= @pYearMth
				And (isnull(wIsLocalCapital,'') ='Y' or isnull(wIsMthInterestRoll,'')='Y')
				Group by wTranNo
		)
		Select rd.wTranNo, rd.wSeqNo, rd.wIsLocalCapital, rd.wIsMthInterestRoll, rd.wSetType, rd.RowID, rd.wYear+rd.wMonth
			from eRollTranDtl rd
			inner join cteRollKey rk on rk.wTranNo=rd.wTranNo
			Order by rd.wYear, rd.wMonth, rd.wTranNo, rd.wSeqNo	
	OPEN cuTran
	FETCH NEXT FROM cuTran INTO @sTranNo, @sSeqNo, @sIsLocalCapitalOrg, @sIsMthInterestRollOrg, @sSetType, @sRowID, @sYearMth
	WHILE (@@FETCH_STATUS = 0)
	BEGIN		
		IF (@sSetType ='KEY') BEGIN		
			SET @sCur_TranNo = @sTranNo
			SET @sCur_IsLocalCapital = @sIsLocalCapitalOrg
			SET @sCur_IsMthInterestRoll = @sIsMthInterestRollOrg
		END
		----
		SET @sIsChange =''
		IF (@sCur_TranNo = @sCur_TranNo And (@sCur_IsLocalCapital <> @sIsLocalCapitalOrg Or @sCur_IsMthInterestRoll <> @sIsMthInterestRollOrg)) BEGIN
			SET @sIsChange ='Y'
		ENd
		----
		INSERT INTO #sRollTranDtl (wTranNo, wSeqNo, wIsLocalCapitalOrg, wIsMthInterestRollOrg, wIsLocalCapital, wIsMthInterestRoll,
				wIsChange, wSetType, wRowID, wYearMth)
		Select @sTranNo, @sSeqNo, @sIsLocalCapitalOrg, @sIsMthInterestRollOrg, 
				(CASE WHEN @sIsChange='Y' THEN @sCur_IsLocalCapital ELSE '' END), 
				(CASE WHEN @sIsChange='Y' THEN @sCur_IsMthInterestRoll ELSE '' END),
				@sIsChange, @sSetType, @sRowID, @sYearMth
		----		
		FETCH NEXT FROM cuTran INTO @sTranNo, @sSeqNo, @sIsLocalCapitalOrg, @sIsMthInterestRollOrg, @sSetType, @sRowID, @sYearMth
	END
	CLOSE cuTran
	DEALLOCATE cuTran
	
	----	
	--SELECT * FROM #sRollTranDtl Order by wYearMth, wTranNo, wSeqNo
	SELECT * FROM #sRollTranDtl Where wIsChange='Y'
	----------------------------------------------------------------------------------------
	IF (@pUpdate = 'Y') BEGIN
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;
				Update rd Set
						wIsLocalCapital = rdt.wIsLocalCapital,
						wIsMthInterestRoll = rdt.wIsMthInterestRoll
					From eRollTranDtl rd
					inner join #sRollTranDtl rdt on rdt.wRowID=rd.RowID
					Where rdt.wIsChange='Y' And rdt.wSetType != 'KEY'
			COMMIT
		END TRY
		BEGIN CATCH			
			ROLLBACK
		END CATCH						
	END
END




GO
