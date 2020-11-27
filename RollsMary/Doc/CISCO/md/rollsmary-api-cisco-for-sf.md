RollsMary API for Cisco flow diagram (ver 1.0)
====================================
#### 1.0 Flow digram for Apps Pwd forgot
##### 1.1 APP TRIGGER FLOW:
```plantuml
@startuml
|SF App & PBX API|
start
:用戶輸入電話+CAPTCHA, 入到PW頁, 點忘記PW;
:popup要拿走OTP的選項, 只剩打電話;
:用戶點打電話, APP同時通知SERVER用戶目前APP的語言 (FOR之後語音);
|RollsMary|
:🆗PBX API call {CISCO_API_URL}/V1/getAgentByTelNo(
	string license_key,
	string dial_code,
	string tel_no 
)
>>> return agent info list;
|SF App & PBX API|
:如電話只綁了一個戶口, SKIP戶口號碼輸入;
:如多於一個綁定. 語音會叫他入戶口號碼 (數字格式, TBC有些戶口沒有數字;:格式的處理),;
' |RollsMary|
' :⬜️PBX API call SunFinance API -- getAgentInfo(
' 	string agentCode_Src
' )
' >>> return list of agent info (Agent > Auth(First));
' |SF App & PBX API|
if(戶口號碼輸入錯誤) then (否)
|SF App & PBX API|
:請用戶入IVR來認證;
else (是)
:如戶口號碼輸入錯誤, 會請用戶重新輸入 (失敗3次就結束);
' |RollsMary|
' :✅PBX API call {CISCO_API_URL}/V1/update_status
'  with new code (4001??);
 stop
endif
|RollsMary|
:✅PBX API call {CISCO_API_URL}/V1/update_status 
with IVR code (0002);
|SF App & PBX API|
if (Call {CISCO_API_URL}/V1/update_status
    with status (0000-正在核對戶主認証密碼) 認證成功?) then (否)
:如IVR輸入錯誤, 會請用戶重新輸入 (失敗3次就結束);
|RollsMary|
:✅PBX API call {CISCO_API_URL}/V1/update_status 
with IVR code (2000);
stop
else (是)
endif
|SF App & PBX API|
:如IVR輸入正確, 語音會播放臨時密碼;
|RollsMary|

:🆗PBX API call {CISCO_API_URL}/V1/get_agent_otp(
	string license_key,
	string agent_code_in, 
	string dial_code, 
	string tel_no
)
>>> return OTP & UUID & ref ID;
|SF App & PBX API|
:可點1字重播;
:用戶可以把臨時密碼填入APP;
|RollsMary|
:✅SF App call SunFinance API -- setVerifyAllPass;
|SF App & PBX API|
:顯示重設密碼頁;
:重設後顯示戶口頁, 選戶口後登入成功;
' |RollsMary|
' :⬜️PBX API call SunFinance API -- setFinanceApps(
' 	string dialCd,
' 	string tel,
' 	string processType,
' 	string resultCd "SUCCESS/FAIL"
' );
' |SF App & PBX API|
@enduml
```

##### 1.2 MARY TRIGGER FLOW: (這部分 帳房職員可聽到IVR 的錄音，但當播出一次性語音密碼時，職員只可聽到音樂)
```plantuml
@startuml
|SF App & PBX API|
|RollsMary|
start
:✅用戶打去賬房, Mary電話識別, popup與這電話有綁定的用戶;
:✅員工通過電話確認用戶後, 在mary選用戶,;
:🆗MARY UI新增BTN"重置密碼"鍵 (TBC字眼), 點撃它;
:🆗PBX 收到Mary API會開始電話驗證
(RollsMary Set IVR status code 0002);
|SF App & PBX API|
:播放放語音提示輸入密碼(IVR);
:客人密碼(IVR)輸入;
:Mary API進行驗證;
if (✅Call {CISCO_API_URL}/V1/update_status
    with status (0000-正在核對戶主認証密碼) 認證成功?) then (否)
  if (認證失敗三次?) then (是)
	|SF App & PBX API|
    :✅call {CISCO_API_URL}/V1/update_status
    with check IVR code if failed 3 times
    (0006-核對失敗);
  else (否)
    :✅Call {CISCO_API_URL}/V1/update_status
    with status (0000-正在核對戶主認証密碼); 再次認證;
  endif
	|RollsMary|
	:✅失敗三次(Mary界面都會有pop up);
	:✅如密碼不正確, 職員可重新操作;
	stop
else (是)
    |RollsMary|
    :✅RollsMary set IVR status 0007;
		|SF App & PBX API|
endif
|RollsMary|
:✅密碼正確(Mary界面都會有pop up);
:退出IVR連接帳房;
|SF App & PBX API|
:🆗RollsMary call PBX API
/corepbx/pin/otp?guid=&lang=&api_key=&appcode=&otp=;
:如密碼正確, 此時職員那邊會聽到音樂, 而在用戶那邊, 語音會播放臨時碼;
:用戶登入APP, 輸入電話+CAPTCHA後, 會顯示臨時密碼頁;
:顯示重設密碼頁;
:重設後顯示戶口頁, 選戶口後登入成功;
|RollsMary|
:✅SF App call SunFinance API -- setVerifyAllPass;

stop
@enduml
```