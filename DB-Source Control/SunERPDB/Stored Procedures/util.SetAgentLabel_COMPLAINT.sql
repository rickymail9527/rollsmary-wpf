SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_COMPLAINT] 
	/*
		
		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_COMPLAIN'

			投訴：COMPLAIN
			
		Trigger table--
		Complain + PitContact 

		exec [util].[SetAgentLabel_COMPLAIN] '', 'N', 0 ,''
		--查看戶口最後一次投訴的時間, 如果接觸時間是大於最後一次投訴時間, label 便會消除.

		OP#44948, 場面投訴標籤取消旅程條件
	*/

	@pAgentCodeIn	VARCHAR(14) = '',
	@pIsUpdate		CHAR(1) = 'N',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) = '' OUTPUT
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;



	DECLARE
		@sAgentCodeIn		VARCHAR(14),
		@sBeginTranCount	INT = 0,
		@sJson				NVARCHAR(MAX),
		@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';

	SET @sAgentCodeIn = @pAgentCodeIn

	CREATE TABLE #LabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30),
		LabelCount		INT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #CurrLabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30)
	)

	CREATE TABLE #ShowLabel (
		LabelCode		VARCHAR(30),
		RecType			VARCHAR(20)
	)

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_COMPLAINT'


	BEGIN
		;WITH cteMaxDtComplainList AS(
			SELECT ec.wAgentCodeIn, MAX(ec.wCrtDt) AS MaxCrtDt
			FROM CRM.dbo.eComplaint ec
			WHERE 
				(ec.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
				AND ec.wStatus = 'A' 
				GROUP BY ec.wAgentCodeIn
		),
		cteMaxPitContact AS (
			SELECT 
				pt.AgentCodeIn, 
				MAX(pcd.UpdDT) AS MaxContactDt
			FROM cteMaxDtComplainList cmcl		
			INNER JOIN dbo.PitTran AS pt 
				ON pt.AgentCodeIn = cmcl.wAgentCodeIn 
				AND pt.RecStatus != 'D'
			INNER JOIN dbo.PitContact AS pc
				ON pt.RowID = pc.PitTranRID
			INNER JOIN dbo.PitContactDtl AS pcd
				ON pcd.PitContactRID = pc.RowID 
			WHERE 
				pcd.RecType = 'PIT_CONTACT_TYPE' 
				AND pcd.ContactValue = 'Y' 
				AND pcd.ItemCode = 'COMPLAINCUSTOMER' 
				AND pc.RecStatus = 'A'
			GROUP BY pt.AgentCodeIn
		)	
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode 
		)
		SELECT cmcl.wAgentCodeIn, 'COMPLAIN' FROM cteMaxDtComplainList cmcl
		LEFT JOIN cteMaxPitContact cmp
			ON cmcl.wAgentCodeIn = cmp.AgentCodeIn
		WHERE 
			(cmp.AgentCodeIn IS NULL OR cmcl.MaxCrtDt > cmp.MaxContactDt)


		-- 新增Label
		INSERT INTO #LabelList
		(
			AgentCodeIn,
			LabelCode,
			LabelCount,
			RecordState
		)
		SELECT 
			cll.AgentCodeIn,
			cll.LabelCode,
			-1,
			'I' 
		FROM #ShowLabel sl
		INNER JOIN #CurrLabelList cll
			ON cll.LabelCode = sl.LabelCode
		LEFT JOIN dbo.AgentLabelSnapshot als
			ON als.LabelCode = cll.LabelCode
			AND als.AgentCodeIn = cll.AgentCodeIn
		WHERE 
			sl.RecType = 'COMPLAIN'
			AND als.AgentCodeIn IS NULL

		-- Del舊Label
		INSERT INTO #LabelList
		(
			AgentCodeIn,
			LabelCode,
			LabelCount,
			RecordState
		)
		SELECT 
			als.AgentCodeIn,
			als.LabelCode,
			als.LabelCount,
			'D' 
		FROM #ShowLabel sl
		INNER JOIN dbo.AgentLabelSnapshot als
			ON als.LabelCode = sl.LabelCode
		LEFT JOIN #CurrLabelList cll
			ON cll.LabelCode = als.LabelCode 
			AND cll.AgentCodeIn = als.AgentCodeIn
		WHERE 
			sl.RecType = 'COMPLAIN'
			AND (als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
			AND cll.AgentCodeIn IS NULL
	END
	
	
	IF @pIsUpdate = 'N'
	BEGIN
		SELECT * FROM #LabelList 
	END
	ELSE IF (SELECT COUNT(ll.AgentCodeIn) FROM #LabelList ll) > 0
	BEGIN
		BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			SELECT @sJson = (SELECT * FROM #LabelList FOR JSON AUTO)

			EXEC spa.SetAgentLabelSnapshot 
				@pJson = @sJson,      
                @pBaseJson = @sBaseJson,                 -- nvarchar(max)
                @pMainCompNo = 10,             -- int
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN            
                COMMIT;
			END

		END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  10, 10, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
		END CATCH;
	END

	IF object_id('tempdb..#LabelList') IS NOT NULL
		DROP TABLE #LabelList

	IF object_id('tempdb..#CurrLabelList') IS NOT NULL
		DROP TABLE #CurrLabelList

	IF object_id('tempdb..#ShowLabel') IS NOT NULL
		DROP TABLE #ShowLabel

END

GO
