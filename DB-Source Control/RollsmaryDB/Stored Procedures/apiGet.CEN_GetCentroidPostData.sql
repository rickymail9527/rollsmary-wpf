SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CEN_GetCentroidPostData] ( @pAgentCodeIn NVARCHAR(18) )
AS
    BEGIN
	/*This procdure */
        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        ;
        WITH    cteEndPoint
                  AS ( SELECT TOP 1
                                wValue
                       FROM     dbo.mSysTable
                       WHERE    wItemCode = 'CENTROID_WEBAPI_ENDPOINT'),
                cteVisCentroid
                  AS ( SELECT TOP 1
                                wValue
                       FROM     dbo.mSysTable
                       WHERE    wItemCode = 'IS_VIS_CENTROID'),
                ctePublicKey
                  AS ( SELECT TOP 1
                                wValue
                       FROM     dbo.mSysTable
                       WHERE    wItemCode = 'CENTROID_PUBLIC_KEY'),
                cteJunketCode
                  AS ( SELECT TOP 1
                                wValue
                       FROM     dbo.mSysTable
                       WHERE    wItemCode = 'CENTROID_JUNKET_CODE')
            SELECT  a.RowID,
                    a.wAgentCode,
                    a.wAgentCodeIn,
                    a.wCName,
                    a.wEName,
                    a.wBirthDate,
                    a.wIDType,
                    a.wIDNo,
                    e.wValue AS wEndPoint,
                    v.wValue AS wVisCentroid,
                    p.wValue AS wPublicKey,
                    j.wValue AS wJunketCode
            FROM    dbo.mAgent a,
                    cteEndPoint e,
                    cteVisCentroid v,
                    ctePublicKey p,
                    cteJunketCode j
            WHERE   a.wAgentCodeIn = @pAgentCodeIn
                    AND a.wStatus = 'A';
           
    END;	
		 


GO
