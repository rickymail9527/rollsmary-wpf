--¸üÐÂÅf”µ“þ
update CRM.dbo.eUpdateFerryAndHeliCost
set wCalculateCostWay= CASE WHEN wTicketType='ST' THEN 'FT'
                            WHEN wTicketType='CO' THEN 'DP'
                            WHEN wTicketType='T' THEN 'NF'
                            WHEN wTicketType='SC' THEN 'ME'
                            WHEN wTicketType='L' THEN 'ME'
                            WHEN wTicketType='CT' THEN 'RR'
                            ELSE ''
                            END