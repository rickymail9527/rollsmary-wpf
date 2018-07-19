
IF NOT EXISTS ( SELECT  1
                FROM    RollsMary.dbo.mUsrSMSGroup
                WHERE   wSMSType = 'SMS_CRM_ADDITIONALEXPENSESBOOKING' )
    BEGIN
        INSERT  INTO RollsMary.dbo.mUsrSMSGroup
                ( wCompNo ,
                  wSMSGrp ,
                  wSMSType ,
                  wDesc ,
                  wType ,
                  wSeq
                )
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_ADDITIONALEXPENSESBOOKING' ,
                        N'其它消費' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND' ,
                        N'其它消費-退款' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_AIRTICKETBOOKING' ,
                        N'機票-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_AIRTICKETBOOKING_CANCEL' ,
                        N'機票-取消' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_AIRTICKETBOOKING_UPDATE' ,
                        N'機票-改票' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_AIRTICKETCLIENT' ,
                        N'機票乘客 - 改票' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_AIRTICKETCLIENT_REFUND' ,
                        N'機票乘客 - 退票' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_AIRTICKETCLIENT_WAIT' ,
                        N'機票乘客 - 待飛' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_AIRTICKETSTANDBY' ,
                        N'機票-待飛' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_CHECKINBOOKING' ,
                        N'流動登機服務' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_CHECKINBOOKING_CANCEL' ,
                        N'流動登機服務-取消' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_FERRYBOOKING' ,
                        N'船票-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_FERRYBOOKING_CANCEL' ,
                        N'船票-取消' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELIBOOKING' ,
                        N'直升機-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELIBOOKING_CHARTER' ,
                        N'直升機包機-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELIBOOKING_CHARTER_REFUND' ,
                        N'直升機包機-退款' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELIBOOKING_CHARTER_UPDATE' ,
                        N'直升機包機-更改' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELIBOOKING_REFUND' ,
                        N'直升機-退款' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELIBOOKING_UPDATE' ,
                        N'直升機-更改' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELICLIENT' ,
                        N'直昇機票乘客 - 改票' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HELICLIENT_REFUND' ,
                        N'直昇機票乘客 - 退票' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_HOTELCHANGE' ,
                        N'更改入住日期' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_LEADINGBOOKING' ,
                        N'警察開路' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_LEADINGBOOKING_REFUND' ,
                        N'警察開路 - 退款' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_PICKUPDROPOFFBOOKING' ,
                        N'接機或送機-服務' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_PICKUPDROPOFFBOOKING_REFUND' ,
                        N'接機或送機-服務 - 取消' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_PRIVATEPLANEBOOKING' ,
                        N'私人飛機' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_PRIVATEPLANEBOOKING_CANCEL' ,
                        N'私人飛機 - 取消' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_PRIVATEPLANEBOOKING_UPDATE' ,
                        N'私人飛機 - 更改' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_RESTAURANTBOOKING' ,
                        N'餐廳-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_RESTAURANTBOOKING_CANCEL' ,
                        N'餐廳-取消' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_ROOMBOOKING_COLLECTKEY' ,
                        N'取房卡-溫馨提示' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY' ,
                        N'確認房間-服務部取房卡' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL' ,
                        N'取消房間-服務部取房卡' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY' ,
                        N'確認房間-酒店取房卡' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL' ,
                        N'取消房間-酒店取房卡' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_SHOWBOOKING' ,
                        N'門票-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_SHOWBOOKING_REFUND' ,
                        N'門票-退款' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_SHOWBOOKING_REMIND' ,
                        N'門票 - 有票可取 - 溫馨提示' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_TOURGUIDEBOOKING' ,
                        N'導遊-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_TOURGUIDEBOOKING_REFUND' ,
                        N'導遊-退款' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_TRAVELPACKAGEBOOKING' ,
                        N'旅遊套票-預訂' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_TRAVELPACKAGEBOOKING_REFUND' ,
                        N'旅遊套票-退款' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_VISABOOKING' ,
                        N'簽證-服務' ,
                        'AGENT' ,
                        6
                UNION ALL
                SELECT  0 ,
                        'SMS_GRP_EXPENSE' ,
                        'SMS_CRM_VISABOOKING_REFUND' ,
                        N'簽證-服務 - 退費' ,
                        'AGENT' ,
                        6;
    END;
                