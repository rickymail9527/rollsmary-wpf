/****** Object:  Table [dbo].[mAgentCompRelate]    Script Date: 2/5/2018 11:57:28 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[mAgentCompRelate](
	[wCompNo] [INT] NOT NULL,
	[wShareGrp] [NVARCHAR](10) NOT NULL,
	[wAgentCodeIn] [VARCHAR](14) NOT NULL,
	[wStatus] [VARCHAR](1) NOT NULL CONSTRAINT [DF_mAgentCompRelate_wStatus]  DEFAULT ('A'),
	[wUpdDt] [DATETIME2](7) NOT NULL CONSTRAINT [DF_mAgentCompRelate_wUpdDt]  DEFAULT ([dbo].[fnUTC8Now]()),
 CONSTRAINT [PK_mAgentCompRelate] PRIMARY KEY CLUSTERED 
(
	[wCompNo] ASC,
	[wShareGrp] ASC,
	[wAgentCodeIn] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_DFG]
) ON [OLTP_DFG]

GO

SET ANSI_PADDING OFF
GO


-------------------------------------------------
-- Insert Data
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'EB',	'1000010359' -- EB1  海外部
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'EE',	'5000010360' -- EE1  幸運籌碼(澳門)
																											 
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 50, 'XX',	'5000010578' -- XX1  威尼斯人太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 80, 'XX',	'5000010579' -- XX2  巴黎人太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 90, 'XX',	'1000010580' -- XX3  皇冠太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 27, 'XX',	'1000010583' -- XX4  新濠影匯太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 28, 'XX',	'1000032471' -- XX5  金沙城太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 25, 'XX',	'2500010584' -- XX6  凱旋門太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 26, 'XX',	'2500010584' -- XX6  凱旋門太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 23, 'XX',	'2300010585' -- XX7  四季太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 21, 'XX',	'2100010586' -- XX8  銀河1太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 29, 'XX',	'9500026250' -- XX9  銀河2太陽城

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 36, 'JJ',	'9500026193' -- JJ1	 馬尼拉新濠太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 37, 'JJ',	'9500026193' -- JJ1	 馬尼拉新濠太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 33, 'JJ',	'9500026194' -- JJ2	 馬尼拉晨麗太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 34, 'JJ',	'9500026194' -- JJ2	 馬尼拉晨麗太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 39, 'JJ',	'9500026194' -- JJ2	 馬尼拉晨麗太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'JJ',	'9500026195' -- JJ3	 馬尼拉市場部電投客人
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 41, 'JJ',	'9500027060' -- JJ5	 馬尼拉索菲特太陽城

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'EEO',	'9500026944' -- EEO1 海外部客人

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'JJS',	'9500026254' -- JJS1 馬尼拉員工介紹新客戶轉碼戶口

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'XXXO','9500026943' -- XXXO1 市場部客人
	
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'ZZ',	'1000010601' -- ZZ1 公司
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 24, 'ZZ',	'1000046954' -- ZZ2 銀河卡利太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 85, 'ZZ',	'1000048583' -- ZZ4 新濠鋒太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 86, 'ZZ',	'1000053090' -- ZZ5 MGM2太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 61, 'ZZ',	'9500026147' -- ZZ7 永利1太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 70, 'ZZ',	'7000010604' -- ZZ9 永利皇宮太陽成

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'ZZS',	'2800020162' -- ZZS1 員工介紹新客戶轉碼戶口

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'XBD',	'9500026405' -- XBD1 業務部轉介

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 31, 'EO',	'1000049251' -- EO1 墨爾本皇冠太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 35, 'EO',	'9500026109' -- EO2 韓國華克太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 30, 'EO',	'1000056218' -- EO3 卡卡灣太陽城
INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 51, 'EO',	'9500026162' -- EO4 越南皇冠太陽城

INSERT INTO mAgentCompRelate ( wCompNo, wShareGrp, wAgentCodeIn ) SELECT 0,  'AA',	'1000010180' -- AA1	

-------------------------------------------------
-- Insert Trigger
USE [RollsMary]
GO

/****** Object:  Trigger [dbo].[trmAgentCompRelateLog]    Script Date: 3/5/2018 12:52:58 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE TRIGGER [dbo].[trmAgentCompRelateLog] ON [dbo].[mAgentCompRelate]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow DATETIME = GETDATE()
	DECLARE @sContext_info VARBINARY(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
	    DECLARE
        	@sTableName			VARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
        	@sShareGrp			NVARCHAR(10),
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
            	NULL AS RowID, wCompNo, NULL AS wCageCodeIn, wAgentCodeIn, NULL AS wUpdBy, wUpdDt, 
                (SELECT * FROM inserted FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	NULL AS RowID, wCompNo, NULL AS wCageCodeIn, wAgentCodeIn, NULL AS wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted FOR XML AUTO) AS wContentOld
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



GO


