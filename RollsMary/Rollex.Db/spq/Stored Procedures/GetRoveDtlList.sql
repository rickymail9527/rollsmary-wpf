



CREATE PROCEDURE [spq].[GetRoveDtlList]
    (
      @pTranNo	VARCHAR(14)
    )
AS
    BEGIN
	/*
		版面：戶口 > 巨額報表管理
	*/
	 --SET NOCOUNT ON added to prevent extra result sets from
	 --interfering with SELECT statements.
        SET NOCOUNT ON;
	
	--dbml
    --    DECLARE @RtnResult TABLE
    --        (
				--RowID	bigint						NOT NULL,
				--wCompNo	int						NOT NULL,
				--wCompCName NVARCHAR(60)			NOT NULL,
				--wAgentCodeIn	varchar(14)			NOT NULL,
				--wAgentCode_Display	NVARCHAR(60) NOT NULL,
				--wCustomerRid	bigint				,
				--wTranNo	varchar(14)				NOT NULL,
				--wTranType	varchar(5)				NOT NULL,
				--wTenderType	varchar(10)			NOT NULL,
				--wType	varchar(10)					,
				--wAmount	numeric					NOT NULL,
				--wBankConc	varchar(10)				NOT NULL,
				--wTicketRefNo	varchar(30)			NOT NULL,
				--wRelName	nvarchar(60)			NOT NULL,
				--wFundTransfer	char(1)				NOT NULL,
				--wRefTable	varchar(50)				NOT NULL,
				--wRefRIDs	varchar(100)			NOT NULL,
				--wCurDateTime	datetime2			NOT NULL,
				--wUpdBy	bigint					NOT NULL,
				--wUpdByName nvarchar(60)			NOT NULL,
				--wUpdDt	datetime2				NOT NULL,
				--wAuthBy	bigint					,
				--wIsVoid	char(1)					NOT NULL
    --        );

    --    SELECT  *
    --    FROM    @RtnResult;
    --    RETURN;


     --Insert statements for procedure here
		SELECT ertd.RowID,
			ertd.wCompNo,
			mc.wCName AS wCompCName,
			ertd.wAgentCodeIn,
			ma.wAgentCode_Display,
			ertd.wCustomerRid,
			ertd.wTranNo,
			ertd.wTranType,
			ertd.wTenderType,
			ertd.wType,
			ertd.wAmount,
			ertd.wBankConc,
			ertd.wTicketRefNo,
			ertd.wRelName,
			ertd.wFundTransfer,
			ertd.wRefTable,
			ertd.wRefRIDs,
			ertd.wCurDateTime,
			ertd.wUpdBy,
			mu.wCName AS wUpdByName,
			ertd.wUpdDt,
			ertd.wAuthBy,
			ertd.wIsVoid
		FROM eRoveTranDtl ertd
		LEFT JOIN mCompany mc
			ON mc.wCompNo = ertd.wCompNo
		LEFT JOIN mAgent ma
			ON ma.wAgentCodeIn = ertd.wAgentCodeIn
		LEFT JOIN mUsr mu
			ON mu.RowID = ertd.wUpdBy
		WHERE (@pTranNo = ertd.wTranNo)
			AND wIsVoid = 'N';



    END;