SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCasinoByPerson] ( @wPersonRID BIGINT )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

    -- Insert statements for procedure here
        SELECT  RowID ,
                wPersonRID ,
                wCardType ,
                wCardNo ,
                wExpiryDate ,
                wStatus ,
                wCrtDt ,
                wCrtBy ,
                wUpdDt ,
                wUpdBy
        FROM    mPersonMemberCard pmc
        WHERE   wPersonRID = @wPersonRID
                AND pmc.wStatus = 'A';

    END;




GO
