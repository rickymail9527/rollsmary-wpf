USE CRM
GO
WITH Temp AS(
SELECT 
       B.StrColumn AS wCode,A.RowID,A.StrXml
FROM
(
      SELECT  StrXml = CONVERT(xml,'<root><v>' + REPLACE(StrName, ',', '</v><v>') + '</v></root>'),RowID
      FROM (SELECT LEFT(wHotelCodeSCV,len(wHotelCodeSCV)-1) AS StrName,RowID FROM CRM.dbo.eHotelRequest hq where hq.wHotelCodeSCV is not null AND hq.wHotelCodeSCV!='') C
)A
OUTER APPLY
(
      SELECT StrColumn = N.v.value('.', 'nvarchar(40)')
      FROM A.StrXml.nodes('/root/v') N(v)
)B
),
Temp2 AS(
SELECT t.*,h.RowID AS wHotelRid FROM Temp t
INNER JOIN mHotel h ON h.wCode=t.wCode
),
Temp3 AS(
SELECT   d.RowID ,STUFF(( SELECT  ',' + CAST(x.wHotelRid AS VARCHAR)
                                                    FROM    Temp2 x
                                                    WHERE   x.RowID = d.RowID
                                                    ORDER BY x.RowID
                                                  FOR
                                                    XML PATH('')
                                                  ), 1, 1, '') AS wGrpHotelRid
    FROM     eHotelRequest d
    WHERE d.wHotelCodeSCV IS NOT NULL AND d.wHotelCodeSCV!=''
    GROUP BY d.RowID)

UPDATE hq
SET hq.wHotelRidSVC=t.wGrpHotelRid
FROM eHotelRequest hq
INNER JOIN Temp3 t ON hq.RowID=t.RowID



