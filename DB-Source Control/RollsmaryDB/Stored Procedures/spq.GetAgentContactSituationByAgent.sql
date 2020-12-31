SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: CRM Dashboard -> 客戶接觸/禮遇 概況
		EXEC [spq].[GetAgentContactSituationByAgent] '1000031235'
	*/
CREATE PROCEDURE [spq].[GetAgentContactSituationByAgent]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        SET NOCOUNT ON;	

		/*DBML
		DECLARE @rtn TABLE (
			wFinalContactDate		DATETIME2
			wEntryNoContactCnt		INT,
			wThisMonthContactCnt	INT,
			wNeedContact			VARCHAR(1)
		)
		SELECT * FROM @rtn r RETURN
		--*/
		
		Declare 
			@FinalContactDate DATETIME2,
			@EntryNoContactCnt INT,
			@ThisMonthContactCnt INT,
			@NeedContact VARCHAR(1)

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
					
		WITH cteAgentContact AS (
			 SELECT RowID, wContactDateTime, wAgentCodeIn FROM dbo.eAgentContact AS eac
			 UNION ALL
			 SELECT RowID, wContactDateTime, wAgentCodeIn FROM arch.vwAgentContact AS vac
		),
		cteData
		AS (
			SELECT  ac.RowID,
					ac.wContactDateTime
			FROM    cteAgentContact ac
			WHERE @pAgentCodeIn = '' OR ac.wAgentCodeIn = @pAgentCodeIn
		)
		Select * INTO #sAllContact FROM cteData

		Select TOP 1 @FinalContactDate = c.wContactDateTime, 
					 @NeedContact = CASE WHEN (CONVERT(date,DATEADD(day, 30,c.wContactDateTime))) < CONVERT(date, GETDATE()) THEN 'T' ELSE 'F' END
		FROM #sAllContact c
		Order by c.wContactDateTime desc

		Select @ThisMonthContactCnt = Count(*)
		FROM #sAllContact c
		WHERE c.wContactDateTime >= DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)
		AND c.wContactDateTime < DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())+1, 0);


		--;With cteAllPlaceNotifyTran AS (
		--	SELECT epnt.RowID, epnt.wAgentCodeIn,epnt.wRollTranRID FROM dbo.ePlaceNotifyTran AS epnt
		--	UNION ALL
		--	SELECT vpnt.RowID, vpnt.wAgentCodeIn,vpnt.wRollTranRID FROM arch.vwPlaceNotifyTran AS vpnt
		--),
		;WITH cteAllRollTran AS
		(
			SELECT RowID,wTranNo,wAgentCodeIn FROM arch.vwRollTran WITH (NOLOCK)
			UNION ALL
			SELECT RowID,wTranNo,wAgentCodeIn FROM dbo.eRollTran WITH (NOLOCK)
		),
		cteAllMDContactNotes AS (
			SELECT emcn.RowID, emcn.wRollTranNo FROM dbo.eMDContactNotes AS emcn
			UNION ALL
			SELECT vmcn.RowID, vmcn.wRollTranNo FROM arch.vwMDContactNotes AS vmcn
		),
		cteEntryNoContact
		AS (
			SELECT COUNT(*) AS wCnt
            FROM     cteAllRollTran rt
			LEFT JOIN cteAllMDContactNotes mdcn ON mdcn.wRollTranNo = rt.wTranNo
			WHERE  @pAgentCodeIn = '' OR rt.wAgentCodeIn = @pAgentCodeIn
			AND mdcn.RowID IS NULL
		)
		Select @EntryNoContactCnt = cteEntryNoContact.wCnt
		FROM cteEntryNoContact

		Select	@FinalContactDate AS wFinalContactDate,
				@EntryNoContactCnt AS wEntryNoContactCnt,
				@ThisMonthContactCnt AS wThisMonthContactCnt,
				@NeedContact  AS wNeedContact
END;
GO
