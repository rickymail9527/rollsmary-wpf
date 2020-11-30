RollsMary API for Cisco flow diagram (ver 1.0)
====================================
#### 1.0 Flow digram of RollsMary & PBX communication
##### 1.1 Caller Display (Call from PBX to RollsMary)
```plantuml
@startuml
|PBX API|
start
:Client calls to PBX phone;

:Call RollsMary API to send the incoming call info

* {CISCO_API_URL}/V1/device_notice(
  string tel_ext,
  string contry_code,
  string tel_no,
  string display_type,
  string license_key
);

|RollsMary|

:Insert eTelRequest & ePushData records in RollsMary DB;
note right
  <b>Referrer:</b>
  * ✅//change RollsMary.dbo.eTelRequest//
====
  add wReferrerProfileRid in eTelRequest
end note
partition DB-SiganlR-Process {
  :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

  :SignalR push notification message to RollsMary Client;

  :RollsMary.Core's SignalR Hub forward notification message
  by MVVM(CiscoDataMessage) message;
}

:Popup "來電戶口/稍候" Option Dialog;

:Select "來電戶口";

:Popup agent list options related to that agent;
note right
  <b>Referrer:</b>
  * ✅//change RollsMary.dbo.GetAgentByTelNo//
====
  add eUsrSMSTel type <b>"REFERRER"</b>
	& join dbo.ReferrerProfile table
end note

:Select agent;

:Popup 查數易;

:查數易 > 認證 > press "開始電話認證"
* (Call WCF function--SetAPIPinVerify);
note right
  <b>Referrer:</b>
  * ✅//change WCF SetAPIPinVerify (and others)//
====
  add wReferrerProfileRid in SetAPIPinVerify (and others)
end note

:Update eTelRequest record with the selected agent info;
note right
  <b>Referrer:</b>
  * ✅//change GetTelRequest & SetTelRequest & dbml//
====
  add wReferrerProfileRid
end note


:Call PBX API to start IVR

* {PBX_API_URL}/pin/login(
  string guid,
  string language,
  string api_key
);

:Set PustData to 0002 (等待核對戶主認証密碼輸入);
|PBX API|

repeat
:Client input IVR;
:* Call {CISCO_API_URL}/V1/update_status
    with status (0000-正在核對戶主認証密碼);
if(Is Success?) then (yes)
  |RollsMary|
  :Set IVR status 0007;
   partition DB-SiganlR-Process {
    :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

    :SignalR push notification message to RollsMary Client;

    :RollsMary.Core's SignalR Hub forward notification message
    by MVVM(CiscoStatusMessage) message;
  }
  :Cache verified info for 30 mins;
  :Close IVR popup dialog;
  stop
else (no)
endif
|PBX API|
repeat while (Fail Cnt < 3 & not success) is (yes)
->no;
if (Failed 3 times?) then (yes)
  :* Call {CISCO_API_URL}/V1/update_status
    with check IVR code if failed 3 times
    (0006-核對失敗);
  
  |RollsMary|
  partition DB-SiganlR-Process {
    :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

    :SignalR push notification message to RollsMary Client;

    :RollsMary.Core's SignalR Hub forward notification message
    by MVVM(CiscoStatusMessage) message;
  }

  :Display message failed 3 times;

  :Enable buttons related to telephone system;
else (no, is success)
  |RollsMary|
  :Set IVR status 0007;
   partition DB-SiganlR-Process {
    :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

    :SignalR push notification message to RollsMary Client;

    :RollsMary.Core's SignalR Hub forward notification message
    by MVVM(CiscoStatusMessage) message;
  }
  :Cache verified info for 30 mins;
  :Close IVR popup dialog;
  stop
endif
stop
@enduml
```
##### 1.2 Click to dial (Call from RollsMary to PBX)
```plantuml
@startuml
|PBX API|
|RollsMary|
start
:User open Agent Summary > press "轉用電話認證";
note right
  <b>Referrer:</b>
  * ❌(Not implemented yet) //Add Referrer UI//
end note
:In Agent List at the bottom, press "撥號"
* (Call WCF function--SetAPIPinVerify);
note right
  <b>Referrer:</b>
  * ❌(Not implemented yet) //Add Referrer UI//
====
  ❌(Not implemented yet) call WCF function 
	to call ✅[spq].[GetIVRReferrer]
end note
:Insert eTelRequest record in RollsMary DB;

:Call PBX API to start IVR

* {PBX_API_URL}/clicktodial/register(
  string extension,
  string countrycode,
  string phonenum,
  string api_key,
  string guid
);
|PBX API|
:CISCO phone receives call;
:* Call {CISCO_API_URL}/V1/update_status
  (1200-已接通客戶);
|RollsMary|
partition DB-SiganlR-Process {
  :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

  :SignalR push notification message to RollsMary Client;

  :RollsMary.Core's SignalR Hub forward notification message
  by MVVM(CiscoStatusMessage) message;
}

:Enable buttons related to telephone system;

:press "開始電話認證"
* (Call WCF function--SetAPIPinVerify);

:Update eTelRequest record with the selected agent info;

:Call PBX API to start IVR

* {PBX_API_URL}/pin/login(
  string guid,
  string language,
  string api_key
);

:Set PustData to 0002 (等待核對戶主認証密碼輸入);
|PBX API|
repeat
:Client input IVR;
:* Call {CISCO_API_URL}/V1/update_status
    with status (0000-正在核對戶主認証密碼);
if(Is Success?) then (yes)
  |RollsMary|
  :Set IVR status 0007;
   partition DB-SiganlR-Process {
    :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

    :SignalR push notification message to RollsMary Client;

    :RollsMary.Core's SignalR Hub forward notification message
    by MVVM(CiscoStatusMessage) message;
  }
  :Cache verified info for 30 mins;
  :Close IVR popup dialog;
stop
else (No)
endif
|PBX API|
repeat while (Fail Cnt < 3 & not success) is (yes)
->no;
if (Failed 3 times) then (yes)
  :* Call {CISCO_API_URL}/V1/update_status
    with check IVR code if failed 3 times
    (0006-核對失敗);
  
  |RollsMary|
  partition DB-SiganlR-Process {
    :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

    :SignalR push notification message to RollsMary Client;

    :RollsMary.Core's SignalR Hub forward notification message
    by MVVM(CiscoStatusMessage) message;
  }

  :Display message failed 3 times;

  :Enable buttons related to telephone system;
else (Is Success)
  |RollsMary|
  :Set IVR status 0007;
   partition DB-SiganlR-Process {
    :SignalR/database-trigger(UAT stage) receive DB new data event from SQLDepedency;

    :SignalR push notification message to RollsMary Client;

    :RollsMary.Core's SignalR Hub forward notification message
    by MVVM(CiscoStatusMessage) message;
  }
  :Cache verified info for 30 mins;
	note right
  <b>Referrer:</b>
  * ❌(Not implemented yet) //Add Referrer Info in cache//
end note
  :Close IVR popup dialog;
  stop
endif

stop
@enduml
```