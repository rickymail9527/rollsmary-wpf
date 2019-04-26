import { callApi, getAPIConfig } from "../utils/apiUtils";
import { apisc_root, getLicenseKey } from "../constants/config";
import { OTP as OTPActions } from "../constants/actionTypes";

export function resetOTP(params) {
  // console.log('PostVerify',params)

  let url = apisc_root + "/apiSC/v1/SetResetOTP/";
  let jsonBody = {
    license_key: getLicenseKey(params.sys_source),
    sys_source: params.sys_source,
    wRequestID: params.requestId
  };

  url+='?pData='+JSON.stringify(jsonBody);

  let config = getAPIConfig("POST", '');

  // console.log('body',jsonBody)
  
  return callApi(
    url,
    config,
    resetOTPRequest(params),
    resetOTPSuccess,
    resetOTPFail
  );
}

function resetOTPRequest(params) {
  return { type: OTPActions.RESET_OTP_REQUEST, params };
}

function resetOTPSuccess(response) {
  return { type: OTPActions.RESET_OTP_SUCCESS, response };
}
function resetOTPFail(error) {
  return { type: OTPActions.RESET_OTP_FAIL, error };
}

export function getRequestIDRemainTime(params) {
  let url;
  url = apisc_root + "/apiSC/v1/GetRequestIDRemainTime/";

  let jsonBody = {
    RequestID: params.RequestID,
  };

  // console.log(url);

  let config = getAPIConfig("POST", jsonBody);

  return callApi(
    url,
    config,
    getRequestIDRemainTimeRequest(params),
    getRequestIDRemainTimeSuccess,
    getRequestIDRemainTimeFail
  );
}

function getRequestIDRemainTimeRequest(params) {
  return {
    type: OTPActions.REMAIN_TIME_REQUEST,
    params
  };
}

function getRequestIDRemainTimeSuccess(response) {
  return {
    type: OTPActions.REMAIN_TIME_SUCCESS,
    response
  };
}
function getRequestIDRemainTimeFail(error) {
  return { type: OTPActions.REMAIN_TIME_FAIL, error };
}

export function startCounter(){
  return dispatch => {
    let id=setInterval(() => {    
      dispatch(decreaseCounter());
    }, 1000); 
    dispatch(setCounterId(id));    
  }
}
function decreaseCounter(){
  return {type: OTPActions.DECREASE_COUNTER};
}

function setCounterId(id){
  return {type: OTPActions.SET_COUNTER_ID,id};
}

