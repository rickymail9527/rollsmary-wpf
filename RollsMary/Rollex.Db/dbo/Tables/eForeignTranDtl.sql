CREATE TABLE [dbo].[eForeignTranDtl] (
    [RowID]                                BIGINT          NOT NULL,
    [wForeignTranRID]                      BIGINT          NOT NULL,
    [wSeqNo]                               INT             CONSTRAINT [DF__eForeignT__wSeqN__475C8B58] DEFAULT ((0)) NOT NULL,
    [wCompNo]                              INT             NOT NULL,
    [wCageCodeIn]                          VARCHAR (14)    NOT NULL,
    [wCurDateTime]                         DATETIME2 (7)   CONSTRAINT [DF__eForeignT__wCurD__5B196B42] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                                DATE            NOT NULL,
    [wShift]                               CHAR (1)        NOT NULL,
    [wGunterID]                            VARCHAR (30)    NULL,
    [wPeriodCodeIn]                        VARCHAR (14)    NULL,
    [wGameSite]                            VARCHAR (30)    NOT NULL,
    [wGameSiteTax]                         NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wGame__4850AF91] DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn]                         VARCHAR (14)    NOT NULL,
    [wRollTranNo]                          VARCHAR (14)    NOT NULL,
    [wCommType]                            VARCHAR (5)     NOT NULL,
    [wCommRate]                            NUMERIC (18, 4) NOT NULL,
    [wDrinkRate]                           NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wDrin__4944D3CA] DEFAULT ((0)) NOT NULL,
    [wDiscountRebateRate]                  NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wDisc__4A38F803] DEFAULT ((0)) NOT NULL,
    [wTableName]                           NVARCHAR (50)   CONSTRAINT [DF__eForeignT__wTabl__4B2D1C3C] DEFAULT ('') NOT NULL,
    [wPlayType]                            VARCHAR (10)    NOT NULL,
    [wRemark]                              NVARCHAR (1000) NOT NULL,
    [wStatusPlace]                         CHAR (1)        CONSTRAINT [DF__eForeignT__wStat__3CC22EB0] DEFAULT ('') NOT NULL,
    [wStatusForeign]                       VARCHAR (5)     CONSTRAINT [DF__eForeignT__wStat__4D1564AE] DEFAULT ('') NOT NULL,
    [wStatusSMS]                           CHAR (1)        CONSTRAINT [DF__eForeignT__wStat__342CE8AF] DEFAULT ('0') NOT NULL,
    [wCapitalType]                         VARCHAR (15)    NULL,
    [wCapital]                             NUMERIC (18, 4) NOT NULL,
    [wCapitalTypeTemp]                     VARCHAR (15)    CONSTRAINT [DF_eForeignTranDtl_wCapitalTypeTemp] DEFAULT ('') NOT NULL,
    [wCapitalTemp]                         NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__4EFDAD20] DEFAULT ((0)) NULL,
    [wCapitalTempSMS]                      NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__4FF1D159] DEFAULT ((0)) NULL,
    [wCapitalCurrCode]                     VARCHAR (3)     NOT NULL,
    [wCapitalFxRate]                       NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCapi__50E5F592] DEFAULT ((1)) NOT NULL,
    [wCapitalFxRateDiv]                    NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCapi__51DA19CB] DEFAULT ((0)) NULL,
    [wDateFxRate]                          NUMERIC (12, 6) CONSTRAINT [DF_eForeignTranDtl_wDateFxRate] DEFAULT ((1)) NOT NULL,
    [wDateFxRateDiv]                       NUMERIC (12, 6) CONSTRAINT [DF_eForeignTranDtl_wDateFxRateDiv] DEFAULT ((1)) NOT NULL,
    [wCustAmount]                          NUMERIC (18, 4) NULL,
    [wCustCurrCode]                        VARCHAR (3)     CONSTRAINT [DF__eForeignT__wCust__35210CE8] DEFAULT ('') NOT NULL,
    [wCustFxRate]                          NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__53C2623D] DEFAULT ((1)) NOT NULL,
    [wCustFxRateDiv]                       NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__54B68676] DEFAULT ((0)) NULL,
    [wSettleCurrCode]                      VARCHAR (3)     NULL,
    [wAmount]                              NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wAmou__55AAAAAF] DEFAULT ((0)) NOT NULL,
    [wCapitalToCompFxRate]                 NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCapi__569ECEE8] DEFAULT ((1)) NULL,
    [wCapitalToCompFxRateDiv]              NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCapi__5792F321] DEFAULT ((1)) NULL,
    [wCustToCompFxRate]                    NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__5887175A] DEFAULT ((1)) NULL,
    [wCustToCompFxRateDiv]                 NUMERIC (12, 6) CONSTRAINT [DF__eForeignT__wCust__597B3B93] DEFAULT ((1)) NULL,
    [wRolling]                             NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wRoll__5A6F5FCC] DEFAULT ((0)) NOT NULL,
    [wWinLoss]                             NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wWinL__5B638405] DEFAULT ((0)) NOT NULL,
    [wSendAgentSMS]                        CHAR (1)        CONSTRAINT [DF__eForeignT__wSend__3F9E9B5B] DEFAULT ('N') NOT NULL,
    [wOpenBalance]                         NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wOpen__5D4BCC77] DEFAULT ((0)) NULL,
    [wOpenBalanceRemark]                   NVARCHAR (500)  CONSTRAINT [DF__eForeignT__wOpen__5E3FF0B0] DEFAULT ('') NULL,
    [wStartBy]                             BIGINT          NULL,
    [wEndBy]                               BIGINT          NULL,
    [wUpdBy]                               BIGINT          NOT NULL,
    [wUpdDt]                               DATETIME2 (7)   CONSTRAINT [DF__eForeignT__wUpdD__5C0D8F7B] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wGunterLogin]                         VARCHAR (30)    CONSTRAINT [DF__eForeignT__wGunt__305C57CB] DEFAULT ('') NULL,
    [wGunterPassword]                      VARCHAR (30)    CONSTRAINT [DF__eForeignT__wGunt__31507C04] DEFAULT ('') NULL,
    [wExternalAgentCodeName]               NVARCHAR (100)  CONSTRAINT [DF__eForeignT__wExte__611C5D5B] DEFAULT ('') NULL,
    [wFollowStaff]                         NVARCHAR (100)  CONSTRAINT [DF__eForeignT__wFoll__62108194] DEFAULT ('') NULL,
    [wCapitalTempRemark]                   NVARCHAR (100)  CONSTRAINT [DF__eForeignT__wCapi__6304A5CD] DEFAULT ('') NULL,
    [wMainDailySeqNo]                      INT             CONSTRAINT [DF__eForeignT__wMain__63F8CA06] DEFAULT ((0)) NULL,
    [wOnTableCapitalAmt]                   NUMERIC (18, 4) NULL,
    [wExpense]                             NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wExpe__64ECEE3F] DEFAULT ((0)) NOT NULL,
    [wCashOut]                             NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCash__65E11278] DEFAULT ((0)) NOT NULL,
    [wCreditDay]                           NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCred__66D536B1] DEFAULT ((0)) NOT NULL,
    [wAirTicketRebate]                     NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wAirT__67C95AEA] DEFAULT ((0)) NOT NULL,
    [wInDateTime]                          DATETIME2 (7)   CONSTRAINT [DF__eForeignT__wInDa__68BD7F23] DEFAULT (NULL) NULL,
    [wOutDateTime]                         DATETIME2 (7)   CONSTRAINT [DF__eForeignT__wOutD__69B1A35C] DEFAULT (NULL) NULL,
    [wAuthBy]                              BIGINT          NULL,
    [wPoint]                               NUMERIC (18, 4) NULL,
    [wFollowStaffTel]                      VARCHAR (26)    CONSTRAINT [DF__eForeignT__wFoll__1E87C053] DEFAULT ('') NOT NULL,
    [wCapitalThisGame]                     NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__1F7BE48C] DEFAULT ((0)) NOT NULL,
    [wCreditExpireDate]                    DATETIME2 (7)   NULL,
    [wQuickRepayDay]                       INT             CONSTRAINT [DF_eForeignTranDtl_wQuickRepayDay] DEFAULT ((0)) NOT NULL,
    [wQuickRepayExpireDate]                DATETIME2 (7)   NULL,
    [wQuickRepayCommRebateRate]            NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranDtl_wQuickRepayCommRebateRate] DEFAULT ((0)) NOT NULL,
    [wForeignCashRollQuickRepayRebateRate] NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranDtl_wForeignCashRollQuickRepayRebateRate] DEFAULT ((0)) NOT NULL,
    [wGambleTableDownAmt]                  NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranDtl_wGambleTableDownAmt] DEFAULT ((0)) NOT NULL,
    [wGambleTableUpAmt]                    NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranDtl_wGambleTableUpAmt] DEFAULT ((0)) NOT NULL,
    [wCapitalTmpStr]                       VARCHAR (200)   CONSTRAINT [DF_eForeignTranDtl_wCapitalTmpSMSStr] DEFAULT ('') NOT NULL,
    [wIsTourFinish]                        CHAR (1)        CONSTRAINT [DF_eForeignTranDtl_wIsTour] DEFAULT ('N') NOT NULL,
    CONSTRAINT [PK_eForeignTranDtl] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);
































GO
CREATE TRIGGER [dbo].[treForeignTranDtlLog] ON [dbo].[eForeignTranDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
	    DECLARE
        	@sTableName			VARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
	        @sAgentCodeIn		VARCHAR(14),
    	    @sRowId				BIGINT,
	        @sContentOld		NVARCHAR(MAX) = '',
    	    @sContentNew		NVARCHAR(MAX) = '',
	        @sUpdBy				BIGINT,
    	    @sUpdDt				DATETIME2(6),
    		@sRtnCode			INT,
	        @pErrMsg			NVARCHAR(2000)

		SELECT
    		@sTableName = OBJECT_NAME(parent_id)
		FROM
    		sys.triggers
		WHERE
    		object_id = @@PROCID

		IF EXISTS(SELECT * FROM inserted)
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'u'
			ELSE
				SELECT @sEventType = 'i'
		ELSE
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'd'
			ELSE
				SELECT @sEventType = '-'

    	DECLARE curData CURSOR FOR 
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END